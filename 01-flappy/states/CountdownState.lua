local Class = require('class')
local BaseState = require('states.BaseState')

local CountdownState = Class({ __includes = BaseState })

local COUNTDOWN_TIME = 0.75

function CountdownState:init(game)
    self.game = game
    self.count = 3
    self.timer = 0
end

function CountdownState:update(dt)
    self.timer = self.timer + dt

    if self.timer > COUNTDOWN_TIME then
        self.timer = self.timer % COUNTDOWN_TIME
        self.count = self.count - 1

        if self.count == 0 then
            self.game.stateMachine:change('play')
        end
    end
end

function CountdownState:render()
    love.graphics.setFont(self.game.fonts.huge)
    love.graphics.printf(tostring(self.count), 0, 120, self.game.virtualWidth, 'center')
end

return CountdownState
