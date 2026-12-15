local Class = require('class')
local Pipe = require('Pipe')

local PipePair = Class({})

PipePair.GAP_HEIGHT = 90

local SPAWN_OFFSET_X = 32

function PipePair:init(game, y)
    self.scored = false
    self.x = game.virtualWidth + SPAWN_OFFSET_X
    self.y = y

    self.pipes = {
        upper = Pipe(game, 'top', self.x, self.y),
        lower = Pipe(game, 'bottom', self.x, self.y + Pipe.HEIGHT + PipePair.GAP_HEIGHT),
    }

    self.remove = false
end

function PipePair:update(dt)
    if self.x > -Pipe.WIDTH then
        self.x = self.x - Pipe.SPEED * dt
        self.pipes.lower.x = self.x
        self.pipes.upper.x = self.x
    else
        self.remove = true
    end
end

function PipePair:render()
    for _, pipe in pairs(self.pipes) do
        pipe:render()
    end
end

return PipePair
