local push = require('lib.push')

local W, H = 1280, 720
local VW, VH = 432, 243
local PADDLE_W, PADDLE_H = 64, 16
local PADDLE_SPEED = 200
local BALL_SIZE = 8

local images, quads, fonts, sounds
local paddle, ball
local state = 'title' -- 'title' | 'serve' | 'play'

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

    sounds = {
        paddle_hit = love.audio.newSource('sounds/paddle_hit.wav', 'static'),
        wall_hit = love.audio.newSource('sounds/wall_hit.wav', 'static'),
        hurt = love.audio.newSource('sounds/hurt.wav', 'static'),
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
    if state == 'title' then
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

    if ball.x < 0 then
        ball.x = 0
        ball.dx = -ball.dx
        sounds.wall_hit:stop()
        sounds.wall_hit:play()
    elseif ball.x + ball.w > VW then
        ball.x = VW - ball.w
        ball.dx = -ball.dx
        sounds.wall_hit:stop()
        sounds.wall_hit:play()
    end

    if ball.y < 0 then
        ball.y = 0
        ball.dy = -ball.dy
        sounds.wall_hit:stop()
        sounds.wall_hit:play()
    end

    if collides(ball, paddle) and ball.dy > 0 then
        ball.y = paddle.y - ball.h
        local offset = (ball.x + ball.w / 2) - (paddle.x + paddle.w / 2)
        ball.dx = offset * 6
        ball.dy = -ball.dy
        sounds.paddle_hit:stop()
        sounds.paddle_hit:play()
    end

    if ball.y > VH then
        ball.dx = 0
        ball.dy = 0
        placeBallOnPaddle()
        state = 'serve'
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
        love.graphics.draw(images.sheet, quads.paddle, paddle.x, paddle.y)
        love.graphics.draw(images.sheet, quads.ball, ball.x, ball.y)

        if state == 'serve' then
            love.graphics.setFont(fonts.small)
            love.graphics.printf('Press Space', 0, 130, VW, 'center')
        end
    end

    push.finish()
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    elseif key == 'return' and state == 'title' then
        state = 'serve'
    elseif key == 'space' and state == 'serve' then
        ball.dx = math.random(-120, 120)
        ball.dy = -160
        state = 'play'
    end
end
