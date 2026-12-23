--[[
    GD50
    Match-3 Remake

    -- Board Class --

    Author: Colton Ogden
    cogden@cs50.harvard.edu

    The Board is our arrangement of Tiles with which we must try to find matching
    sets of three horizontally or vertically.
]]

Board = Class{}

-- [ASSIGNMENT] subset of 8 distinct colors so boards reliably have valid matches
local BOARD_COLORS = { 1, 2, 5, 6, 9, 10, 14, 15 }
local SHINY_CHANCE = 10

function Board:init(x, y, level)
    self.x = x
    self.y = y
    self.level = level or 1
    self.matches = {}

    self:initializeTiles()
end

-- [ASSIGNMENT] helper to spawn a tile respecting level variety cap and shiny chance
function Board:createRandomTile(gridX, gridY)
    local color = BOARD_COLORS[math.random(#BOARD_COLORS)]
    local maxVariety = math.min(6, self.level)
    local variety = math.random(1, maxVariety)
    local shiny = math.random(SHINY_CHANCE) == 1
    return Tile(gridX, gridY, color, variety, shiny)
end

function Board:initializeTiles()
    self.tiles = {}

    for tileY = 1, 8 do
        
        -- empty table that will serve as a new row
        table.insert(self.tiles, {})

        for tileX = 1, 8 do
            
            -- create a new tile at X,Y with a random color and variety
            table.insert(self.tiles[tileY], self:createRandomTile(tileX, tileY))
        end
    end

    -- [ASSIGNMENT] ensure board starts with no pre-existing matches and at least one valid move
    while self:calculateMatches() or not self:hasPossibleMatches() do
        self:initializeTiles()
    end
end

-- [ASSIGNMENT] check if any adjacent swap on the board produces a match
function Board:hasPossibleMatches()
    local savedMatches = self.matches

    local function swapGrid(a, b)
        a.gridX, b.gridX = b.gridX, a.gridX
        a.gridY, b.gridY = b.gridY, a.gridY
        self.tiles[a.gridY][a.gridX] = a
        self.tiles[b.gridY][b.gridX] = b
    end

    for y = 1, 8 do
        for x = 1, 8 do
            local tile = self.tiles[y][x]
            if x < 8 then
                local right = self.tiles[y][x + 1]
                swapGrid(tile, right)
                local found = self:calculateMatches() ~= false
                swapGrid(tile, right)
                if found then
                    self.matches = savedMatches
                    return true
                end
            end
            if y < 8 then
                local down = self.tiles[y + 1][x]
                swapGrid(tile, down)
                local found = self:calculateMatches() ~= false
                swapGrid(tile, down)
                if found then
                    self.matches = savedMatches
                    return true
                end
            end
        end
    end

    self.matches = savedMatches
    return false
end

--[[
    Goes left to right, top to bottom in the board, calculating matches by counting consecutive
    tiles of the same color. Doesn't need to check the last tile in every row or column if the 
    last two haven't been a match.
]]
function Board:calculateMatches()
    local matches = {}

    -- how many of the same color blocks in a row we've found
    local matchNum = 1

    -- horizontal matches first
    for y = 1, 8 do
        local colorToMatch = self.tiles[y][1].color

        matchNum = 1
        
        -- every horizontal tile
        for x = 2, 8 do
            
            -- if this is the same color as the one we're trying to match...
            if self.tiles[y][x].color == colorToMatch then
                matchNum = matchNum + 1
            else
                
                -- set this as the new color we want to watch for
                colorToMatch = self.tiles[y][x].color

                -- if we have a match of 3 or more up to now, add it to our matches table
                if matchNum >= 3 then
                    local match = {}
                    local hasShiny = false

                    -- go backwards from here by matchNum
                    for x2 = x - 1, x - matchNum, -1 do
                        if self.tiles[y][x2].shiny then
                            hasShiny = true
                        end
                        -- add each tile to the match that's in that match
                        table.insert(match, self.tiles[y][x2])
                    end

                    -- [ASSIGNMENT] shiny tile in horizontal match clears entire row
                    if hasShiny then
                        match = {}
                        for x2 = 1, 8 do
                            table.insert(match, self.tiles[y][x2])
                        end
                    end

                    -- add this match to our total matches table
                    table.insert(matches, match)
                end

                matchNum = 1

                -- don't need to check last two if they won't be in a match
                if x >= 7 then
                    break
                end
            end
        end

        -- account for the last column ending with a match
        if matchNum >= 3 then
            local match = {}
            local hasShiny = false
            
            -- go backwards from end of last column by matchNum
            for x = 8, 8 - matchNum + 1, -1 do
                if self.tiles[y][x].shiny then
                    hasShiny = true
                end
                table.insert(match, self.tiles[y][x])
            end

            -- [ASSIGNMENT] shiny tile in horizontal match clears entire row
            if hasShiny then
                match = {}
                for x = 1, 8 do
                    table.insert(match, self.tiles[y][x])
                end
            end

            table.insert(matches, match)
        end
    end

    -- vertical matches (moving by rows now)
    for x = 1, 8 do
        local colorToMatch = self.tiles[1][x].color

        matchNum = 1

        -- every vertical tile in column
        for y = 2, 8 do
            if self.tiles[y][x].color == colorToMatch then
                matchNum = matchNum + 1
            else
                colorToMatch = self.tiles[y][x].color

                if matchNum >= 3 then
                    local match = {}
                    local hasShiny = false

                    for y2 = y - 1, y - matchNum, -1 do
                        if self.tiles[y2][x].shiny then
                            hasShiny = true
                        end
                        table.insert(match, self.tiles[y2][x])
                    end

                    -- [ASSIGNMENT] shiny tile in vertical match clears entire column
                    if hasShiny then
                        match = {}
                        for y2 = 1, 8 do
                            table.insert(match, self.tiles[y2][x])
                        end
                    end

                    table.insert(matches, match)
                end

                matchNum = 1

                -- don't need to check last two if they won't be in a match
                if y >= 7 then
                    break
                end
            end
        end

        -- account for the last row ending with a match
        if matchNum >= 3 then
            local match = {}
            local hasShiny = false
            
            -- go backwards from end of last row by matchNum
            for y = 8, 8 - matchNum + 1, -1 do
                if self.tiles[y][x].shiny then
                    hasShiny = true
                end
                table.insert(match, self.tiles[y][x])
            end

            -- [ASSIGNMENT] shiny tile in vertical match clears entire column
            if hasShiny then
                match = {}
                for y = 1, 8 do
                    table.insert(match, self.tiles[y][x])
                end
            end

            table.insert(matches, match)
        end
    end

    -- store matches for later reference
    self.matches = matches

    -- return matches table if > 0, else just return false
    return #self.matches > 0 and self.matches or false
end

--[[
    Remove the matches from the Board by just setting the Tile slots within
    them to nil, then setting self.matches to nil.
]]
function Board:removeMatches()
    for k, match in pairs(self.matches) do
        for k, tile in pairs(match) do
            self.tiles[tile.gridY][tile.gridX] = nil
        end
    end

    self.matches = nil
end

--[[
    Shifts down all of the tiles that now have spaces below them, then returns a table that
    contains tweening information for these new tiles.
]]
function Board:getFallingTiles()
    -- tween table, with tiles as keys and their x and y as the to values
    local tweens = {}

    -- for each column, go up tile by tile till we hit a space
    for x = 1, 8 do
        local space = false
        local spaceY = 0

        local y = 8
        while y >= 1 do
            
            -- if our last tile was a space...
            local tile = self.tiles[y][x]
            
            if space then
                
                -- if the current tile is *not* a space, bring this down to the lowest space
                if tile then
                    
                    -- put the tile in the correct spot in the board and fix its grid positions
                    self.tiles[spaceY][x] = tile
                    tile.gridY = spaceY

                    -- set its prior position to nil
                    self.tiles[y][x] = nil

                    -- tween the Y position to 32 x its grid position
                    tweens[tile] = {
                        y = (tile.gridY - 1) * 32
                    }

                    -- set Y to spaceY so we start back from here again
                    space = false
                    y = spaceY

                    -- set this back to 0 so we know we don't have an active space
                    spaceY = 0
                end
            elseif tile == nil then
                space = true
                
                -- if we haven't assigned a space yet, set this to it
                if spaceY == 0 then
                    spaceY = y
                end
            end

            y = y - 1
        end
    end

    -- create replacement tiles at the top of the screen
    for x = 1, 8 do
        for y = 8, 1, -1 do
            local tile = self.tiles[y][x]

            -- if the tile is nil, we need to add a new one
            if not tile then

                -- [ASSIGNMENT] spawn replacement tile using level variety cap and shiny chance
                local newTile = self:createRandomTile(x, y)
                newTile.y = -32
                self.tiles[y][x] = newTile

                -- create a new tween to return for this tile to fall down
                tweens[newTile] = {
                    y = (newTile.gridY - 1) * 32
                }
            end
        end
    end

    return tweens
end

function Board:render()
    for y = 1, #self.tiles do
        for x = 1, #self.tiles[1] do
            self.tiles[y][x]:render(self.x, self.y)
        end
    end
end