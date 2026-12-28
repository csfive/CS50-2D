local push = require('lib.push')

local W, H = 1280, 720
local VW, VH = 432, 243
local PADDLE_W, PADDLE_H = 64, 16
local PADDLE_SPEED = 200
local BALL_SIZE = 8
local BALL_SPEED = 180
local BRICK_W, BRICK_H = 32, 16
local BRICK_COLS = 11
local ROW_HP = { 3, 2, 2, 1, 1 }
local MAX_LIVES = 3

local BRICK_COLORS = {
    { 0.39, 0.61, 1.00 }, -- blue
    { 0.42, 0.75, 0.18 }, -- green
    { 0.85, 0.34, 0.39 }, -- red
    { 0.84, 0.48, 0.73 }, -- purple
    { 0.98, 0.95, 0.21 }, -- gold
}

local images, quads, fonts, sounds, psystem
local paddle, ball, bricks
local score, lives
local state = 'title' -- 'title' | 'serve' | 'play' | 'victory' | 'gameover'

local function collides(a, b)
    if a.x >= b.x + b.w or b.x >= a.x + a.w then
        return false
    end
    if a.y >= b.y + b.h or b.y >= a.y + a.h then
        return false
    end
    return true
end

local function placeBallOnPaddle()
    ball.x = paddle.x + (paddle.w - ball.w) / 2
    ball.y = paddle.y - ball.h
end

local function createBricks()
    local list = {}
    local startX = (VW - BRICK_COLS * BRICK_W) / 2
    local startY = 24

    for row = 1, #ROW_HP do
        for col = 1, BRICK_COLS do
            table.insert(list, {
                x = startX + (col - 1) * BRICK_W,
                y = startY + (row - 1) * BRICK_H,
                w = BRICK_W,
                h = BRICK_H,
                color = row,
                hp = ROW_HP[row],
            })
        end
    end

    return list
end

local function resetGame()
    paddle = {
        x = (VW - PADDLE_W) / 2,
        y = VH - 32,
        w = PADDLE_W,
        h = PADDLE_H,
    }
    ball = {
        x = 0,
        y = 0,
        w = BALL_SIZE,
        h = BALL_SIZE,
        dx = 0,
        dy = 0,
    }
    placeBallOnPaddle()
    bricks = createBricks()
    psystem:reset()
    score = 0
    lives = MAX_LIVES
end

local function bounceWalls()
    if ball.x < 0 then
        ball.x = 0
        ball.dx = -ball.dx
        sounds.wall_hit:play()
    elseif ball.x + ball.w > VW then
        ball.x = VW - ball.w
        ball.dx = -ball.dx
        sounds.wall_hit:play()
    end

    if ball.y < 0 then
        ball.y = 0
        ball.dy = -ball.dy
        sounds.wall_hit:play()
    end
end

local function bouncePaddle()
    if not collides(ball, paddle) or ball.dy <= 0 then
        return
    end

    ball.y = paddle.y - ball.h
    local offset = (ball.x + ball.w / 2) - (paddle.x + paddle.w / 2)
    local hitRatio = math.max(-1, math.min(1, offset / (paddle.w / 2)))
    local angle = hitRatio * math.rad(60)
    ball.dx = math.sin(angle) * BALL_SPEED
    ball.dy = -math.cos(angle) * BALL_SPEED
    sounds.paddle_hit:play()
end

local function hitBricks()
    for i = #bricks, 1, -1 do
        local brick = bricks[i]
        if collides(ball, brick) then
            local overlapLeft = (ball.x + ball.w) - brick.x
            local overlapRight = (brick.x + brick.w) - ball.x
            local overlapTop = (ball.y + ball.h) - brick.y
            local overlapBottom = (brick.y + brick.h) - ball.y

            if math.min(overlapLeft, overlapRight) < math.min(overlapTop, overlapBottom) then
                ball.x = overlapLeft < overlapRight and brick.x - ball.w or brick.x + brick.w
                ball.dx = -ball.dx
            else
                ball.y = overlapTop < overlapBottom and brick.y - ball.h or brick.y + brick.h
                ball.dy = -ball.dy
            end

            brick.hp = brick.hp - 1
            score = score + 50
            local destroyed = brick.hp == 0
            if destroyed then
                table.remove(bricks, i)
            end
            if #bricks == 0 then
                ball.dx = 0
                ball.dy = 0
                state = 'victory'
            end

            local color = BRICK_COLORS[brick.color]
            psystem:setPosition(brick.x + brick.w / 2, brick.y + brick.h / 2)
            psystem:setColors(color[1], color[2], color[3], 0.85, color[1], color[2], color[3], 0)
            psystem:emit(20)

            local sound = destroyed and sounds.brick_break or sounds.brick_hit
            sound:stop()
            sound:play()
            if state == 'victory' then
                sounds.victory:play()
            end
            break
        end
    end
end

