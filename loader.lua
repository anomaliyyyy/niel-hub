--==================================================
-- NIEL HUB | NORTHWINDUI EDITION
-- Version 3.6 (Dashboard Player + Game Info)
--==================================================

local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local REPO = "https://raw.githubusercontent.com/solmar26po/NorthwindUI/main/"
local DATABASE_URL = "https://raw.githubusercontent.com/anomaliyyyy/niel-hub/main/scripts.json"

local CONFIG_FOLDER = "NIEL"
local CONFIG_FILE = CONFIG_FOLDER .. "/gui_config.json"
local DEFAULT_SCALE = 0.70

--==================================================
-- CONFIG STATE
--==================================================

local autoDestroyEnabled = false

--==================================================
-- CONFIG IO
--==================================================

local function LoadConfig()
    local ok, result = pcall(function()
        if isfile and isfile(CONFIG_FILE) then
            local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
            return {
                Scale = math.clamp(tonumber(data.Scale) or DEFAULT_SCALE, 0.55, 1.10),
                AutoDestroy = data.AutoDestroy == true
            }
        end
        return {
            Scale = DEFAULT_SCALE,
            AutoDestroy = false
        }
    end)

    if ok and type(result) == "table" then
        return result
    end
    return {
        Scale = DEFAULT_SCALE,
        AutoDestroy = false
    }
end

local function SaveConfig(scale, autoDestroy)
    local ok, err = pcall(function()
        assert(writefile, "writefile tidak tersedia")

        if makefolder then
            pcall(makefolder, CONFIG_FOLDER)
        end

        writefile(CONFIG_FILE, HttpService:JSONEncode({
            Scale = scale,
            AutoDestroy = autoDestroy == true
        }))
    end)

    if ok then
        print("[NIEL] Config berhasil disimpan")
    else
        warn("[NIEL] Save Config gagal:", err)
    end
end

--==================================================
-- DATABASE
--==================================================

local function LoadDatabase()
    local ok, result = pcall(function()
        local response = game:HttpGet(DATABASE_URL)
        return HttpService:JSONDecode(response)
    end)

    if not ok then
        warn("[NIEL] Database gagal dimuat:", result)
        return nil
    end

    if type(result) ~= "table"
        or type(result.categories) ~= "table" then
        warn("[NIEL] Format database tidak valid")
        return nil
    end

    return result
end

--==================================================
-- LOADING UI
--==================================================

local currentLoadingUI = nil

local function CleanupLoadingUI()
    if currentLoadingUI then
        pcall(function()
            currentLoadingUI:Destroy()
        end)
        currentLoadingUI = nil
    end
end

local function CreateLoadingUI(titleText)
    CleanupLoadingUI()

    local old = CoreGui:FindFirstChild("NIEL_LoadingUI")
    if old then
        pcall(function() old:Destroy() end)
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "NIEL_LoadingUI"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 2147483647
    gui.Parent = CoreGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(300, 104)
    frame.Position = UDim2.new(0.5, -150, 0.5, -52)
    frame.BackgroundColor3 = Color3.fromRGB(15, 18, 24)
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(124, 138, 255)
    stroke.Thickness = 1.5
    stroke.Transparency = 1
    stroke.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 24)
    title.Position = UDim2.new(0, 10, 0, 12)
    title.BackgroundTransparency = 1
    title.Text = titleText or "NIEL EXECUTING..."
    title.TextColor3 = Color3.fromRGB(248, 249, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.Parent = frame

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -20, 0, 18)
    status.Position = UDim2.new(0, 10, 0, 38)
    status.BackgroundTransparency = 1
    status.Text = "Menyiapkan..."
    status.TextColor3 = Color3.fromRGB(160, 174, 192)
    status.Font = Enum.Font.Gotham
    status.TextSize = 11
    status.Parent = frame

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -20, 0, 6)
    barBg.Position = UDim2.new(0, 10, 1, -14)
    barBg.BackgroundColor3 = Color3.fromRGB(30, 35, 45)
    barBg.BorderSizePixel = 0
    barBg.Parent = frame

    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(1, 0)
    barCorner.Parent = barBg

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = Color3.fromRGB(124, 138, 255)
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = barFill

    currentLoadingUI = gui

    TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0
    }):Play()
    TweenService:Create(stroke, TweenInfo.new(0.25), {
        Transparency = 0
    }):Play()

    local function setProgress(pct, text)
        if text then status.Text = text end
        pct = math.clamp(pct, 0, 1)
        TweenService:Create(barFill, TweenInfo.new(0.2), {
            Size = UDim2.new(pct, 0, 1, 0)
        }):Play()
    end

    local function setTitle(text)
        title.Text = text
    end

    local function setColor(color)
        stroke.Color = color
        barFill.BackgroundColor3 = color
    end

    local function destroy()
        if not currentLoadingUI then return end
        currentLoadingUI = nil
        TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            BackgroundTransparency = 1
        }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.25), {
            Transparency = 1
        }):Play()
        task.delay(0.3, function()
            pcall(function() gui:Destroy() end)
        end)
    end

    return {
        setProgress = setProgress,
        setTitle = setTitle,
        setColor = setColor,
        destroy = destroy
    }
