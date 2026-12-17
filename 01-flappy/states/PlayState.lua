local Class = require('class')
local BaseState = require('states.BaseState')
local Bird = require('Bird')
local Pipe = require('Pipe')
local PipePair = require('PipePair')

local PlayState = Class({ __includes = BaseState })

local SPAWN_INTERVAL_MIN, SPAWN_INTERVAL_MAX = 1.6, 2.8
local GAP_HEIGHT_MIN, GAP_HEIGHT_MAX = 80, 115
local PIPE_MIN_TOP_MARGIN, PIPE_MIN_BOTTOM_MARGIN = 10, 10
local PIPE_Y_VARIANCE = 20
local INITIAL_Y_RANGE, INITIAL_Y_OFFSET = 80, 20

-- Randomize horizontal spawn interval between pipe pairs.
local function nextSpawnInterval()
    return math.random() * (SPAWN_INTERVAL_MAX - SPAWN_INTERVAL_MIN) + SPAWN_INTERVAL_MIN
end

function PlayState:init(game)
    self.game = game
    self.bird = Bird(game)
    self.pipePairs = {}
    self.timer = 0
    self.spawnInterval = nextSpawnInterval()
    self.score = 0
    self.paused = false
    self.lastY = -Pipe.HEIGHT + math.random(INITIAL_Y_RANGE) + INITIAL_Y_OFFSET
end

function PlayState:gameOver()
    self.game.sounds.explosion:play()
    self.game.sounds.hurt:play()

    self.game.stateMachine:change('score', {
        score = self.score,
    })
end

-- Toggle pause state: freeze gameplay, scrolling, and background music.
function PlayState:togglePause()
    self.paused = not self.paused
    self.game.scrolling = not self.paused

    if self.paused then
        self.game.sounds.music:pause()
    else
        self.game.sounds.music:play()
    end
end

function PlayState:update(dt)
    if self.game:wasKeyPressed('p') then
        self:togglePause()
        return
    end

    if self.paused then
        return
    end

    self.timer = self.timer + dt

    if self.timer > self.spawnInterval then
        -- Randomize vertical gap height and clamp pipe Y within screen bounds.
        local gapHeight = math.random(GAP_HEIGHT_MIN, GAP_HEIGHT_MAX)
        local minY = -Pipe.HEIGHT + PIPE_MIN_TOP_MARGIN
        local maxY = self.game.virtualHeight - self.game.groundHeight - gapHeight - Pipe.HEIGHT - PIPE_MIN_BOTTOM_MARGIN
        local y = math.max(minY, math.min(self.lastY + math.random(-PIPE_Y_VARIANCE, PIPE_Y_VARIANCE), maxY))
        self.lastY = y

        table.insert(self.pipePairs, PipePair(self.game, y, gapHeight))
        self.timer = 0
        self.spawnInterval = nextSpawnInterval()
    end

    for _, pair in pairs(self.pipePairs) do
        if not pair.scored then
            if pair.x + Pipe.WIDTH < self.bird.x then
                self.score = self.score + 1
                pair.scored = true
                self.game.sounds.score:play()
            end
        end

        pair:update(dt)
    end

    for i = #self.pipePairs, 1, -1 do
        if self.pipePairs[i].remove then
            table.remove(self.pipePairs, i)
        end
    end

    for _, pair in pairs(self.pipePairs) do
        for _, pipe in pairs(pair.pipes) do
            if self.bird:collides(pipe) then
                self:gameOver()
                return
            end
        end
    end

    self.bird:update(dt)

    if self.bird.y + self.bird.height >= self.game.virtualHeight - self.game.groundHeight then
        self:gameOver()
        return
    end
end

function PlayState:render()
    for _, pair in pairs(self.pipePairs) do
        pair:render()
    end

    love.graphics.setFont(self.game.fonts.flappy)
    love.graphics.print('Score: ' .. tostring(self.score), 8, 8)

    self.bird:render()

    -- Render pause overlay and icon when paused.
    if self.paused then
        love.graphics.setColor(0, 0, 0, 0.4)
        love.graphics.rectangle('fill', 0, 0, self.game.virtualWidth, self.game.virtualHeight - self.game.groundHeight)

        love.graphics.setColor(1, 1, 1, 1)
        local centerX = self.game.virtualWidth / 2
        love.graphics.rectangle('fill', centerX - 10, 92, 6, 20)
        love.graphics.rectangle('fill', centerX + 4, 92, 6, 20)

        love.graphics.setFont(self.game.fonts.flappy)
        love.graphics.printf('PAUSED', 0, 122, self.game.virtualWidth, 'center')

        love.graphics.setFont(self.game.fonts.medium)
        love.graphics.printf('Press P to Resume', 0, 158, self.game.virtualWidth, 'center')
    end
end

function PlayState:enter()
    self.game.scrolling = true
end

function PlayState:exit()
    self.game.scrolling = false
end

return PlayState
