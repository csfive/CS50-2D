local push = require('lib.push')

local W, H = 1280, 720
local VW, VH = 512, 288
local BOARD_SIZE = 8
local TILE_SIZE = 32
local BOARD_X = (VW - BOARD_SIZE * TILE_SIZE) / 2
local BOARD_Y = (VH - BOARD_SIZE * TILE_SIZE) / 2
local NUM_COLORS = 6

local tileSheet
local tileQuads = {}
local board = {}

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

    tileSheet = love.graphics.newImage('graphics/match3.png')
    for i = 1, NUM_COLORS do
        tileQuads[i] = love.graphics.newQuad(0, (i - 1) * TILE_SIZE, TILE_SIZE, TILE_SIZE, tileSheet:getDimensions())
    end

    for row = 1, BOARD_SIZE do
        board[row] = {}
        for col = 1, BOARD_SIZE do
            board[row][col] = {
                row = row,
                col = col,
                x = BOARD_X + (col - 1) * TILE_SIZE,
                y = BOARD_Y + (row - 1) * TILE_SIZE,
                color = math.random(NUM_COLORS),
            }
        end
    end
end

function love.resize(w, h)
    push.resize(w, h)
end

function love.draw()
    push.start()

    love.graphics.clear(0.12, 0.14, 0.18)
    for row = 1, BOARD_SIZE do
        for col = 1, BOARD_SIZE do
            local tile = board[row][col]
            love.graphics.draw(tileSheet, tileQuads[tile.color], tile.x, tile.y)
        end
    end

    push.finish()
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    end
end
