local push = require('lib.push')

local W, H = 1280, 720
local VW, VH = 512, 288
local GROUND_H = 16
local BG_SPEED, GROUND_SPEED = 30, 60
local BG_LOOP = 413
local GRAVITY, JUMP_DY = 980, -300

local images, sounds
local bird
local bgScroll, groundScroll = 0, 0

function love.load()
    love.graphics.setDefaultFilter('nearest', 'nearest')
    love.window.setTitle('Flappy Bird Mini')
    math.randomseed(os.time())

    love.window.setMode(W, H, {
        vsync = true,
        fullscreen = false,
        resizable = true,
    })
    push.setupScreen(VW, VH, { upscale = 'normal' })

    images = {
        background = love.graphics.newImage('images/background.png'),
        ground = love.graphics.newImage('images/ground.png'),
        bird = love.graphics.newImage('images/bird.png'),
        pipe = love.graphics.newImage('images/pipe.png'),
    }

    sounds = {
        jump = love.audio.newSource('sounds/jump.wav', 'static'),
        score = love.audio.newSource('sounds/score.wav', 'static'),
        hurt = love.audio.newSource('sounds/hurt.wav', 'static'),
        explosion = love.audio.newSource('sounds/explosion.wav', 'static'),
    }

    local birdW, birdH = images.bird:getDimensions()
    bird = {
        x = (VW - birdW) / 2,
        y = (VH - birdH) / 2,
        w = birdW,
        h = birdH,
        dy = 0,
    }
end

function love.resize(w, h)
    push.resize(w, h)
end

function love.update(dt)
    bgScroll = (bgScroll + BG_SPEED * dt) % BG_LOOP
    groundScroll = (groundScroll + GROUND_SPEED * dt) % VW

    bird.dy = bird.dy + GRAVITY * dt
    bird.y = bird.y + bird.dy * dt

    local groundY = VH - GROUND_H - bird.h
    if bird.y > groundY then
        bird.y = groundY
        bird.dy = 0
    end
end

function love.draw()
    push.start()

    love.graphics.draw(images.background, -bgScroll, 0)
    love.graphics.draw(images.bird, bird.x, bird.y)
    love.graphics.draw(images.ground, -groundScroll, VH - GROUND_H)

    push.finish()
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    elseif key == 'space' then
        bird.dy = JUMP_DY
        sounds.jump:play()
    end
end