function love.load()
    love.graphics.setDefaultFilter('nearest', 'nearest')
    love.window.setTitle('Breakout Mini')
    math.randomseed(os.time())

    love.window.setMode(W, H, {
        vsync = true,
        fullscreen = false,
        resizable = true,
    })
    push.setupScreen(VW, VH, { upscale = 'normal' })

    images = {
        sheet = love.graphics.newImage('images/breakout.png'),
        particle = love.graphics.newImage('images/particle.png'),
        hearts = love.graphics.newImage('images/hearts.png'),
    }

    quads = {
        paddle = love.graphics.newQuad(32, 64, PADDLE_W, PADDLE_H, images.sheet:getDimensions()),
        ball = love.graphics.newQuad(96, 48, BALL_SIZE, BALL_SIZE, images.sheet:getDimensions()),
        heartFull = love.graphics.newQuad(0, 0, 10, 9, images.hearts:getDimensions()),
        heartEmpty = love.graphics.newQuad(10, 0, 10, 9, images.hearts:getDimensions()),
        bricks = {},
    }
    for i = 0, 19 do
        local col = i % 6
        local row = math.floor(i / 6)
        quads.bricks[i + 1] =
            love.graphics.newQuad(col * BRICK_W, row * BRICK_H, BRICK_W, BRICK_H, images.sheet:getDimensions())
    end

    fonts = {
        small = love.graphics.newFont('fonts/font.ttf', 8),
        large = love.graphics.newFont('fonts/font.ttf', 24),
    }

    sounds = {
        paddle_hit = love.audio.newSource('sounds/paddle_hit.wav', 'static'),
        wall_hit = love.audio.newSource('sounds/wall_hit.wav', 'static'),
        brick_hit = love.audio.newSource('sounds/brick_hit.wav', 'static'),
        brick_break = love.audio.newSource('sounds/brick_break.wav', 'static'),
        hurt = love.audio.newSource('sounds/hurt.wav', 'static'),
        victory = love.audio.newSource('sounds/victory.wav', 'static'),
    }

    psystem = love.graphics.newParticleSystem(images.particle, 64)
    psystem:setParticleLifetime(0.3, 0.6)
    psystem:setLinearAcceleration(-20, 40, 20, 120)
    psystem:setEmissionArea('normal', 10, 6)
    psystem:setSpeed(20, 60)
    psystem:setSpread(math.pi * 2)

    resetGame()
end

function love.resize(w, h)
    push.resize(w, h)
end

function love.update(dt)
    psystem:update(dt)

    if state ~= 'serve' and state ~= 'play' then
        return
    end

    if love.keyboard.isDown('left', 'a') then
        paddle.x = math.max(0, paddle.x - PADDLE_SPEED * dt)
    elseif love.keyboard.isDown('right', 'd') then
        paddle.x = math.min(VW - paddle.w, paddle.x + PADDLE_SPEED * dt)
    end

    if state == 'serve' then
        placeBallOnPaddle()
        return
    end

    ball.x = ball.x + ball.dx * dt
    ball.y = ball.y + ball.dy * dt

    bounceWalls()
    bouncePaddle()
    hitBricks()

    if ball.y > VH then
        lives = lives - 1
        ball.dx = 0
        ball.dy = 0
        if lives == 0 then
            state = 'gameover'
        else
            placeBallOnPaddle()
            state = 'serve'
        end
        sounds.hurt:play()
    end
end

function love.draw()
    push.start()

    love.graphics.clear(0.12, 0.14, 0.18)

    if state == 'title' then
        love.graphics.setFont(fonts.large)
        love.graphics.printf('Breakout Mini', 0, 80, VW, 'center')
        love.graphics.setFont(fonts.small)
        love.graphics.printf('Press Enter', 0, 130, VW, 'center')
    else
        for _, brick in ipairs(bricks) do
            local quad = quads.bricks[(brick.color - 1) * 4 + brick.hp]
            love.graphics.draw(images.sheet, quad, brick.x, brick.y)
        end
        love.graphics.draw(images.sheet, quads.paddle, paddle.x, paddle.y)
        love.graphics.draw(images.sheet, quads.ball, ball.x, ball.y)
        love.graphics.draw(psystem)

        love.graphics.setFont(fonts.small)
        love.graphics.print('Score: ' .. score, 8, 6)
        for i = 1, MAX_LIVES do
            local quad = i <= lives and quads.heartFull or quads.heartEmpty
            local x = VW - 8 - (MAX_LIVES - i + 1) * 11
            love.graphics.draw(images.hearts, quad, x, 6)
        end

        if state == 'serve' then
            love.graphics.printf('Press Space', 0, 150, VW, 'center')
        elseif state == 'victory' or state == 'gameover' then
            local heading = state == 'victory' and 'You Win!' or 'Game Over'
            love.graphics.setFont(fonts.large)
            love.graphics.printf(heading, 0, 100, VW, 'center')
            love.graphics.setFont(fonts.small)
            love.graphics.printf('Press Enter', 0, 140, VW, 'center')
        end
    end

    push.finish()
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    elseif key == 'return' then
        if state == 'title' then
            state = 'serve'
        elseif state == 'victory' then
            bricks = createBricks()
            placeBallOnPaddle()
            state = 'serve'
        elseif state == 'gameover' then
            resetGame()
            state = 'serve'
        end
    elseif key == 'space' and state == 'serve' then
        local angle = math.rad(math.random(-35, 35))
        ball.dx = math.sin(angle) * BALL_SPEED
        ball.dy = -math.cos(angle) * BALL_SPEED
        state = 'play'
    end
end
