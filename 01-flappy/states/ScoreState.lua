--[[
    ScoreState Class
    Author: Colton Ogden
    cogden@cs50.harvard.edu

    A simple state used to display the player's score before they
    transition back into the play state. Transitioned to from the
    PlayState when they collide with a Pipe.
]]

ScoreState = Class{__includes = BaseState}

--[[
    When we enter the score state, we expect to receive the score
    from the play state so we know what to render to the State.
]]
function ScoreState:enter(params)
    self.score = params.score

    -- [ASSIGNMENT] award bronze/silver/gold medal based on score
    if self.score >= 10 then
        self.medal = { image = gTextures['medal_gold'], label = 'Gold Medal' }
    elseif self.score >= 5 then
        self.medal = { image = gTextures['medal_silver'], label = 'Silver Medal' }
    elseif self.score >= 1 then
        self.medal = { image = gTextures['medal_bronze'], label = 'Bronze Medal' }
    else
        self.medal = nil
    end
end

function ScoreState:update(dt)
    -- go back to play if enter is pressed
    if love.keyboard.wasPressed('enter') or love.keyboard.wasPressed('return') then
        gStateMachine:change('countdown')
    end
end

function ScoreState:render()
    -- simply render the score to the middle of the screen
    love.graphics.setFont(flappyFont)
    love.graphics.printf('Oof! You lost!', 0, 48, VIRTUAL_WIDTH, 'center')

    love.graphics.setFont(mediumFont)
    love.graphics.printf('Score: ' .. tostring(self.score), 0, 84, VIRTUAL_WIDTH, 'center')

    -- [ASSIGNMENT] render awarded medal image and label
    if self.medal then
        local scale = 2
        local width = self.medal.image:getWidth() * scale
        love.graphics.draw(self.medal.image, VIRTUAL_WIDTH / 2 - width / 2, 106, 0, scale, scale)
        love.graphics.setFont(smallFont)
        love.graphics.printf(self.medal.label, 0, 160, VIRTUAL_WIDTH, 'center')
    end

    love.graphics.setFont(mediumFont)
    love.graphics.printf('Press Enter to Play Again!', 0, self.medal and 192 or 140, VIRTUAL_WIDTH, 'center')
end