end

--==================================================
-- NORTHWIND UI
--==================================================

local Library = loadstring(
    game:HttpGet(REPO .. "Library.lua")
)()

local Window = Library:CreateWindow({
    Title = "NIEL HUB",
    Subtitle = "Northwind Edition",

    ToggleKey = Enum.KeyCode.RightShift,
    Settings = true,

    Transparency = 0.06,
    CornerRadius = 18,
    PanelsFollowMenuVisibility = false,

    Size = UDim2.fromOffset(700, 480),
    FontPreset = "Gotham",

    Motion = {
        Enabled = true,
        Speed = 1
    },

    BrandGradient = {
        Enabled = true,
        Animated = true,
        Start = Color3.fromRGB(248, 249, 255),
        Finish = Color3.fromRGB(124, 138, 255),
        Speed = 0.45,
        ApplyToFPS = true
    },

    BackgroundAnimation = {
        Enabled = true,
        Preset = "Stars",
        Speed = 0.7,
        Density = 0.5,
        Color = Color3.fromRGB(154, 165, 255)
    },

    ScreenAnimation = {
        Enabled = true,
        Preset = "Snow",
        Speed = 0.85,
        Density = 0.6,
        Color = Color3.fromRGB(242, 246, 255)
    },

    LogoStyle = "Monogram",
    LogoText = "N",
    LogoSize = 38
})

--==================================================
-- APPLY CONFIG
--==================================================

local loadedConfig = LoadConfig()
local currentScale = loadedConfig.Scale
autoDestroyEnabled = loadedConfig.AutoDestroy

Window.Scale.Scale = currentScale

--==================================================
-- DASHBOARD
--==================================================

local Dashboard = Window:AddTab({
    Name = "Dashboard",
    Description = "NIEL HUB Overview",
    Icon = "home"
})

--==================================================
-- PLAYER & GAME INFO PANEL (Northwind style)
--==================================================

local infoPanel = Instance.new("Frame")
infoPanel.Name = "NIEL_PlayerGameInfo"
infoPanel.Size = UDim2.fromOffset(650, 150)
infoPanel.Position = UDim2.new(0.5, -325, 0, 48)
infoPanel.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
infoPanel.BackgroundTransparency = 0.08
infoPanel.BorderSizePixel = 0
infoPanel.ZIndex = 5
infoPanel.Parent = Window.Gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 14)
panelCorner.Parent = infoPanel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(124, 138, 255)
panelStroke.Thickness = 1
panelStroke.Transparency = 0.4
panelStroke.Parent = infoPanel

-- Player card
local playerCard = Instance.new("Frame")
playerCard.Size = UDim2.new(0.48, 0, 1, 0)
playerCard.Position = UDim2.new(0, 0, 0, 0)
playerCard.BackgroundTransparency = 1
playerCard.Parent = infoPanel

local avatarImage = Instance.new("ImageLabel")
avatarImage.Name = "Avatar"
avatarImage.Size = UDim2.fromOffset(100, 100)
avatarImage.Position = UDim2.fromOffset(16, 25)
avatarImage.BackgroundColor3 = Color3.fromRGB(30, 35, 45)
avatarImage.BorderSizePixel = 0
avatarImage.Image = ""
avatarImage.Parent = playerCard

local avatarCorner = Instance.new("UICorner")
avatarCorner.CornerRadius = UDim.new(0, 12)
avatarCorner.Parent = avatarImage

