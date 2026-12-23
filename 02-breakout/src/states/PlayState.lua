--[[
    CS50 2D
    Breakout Remake

    -- PlayState Class --

    Author: Colton Ogden
    cogden@cs50.harvard.edu

    Represents the state of the game in which we are actively playing;
    player should control the paddle, with the ball actively bouncing between
    the bricks, walls, and the paddle. If the ball goes below the paddle, then
    the player should lose one point of health and be taken either to the Game
    Over screen if at 0 health or the Serve screen otherwise.
]]

PlayState = Class{__includes = BaseState}

--[[
    We initialize what's in our PlayState via a state table that we pass between
    states as we go from playing to serving.
]]
function PlayState:enter(params)
    self.paddle = params.paddle
    self.bricks = params.bricks
    self.health = params.health
    self.score = params.score
    self.highScores = params.highScores
    self.level = params.level

    self.recoverPoints = params.recoverPoints

    -- give ball random starting velocity
    local ball = params.ball
    ball.dx = math.random(-200, 200)
    ball.dy = math.random(-50, -60)

    -- [ASSIGNMENT] support multiple active balls, falling powerups, and key state
    self.balls = { ball }
    self.powerups = {}
    self.hasKey = params.hasKey or false
    self.keyFallbackTimer = 0
end

-- [ASSIGNMENT] helpers for locked bricks and powerup spawning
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

function PlayState:spawnExtraBalls()
    for _ = 1, 2 do
        local ball = Ball(math.random(7))
        ball.x = self.paddle.x + self.paddle.width / 2 - ball.width / 2
        ball.y = self.paddle.y - ball.height
        ball.dx = math.random(-200, 200)
        ball.dy = math.random(-60, -50)
        table.insert(self.balls, ball)
    end
end

