
--========================================
-- NIEL LOADER CORE
-- Version: 3.1.0
-- Dynamic Folder Reader
--========================================

local NIEL = {
    Name = "NIEL",
    Version = "3.1.0",
    DatabaseURL = "https://raw.githubusercontent.com/anomaliyyyy/niel-hub/refs/heads/main/scripts.json"
}

local HttpService = game:GetService("HttpService")

-- LOG
local function Log(message)
    print("[NIEL] " .. tostring(message))
end

-- DOWNLOAD DATABASE
local function GetDatabase()
    local success, response = pcall(function()
        return game:HttpGet(NIEL.DatabaseURL)
    end)

    if not success then
        error("Database connection failed: " .. tostring(response))
    end

    if type(response) ~= "string" or response == "" then
        error("Empty database response")
    end

    local successDecode, database = pcall(function()
        return HttpService:JSONDecode(response)
    end)

    if not successDecode or type(database) ~= "table" then
        error("Invalid JSON database")
    end

    return database
end

-- VALIDATE DATABASE
local function ValidateDatabase(database)
    assert(type(database.name) == "string", "Missing database name")
    assert(type(database.categories) == "table", "Missing categories")

    for _, category in ipairs(database.categories) do
        assert(type(category.id) == "string", "Invalid category ID")
        assert(type(category.name) == "string", "Invalid category name")
        assert(type(category.scripts) == "table", "Invalid script list")

        for _, item in ipairs(category.scripts) do
            assert(type(item.id) == "string", "Invalid script ID")
            assert(type(item.name) == "string", "Invalid script name")
            assert(type(item.enabled) == "boolean", "Invalid enabled status")
            assert(type(item.placeIds) == "table", "Invalid PlaceId list")
        end
    end

    return true
end

-- GET ENABLED SCRIPTS
local function GetEnabledScripts(category)
    local results = {}

    for _, item in ipairs(category.scripts) do
        if item.enabled == true then
            table.insert(results, item)
        end
    end

    return results
end

-- FIND PLACEID MATCHES
local function FindMatchingScripts(database, placeId)
    local matches = {}

    for _, category in ipairs(database.categories) do
        for _, item in ipairs(category.scripts) do
            if item.enabled == true then
                for _, id in ipairs(item.placeIds) do
                    if tonumber(id) == tonumber(placeId) then
                        table.insert(matches, {
                            category = category.name,
                            script = item
                        })
                        break
                    end
                end
            end
        end
    end

    return matches
end

-- DISPLAY DATABASE
local function DisplayDatabase(database)
    print("")
    print("================================")
    print("          NIEL HUB")
    print("================================")

    Log("Version   : " .. NIEL.Version)
    Log("Database  : CONNECTED")
    Log("DB Name   : " .. database.name)
    Log("DB Version: " .. tostring(database.version))
    Log("Game      : " .. game.Name)
    Log("Place ID  : " .. game.PlaceId)

    local total = 0

    for _, category in ipairs(database.categories) do
        local scripts = GetEnabledScripts(category)

        print("")
        print("📁 " .. category.name)

        if #scripts == 0 then
            print("   No active scripts")
        else
            for index, item in ipairs(scripts) do
                total = total + 1

                print("   [" .. index .. "] " .. item.name)
                print("       ID: " .. item.id)
                print("       Version: " .. tostring(item.version))
            end
        end
    end

    print("")
    Log("Active scripts: " .. total)

    local matches = FindMatchingScripts(database, game.PlaceId)

    print("")
    print("========== GAME MATCH ==========")

    if #matches > 0 then
        for _, result in ipairs(matches) do
            Log("MATCH: " .. result.category .. " / " .. result.script.name)
        end
    else
        Log("No matching script for this PlaceId.")
    end

    print("================================")
end

-- MAIN
local success, err = pcall(function()
    Log("Starting NIEL " .. NIEL.Version)

    local database = GetDatabase()

    ValidateDatabase(database)

    Log("Database validation passed.")

    DisplayDatabase(database)
end)

if not success then
    warn("[NIEL ERROR] " .. tostring(err))
end