local avatarStroke = Instance.new("UIStroke")
avatarStroke.Color = Color3.fromRGB(124, 138, 255)
avatarStroke.Thickness = 1
avatarStroke.Transparency = 0.5
avatarStroke.Parent = avatarImage

local usernameLabel = Instance.new("TextLabel")
usernameLabel.Size = UDim2.new(1, -140, 0, 22)
usernameLabel.Position = UDim2.fromOffset(130, 22)
usernameLabel.BackgroundTransparency = 1
usernameLabel.Text = "@" .. tostring(player.Name)
usernameLabel.TextColor3 = Color3.fromRGB(248, 249, 255)
usernameLabel.Font = Enum.Font.GothamBold
usernameLabel.TextSize = 15
usernameLabel.TextXAlignment = Enum.TextXAlignment.Left
usernameLabel.Parent = playerCard

local displayLabel = Instance.new("TextLabel")
displayLabel.Size = UDim2.new(1, -140, 0, 18)
displayLabel.Position = UDim2.fromOffset(130, 46)
displayLabel.BackgroundTransparency = 1
displayLabel.Text = tostring(player.DisplayName)
displayLabel.TextColor3 = Color3.fromRGB(180, 190, 210)
displayLabel.Font = Enum.Font.Gotham
displayLabel.TextSize = 12
displayLabel.TextXAlignment = Enum.TextXAlignment.Left
displayLabel.Parent = playerCard

local userIdLabel = Instance.new("TextLabel")
userIdLabel.Size = UDim2.new(1, -140, 0, 18)
userIdLabel.Position = UDim2.fromOffset(130, 66)
userIdLabel.BackgroundTransparency = 1
userIdLabel.Text = "User ID: " .. tostring(player.UserId)
userIdLabel.TextColor3 = Color3.fromRGB(160, 174, 192)
userIdLabel.Font = Enum.Font.Gotham
userIdLabel.TextSize = 11
userIdLabel.TextXAlignment = Enum.TextXAlignment.Left
userIdLabel.Parent = playerCard

-- Game card
local gameCard = Instance.new("Frame")
gameCard.Size = UDim2.new(0.52, -10, 1, 0)
gameCard.Position = UDim2.new(0.48, 10, 0, 0)
gameCard.BackgroundTransparency = 1
gameCard.Parent = infoPanel

local gameNameLabel = Instance.new("TextLabel")
gameNameLabel.Size = UDim2.new(1, -20, 0, 20)
gameNameLabel.Position = UDim2.fromOffset(10, 18)
gameNameLabel.BackgroundTransparency = 1
gameNameLabel.Text = "Game: " .. tostring(game.Name)
gameNameLabel.TextColor3 = Color3.fromRGB(248, 249, 255)
gameNameLabel.Font = Enum.Font.GothamBold
gameNameLabel.TextSize = 12
gameNameLabel.TextXAlignment = Enum.TextXAlignment.Left
gameNameLabel.Parent = gameCard

local placeIdLabel = Instance.new("TextLabel")
placeIdLabel.Size = UDim2.new(1, -20, 0, 18)
placeIdLabel.Position = UDim2.fromOffset(10, 40)
placeIdLabel.BackgroundTransparency = 1
placeIdLabel.Text = "Place ID: " .. tostring(game.PlaceId)
placeIdLabel.TextColor3 = Color3.fromRGB(180, 190, 210)
placeIdLabel.Font = Enum.Font.Gotham
placeIdLabel.TextSize = 11
placeIdLabel.TextXAlignment = Enum.TextXAlignment.Left
placeIdLabel.Parent = gameCard

local jobIdLabel = Instance.new("TextLabel")
jobIdLabel.Size = UDim2.new(1, -20, 0, 18)
jobIdLabel.Position = UDim2.fromOffset(10, 60)
jobIdLabel.BackgroundTransparency = 1
jobIdLabel.Text = "Job ID: " .. (game.JobId ~= "" and game.JobId or "N/A")
jobIdLabel.TextColor3 = Color3.fromRGB(160, 174, 192)
jobIdLabel.Font = Enum.Font.Gotham
jobIdLabel.TextSize = 11
jobIdLabel.TextXAlignment = Enum.TextXAlignment.Left
jobIdLabel.Parent = gameCard

