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
local HITBOX_INSET = 2

local images, sounds, fonts
local bgScroll, groundScroll = 0, 0
local bird, pipes, pipeW
local spawnTimer, spawnInterval, lastGapTop
local score
local state = 'title' -- 'title' | 'play' | 'score'

local function resetGame()
    local birdW, birdH = images.bird:getDimensions()
    bird = {
        x = (VW - birdW) / 2,
        y = (VH - birdH) / 2,
        w = birdW,
        h = birdH,
        dy = 0,
    }
    pipes = {}
    spawnTimer = 0
    spawnInterval = INTERVAL_MIN
    lastGapTop = 60
    score = 0
end

local function gameOver()
    state = 'score'
    sounds.explosion:play()
    sounds.hurt:play()
end

local function hitPipe(pipe)
    local left = bird.x + HITBOX_INSET
    local right = bird.x + bird.w - HITBOX_INSET
    local top = bird.y + HITBOX_INSET
    local bottom = bird.y + bird.h - HITBOX_INSET

    if right <= pipe.x or left >= pipe.x + pipeW then
        return false
    end
    if top >= pipe.gapTop and bottom <= pipe.gapTop + pipe.gap then
        return false
    end
    return true
end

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

    fonts = {
        small = love.graphics.newFont('fonts/flappy.ttf', 16),
        large = love.graphics.newFont('fonts/flappy.ttf', 28),
    }

    pipeW = images.pipe:getWidth()
    resetGame()
end

function love.resize(w, h)
    push.resize(w, h)
end

function love.update(dt)
    bgScroll = (bgScroll + BG_SPEED * dt) % BG_LOOP
    groundScroll = (groundScroll + GROUND_SPEED * dt) % VW

    if state ~= 'play' then
        return
    end

    bird.dy = bird.dy + GRAVITY * dt
    bird.y = bird.y + bird.dy * dt

    if bird.y < 0 then
        bird.y = 0
        bird.dy = 0
    end

    local groundY = VH - GROUND_H - bird.h
    if bird.y >= groundY then
        bird.y = groundY
        gameOver()
        return
    end

    spawnTimer = spawnTimer + dt
    if spawnTimer >= spawnInterval then
        spawnTimer = 0
        spawnInterval = INTERVAL_MIN + math.random() * (INTERVAL_MAX - INTERVAL_MIN)

        local gap = math.random(GAP_MIN, GAP_MAX)
        local maxY = VH - GROUND_H - 20 - gap
        lastGapTop = math.max(20, math.min(maxY, lastGapTop + math.random(-20, 20)))

        table.insert(pipes, {
            x = VW,
            gapTop = lastGapTop,
            gap = gap,
            scored = false,
        })
    end

    for i = #pipes, 1, -1 do
        local pipe = pipes[i]
        pipe.x = pipe.x - PIPE_SPEED * dt

        if hitPipe(pipe) then
            gameOver()
            return
        end

        if not pipe.scored and pipe.x + pipeW < bird.x then
            pipe.scored = true
            score = score + 1
            sounds.score:play()
        end

        if pipe.x + pipeW < 0 then
            table.remove(pipes, i)
        end
    end
end

function love.draw()
    push.start()

    love.graphics.draw(images.background, -bgScroll, 0)

    if state == 'play' then
        for _, pipe in ipairs(pipes) do
            love.graphics.draw(images.pipe, pipe.x, pipe.gapTop, 0, 1, -1)
            love.graphics.draw(images.pipe, pipe.x, pipe.gapTop + pipe.gap)
        end
        love.graphics.draw(images.bird, bird.x, bird.y)
    end

    love.graphics.draw(images.ground, -groundScroll, VH - GROUND_H)

    if state == 'title' then
        love.graphics.setFont(fonts.large)
        love.graphics.printf('Flappy Mini', 0, 64, VW, 'center')
        love.graphics.setFont(fonts.small)
        love.graphics.printf('Press Enter', 0, 108, VW, 'center')
    elseif state == 'play' then
        love.graphics.setFont(fonts.large)
        love.graphics.print(score, 8, 8)
    elseif state == 'score' then
        love.graphics.setFont(fonts.large)
        love.graphics.printf('Score: ' .. score, 0, 64, VW, 'center')
        love.graphics.setFont(fonts.small)
        love.graphics.printf('Press Enter', 0, 108, VW, 'center')
    end

    push.finish()
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    elseif key == 'return' and state ~= 'play' then
        resetGame()
        state = 'play'
    elseif key == 'space' and state == 'play' then
        bird.dy = JUMP_DY
        sounds.jump:stop()
        sounds.jump:play()
    end
end
