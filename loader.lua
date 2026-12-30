
--[[
    NIEL LOADER
    Version: 1.0.0
    Developer: NIEL
]]

local NIEL = {
    Name = "NIEL",
    Version = "1.0.0",
    Description = "Roblox Game Script Manager"
}

local function Start()
    print("================================")
    print("       NIEL LOADER STARTED")
    print("================================")
    print("Version: " .. NIEL.Version)
    print("Game: " .. game.Name)
    print("Place ID: " .. tostring(game.PlaceId))
    print("NIEL is ready!")
end

Start()
