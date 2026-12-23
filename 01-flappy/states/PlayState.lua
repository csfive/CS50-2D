--[[
    PlayState Class
    Author: Colton Ogden
    cogden@cs50.harvard.edu

    The PlayState class is the bulk of the game, where the player actually controls the bird and
    avoids pipes. When the player collides with a pipe, we should go to the GameOver state, where
    we then go back to the main menu.
]]

PlayState = Class{__includes = BaseState}

PIPE_SPEED = 60
PIPE_WIDTH = 70
PIPE_HEIGHT = 288

BIRD_WIDTH = 38
BIRD_HEIGHT = 24

function PlayState:init()
    self.bird = Bird()
    self.pipePairs = {}
    self.timer = 0
    self.score = 0

    -- [ASSIGNMENT] randomized pipe spawn interval and pause flag
    self.spawnInterval = math.random() * 1.2 + 1.6
    self.paused = false

    -- initialize our last recorded Y value for a gap placement to base other gaps off of
    self.lastY = -PIPE_HEIGHT + math.random(80) + 20
end

function PlayState:update(dt)
    -- [ASSIGNMENT] toggle pause with 'p', freezing gameplay, scrolling, and music
    if love.keyboard.wasPressed('p') then
        self.paused = not self.paused
        scrolling = not self.paused
        if self.paused then
            gSounds['music']:pause()
        else
            gSounds['music']:play()
        end
        return
    end

    if self.paused then
        return
    end

    -- update timer for pipe spawning
    self.timer = self.timer + dt

    -- [ASSIGNMENT] spawn pipe pairs at randomized intervals with randomized vertical gaps
    if self.timer > self.spawnInterval then
        local gapHeight = math.random(80, 115)
        local y = math.max(-PIPE_HEIGHT + 10,
            math.min(self.lastY + math.random(-20, 20), VIRTUAL_HEIGHT - 16 - gapHeight - PIPE_HEIGHT - 10))
        self.lastY = y

        -- add a new pipe pair at the end of the screen at our new Y
        table.insert(self.pipePairs, PipePair(y, gapHeight))

        -- reset timer and pick next random interval
        self.timer = 0
        self.spawnInterval = math.random() * 1.2 + 1.6
    end

    -- for every pair of pipes..
    for k, pair in pairs(self.pipePairs) do
        -- score a point if the pipe has gone past the bird to the left all the way
        -- be sure to ignore it if it's already been scored
        if not pair.scored then
            if pair.x + PIPE_WIDTH < self.bird.x then
                self.score = self.score + 1
                pair.scored = true
                gSounds['score']:play()
            end
        end

        -- update position of pair
        pair:update(dt)
    end

    -- we need this second loop, rather than deleting in the previous loop, because
    -- modifying the table in-place without explicit keys will result in skipping the
    -- next pipe, since all implicit keys (numerical indices) are automatically shifted
    -- down after a table removal
    for k, pair in pairs(self.pipePairs) do
        if pair.remove then
            table.remove(self.pipePairs, k)
        end
    end

    -- simple collision between bird and all pipes in pairs
    for k, pair in pairs(self.pipePairs) do
        for l, pipe in pairs(pair.pipes) do
            if self.bird:collides(pipe) then
                gSounds['explosion']:play()
                gSounds['hurt']:play()

                gStateMachine:change('score', {
                    score = self.score
                })
            end
        end
    end

    -- update bird based on gravity and input
    self.bird:update(dt)

    -- reset if we get to the ground
    if self.bird.y > VIRTUAL_HEIGHT - 15 then
        gSounds['explosion']:play()
        gSounds['hurt']:play()

        gStateMachine:change('score', {
            score = self.score
        })
    end
end

function PlayState:render()
    for k, pair in pairs(self.pipePairs) do
        pair:render()
    end

    love.graphics.setFont(flappyFont)
    love.graphics.print('Score: ' .. tostring(self.score), 8, 8)

    self.bird:render()

    -- [ASSIGNMENT] render pause overlay and icon when paused
    if self.paused then
        love.graphics.setColor(0, 0, 0, 0.4)
        love.graphics.rectangle('fill', 0, 0, VIRTUAL_WIDTH, VIRTUAL_HEIGHT - 16)

        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.rectangle('fill', VIRTUAL_WIDTH / 2 - 10, 92, 6, 20)
        love.graphics.rectangle('fill', VIRTUAL_WIDTH / 2 + 4, 92, 6, 20)

        love.graphics.setFont(flappyFont)
        love.graphics.printf('PAUSED', 0, 122, VIRTUAL_WIDTH, 'center')

        love.graphics.setFont(mediumFont)
        love.graphics.printf('Press P to Resume', 0, 158, VIRTUAL_WIDTH, 'center')
    end
end

--[[
    Called when this state is transitioned to from another state.
]]
function PlayState:enter()
    -- if we're coming from death, restart scrolling
    scrolling = true
end

--[[
    Called when this state changes to another state.
]]
function PlayState:exit()
    -- stop scrolling for the death/score screen
    scrolling = false
end
