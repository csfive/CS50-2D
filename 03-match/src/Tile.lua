--[[
    GD50
    Match-3 Remake

    -- Tile Class --

    Author: Colton Ogden
    cogden@cs50.harvard.edu

    The individual tiles that make up our game board. Each Tile can have a
    color and a variety, with the varietes adding extra points to the matches.
]]

Tile = Class{}

function Tile:init(x, y, color, variety, shiny)
    
    -- board positions
    self.gridX = x
    self.gridY = y

    -- coordinate positions
    self.x = (self.gridX - 1) * 32
    self.y = (self.gridY - 1) * 32

    -- tile appearance/points
    self.color = color
    self.variety = variety

    -- [ASSIGNMENT] shiny flag: destroys entire row/column on match
    self.shiny = shiny or false
end

function Tile:render(x, y)
    
    -- draw shadow
    love.graphics.setColor(34/255, 32/255, 52/255, 255/255)
    love.graphics.draw(gTextures['main'], gFrames['tiles'][self.color][self.variety],
        self.x + x + 2, self.y + y + 2)

    -- draw tile itself
    love.graphics.setColor(255/255, 255/255, 255/255, 255/255)
    love.graphics.draw(gTextures['main'], gFrames['tiles'][self.color][self.variety],
        self.x + x, self.y + y)

    -- [ASSIGNMENT] draw pulsing sparkle border and glint on shiny tiles
    if self.shiny then
        local pulse = 0.55 + 0.45 * math.sin(love.timer.getTime() * 6)
        love.graphics.setColor(1, 0.95, 0.4, pulse)
        love.graphics.setLineWidth(2)
        love.graphics.rectangle('line', self.x + x + 2, self.y + y + 2, 28, 28, 4)
        love.graphics.setColor(1, 1, 1, pulse)
        love.graphics.rectangle('fill', self.x + x + 6, self.y + y + 6, 4, 4)
        love.graphics.setLineWidth(1)
        love.graphics.setColor(1, 1, 1, 1)
    end
end