function PlayState:maybeSpawnPowerup(brick)
    if math.random() > 0.25 then
        return
    end

    local needsKey = self:hasLockedBrick() and not self.hasKey and not self:hasActiveKeyPowerup()
    local kind = Powerup.MULTI_BALL
    if needsKey and math.random() < 0.5 then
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

    -- update positions based on velocity
    self.paddle:update(dt)

    -- [ASSIGNMENT] fallback timer so a key powerup always drops when a locked brick remains
    if self:hasLockedBrick() and not self.hasKey and not self:hasActiveKeyPowerup() then
        self.keyFallbackTimer = self.keyFallbackTimer + dt
        if self.keyFallbackTimer >= 6 then
            self.keyFallbackTimer = 0
            table.insert(self.powerups, Powerup(math.random(16, VIRTUAL_WIDTH - 32), 16, Powerup.KEY))
        end
    else
        self.keyFallbackTimer = 0
    end

    -- [ASSIGNMENT] update falling powerups and handle paddle collection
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

    -- [ASSIGNMENT] update and check collisions for every active ball
    for i = #self.balls, 1, -1 do
        local ball = self.balls[i]
        ball:update(dt)

        if ball:collides(self.paddle) then
            -- raise ball above paddle in case it goes below it, then reverse dy
            ball.y = self.paddle.y - 8
            ball.dy = -ball.dy

            --
            -- tweak angle of bounce based on where it hits the paddle
            --

            local isPaddleMovingLeft = self.paddle.dx < 0
            local isPaddleMovingRight = self.paddle.dx > 0
            local paddleCenter = self.paddle.x + self.paddle.width / 2

            -- adjustable values for the feel of bounce speed/angle
            local startingBounceDX = 50
            local bounceAngleMultiplier = 8

            -- if we hit the paddle on its left side while moving left...
            if ball.x < paddleCenter and isPaddleMovingLeft then
                local ballOffset = paddleCenter - ball.x
                ball.dx = -startingBounceDX - bounceAngleMultiplier * ballOffset

            -- else if we hit the paddle on its right side while moving right...
            elseif ball.x > paddleCenter and isPaddleMovingRight then
                local ballOffset = ball.x - paddleCenter
                ball.dx = startingBounceDX + bounceAngleMultiplier * ballOffset
            end

            gSounds['paddle-hit']:play()
        end

        -- detect collision across all bricks with the ball
        for k, brick in pairs(self.bricks) do

            -- only check collision if we're in play
            if brick.inPlay and ball:collides(brick) then
                -- [ASSIGNMENT] handle locked brick hit, bonus points, powerups, and paddle growth
                local wasLocked = brick.locked
                local hitPoints = brick.tier * 200 + brick.color * 25
                local damaged = brick:hit(self.hasKey)

                if damaged then
                    if wasLocked then
                        self.score = self.score + 1000
                    else
                        self.score = self.score + hitPoints
                    end

                    self:maybeSpawnPowerup(brick)

                    if self.score >= self.paddle.growPoints then
                        self.paddle:resize(1)
                        self.paddle.growPoints = self.paddle.growPoints + 2000
                    end

                    -- if we have enough points, recover a point of health
                    if self.score > self.recoverPoints then
                        -- can't go above 3 health
                        self.health = math.min(3, self.health + 1)

                        -- multiply recover points by 2
                        self.recoverPoints = math.min(100000, self.recoverPoints * 2)

                        -- play recover sound effect
                        gSounds['recover']:play()
                    end

                    -- go to our victory screen if there are no more bricks left
                    if self:checkVictory() then
                        gSounds['victory']:play()

                        gStateMachine:change('victory', {
                            level = self.level,
                            paddle = self.paddle,
                            health = self.health,
                            score = self.score,
                            highScores = self.highScores,
                            ball = ball,
                            recoverPoints = self.recoverPoints
                        })
                        return
                    end
                end

                --
                -- collision code for bricks
                --
                -- we check to see how much we overlap on the brick between X and Y axes;
                -- the delta between the centers of the brick and ball will help us pinpoint
                -- which side, and then how far in the ball has overlapped will determine
                -- whether to prioritize a Y bounce or an X bounce

                local BALL_RADIUS = 4
                local BRICK_W, BRICK_H = brick.width, brick.height

                -- centers of X and Y of our brick and ball
                local cxB, cyB = brick.x + BRICK_W / 2, brick.y + BRICK_H / 2
                local cxb, cyb = ball.x + BALL_RADIUS, ball.y + BALL_RADIUS

                -- signed collision offsets between brick and ball
                local ox = cxB - cxb
                local oy = cyB - cyb

                -- penetration depth of the ball on X and Y;
                -- add half-extents of brick and ball, then subtract
                -- amount of overlap on that axis; the higher penetration
                -- depth is the prioritized collision and axis of bounce
                local px = BRICK_W / 2 + BALL_RADIUS - math.abs(ox)
                local py = BRICK_H / 2 + BALL_RADIUS - math.abs(oy)

                if px < py then
                    ball.dx = -ball.dx
                    ball.x = ball.x + (ox > 0 and -px or px)
                else
                    ball.dy = -ball.dy
                    ball.y = ball.y + (oy > 0 and -py or py)
                end

                -- slightly scale the y velocity to speed up the game, capping at +- 150
                if math.abs(ball.dy) < 150 then
                    ball.dy = ball.dy * 1.02
                end

                -- only allow colliding with one brick, for corners
                break
            end
        end

        -- remove ball if it falls below bounds
        if ball.y >= VIRTUAL_HEIGHT then
            table.remove(self.balls, i)
        end
    end

    -- [ASSIGNMENT] only lose a heart and shrink paddle when all balls are gone
    if #self.balls == 0 then
        self.health = self.health - 1
        gSounds['hurt']:play()

        if self.health == 0 then
            gStateMachine:change('game-over', {
                score = self.score,
                highScores = self.highScores
            })
        else
            self.paddle:resize(-1)
            gStateMachine:change('serve', {
                paddle = self.paddle,
                bricks = self.bricks,
                health = self.health,
                score = self.score,
                highScores = self.highScores,
                level = self.level,
                recoverPoints = self.recoverPoints,
                hasKey = self.hasKey
            })
        end
        return
    end

    -- for rendering particle systems
    for k, brick in pairs(self.bricks) do
        brick:update(dt)
    end

    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    end
end

function PlayState:render()
    -- render bricks
    for k, brick in pairs(self.bricks) do
        brick:render()
    end

    -- render all particle systems
    for k, brick in pairs(self.bricks) do
        brick:renderParticles()
    end

    -- [ASSIGNMENT] render powerups, all active balls, and key HUD indicator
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

    -- pause text, if paused
    if self.paused then
        love.graphics.setFont(gFonts['large'])
        love.graphics.printf("PAUSED", 0, VIRTUAL_HEIGHT / 2 - 16, VIRTUAL_WIDTH, 'center')
    end
end

function PlayState:checkVictory()
    for k, brick in pairs(self.bricks) do
        if brick.inPlay then
            return false
        end
    end

    return true
end
