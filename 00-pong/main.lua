local push = require('lib.push')

local W, H = 1280, 720
local VW, VH = 432, 243
local PADDLE_W, PADDLE_H = 5, 20
local PADDLE_SPEED = 200
local BALL_SIZE = 4

local p1, p2, ball
local sounds

local function movePaddle(paddle, dir, dt)
    paddle.y = math.max(0, math.min(VH - paddle.h, paddle.y + dir * PADDLE_SPEED * dt))
end

local function collides(a, b)
    if a.x >= b.x + b.w or b.x >= a.x + a.w then
        return false
    end
    if a.y >= b.y + b.h or b.y >= a.y + a.h then
        return false
    end
    return true
end

local function bouncePaddle(resetX)
    ball.x = resetX
    ball.dx = -ball.dx * 1.03
    ball.dy = ball.dy < 0 and -math.random(20, 120) or math.random(20, 120)
    sounds.paddle_hit:play()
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

    sounds = {
        paddle_hit = love.audio.newSource('sounds/paddle_hit.wav', 'static'),
        wall_hit = love.audio.newSource('sounds/wall_hit.wav', 'static'),
        score = love.audio.newSource('sounds/score.wav', 'static'),
    }

    p1 = { x = 10, y = (VH - PADDLE_H) / 2, w = PADDLE_W, h = PADDLE_H }
    p2 = { x = VW - 10 - PADDLE_W, y = (VH - PADDLE_H) / 2, w = PADDLE_W, h = PADDLE_H }
    ball = {
        x = (VW - BALL_SIZE) / 2,
        y = (VH - BALL_SIZE) / 2,
        w = BALL_SIZE,
        h = BALL_SIZE,
        dx = 160,
        dy = math.random(-60, 60),
    }
end

function love.resize(w, h)
    push.resize(w, h)
end

function love.update(dt)
    if love.keyboard.isDown('w') then
        movePaddle(p1, -1, dt)
    elseif love.keyboard.isDown('s') then
        movePaddle(p1, 1, dt)
    end

    if love.keyboard.isDown('up') then
        movePaddle(p2, -1, dt)
    elseif love.keyboard.isDown('down') then
        movePaddle(p2, 1, dt)
    end

    ball.x = ball.x + ball.dx * dt
    ball.y = ball.y + ball.dy * dt

    if ball.y <= 0 then
        ball.y = 0
        ball.dy = -ball.dy
        sounds.wall_hit:play()
    elseif ball.y >= VH - ball.h then
        ball.y = VH - ball.h
        ball.dy = -ball.dy
        sounds.wall_hit:play()
    end

    if collides(ball, p1) then
        bouncePaddle(p1.x + p1.w)
    elseif collides(ball, p2) then
        bouncePaddle(p2.x - ball.w)
    end
end

function love.draw()
    push.start()

    love.graphics.clear(0.12, 0.14, 0.18)

    love.graphics.setColor(0.95, 0.96, 0.98)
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
    end
end
