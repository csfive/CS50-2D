local push = require('lib.push')

local W, H = 1280, 720
local VW, VH = 432, 243
local PADDLE_W, PADDLE_H = 64, 16
local PADDLE_SPEED = 200
local BALL_SIZE = 8

local images, quads, fonts
local paddle, ball

local function placeBallOnPaddle()
    ball.x = paddle.x + (paddle.w - ball.w) / 2
    ball.y = paddle.y - ball.h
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
    }

    quads = {
        paddle = love.graphics.newQuad(32, 64, PADDLE_W, PADDLE_H, images.sheet:getDimensions()),
        ball = love.graphics.newQuad(96, 48, BALL_SIZE, BALL_SIZE, images.sheet:getDimensions()),
    }

    fonts = {
        small = love.graphics.newFont('fonts/font.ttf', 8),
        large = love.graphics.newFont('fonts/font.ttf', 24),
    }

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
end

function love.resize(w, h)
    push.resize(w, h)
end

function love.update(dt)
    if love.keyboard.isDown('left', 'a') then
        paddle.x = math.max(0, paddle.x - PADDLE_SPEED * dt)
    elseif love.keyboard.isDown('right', 'd') then
        paddle.x = math.min(VW - paddle.w, paddle.x + PADDLE_SPEED * dt)
    end

    placeBallOnPaddle()
end

function love.draw()
    push.start()

    love.graphics.clear(0.12, 0.14, 0.18)
    love.graphics.draw(images.sheet, quads.paddle, paddle.x, paddle.y)
    love.graphics.draw(images.sheet, quads.ball, ball.x, ball.y)

    push.finish()
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    end
end
