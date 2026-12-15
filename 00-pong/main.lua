local push = require('push')
local Paddle = require('Paddle')
local Ball = require('Ball')

local WINDOW_WIDTH, WINDOW_HEIGHT = 1280, 720
local VIRTUAL_WIDTH, VIRTUAL_HEIGHT = 432, 243

local PADDLE_WIDTH, PADDLE_HEIGHT = 5, 20
local PADDLE_SPEED = 200
local PADDLE_MARGIN_X, PADDLE_MARGIN_Y = 10, 30
local AI_DEADZONE = 4

local BALL_SIZE = 4
local BALL_SPEED_MULTIPLIER = 1.03
local SERVE_DX_MIN, SERVE_DX_MAX = 140, 200
local SERVE_DY_RANGE = 50
local BOUNCE_DY_MIN, BOUNCE_DY_MAX = 10, 150

local WINNING_SCORE = 10

local fonts, sounds
local player1, player2, ball
local player1Score, player2Score
local servingPlayer, winningPlayer
local gameState -- 'start' | 'serve' | 'play' | 'done'

local function serveBall()
    ball.dy = math.random(-SERVE_DY_RANGE, SERVE_DY_RANGE)
    if servingPlayer == 1 then
        ball.dx = math.random(SERVE_DX_MIN, SERVE_DX_MAX)
    else
        ball.dx = -math.random(SERVE_DX_MIN, SERVE_DX_MAX)
    end
end

local function bounceOffPaddle(resetX)
    ball.dx = -ball.dx * BALL_SPEED_MULTIPLIER
    ball.x = resetX

    if ball.dy < 0 then
        ball.dy = -math.random(BOUNCE_DY_MIN, BOUNCE_DY_MAX)
    else
        ball.dy = math.random(BOUNCE_DY_MIN, BOUNCE_DY_MAX)
    end

    sounds.paddle_hit:play()
end

local function displayScore()
    love.graphics.setFont(fonts.score)
    love.graphics.print(tostring(player1Score), VIRTUAL_WIDTH / 2 - 50, VIRTUAL_HEIGHT / 3)
    love.graphics.print(tostring(player2Score), VIRTUAL_WIDTH / 2 + 30, VIRTUAL_HEIGHT / 3)
end

local function displayFPS()
    love.graphics.setFont(fonts.small)
    love.graphics.setColor(0, 1, 0, 1)
    love.graphics.print('FPS: ' .. tostring(love.timer.getFPS()), 10, 10)
    love.graphics.setColor(1, 1, 1, 1)
end

function love.load()
    love.graphics.setDefaultFilter('nearest', 'nearest')
    love.window.setTitle('Pong')
    math.randomseed(os.time())

    fonts = {
        small = love.graphics.newFont('fonts/font.ttf', 8),
        large = love.graphics.newFont('fonts/font.ttf', 16),
        score = love.graphics.newFont('fonts/font.ttf', 32),
    }
    love.graphics.setFont(fonts.small)

    sounds = {
        paddle_hit = love.audio.newSource('sounds/paddle_hit.wav', 'static'),
        score = love.audio.newSource('sounds/score.wav', 'static'),
        wall_hit = love.audio.newSource('sounds/wall_hit.wav', 'static'),
    }

    love.window.setMode(WINDOW_WIDTH, WINDOW_HEIGHT, {
        resizable = true,
        fullscreen = false,
        vsync = true,
    })

    push.setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, { upscale = 'normal' })

    player1 = Paddle(PADDLE_MARGIN_X, PADDLE_MARGIN_Y, PADDLE_WIDTH, PADDLE_HEIGHT)
    player2 = Paddle(
        VIRTUAL_WIDTH - PADDLE_MARGIN_X - PADDLE_WIDTH,
        VIRTUAL_HEIGHT - PADDLE_MARGIN_Y - PADDLE_HEIGHT,
        PADDLE_WIDTH,
        PADDLE_HEIGHT
    )
    ball = Ball(VIRTUAL_WIDTH / 2 - BALL_SIZE / 2, VIRTUAL_HEIGHT / 2 - BALL_SIZE / 2, BALL_SIZE, BALL_SIZE)

    player1Score = 0
    player2Score = 0
    servingPlayer = 1
    winningPlayer = 0
    gameState = 'start'
