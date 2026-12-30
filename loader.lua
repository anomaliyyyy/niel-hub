
--========================================
-- NIEL LOADER CORE
-- Version: 1.3.0
-- Online Database Reader
--========================================

local NIEL = {
    Name = "NIEL",
    Version = "1.3.0",

    DatabaseURL =
        "https://raw.githubusercontent.com/anomaliyyyy/niel-hub/refs/heads/main/scripts.json"
}

local HttpService = game:GetService("HttpService")

-- DOWNLOAD DATABASE
local function GetDatabase()
    local success, result = pcall(function()
        return HttpService:GetAsync(NIEL.DatabaseURL)
    end)

    if not success then
        error("Gagal mengambil database: " .. tostring(result))
    end

    -- DECODE JSON
    local decodeSuccess, database = pcall(function()
        return HttpService:JSONDecode(result)
    end)

    if not decodeSuccess or type(database) ~= "table" then
        error("Format database JSON tidak valid")
    end

    return database
end

-- DETECT GAME
local function DetectGame()
    return {
        placeId = game.PlaceId,
        universeId = game.GameId,
        gameName = game.Name
    }
end

-- FIND SCRIPT
local function FindScript(database, placeId)
    if type(database.scripts) ~= "table" then
        return nil
    end

    for _, item in ipairs(database.scripts) do
        if item.enabled == true then
            for _, id in ipairs(item.placeIds or {}) do
                if tonumber(id) == tonumber(placeId) then
                    return item
                end
            end
        end
    end

    return nil
end

-- MAIN
local function Start()
    print("================================")
    print("          NIEL LOADER")
    print("================================")

    local info = DetectGame()

    print("Version  : " .. NIEL.Version)
    print("Game     : " .. info.gameName)
    print("Place ID : " .. info.placeId)

    local database = GetDatabase()

    print("Database : CONNECTED")
    print("DB Name  : " .. tostring(database.name))
    print("DB Ver   : " .. tostring(database.version))

    local match = FindScript(database, info.placeId)

    if match then
        print("Status   : SUPPORTED")
        print("Script   : " .. tostring(match.name))
        print("Version  : " .. tostring(match.version))
    else
        print("Status   : UNSUPPORTED")
        print("No matching script found.")
    end

    print("================================")
end

local success, err = pcall(Start)

if not success then
    warn("[NIEL ERROR] " .. tostring(err))
end
