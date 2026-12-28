local push = require('lib.push')
local Timer = require('lib.knife.timer')

local W, H = 1280, 720
local VW, VH = 512, 288
local BOARD_SIZE = 8
local TILE_SIZE = 32
local BOARD_X = (VW - BOARD_SIZE * TILE_SIZE) / 2
local BOARD_Y = (VH - BOARD_SIZE * TILE_SIZE) / 2
local NUM_COLORS = 6
local GAME_TIME = 60

local images, quads, fonts, sounds
local board, selected, isAnimating
local score, timeLeft
local state = 'title' -- 'title' | 'play' | 'gameover'

local function tileX(col)
    return BOARD_X + (col - 1) * TILE_SIZE
end

local function tileY(row)
    return BOARD_Y + (row - 1) * TILE_SIZE
end

local function swapLogic(a, b)
    a.row, b.row = b.row, a.row
    a.col, b.col = b.col, a.col
    board[a.row][a.col] = a
    board[b.row][b.col] = b
end

local function findMatches()
    local matched = {}

    for row = 1, BOARD_SIZE do
        for col = 1, BOARD_SIZE do
            local tile = board[row][col]
            if tile then
                if col <= BOARD_SIZE - 2 then
                    local right1, right2 = board[row][col + 1], board[row][col + 2]
                    if right1 and right2 and tile.color == right1.color and tile.color == right2.color then
                        matched[tile], matched[right1], matched[right2] = true, true, true
                    end
                end
                if row <= BOARD_SIZE - 2 then
                    local down1, down2 = board[row + 1][col], board[row + 2][col]
                    if down1 and down2 and tile.color == down1.color and tile.color == down2.color then
                        matched[tile], matched[down1], matched[down2] = true, true, true
                    end
                end
            end
        end
    end

    return matched
end

local function hasPossibleMove()
    for row = 1, BOARD_SIZE do
        for col = 1, BOARD_SIZE do
            local tile = board[row][col]
            if col < BOARD_SIZE then
                local right = board[row][col + 1]
                swapLogic(tile, right)
                local ok = next(findMatches()) ~= nil
                swapLogic(tile, right)
                if ok then
                    return true
                end
            end
            if row < BOARD_SIZE then
                local down = board[row + 1][col]
                swapLogic(tile, down)
                local ok = next(findMatches()) ~= nil
                swapLogic(tile, down)
                if ok then
                    return true
                end
            end
        end
    end
    return false
end

local function initBoard()
    board = {}
    repeat
        for row = 1, BOARD_SIZE do
            board[row] = {}
            for col = 1, BOARD_SIZE do
                board[row][col] = {
                    row = row,
                    col = col,
                    x = tileX(col),
                    y = tileY(row),
                    color = math.random(NUM_COLORS),
                }
            end
        end
    until not next(findMatches()) and hasPossibleMove()
end

local function resetGame()
    Timer.clear()
    selected = nil
    isAnimating = false
    score = 0
    timeLeft = GAME_TIME
    initBoard()
end

local function fallAndRefill()
    local tweens = {}

    for col = 1, BOARD_SIZE do
        local writeRow = BOARD_SIZE

        for row = BOARD_SIZE, 1, -1 do
            local tile = board[row][col]
            if tile then
                if row ~= writeRow then
                    board[writeRow][col] = tile
                    board[row][col] = nil
                    tile.row = writeRow
                    tweens[tile] = { y = tileY(writeRow) }
                end
                writeRow = writeRow - 1
            end
        end

        for row = writeRow, 1, -1 do
            local tile = {
                row = row,
                col = col,
                x = tileX(col),
                y = tileY(row - writeRow),
                color = math.random(NUM_COLORS),
            }
            board[row][col] = tile
            tweens[tile] = { y = tileY(row) }
        end
    end

    return tweens
end

local function resolveMatches(matched)
    matched = matched or findMatches()
    if not next(matched) then
        if not hasPossibleMove() then
            initBoard()
        end
        isAnimating = false
        return
    end

    for tile in pairs(matched) do
        board[tile.row][tile.col] = nil
        score = score + 50
        timeLeft = timeLeft + 1
    end

    sounds.match:stop()
    sounds.match:play()

    local tweens = fallAndRefill()
    Timer.tween(0.25, tweens):finish(function()
        resolveMatches()
    end)
