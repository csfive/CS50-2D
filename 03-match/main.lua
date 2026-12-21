local W, H = 1280, 720
local VW, VH = 512, 288
local BOARD_SIZE = 8
local TILE_SIZE = 32
local BOARD_X = (VW - BOARD_SIZE * TILE_SIZE) / 2
local BOARD_Y = (VH - BOARD_SIZE * TILE_SIZE) / 2

local push = require('lib.push')

function love.load()
    love.graphics.setDefaultFilter('nearest', 'nearest')
    love.window.setTitle('Match 3 Mini')
    math.randomseed(os.time())

    love.window.setMode(W, H, {
        vsync = true,
        fullscreen = false,
        resizable = true,
    })
    push.setupScreen(VW, VH, { upscale = 'normal' })
end

function love.resize(w, h)
    push.resize(w, h)
end

function love.draw()
    push.start()

    love.graphics.clear(0.12, 0.14, 0.18)
    love.graphics.setColor(1, 1, 1, 0.25)
    for row = 1, BOARD_SIZE do
        for col = 1, BOARD_SIZE do
            local x = BOARD_X + (col - 1) * TILE_SIZE
            local y = BOARD_Y + (row - 1) * TILE_SIZE
            love.graphics.rectangle('line', x, y, TILE_SIZE, TILE_SIZE)
        end
    end
    love.graphics.setColor(1, 1, 1, 1)

    push.finish()
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    end
end
