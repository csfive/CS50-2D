-- Falling powerup entity (multi-ball or key) spawned during gameplay.
Powerup = Class({})

Powerup.MULTI_BALL = 9
Powerup.KEY = 10

local FALL_SPEED = 45

function Powerup:init(x, y, kind)
    self.x = x
    self.y = y
    self.width = 16
    self.height = 16
    self.dy = FALL_SPEED
    self.kind = kind
    self.inPlay = true
end

function Powerup:collides(target)
    if self.x > target.x + target.width or target.x > self.x + self.width then
        return false
    end
    if self.y > target.y + target.height or target.y > self.y + self.height then
        return false
    end
    return true
end

function Powerup:update(dt)
    self.y = self.y + self.dy * dt
    if self.y >= VIRTUAL_HEIGHT then
        self.inPlay = false
    end
end

function Powerup:render()
    if self.inPlay then
        love.graphics.draw(gTextures['main'], gFrames['powerups'][self.kind], self.x, self.y)
    end
end
