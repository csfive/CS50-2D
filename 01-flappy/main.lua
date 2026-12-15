local push = require('push')
local StateMachine = require('StateMachine')
local TitleScreenState = require('states.TitleScreenState')
local CountdownState = require('states.CountdownState')
local PlayState = require('states.PlayState')
local ScoreState = require('states.ScoreState')

local WINDOW_WIDTH, WINDOW_HEIGHT = 1280, 720
local VIRTUAL_WIDTH, VIRTUAL_HEIGHT = 512, 288

local BACKGROUND_SCROLL_SPEED, GROUND_SCROLL_SPEED = 30, 60
local BACKGROUND_LOOPING_POINT = 413
local GROUND_HEIGHT = 16

local backgroundScroll, groundScroll = 0, 0

local game = {
    virtualWidth = VIRTUAL_WIDTH,
    virtualHeight = VIRTUAL_HEIGHT,
    groundHeight = GROUND_HEIGHT,
    scrolling = true,
    keysPressed = {},
    mousePressed = {},
}

function game:wasKeyPressed(key)
    return self.keysPressed[key]
end

function game:wasMousePressed(button)
    return self.mousePressed[button]
end

function love.load()
    love.graphics.setDefaultFilter('nearest', 'nearest')
    love.window.setTitle('Fifty Bird')
    math.randomseed(os.time())

    game.fonts = {
        small = love.graphics.newFont('fonts/font.ttf', 8),
        medium = love.graphics.newFont('fonts/flappy.ttf', 14),
        flappy = love.graphics.newFont('fonts/flappy.ttf', 28),
        huge = love.graphics.newFont('fonts/flappy.ttf', 56),
    }
    love.graphics.setFont(game.fonts.flappy)

    game.textures = {
        background = love.graphics.newImage('images/background.png'),
        ground = love.graphics.newImage('images/ground.png'),
        bird = love.graphics.newImage('images/bird.png'),
        pipe = love.graphics.newImage('images/pipe.png'),
        medalBronze = love.graphics.newImage('images/medal_bronze.png'),
        medalSilver = love.graphics.newImage('images/medal_silver.png'),
        medalGold = love.graphics.newImage('images/medal_gold.png'),
    }

    game.sounds = {
        jump = love.audio.newSource('sounds/jump.wav', 'static'),
        explosion = love.audio.newSource('sounds/explosion.wav', 'static'),
        hurt = love.audio.newSource('sounds/hurt.wav', 'static'),
        score = love.audio.newSource('sounds/score.wav', 'static'),
        music = love.audio.newSource('sounds/marios_way.mp3', 'stream'),
    }

    game.sounds.music:setLooping(true)
    game.sounds.music:play()

    love.window.setMode(WINDOW_WIDTH, WINDOW_HEIGHT, {
        vsync = true,
        fullscreen = false,
        resizable = true,
    })

    push.setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, { upscale = 'normal' })

    game.stateMachine = StateMachine({
        title = function()
            return TitleScreenState(game)
        end,
        countdown = function()
            return CountdownState(game)
        end,
        play = function()
            return PlayState(game)
        end,
        score = function()
            return ScoreState(game)
        end,
    })
    game.stateMachine:change('title')
end

function love.resize(w, h)
    push.resize(w, h)
end

function love.keypressed(key)
    game.keysPressed[key] = true

    if key == 'escape' then
        love.event.quit()
    end
end

function love.mousepressed(x, y, button)
    game.mousePressed[button] = true
end

function love.update(dt)
    if game.scrolling then
        backgroundScroll = (backgroundScroll + BACKGROUND_SCROLL_SPEED * dt) % BACKGROUND_LOOPING_POINT
        groundScroll = (groundScroll + GROUND_SCROLL_SPEED * dt) % VIRTUAL_WIDTH
    end

    game.stateMachine:update(dt)

    game.keysPressed = {}
    game.mousePressed = {}
end

function love.draw()
    push.start()

    love.graphics.draw(game.textures.background, -backgroundScroll, 0)
    game.stateMachine:render()
    love.graphics.draw(game.textures.ground, -groundScroll, VIRTUAL_HEIGHT - GROUND_HEIGHT)

    push.finish()
end
