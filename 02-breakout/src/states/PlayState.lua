PlayState = Class({ __includes = BaseState })

local POWERUP_DROP_CHANCE = 0.25
local KEY_DROP_CHANCE_WHEN_LOCKED = 0.5
local KEY_FALLBACK_INTERVAL = 6
local LOCKED_BRICK_BONUS = 1000
local EXTRA_BALLS_COUNT = 2

function PlayState:enter(params)
    self.paddle = params.paddle
    self.bricks = params.bricks
    self.health = params.health
    self.score = params.score
    self.highScores = params.highScores
    self.level = params.level
    self.recoverPoints = params.recoverPoints
    self.hasKey = params.hasKey or false

    local ball = params.ball
    ball.dx = math.random(-200, 200)
    ball.dy = math.random(-50, -60)

    self.balls = { ball }
    self.powerups = {}
    self.keyFallbackTimer = 0
end

function PlayState:hasLockedBrick()
    for _, brick in pairs(self.bricks) do
        if brick.inPlay and brick.locked then
            return true
        end
    end
    return false
end

function PlayState:hasActiveKeyPowerup()
    for _, powerup in ipairs(self.powerups) do
        if powerup.inPlay and powerup.kind == Powerup.KEY then
            return true
        end
    end
    return false
end

-- Spawn two additional balls above the paddle when the multi-ball powerup is collected.
function PlayState:spawnExtraBalls()
    for _ = 1, EXTRA_BALLS_COUNT do
        local ball = Ball(math.random(7))
        ball.x = self.paddle.x + self.paddle.width / 2 - ball.width / 2
        ball.y = self.paddle.y - ball.height
        ball.dx = math.random(-200, 200)
        ball.dy = math.random(-60, -50)
        table.insert(self.balls, ball)
    end
end

-- Randomly drop a multi-ball or key powerup from a hit brick.
function PlayState:maybeSpawnPowerup(brick)
    if math.random() > POWERUP_DROP_CHANCE then
        return
    end

    local needsKey = self:hasLockedBrick() and not self.hasKey and not self:hasActiveKeyPowerup()
    local kind = Powerup.MULTI_BALL
    if needsKey and math.random() < KEY_DROP_CHANCE_WHEN_LOCKED then
        kind = Powerup.KEY
    end

    table.insert(self.powerups, Powerup(brick.x + brick.width / 2 - 8, brick.y, kind))
end

