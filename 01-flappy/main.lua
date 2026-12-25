local push = require('lib.push')

local W, H = 1280, 720
local VW, VH = 512, 288
local GROUND_H = 16
local BG_SPEED, GROUND_SPEED = 30, 60
local BG_LOOP = 413
local GRAVITY, JUMP_DY = 980, -300
local PIPE_SPEED = GROUND_SPEED
local GAP_MIN, GAP_MAX = 80, 110
local INTERVAL_MIN, INTERVAL_MAX = 1.6, 2.8

local images, sounds
local bgScroll, groundScroll = 0, 0
local bird
local pipes = {}
local pipeW
local spawnTimer, spawnInterval = 0, 2
local lastGapY = 60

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

    pipeW = images.pipe:getWidth()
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

    spawnTimer = spawnTimer + dt
    if spawnTimer >= spawnInterval then
        spawnTimer = 0
        spawnInterval = INTERVAL_MIN + math.random() * (INTERVAL_MAX - INTERVAL_MIN)

        local gap = math.random(GAP_MIN, GAP_MAX)
        local minY = 20
        local maxY = VH - GROUND_H - 20 - gap
        lastGapY = math.max(minY, math.min(maxY, lastGapY + math.random(-20, 20)))

        table.insert(pipes, {
            x = VW,
            gapY = lastGapY,
            gap = gap,
            scored = false,
        })
    end

    for i = #pipes, 1, -1 do
        local pipe = pipes[i]
        pipe.x = pipe.x - PIPE_SPEED * dt

        if pipe.x + pipeW < 0 then
            table.remove(pipes, i)
        end
    end
end

function love.draw()
    push.start()

    love.graphics.draw(images.background, -bgScroll, 0)
    for _, pipe in ipairs(pipes) do
        love.graphics.draw(images.pipe, pipe.x, pipe.gapY, 0, 1, -1)
        love.graphics.draw(images.pipe, pipe.x, pipe.gapY + pipe.gap)
    end
    love.graphics.draw(images.bird, bird.x, bird.y)
    love.graphics.draw(images.ground, -groundScroll, VH - GROUND_H)

    push.finish()
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    elseif key == 'space' then
        bird.dy = JUMP_DY
        sounds.jump:stop()
        sounds.jump:play()
    end
end
