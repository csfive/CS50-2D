local push = require('lib.push')

local W, H = 1280, 720
local VW, VH = 432, 243
local PADDLE_W, PADDLE_H = 5, 20
local PADDLE_SPEED = 200
local BALL_SIZE = 4
local MAX_BALL_DX = 260
local AI_DEADZONE = 4
local WIN_SCORE = 3

local p1, p2, ball
local fonts, sounds
local score1, score2 = 0, 0
local server, winner = 1, 0
local state = 'serve' -- 'serve' | 'play' | 'done'

local function collides(a, b)
    if a.x >= b.x + b.w or b.x >= a.x + a.w then
        return false
    end
    if a.y >= b.y + b.h or b.y >= a.y + a.h then
        return false
    end
    return true
end

local function movePaddle(paddle, dir, dt)
    paddle.y = math.max(0, math.min(VH - paddle.h, paddle.y + dir * PADDLE_SPEED * dt))
end

local function resetBall()
    ball.x = (VW - ball.w) / 2
    ball.y = (VH - ball.h) / 2
    ball.dx = 0
    ball.dy = 0
end

local function bounceWall(resetY)
    ball.y = resetY
    ball.dy = -ball.dy
    sounds.wall_hit:play()
end

local function bouncePaddle(resetX)
    ball.x = resetX
    ball.dx = math.max(-MAX_BALL_DX, math.min(MAX_BALL_DX, -ball.dx * 1.03))
    ball.dy = ball.dy < 0 and -math.random(20, 120) or math.random(20, 120)
    sounds.paddle_hit:play()
end

local function scorePoint(scorer)
    if scorer == 1 then
        score1 = score1 + 1
        server = 2
    else
        score2 = score2 + 1
        server = 1
    end

    if score1 == WIN_SCORE or score2 == WIN_SCORE then
        winner = scorer
        state = 'done'
    else
        resetBall()
        state = 'serve'
    end

    sounds.score:play()
end

function love.load()
    love.graphics.setDefaultFilter('nearest', 'nearest')
    love.window.setTitle('Pong Mini')
    math.randomseed(os.time())

    love.window.setMode(W, H, {
        vsync = true,
        fullscreen = false,
        resizable = true,
    })
    push.setupScreen(VW, VH, { upscale = 'normal' })

    fonts = {
        small = love.graphics.newFont('fonts/font.ttf', 8),
        score = love.graphics.newFont('fonts/font.ttf', 32),
    }

    sounds = {
        paddle_hit = love.audio.newSource('sounds/paddle_hit.wav', 'static'),
        wall_hit = love.audio.newSource('sounds/wall_hit.wav', 'static'),
        score = love.audio.newSource('sounds/score.wav', 'static'),
    }

    p1 = { x = 10, y = (VH - PADDLE_H) / 2, w = PADDLE_W, h = PADDLE_H }
    p2 = { x = VW - 10 - PADDLE_W, y = (VH - PADDLE_H) / 2, w = PADDLE_W, h = PADDLE_H }
    ball = { x = 0, y = 0, w = BALL_SIZE, h = BALL_SIZE, dx = 0, dy = 0 }
    resetBall()
end

function love.resize(w, h)
    push.resize(w, h)
end

function love.update(dt)
    dt = math.min(dt, 0.05)

    if state ~= 'play' then
        return
    end

    if love.keyboard.isDown('w') then
        movePaddle(p1, -1, dt)
    elseif love.keyboard.isDown('s') then
        movePaddle(p1, 1, dt)
    end

    if ball.dx > 0 then
        local ballCenterY = ball.y + ball.h / 2
        local paddleCenterY = p2.y + p2.h / 2
        if ballCenterY < paddleCenterY - AI_DEADZONE then
            movePaddle(p2, -1, dt)
        elseif ballCenterY > paddleCenterY + AI_DEADZONE then
            movePaddle(p2, 1, dt)
        end
    end

    ball.x = ball.x + ball.dx * dt
    ball.y = ball.y + ball.dy * dt

    if ball.y <= 0 then
        bounceWall(0)
    elseif ball.y >= VH - ball.h then
        bounceWall(VH - ball.h)
    end

    if collides(ball, p1) and ball.dx < 0 then
        bouncePaddle(p1.x + p1.w)
    elseif collides(ball, p2) and ball.dx > 0 then
        bouncePaddle(p2.x - ball.w)
    end

    if ball.x + ball.w < 0 then
        scorePoint(2)
    elseif ball.x > VW then
        scorePoint(1)
    end
end

function love.draw()
    push.start()

    love.graphics.clear(0.12, 0.14, 0.18)

    love.graphics.setColor(0.95, 0.96, 0.98)
    love.graphics.setFont(fonts.score)
    love.graphics.printf(score1, 0, VH / 3, VW / 2 - 24, 'right')
    love.graphics.printf(score2, VW / 2 + 24, VH / 3, VW / 2 - 24, 'left')

    love.graphics.setFont(fonts.small)
    if state == 'serve' then
        love.graphics.printf('Press Enter', 0, 14, VW, 'center')
    elseif state == 'done' then
        love.graphics.printf('P' .. winner .. ' Wins! Press Enter', 0, 14, VW, 'center')
    end

    love.graphics.rectangle('fill', p1.x, p1.y, p1.w, p1.h)
    love.graphics.rectangle('fill', p2.x, p2.y, p2.w, p2.h)

    love.graphics.setColor(1, 0.85, 0.3)
    love.graphics.rectangle('fill', ball.x, ball.y, ball.w, ball.h)
    love.graphics.setColor(1, 1, 1)

    push.finish()
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    elseif key == 'return' then
        if state == 'serve' then
            local speedX = math.random(140, 200)
            ball.dx = server == 1 and speedX or -speedX
            ball.dy = math.random(-50, 50)
            state = 'play'
        elseif state == 'done' then
            score1, score2 = 0, 0
            server = winner == 1 and 2 or 1
            p1.y = (VH - PADDLE_H) / 2
            p2.y = (VH - PADDLE_H) / 2
            resetBall()
            state = 'serve'
        end
    end
end
