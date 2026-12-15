local Class = require('class')

local Bird = Class({})

local GRAVITY = 980
local JUMP_VELOCITY = -300
local HITBOX_OFFSET = 2

function Bird:init(game)
    self.game = game
    self.image = game.textures.bird
    self.width = self.image:getWidth()
    self.height = self.image:getHeight()
    self.x = game.virtualWidth / 2 - self.width / 2
    self.y = game.virtualHeight / 2 - self.height / 2
    self.dy = 0
end

function Bird:collides(pipe)
    local left = self.x + HITBOX_OFFSET
    local top = self.y + HITBOX_OFFSET
    local width = self.width - HITBOX_OFFSET * 2
    local height = self.height - HITBOX_OFFSET * 2

    if left + width >= pipe.x and left <= pipe.x + pipe.width then
        if top + height >= pipe.y and top <= pipe.y + pipe.height then
            return true
        end
    end

    return false
end

function Bird:update(dt)
    self.dy = self.dy + GRAVITY * dt

    if self.game:wasKeyPressed('space') or self.game:wasMousePressed(1) then
        self.dy = JUMP_VELOCITY
        self.game.sounds.jump:play()
    end

    self.y = self.y + self.dy * dt
end

function Bird:render()
    love.graphics.draw(self.image, self.x, self.y)
end

return Bird
