
--========================================
-- NIEL LOADER CORE
-- Version: 2.0.0
-- Folder Database System
--========================================

local NIEL = {
    Name = "NIEL",
    Version = "2.0.0",
    DatabaseURL = "https://raw.githubusercontent.com/anomaliyyyy/niel-hub/refs/heads/main/scripts.json"
}

local HttpService = game:GetService("HttpService")

-- PRINT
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

    local decoded, database = pcall(function()
        return HttpService:JSONDecode(response)
    end)

    if not decoded or type(database) ~= "table" then
        error("Invalid JSON database")
    end

    return database
end

-- VALIDATE DATABASE
local function ValidateDatabase(database)
    if type(database.categories) ~= "table" then
        error("Missing categories")
    end

    for _, category in ipairs(database.categories) do
        if type(category.name) ~= "string" then
            error("Invalid category name")
        end

        if type(category.scripts) ~= "table" then
            error("Invalid scripts folder: " .. category.name)
        end

        for _, item in ipairs(category.scripts) do
            if type(item.id) ~= "string"
                or type(item.name) ~= "string"
                or type(item.enabled) ~= "boolean" then
                error("Invalid script entry in " .. category.name)
            end
        end
    end

    return true
end

-- PRINT FOLDER DATABASE
local function DisplayDatabase(database)
    print("")
    print("================================")
    print("          NIEL HUB")
    print("================================")

    Log("Version  : " .. NIEL.Version)
    Log("Database : CONNECTED")
    Log("DB Name  : " .. tostring(database.name))
    Log("DB Ver   : " .. tostring(database.version))
    Log("Game     : " .. tostring(game.Name))
    Log("Place ID : " .. tostring(game.PlaceId))

    print("--------------------------------")

    for _, category in ipairs(database.categories) do
        print("")
        print("[FOLDER] " .. category.name)

        if #category.scripts == 0 then
            print("  (Empty folder)")
        else
            for index, item in ipairs(category.scripts) do
                local status = item.enabled and "ON" or "OFF"

                print(
                    "  [" .. index .. "] " ..
                    item.name ..
                    " | " .. status
                )

                print("      ID: " .. item.id)
            end
        end
    end

    print("")
    print("================================")
    Log("Database loaded successfully.")
    Log("Folder browser core ready.")
end

-- MAIN
local function Start()
    Log("Starting NIEL " .. NIEL.Version)

    local database = GetDatabase()

    Log("Checking database...")

    ValidateDatabase(database)

    Log("Database validation passed.")

    DisplayDatabase(database)
end

local success, err = pcall(Start)

if not success then
    warn("[NIEL ERROR] " .. tostring(err))
end
