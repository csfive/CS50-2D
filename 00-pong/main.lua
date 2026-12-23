local push = require('lib.push')

local W, H = 1280, 720
local VW, VH = 432, 243
local PADDLE_W, PADDLE_H = 5, 20
local PADDLE_SPEED = 200
local BALL_SIZE = 4

local p1, p2, ball

local function movePaddle(paddle, dir, dt)
    paddle.y = math.max(0, math.min(VH - paddle.h, paddle.y + dir * PADDLE_SPEED * dt))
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

    p1 = { x = 10, y = (VH - PADDLE_H) / 2, w = PADDLE_W, h = PADDLE_H }
    p2 = { x = VW - 10 - PADDLE_W, y = (VH - PADDLE_H) / 2, w = PADDLE_W, h = PADDLE_H }
    ball = { x = (VW - BALL_SIZE) / 2, y = (VH - BALL_SIZE) / 2, w = BALL_SIZE, h = BALL_SIZE }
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
end

function love.draw()
    push.start()

    love.graphics.clear(0.12, 0.14, 0.18)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle('fill', p1.x, p1.y, p1.w, p1.h)
    love.graphics.rectangle('fill', p2.x, p2.y, p2.w, p2.h)
    love.graphics.rectangle('fill', ball.x, ball.y, ball.w, ball.h)

    push.finish()
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    end
end
