local W, H = 1280, 720
local VW, VH = 512, 288
local BOARD_SIZE = 8
local TILE_SIZE = 32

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

    love.graphics.clear(0.12, 0.14, 0.18, 1)

    push.finish()
end
