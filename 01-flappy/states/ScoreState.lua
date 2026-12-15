local Class = require('class')
local BaseState = require('states.BaseState')

local ScoreState = Class({ __includes = BaseState })

function ScoreState:init(game)
    self.game = game
end

function ScoreState:enter(params)
    self.score = params.score
end

function ScoreState:update(dt)
    if self.game:wasKeyPressed('enter') or self.game:wasKeyPressed('return') then
        self.game.stateMachine:change('countdown')
    end
end

function ScoreState:render()
    love.graphics.setFont(self.game.fonts.flappy)
    love.graphics.printf('Oof! You lost!', 0, 64, self.game.virtualWidth, 'center')

    love.graphics.setFont(self.game.fonts.medium)
    love.graphics.printf('Score: ' .. tostring(self.score), 0, 100, self.game.virtualWidth, 'center')

    love.graphics.printf('Press Enter to Play Again!', 0, 160, self.game.virtualWidth, 'center')
end

return ScoreState
