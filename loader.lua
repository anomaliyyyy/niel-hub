
--========================================
-- NIEL LOADER CORE
-- Version: 1.1.0
--========================================

local NIEL = {
    Name = "NIEL",
    Version = "1.1.0"
}

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

-- DATABASE GAME
-- Masukkan PlaceId game milik sendiri
-- atau game yang kamu punya izin untuk kelola.

local Database = {
    {
        name = "My First Game",
        placeIds = {},
        available = true,
        version = "1.0.0"
    }
}

-- DETEKSI GAME
local function DetectGame()
    return {
        placeId = game.PlaceId,
        universeId = game.GameId,
        gameName = game.Name
    }
end

-- CARI GAME DI DATABASE
local function FindGame(info)
    for _, item in ipairs(Database) do
        if item.available then
            for _, id in ipairs(item.placeIds) do
                if tonumber(id) == info.placeId then
                    return item
                end
            end
        end
    end

    return nil
end

-- JALANKAN LOADER
local function Start()
    local info = DetectGame()
    local match = FindGame(info)

    print("================================")
    print("          NIEL LOADER")
    print("================================")
    print("Version    : " .. NIEL.Version)
    print("Game       : " .. info.gameName)
    print("Place ID   : " .. info.placeId)
    print("Universe ID: " .. info.universeId)

    if match then
        print("Status     : SUPPORTED")
        print("Script     : " .. match.name)
        print("Script Ver : " .. match.version)
    else
        print("Status     : UNSUPPORTED")
        print("No matching game in database.")
    end

    print("================================")
end

local success, err = pcall(Start)

if not success then
    warn("[NIEL ERROR] " .. tostring(err))
end
