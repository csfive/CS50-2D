local push = require('lib.push')

local W, H = 1280, 720
local VW, VH = 256, 144
local BG_H = 128
local TILE_SIZE = 16
local MAP_COLS, MAP_ROWS = 60, 9
local GROUND_ROW = 7
local CAMERA_SPEED = 120

local images, quads
local map
local cameraX = 0

local function createMap()
    local grid = {}
    for row = 1, MAP_ROWS do
        grid[row] = {}
        local tile = row >= GROUND_ROW and 1 or 0
        for col = 1, MAP_COLS do
            grid[row][col] = tile
        end
    end

    local gapWidth = 0
    for col = 5, MAP_COLS - 4 do
        if gapWidth < 2 and math.random(8) == 1 then
            gapWidth = gapWidth + 1
            for row = GROUND_ROW, MAP_ROWS do
                grid[row][col] = 0
            end
        elseif math.random(6) == 1 then
            gapWidth = 0
            grid[GROUND_ROW - 1][col] = 1
            grid[GROUND_ROW - 2][col] = 1
        else
            gapWidth = 0
        end
    end

    return grid
end

function love.load()
    love.graphics.setDefaultFilter('nearest', 'nearest')
    love.window.setTitle('Mario Mini')
    math.randomseed(os.time())

    love.window.setMode(W, H, {
        vsync = true,
        fullscreen = false,
        resizable = true,
    })
    push.setupScreen(VW, VH, { upscale = 'normal' })

    images = {
        bg = love.graphics.newImage('images/backgrounds.png'),
        tiles = love.graphics.newImage('images/tiles.png'),
        toppers = love.graphics.newImage('images/tile_tops.png'),
    }

    quads = {
        bg = love.graphics.newQuad(0, 0, VW, BG_H, images.bg:getDimensions()),
        ground = love.graphics.newQuad(32, 0, TILE_SIZE, TILE_SIZE, images.tiles:getDimensions()),
        topper = love.graphics.newQuad(32, 0, TILE_SIZE, TILE_SIZE, images.toppers:getDimensions()),
    }

    map = createMap()
end

function love.resize(w, h)
    push.resize(w, h)
end

function love.update(dt)
    dt = math.min(dt, 0.05)

    local maxCameraX = MAP_COLS * TILE_SIZE - VW
    if love.keyboard.isDown('left', 'a') then
        cameraX = math.max(0, cameraX - CAMERA_SPEED * dt)
    elseif love.keyboard.isDown('right', 'd') then
        cameraX = math.min(maxCameraX, cameraX + CAMERA_SPEED * dt)
    end
end

function love.draw()
    push.start()

    local bgX = math.floor((cameraX / 3) % VW)
    -- bg is 128px tall (< VH); flip vertically at BG_H * 2 to fill bottom 16px
    love.graphics.draw(images.bg, quads.bg, -bgX, 0)
    love.graphics.draw(images.bg, quads.bg, -bgX, BG_H * 2, 0, 1, -1)
    love.graphics.draw(images.bg, quads.bg, -bgX + VW, 0)
    love.graphics.draw(images.bg, quads.bg, -bgX + VW, BG_H * 2, 0, 1, -1)

    love.graphics.push()
    love.graphics.translate(-math.floor(cameraX), 0)

    for row = 1, MAP_ROWS do
        for col = 1, MAP_COLS do
            if map[row][col] == 1 then
                local x = (col - 1) * TILE_SIZE
                local y = (row - 1) * TILE_SIZE
                love.graphics.draw(images.tiles, quads.ground, x, y)
                if row == 1 or map[row - 1][col] == 0 then
                    love.graphics.draw(images.toppers, quads.topper, x, y)
                end
            end
        end
    end

    love.graphics.pop()

    push.finish()
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    end
end
