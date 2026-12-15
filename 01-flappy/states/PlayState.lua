local Class = require('class')
local BaseState = require('states.BaseState')
local Bird = require('Bird')
local Pipe = require('Pipe')
local PipePair = require('PipePair')

local PlayState = Class({ __includes = BaseState })

local PIPE_SPAWN_INTERVAL = 2
local PIPE_MIN_TOP_MARGIN = 10
local PIPE_Y_VARIANCE = 20
local INITIAL_Y_RANGE, INITIAL_Y_OFFSET = 80, 20

function PlayState:init(game)
    self.game = game
    self.bird = Bird(game)
    self.pipePairs = {}
    self.timer = 0
    self.score = 0
    self.lastY = -Pipe.HEIGHT + math.random(INITIAL_Y_RANGE) + INITIAL_Y_OFFSET
end

function PlayState:gameOver()
    self.game.sounds.explosion:play()
    self.game.sounds.hurt:play()

    self.game.stateMachine:change('score', {
        score = self.score,
    })
end

function PlayState:update(dt)
    self.timer = self.timer + dt

    if self.timer > PIPE_SPAWN_INTERVAL then
        local minY = -Pipe.HEIGHT + PIPE_MIN_TOP_MARGIN
        local maxY = self.game.virtualHeight - PipePair.GAP_HEIGHT - Pipe.HEIGHT
        local y = math.max(minY, math.min(self.lastY + math.random(-PIPE_Y_VARIANCE, PIPE_Y_VARIANCE), maxY))
        self.lastY = y

        table.insert(self.pipePairs, PipePair(self.game, y))
        self.timer = 0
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
end

function PlayState:enter()
    self.game.scrolling = true
end

function PlayState:exit()
    self.game.scrolling = false
end

return PlayState
