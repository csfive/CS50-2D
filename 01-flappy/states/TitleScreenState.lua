local Class = require('class')
local BaseState = require('states.BaseState')

local TitleScreenState = Class({ __includes = BaseState })

function TitleScreenState:init(game)
    self.game = game
end

function TitleScreenState:update(dt)
    if self.game:wasKeyPressed('enter') or self.game:wasKeyPressed('return') then
        self.game.stateMachine:change('countdown')
    end
end

function TitleScreenState:render()
    love.graphics.setFont(self.game.fonts.flappy)
    love.graphics.printf('Fifty Bird', 0, 64, self.game.virtualWidth, 'center')

    love.graphics.setFont(self.game.fonts.medium)
    love.graphics.printf('Press Enter', 0, 100, self.game.virtualWidth, 'center')
end

return TitleScreenState