end

local function swapTiles(a, b)
    swapLogic(a, b)

    local ax, ay = a.x, a.y
    local bx, by = b.x, b.y
    isAnimating = true

    Timer.tween(0.15, {
        [a] = { x = bx, y = by },
        [b] = { x = ax, y = ay },
    }):finish(function()
        local matched = findMatches()
        if next(matched) then
            resolveMatches(matched)
        else
            swapLogic(a, b)
            sounds.error:play()
            Timer.tween(0.15, {
                [a] = { x = ax, y = ay },
                [b] = { x = bx, y = by },
            }):finish(function()
                isAnimating = false
            end)
        end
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

    images = {
        sheet = love.graphics.newImage('images/match3.png'),
    }

    quads = {
        tiles = {},
    }
    for i = 1, NUM_COLORS do
        quads.tiles[i] =
            love.graphics.newQuad(0, (i - 1) * TILE_SIZE, TILE_SIZE, TILE_SIZE, images.sheet:getDimensions())
    end

    fonts = {
        small = love.graphics.newFont('fonts/font.ttf', 16),
        large = love.graphics.newFont('fonts/font.ttf', 24),
    }

    sounds = {
        select = love.audio.newSource('sounds/select.wav', 'static'),
        match = love.audio.newSource('sounds/match.wav', 'static'),
        error = love.audio.newSource('sounds/error.wav', 'static'),
    }

    resetGame()
end

function love.resize(w, h)
    push.resize(w, h)
end

function love.update(dt)
    if state ~= 'play' then
        return
    end

    Timer.update(dt)

    timeLeft = math.max(0, timeLeft - dt)
    if timeLeft == 0 then
        Timer.clear()
        selected = nil
        isAnimating = false
        state = 'gameover'
    end
end

function love.draw()
    push.start()

    love.graphics.clear(0.12, 0.14, 0.18)

    if state == 'play' then
        for row = 1, BOARD_SIZE do
            for col = 1, BOARD_SIZE do
                local tile = board[row][col]
                if tile then
                    love.graphics.draw(images.sheet, quads.tiles[tile.color], tile.x, tile.y)
                end
            end
        end

        love.graphics.setColor(0.12, 0.14, 0.18)
        love.graphics.rectangle('fill', BOARD_X, 0, BOARD_SIZE * TILE_SIZE, BOARD_Y)
        love.graphics.setColor(1, 1, 1)

        if selected then
            love.graphics.setLineWidth(2)
            love.graphics.setColor(1, 0.9, 0.2)
            love.graphics.rectangle('line', selected.x, selected.y, TILE_SIZE, TILE_SIZE)
            love.graphics.setLineWidth(1)
            love.graphics.setColor(1, 1, 1)
        end

        love.graphics.setFont(fonts.small)
        love.graphics.print('Score', 8, 16)
        love.graphics.print(score, 8, 36)
        love.graphics.print('Time', 8, 72)
        love.graphics.print(math.ceil(timeLeft), 8, 92)
    else
        local heading = state == 'title' and 'Match 3 Mini' or 'Score: ' .. score
        love.graphics.setFont(fonts.large)
        love.graphics.printf(heading, 0, 96, VW, 'center')
        love.graphics.setFont(fonts.small)
        love.graphics.printf('Press Enter', 0, 144, VW, 'center')
    end

    push.finish()
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    elseif key == 'return' and state ~= 'play' then
        resetGame()
        state = 'play'
    end
end

function love.mousepressed(x, y, button)
    if state ~= 'play' or button ~= 1 or isAnimating then
        return
    end

    local gx, gy = push.toGame(x, y)
    if not gx or not gy then
        selected = nil
        return
    end

    local col = math.floor((gx - BOARD_X) / TILE_SIZE) + 1
    local row = math.floor((gy - BOARD_Y) / TILE_SIZE) + 1

    if row >= 1 and row <= BOARD_SIZE and col >= 1 and col <= BOARD_SIZE then
        local clicked = board[row][col]
        if not clicked or selected == clicked then
            selected = nil
        elseif selected and math.abs(row - selected.row) + math.abs(col - selected.col) == 1 then
            swapTiles(selected, clicked)
            selected = nil
        else
            selected = clicked
            sounds.select:stop()
            sounds.select:play()
        end
    else
        selected = nil
    end
end