function PlayState:update(dt)
    if self.paused then
        if love.keyboard.wasPressed('space') then
            self.paused = false
            gSounds['pause']:play()
        else
            return
        end
    elseif love.keyboard.wasPressed('space') then
        self.paused = true
        gSounds['pause']:play()
        return
    end

    self.paddle:update(dt)

    -- Fallback timer to guarantee a key powerup drops if a locked brick remains.
    if self:hasLockedBrick() and not self.hasKey and not self:hasActiveKeyPowerup() then
        self.keyFallbackTimer = self.keyFallbackTimer + dt
        if self.keyFallbackTimer >= KEY_FALLBACK_INTERVAL then
            self.keyFallbackTimer = 0
            table.insert(self.powerups, Powerup(math.random(16, VIRTUAL_WIDTH - 32), 16, Powerup.KEY))
        end
    else
        self.keyFallbackTimer = 0
    end

    for i = #self.powerups, 1, -1 do
        local powerup = self.powerups[i]
        powerup:update(dt)

        if powerup.inPlay and powerup:collides(self.paddle) then
            powerup.inPlay = false
            gSounds['recover']:play()

            if powerup.kind == Powerup.MULTI_BALL then
                self:spawnExtraBalls()
            elseif powerup.kind == Powerup.KEY then
                self.hasKey = true
            end
        end

        if not powerup.inPlay then
            table.remove(self.powerups, i)
        end
    end

    for i = #self.balls, 1, -1 do
        local ball = self.balls[i]
        ball:update(dt)

        if ball:collides(self.paddle) then
            ball.y = self.paddle.y - 8
            ball.dy = -ball.dy

            local isPaddleMovingLeft = self.paddle.dx < 0
            local isPaddleMovingRight = self.paddle.dx > 0
            local paddleCenter = self.paddle.x + self.paddle.width / 2

            local startingBounceDX = 50
            local bounceAngleMultiplier = 8

            if ball.x < paddleCenter and isPaddleMovingLeft then
                local ballOffset = paddleCenter - ball.x
                ball.dx = -startingBounceDX - bounceAngleMultiplier * ballOffset
            elseif ball.x > paddleCenter and isPaddleMovingRight then
                local ballOffset = ball.x - paddleCenter
                ball.dx = startingBounceDX + bounceAngleMultiplier * ballOffset
            end

            gSounds['paddle-hit']:play()
        end

        for _, brick in pairs(self.bricks) do
            if brick.inPlay and ball:collides(brick) then
                local wasLocked = brick.locked
                local hitPoints = brick.tier * 200 + brick.color * 25
                local damaged = brick:hit(self.hasKey)

                if damaged then
                    if wasLocked then
                        self.score = self.score + LOCKED_BRICK_BONUS
                    else
                        self.score = self.score + hitPoints
                    end

                    self:maybeSpawnPowerup(brick)

                    -- Grow paddle when score crosses the current threshold.
                    if self.score >= self.paddle.growPoints then
                        self.paddle:resize(1)
                        self.paddle.growPoints = self.paddle.growPoints + 2000
                    end

                    if self.score > self.recoverPoints then
                        self.health = math.min(3, self.health + 1)
                        self.recoverPoints = math.min(100000, self.recoverPoints * 2)
                        gSounds['recover']:play()
                    end

                    if self:checkVictory() then
                        gSounds['victory']:play()

                        gStateMachine:change('victory', {
                            level = self.level,
                            paddle = self.paddle,
                            health = self.health,
                            score = self.score,
                            highScores = self.highScores,
                            ball = ball,
                            recoverPoints = self.recoverPoints,
                        })
                        return
                    end
                end

                local BALL_RADIUS = 4
                local BRICK_W, BRICK_H = brick.width, brick.height

                local cxB, cyB = brick.x + BRICK_W / 2, brick.y + BRICK_H / 2
                local cxb, cyb = ball.x + BALL_RADIUS, ball.y + BALL_RADIUS

                local ox = cxB - cxb
                local oy = cyB - cyb

                local px = BRICK_W / 2 + BALL_RADIUS - math.abs(ox)
                local py = BRICK_H / 2 + BALL_RADIUS - math.abs(oy)

                if px < py then
                    ball.dx = -ball.dx
                    ball.x = ball.x + (ox > 0 and -px or px)
                else
                    ball.dy = -ball.dy
                    ball.y = ball.y + (oy > 0 and -py or py)
                end

                if math.abs(ball.dy) < 150 then
                    ball.dy = ball.dy * 1.02
                end

                break
            end
        end

        if ball.y >= VIRTUAL_HEIGHT then
            table.remove(self.balls, i)
        end
    end

    if #self.balls == 0 then
        self.health = self.health - 1
        gSounds['hurt']:play()

        if self.health == 0 then
            gStateMachine:change('game-over', {
                score = self.score,
                highScores = self.highScores,
            })
        else
            -- Shrink paddle when losing a heart.
            self.paddle:resize(-1)
            gStateMachine:change('serve', {
                paddle = self.paddle,
                bricks = self.bricks,
                health = self.health,
                score = self.score,
                highScores = self.highScores,
                level = self.level,
                recoverPoints = self.recoverPoints,
                hasKey = self.hasKey,
            })
        end
        return
    end

    for _, brick in pairs(self.bricks) do
        brick:update(dt)
    end

    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    end
end

function PlayState:render()
    for _, brick in pairs(self.bricks) do
        brick:render()
    end
    for _, brick in pairs(self.bricks) do
        brick:renderParticles()
    end

    for _, powerup in ipairs(self.powerups) do
        powerup:render()
    end

    self.paddle:render()
    for _, ball in ipairs(self.balls) do
        ball:render()
    end

    if self.hasKey then
        love.graphics.draw(gTextures['main'], gFrames['powerups'][Powerup.KEY], VIRTUAL_WIDTH - 120, 2, 0, 0.75, 0.75)
    end

    renderScore(self.score)
    renderHealth(self.health)
    if self.paused then
        love.graphics.setFont(gFonts['large'])
        love.graphics.printf('PAUSED', 0, VIRTUAL_HEIGHT / 2 - 16, VIRTUAL_WIDTH, 'center')
    end
end

function PlayState:checkVictory()
    for _, brick in pairs(self.bricks) do
        if brick.inPlay then
            return false
        end
    end

    return true
end
