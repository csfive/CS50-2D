local Class = require('class')
local Pipe = require('Pipe')

local PipePair = Class({})

local DEFAULT_GAP_HEIGHT = 90
local SPAWN_OFFSET_X = 32

function PipePair:init(game, y, gapHeight)
    self.scored = false
    self.x = game.virtualWidth + SPAWN_OFFSET_X
    self.y = y

    -- Support randomized vertical gap height per pipe pair.
    local gap = gapHeight or DEFAULT_GAP_HEIGHT
    self.pipes = {
        upper = Pipe(game, 'top', self.x, self.y),
        lower = Pipe(game, 'bottom', self.x, self.y + Pipe.HEIGHT + gap),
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
