local push = require('lib.push')
local Timer = require('lib.knife.timer')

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
local selected = nil
local isAnimating = false

local function swapTiles(a, b)
    a.row, b.row = b.row, a.row
    a.col, b.col = b.col, a.col

    board[a.row][a.col] = a
    board[b.row][b.col] = b

    isAnimating = true
    Timer.tween(0.15, {
        [a] = { x = b.x, y = b.y },
        [b] = { x = a.x, y = a.y },
    }):finish(function()
        isAnimating = false
    end)
end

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

    if selected then
        love.graphics.setLineWidth(2)
        love.graphics.setColor(1, 0.9, 0.2)
        love.graphics.rectangle('line', selected.x, selected.y, TILE_SIZE, TILE_SIZE)
        love.graphics.setLineWidth(1)
        love.graphics.setColor(1, 1, 1)
    end

    push.finish()
end

function love.update(dt)
    Timer.update(dt)
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    end
end

function love.mousepressed(x, y, button)
    if button ~= 1 or isAnimating then
        return
    end

    local gx, gy = push.toGame(x, y)
    if not gx or not gy then
        return
    end

    local col = math.floor((gx - BOARD_X) / TILE_SIZE) + 1
    local row = math.floor((gy - BOARD_Y) / TILE_SIZE) + 1

    if row >= 1 and row <= BOARD_SIZE and col >= 1 and col <= BOARD_SIZE then
        local clicked = board[row][col]
        if selected == clicked then
            selected = nil
        elseif selected and math.abs(row - selected.row) + math.abs(col - selected.col) == 1 then
            swapTiles(selected, clicked)
            selected = nil
        else
            selected = clicked
        end
    else
        selected = nil
    end
end