end

function love.resize(w, h)
    push.resize(w, h)
end

function love.update(dt)
    if gameState == 'play' then
        if ball:collides(player1) then
            bounceOffPaddle(player1.x + player1.width)
        end
        if ball:collides(player2) then
            bounceOffPaddle(player2.x - ball.width)
        end

        if ball.y <= 0 then
            ball.y = 0
            ball.dy = -ball.dy
            sounds.wall_hit:play()
        end

        if ball.y >= VIRTUAL_HEIGHT - ball.height then
            ball.y = VIRTUAL_HEIGHT - ball.height
            ball.dy = -ball.dy
            sounds.wall_hit:play()
        end

        if ball.x + ball.width < 0 then
            servingPlayer = 1
            player2Score = player2Score + 1
            sounds.score:play()

            if player2Score == WINNING_SCORE then
                winningPlayer = 2
                gameState = 'done'
            else
                gameState = 'serve'
                ball:reset()
            end
        end

        if ball.x > VIRTUAL_WIDTH then
            servingPlayer = 2
            player1Score = player1Score + 1
            sounds.score:play()

            if player1Score == WINNING_SCORE then
                winningPlayer = 1
                gameState = 'done'
            else
                gameState = 'serve'
                ball:reset()
            end
        end
    end

    if love.keyboard.isDown('w') then
        player1.dy = -PADDLE_SPEED
    elseif love.keyboard.isDown('s') then
        player1.dy = PADDLE_SPEED
    else
        player1.dy = 0
    end

    -- AI control for player 2: track the ball's vertical center when the ball
    -- is moving toward player 2, using a deadzone to prevent jittering.
    if gameState == 'play' and ball.dx > 0 then
        local ballCenterY = ball.y + ball.height / 2
        local paddleCenterY = player2.y + player2.height / 2

        if ballCenterY < paddleCenterY - AI_DEADZONE then
            player2.dy = -PADDLE_SPEED
        elseif ballCenterY > paddleCenterY + AI_DEADZONE then
            player2.dy = PADDLE_SPEED
        else
            player2.dy = 0
        end
    else
        player2.dy = 0
    end

    if gameState == 'play' then
        ball:update(dt)
    end

    player1:update(dt, VIRTUAL_HEIGHT)
    player2:update(dt, VIRTUAL_HEIGHT)
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    elseif key == 'enter' or key == 'return' then
        if gameState == 'start' then
            gameState = 'serve'
        elseif gameState == 'serve' then
            serveBall()
            gameState = 'play'
        elseif gameState == 'done' then
            gameState = 'serve'
            ball:reset()
            player1Score = 0
            player2Score = 0

            if winningPlayer == 1 then
                servingPlayer = 2
            else
                servingPlayer = 1
            end
        end
    end
end

function love.draw()
    push.start()

    love.graphics.clear(40 / 255, 45 / 255, 52 / 255, 1)

    if gameState == 'start' then
        love.graphics.setFont(fonts.small)
        love.graphics.printf('Welcome to Pong!', 0, 10, VIRTUAL_WIDTH, 'center')
        love.graphics.printf('Press Enter to begin!', 0, 20, VIRTUAL_WIDTH, 'center')
    elseif gameState == 'serve' then
        love.graphics.setFont(fonts.small)
        love.graphics.printf('Player ' .. tostring(servingPlayer) .. "'s serve!", 0, 10, VIRTUAL_WIDTH, 'center')
        love.graphics.printf('Press Enter to serve!', 0, 20, VIRTUAL_WIDTH, 'center')
    elseif gameState == 'done' then
        love.graphics.setFont(fonts.large)
        love.graphics.printf('Player ' .. tostring(winningPlayer) .. ' wins!', 0, 10, VIRTUAL_WIDTH, 'center')
        love.graphics.setFont(fonts.small)
        love.graphics.printf('Press Enter to restart!', 0, 30, VIRTUAL_WIDTH, 'center')
    end

    displayScore()

    player1:render()
    player2:render()
    ball:render()

    displayFPS()

    push.finish()
end
