local Class = require('class')

local Pipe = Class({})

Pipe.WIDTH, Pipe.HEIGHT, Pipe.SPEED = 70, 288, 60

function Pipe:init(game, orientation, x, y)
    self.game = game
    self.x = x
    self.y = y
    self.width = Pipe.WIDTH
    self.height = Pipe.HEIGHT
    self.orientation = orientation
end

function Pipe:render()
    love.graphics.draw(
        self.game.textures.pipe,
        self.x,
        self.orientation == 'top' and self.y + Pipe.HEIGHT or self.y,
        0,
        1,
        self.orientation == 'top' and -1 or 1
    )
end

return Pipe
