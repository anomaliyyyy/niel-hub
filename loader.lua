--==================================================
-- NIEL HUB | NORTHWINDUI EDITION (No Catalog)
-- Version 3.2
--==================================================

local HttpService = game:GetService("HttpService")
local REPO = "https://raw.githubusercontent.com/solmar26po/NorthwindUI/main/"
local CONFIG_FOLDER = "NIEL"
local CONFIG_FILE = CONFIG_FOLDER .. "/gui_config.json"
local DEFAULT_SCALE = 0.70

--==================================================
-- CONFIG
--==================================================

local function LoadScale()
    local ok, result = pcall(function()
        if isfile and isfile(CONFIG_FILE) then
            local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
            return math.clamp(tonumber(data.Scale) or DEFAULT_SCALE, 0.55, 1.10)
        end
        return DEFAULT_SCALE
    end)
    return ok and result or DEFAULT_SCALE
end

local function SaveScale(value)
    local ok, err = pcall(function()
        assert(writefile, "writefile tidak tersedia")
        if makefolder and not (isfolder and isfolder(CONFIG_FOLDER)) then
            pcall(makefolder, CONFIG_FOLDER)
        end
        writefile(CONFIG_FILE, HttpService:JSONEncode({Scale = value}))
    end)
    if ok then
        print("[NIEL] Config berhasil disimpan")
    else
        warn("[NIEL] Save Config gagal:", err)
    end
end

--==================================================
-- NORTHWIND UI
--==================================================

local Library = loadstring(game:HttpGet(REPO .. "Library.lua"))()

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
    Motion = {Enabled = true, Speed = 1},
    BrandGradient = {
        Enabled = true, Animated = true,
        Start = Color3.fromRGB(248, 249, 255),
        Finish = Color3.fromRGB(124, 138, 255),
        Speed = 0.45, ApplyToFPS = true
    },
    BackgroundAnimation = {
        Enabled = true, Preset = "Stars", Speed = 0.7,
        Density = 0.5, Color = Color3.fromRGB(154, 165, 255)
    },
    ScreenAnimation = {
        Enabled = true, Preset = "Snow", Speed = 0.85,
        Density = 0.6, Color = Color3.fromRGB(242, 246, 255)
    },
    LogoStyle = "Monogram", LogoText = "N", LogoSize = 38
})

local currentScale = LoadScale()
Window.Scale.Scale = currentScale

--==================================================
-- DASHBOARD
--==================================================

local Dashboard = Window:AddTab({
    Name = "Dashboard",
    Description = "NIEL HUB Overview",
    Icon = "home"
})

local Welcome = Dashboard:AddSection({
    Name = "Welcome",
    Description = "NIEL Northwind Edition",
    Side = "Left"
})

Welcome:AddButton("NIEL HUB", function()
    print("[NIEL] Welcome")
end)

Welcome:AddButton("Version 3.2", function()
    print("[NIEL] No Catalog Edition")
end)

--==================================================
-- EXECUTE SECTION
--==================================================

local ExecTab = Window:AddTab({
    Name = "Execute",
    Description = "Run scripts directly",
    Icon = "play"
})

local ExecSection = ExecTab:AddSection({
    Name = "Script Runner",
    Description = "Eksekusi script via loadstring",
    Side = "Left"
})

local URLBox = ExecSection:AddTextbox("ScriptURL", {
    Text = "Script URL",
    Default = "",
    Placeholder = "https://raw.githubusercontent.com/.../script.lua",
    Callback = function(value)
        _G.NIEL_LAST_URL = value
    end
})

ExecSection:AddButton("Execute from URL", function()
    local url = _G.NIEL_LAST_URL
    if not url or url == "" then
        warn("[NIEL] URL kosong")
        return
    end
    local ok, err = pcall(function()
        local src = game:HttpGet(url)
        local fn = loadstring(src)
        if fn then
            fn()
            print("[NIEL] Executed:", url)
        else
            warn("[NIEL] Failed to compile:", url)
        end
    end)
    if not ok then
        warn("[NIEL] Error:", err)
    end
end)

ExecSection:AddButton("Execute Clipboard", function()
    local getclip = getclipboard or toclipboard
    if type(getclip) ~= "function" then
        warn("[NIEL] Clipboard tidak tersedia")
        return
    end
    local ok, src = pcall(getclip)
    if not ok or type(src) ~= "string" or src == "" then
        warn("[NIEL] Clipboard kosong")
        return
    end
    local fn = loadstring(src)
    if fn then
        fn()
        print("[NIEL] Executed from clipboard")
    else
        warn("[NIEL] Clipboard tidak valid")
    end
end)

--==================================================
-- QUICK BUTTONS (ISI URL SENDIRI)
--==================================================

local Quick = ExecTab:AddSection({
    Name = "Quick Scripts",
    Description = "Script favorit kamu",
    Side = "Right"
})

local quickScripts = {
    {Name = "Script 1", URL = "https://raw.githubusercontent.com/..."},
    {Name = "Script 2", URL = "https://raw.githubusercontent.com/..."},
    {Name = "Script 3", URL = "https://raw.githubusercontent.com/..."},
}

for _, item in ipairs(quickScripts) do
    Quick:AddButton(item.Name, function()
        local ok, err = pcall(function()
            local src = game:HttpGet(item.URL)
            local fn = loadstring(src)
            if fn then
                fn()
                print("[NIEL] Executed:", item.Name)
            end
        end)
        if not ok then
            warn("[NIEL] Error:", err)
        end
    end)
end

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
    Min = 0.55, Max = 1.10,
    Default = currentScale,
    Suffix = "x",
    Callback = function(value)
        currentScale = value
        Window.Scale.Scale = value
    end
})

ScaleSection:AddButton("Save Config", function()
    SaveScale(currentScale)
end)

ScaleSection:AddButton("Reset Scale", function()
    currentScale = DEFAULT_SCALE
    Window.Scale.Scale = DEFAULT_SCALE
end)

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
-- FINISH
--==================================================

print("================================")
print(" NIEL HUB NORTHWINDUI - NO CATALOG")
print("================================")
print("Toggle: RightShift")
print("Tab Execute: loadstring dari URL / clipboard")
print("================================")
