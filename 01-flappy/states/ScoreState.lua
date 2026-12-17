local Class = require('class')
local BaseState = require('states.BaseState')

local ScoreState = Class({ __includes = BaseState })

-- Award bronze, silver, or gold medal based on final score.
local MEDAL_TIERS = {
    { minScore = 10, textureKey = 'medalGold', label = 'Gold Medal' },
    { minScore = 5, textureKey = 'medalSilver', label = 'Silver Medal' },
    { minScore = 1, textureKey = 'medalBronze', label = 'Bronze Medal' },
}

local MEDAL_SCALE = 2

function ScoreState:init(game)
    self.game = game
end

function ScoreState:enter(params)
    self.score = params.score
    self.medal = nil

    for _, tier in ipairs(MEDAL_TIERS) do
        if self.score >= tier.minScore then
            self.medal = {
                image = self.game.textures[tier.textureKey],
                label = tier.label,
            }
            break
        end
    end
end

function ScoreState:update(dt)
    if self.game:wasKeyPressed('enter') or self.game:wasKeyPressed('return') then
        self.game.stateMachine:change('countdown')
    end
end

function ScoreState:render()
    love.graphics.setFont(self.game.fonts.flappy)
    love.graphics.printf('Oof! You lost!', 0, 48, self.game.virtualWidth, 'center')

    love.graphics.setFont(self.game.fonts.medium)
    love.graphics.printf('Score: ' .. tostring(self.score), 0, 84, self.game.virtualWidth, 'center')

    -- Draw awarded medal image and label above the replay prompt.
    if self.medal then
        local width = self.medal.image:getWidth() * MEDAL_SCALE
        love.graphics.draw(self.medal.image, self.game.virtualWidth / 2 - width / 2, 106, 0, MEDAL_SCALE, MEDAL_SCALE)
        love.graphics.setFont(self.game.fonts.small)
        love.graphics.printf(self.medal.label, 0, 160, self.game.virtualWidth, 'center')
    end

    love.graphics.setFont(self.game.fonts.medium)
    love.graphics.printf('Press Enter to Play Again!', 0, self.medal and 192 or 140, self.game.virtualWidth, 'center')
end

return ScoreState