local playersCountLabel = Instance.new("TextLabel")
playersCountLabel.Size = UDim2.new(1, -20, 0, 18)
playersCountLabel.Position = UDim2.fromOffset(10, 82)
playersCountLabel.BackgroundTransparency = 1
playersCountLabel.Text = "Players: " .. tostring(#Players:GetPlayers())
playersCountLabel.TextColor3 = Color3.fromRGB(160, 174, 192)
playersCountLabel.Font = Enum.Font.Gotham
playersCountLabel.TextSize = 11
playersCountLabel.TextXAlignment = Enum.TextXAlignment.Left
playersCountLabel.Parent = gameCard

-- Ambil avatar hanya sekali
task.spawn(function()
    local ok, thumbnail = pcall(function()
        local thumb, isReady = Players:GetUserThumbnailAsync(
            player.UserId,
            Enum.ThumbnailType.HeadShot,
            Enum.ThumbnailSize.Size150x150
        )
        return thumb
    end)
    if ok and type(thumbnail) == "string" and thumbnail ~= "" then
        avatarImage.Image = thumbnail
    else
        avatarImage.Image = "rbxassetid://0"
    end
end)

-- Live update jumlah pemain
local function refreshPlayersCount()
    playersCountLabel.Text = "Players: " .. tostring(#Players:GetPlayers())
end

Players.PlayerAdded:Connect(refreshPlayersCount)
Players.PlayerRemoving:Connect(refreshPlayersCount)

--==================================================
-- DASHBOARD WELCOME + OVERVIEW
--==================================================

local Welcome = Dashboard:AddSection({
    Name = "Welcome",
    Description = "NIEL Northwind Edition",
    Side = "Left"
})

Welcome:AddButton("NIEL HUB", function()
    print("[NIEL] Welcome")
end)

Welcome:AddButton("Version 3.6", function()
    print("[NIEL] Dashboard Player + Game Info")
end)

local Overview = Dashboard:AddSection({
    Name = "Database",
    Description = "Live catalog information",
    Side = "Right"
})

--==================================================
-- NIEL SETTINGS
--==================================================

local SettingsTab = Window:AddTab({
    Name = "NIEL Settings",
    Description = "Interface preferences",
    Icon = "settings"
})

local ScaleSection = SettingsTab:AddSection({
    Name = "GUI Scale",
    Description = "Adjust entire interface",
    Side = "Left"
})

ScaleSection:AddSlider("NIELScale", {
    Text = "GUI Scale",
    Min = 0.55,
    Max = 1.10,
    Default = currentScale,
    Suffix = "x",

    Callback = function(value)
        currentScale = value
        Window.Scale.Scale = value
    end
})

ScaleSection:AddButton("Save Config", function()
    SaveConfig(currentScale, autoDestroyEnabled)
end)

ScaleSection:AddButton("Reset Scale", function()
    currentScale = DEFAULT_SCALE
    Window.Scale.Scale = DEFAULT_SCALE
end)

local LifecycleSection = SettingsTab:AddSection({
    Name = "Lifecycle",
    Description = "GUI lifecycle behavior",
    Side = "Right"
})

LifecycleSection:AddToggle("AutoDestroyToggle", {
    Text = "Auto Destroy GUI",
    Default = autoDestroyEnabled,

    Callback = function(value)
        autoDestroyEnabled = value == true
        SaveConfig(currentScale, autoDestroyEnabled)
    end
})

--==================================================
-- EFFECTS
--==================================================

local Effects = Window:AddTab({
    Name = "Effects",
    Description = "Northwind visual effects",
    Icon = "sparkles"
})

local Background = Effects:AddSection({
    Name = "Background",
    Description = "Background animation",
    Side = "Left"
})

Background:AddDropdown("BackgroundPreset", {
    Text = "Background Preset",
    Values = {
        "Off", "Stars", "Snow", "Rain",
        "Comets", "Fireflies", "Bubbles",
        "Petals", "Embers"
    },
    Default = "Stars",
    Callback = function(value)
        Window:SetBackgroundAnimation({
            Preset = value,
            Enabled = value ~= "Off"
        })
    end
})

local Screen = Effects:AddSection({
    Name = "Screen",
    Description = "Screen animation",
    Side = "Right"
})

Screen:AddDropdown("ScreenPreset", {
    Text = "Screen Preset",
    Values = {
        "Off", "Stars", "Snow", "Rain",
        "Comets", "Fireflies", "Bubbles",
        "Petals", "Embers"
    },
    Default = "Snow",
    Callback = function(value)
        Window:SetScreenAnimation({
            Preset = value,
            Enabled = value ~= "Off"
        })
    end
})

--==================================================
-- DATABASE CATEGORIES
--==================================================

local database = LoadDatabase()

local totalSlots = 0
local enabledSlots = 0

if database then

    for _, category in ipairs(database.categories) do

        local tab = Window:AddTab({
            Name = category.name,
            Description = "NIEL Script Catalog",
            Icon = "folder"
        })

        local section = tab:AddSection({
            Name = category.name .. " Catalog",
            Description = "NIEL Database",
            Side = "Left"
        })

        local scripts = category.scripts or {}

        for _, scriptInfo in ipairs(scripts) do

            totalSlots = totalSlots + 1

            local enabled = scriptInfo.enabled == true
            if enabled then
                enabledSlots = enabledSlots + 1
            end

            local slotName = tostring(
                scriptInfo.name or scriptInfo.id or "Unnamed Slot"
            )

            -- Nama tombol tanpa suffix status
            section:AddButton(
                slotName,
                function()

                    print("========== NIEL ==========")
                    print("Category:", category.name)
                    print("ID:", scriptInfo.id)
                    print("Name:", slotName)
                    print("Enabled:", enabled)
                    print("Place IDs:", #(scriptInfo.placeIds or {}))
                    print("==========================")

                    if not enabled then
                        warn("[NIEL] Slot belum diaktifkan")
                        return
                    end

                    if type(scriptInfo.source) ~= "string"
                        or scriptInfo.source == "" then
                        warn("[NIEL] Source masih kosong")
                        return
                    end

                    if type(scriptInfo.placeIds) == "table"
                        and #scriptInfo.placeIds > 0 then
                        local allowed = false
                        for _, pid in ipairs(scriptInfo.placeIds) do
                            if game.PlaceId == pid then
                                allowed = true
                                break
                            end
                        end
                        if not allowed then
                            warn("[NIEL] Script tidak untuk game ini")
                            return
                        end
                    end

                    local loading = CreateLoadingUI("NIEL EXECUTING...")
                    loading.setProgress(0.15, "Mengambil source...")

                    task.spawn(function()
                        local ok, err = pcall(function()
                            local src = game:HttpGet(scriptInfo.source)
                            if type(src) ~= "string" or #src < 10 then
                                error("source kosong")
                            end

                            loading.setProgress(0.45, "Mengompilasi...")

                            local fn = loadstring(src)
                            if not fn then
                                error("compile gagal")
                            end

                            loading.setProgress(0.70, "Menjalankan...")

                            fn()

                            loading.setProgress(1, "Selesai")
                        end)

                        if ok then
                            loading.setColor(Color3.fromRGB(98, 178, 118))
                            loading.setTitle("NIEL EXECUTED")
                            print("[NIEL] Executed:", slotName)

                            task.wait(1.5)
                            loading.destroy()

                            if autoDestroyEnabled then
                                pcall(function()
                                    Window:Destroy()
                                end)
                            end
                        else
                            loading.setColor(Color3.fromRGB(230, 57, 70))
                            loading.setTitle("NIEL ERROR")
                            loading.setProgress(1, "Gagal: " .. tostring(err))
                            warn("[NIEL] Error:", tostring(err))

                            task.wait(2.5)
                            loading.destroy()
                        end
                    end)
                end
            )
        end
    end

    Overview:AddButton("Total Slots: " .. totalSlots, function()
        print("[NIEL] Total slots:", totalSlots)
    end)

    Overview:AddButton("Enabled: " .. enabledSlots, function()
        print("[NIEL] Enabled:", enabledSlots)
    end)

    Overview:AddButton("Database Version: " .. tostring(database.version), function()
        print("[NIEL] Database:", database.version)
    end)

else

    Overview:AddButton("Database Offline", function()
        warn("[NIEL] Check database URL or connection")
    end)

end

--==================================================
-- FINISH
--==================================================

print("================================")
print(" NIEL HUB NORTHWINDUI")
print("================================")
print("Database:", database and "Connected" or "Offline")
print("Categories:", database and #database.categories or 0)
print("Total Slots:", totalSlots)
print("Enabled Slots:", enabledSlots)
print("GUI Scale:", currentScale)
print("Auto Destroy:", autoDestroyEnabled and "ON" or "OFF")
print("Toggle: RightShift")
print("================================")
