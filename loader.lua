
--==================================================
-- NIEL HUB V1.0
-- NORTHWIND EDITION
-- Catalog GUI / Mobile Friendly
--==================================================

local NIEL = {
    Name = "NIEL HUB",
    Version = "1.0.0",
    DatabaseURL = "https://raw.githubusercontent.com/anomaliyyyy/niel-hub/refs/heads/main/scripts.json"
}

local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local COLORS = {
    Background = Color3.fromRGB(17, 14, 27),
    Panel = Color3.fromRGB(27, 22, 42),
    Card = Color3.fromRGB(38, 30, 57),
    CardHover = Color3.fromRGB(51, 39, 75),
    Purple = Color3.fromRGB(157, 112, 230),
    PurpleDark = Color3.fromRGB(105, 73, 160),
    Text = Color3.fromRGB(242, 235, 255),
    Muted = Color3.fromRGB(166, 153, 187),
    Green = Color3.fromRGB(115, 220, 160),
    Red = Color3.fromRGB(235, 115, 130)
}

-- CLEAN OLD GUI
pcall(function()
    local old = (gethui and gethui() or game:GetService("CoreGui")):FindFirstChild("NIEL_HUB_GUI")
    if old then old:Destroy() end
end)

-- GUI PARENT
local parent
pcall(function()
    if gethui then
        parent = gethui()
    else
        parent = game:GetService("CoreGui")
    end
end)

if not parent then
    parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end

-- DATABASE
local Database
local Catalog = {}
local SelectedCategory = "all"
local SearchText = ""

local function FetchDatabase()
    local success, result = pcall(function()
        local response = game:HttpGet(NIEL.DatabaseURL)
        local data = HttpService:JSONDecode(response)

        assert(type(data) == "table", "Database invalid")
        assert(type(data.categories) == "table", "Categories missing")

        return data
    end)

    if not success then
        return false, tostring(result)
    end

    Database = result
    Catalog = {}

    for _, category in ipairs(Database.categories) do
        for _, item in ipairs(category.scripts or {}) do
            if item.enabled == true then
                table.insert(Catalog, {
                    id = item.id or "unknown",
                    name = item.name or "Unnamed",
                    category = category.name or "Unknown",
                    categoryId = category.id or "",
                    version = item.version or "1.0",
                    placeIds = item.placeIds or {},
                    source = item.source or ""
                })
            end
        end
    end

    return true
end

-- HELPERS
local function Create(class, props, parentObject)
    local obj = Instance.new(class)

    for key, value in pairs(props or {}) do
        obj[key] = value
    end

    obj.Parent = parentObject
    return obj
end

local function Corner(object, radius)
    Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, object)
end

local function Stroke(object, color, transparency)
    Create("UIStroke", {
        Color = color or COLORS.Purple,
        Transparency = transparency or 0.65,
        Thickness = 1
    }, object)
end

local function Tween(object, properties, duration)
    TweenService:Create(
        object,
        TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    ):Play()
end

-- ROOT
local Screen = Create("ScreenGui", {
    Name = "NIEL_HUB_GUI",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, parent)

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 540, 0, 390),
    Position = UDim2.new(0.5, -270, 0.5, -195),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, Screen)

Corner(Main, 15)
Stroke(Main, COLORS.Purple, 0.35)

local SizeConstraint = Create("UISizeConstraint", {
    MinSize = Vector2.new(300, 300),
    MaxSize = Vector2.new(650, 600)
}, Main)

local Scale = Create("UIScale", {
    Scale = 1
}, Main)

local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize
    local ratio = math.min(viewport.X / 570, viewport.Y / 420, 1)

    Scale.Scale = math.max(0.65, ratio)
end

UpdateScale()

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(UpdateScale)

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
end

-- TOP BAR
local Top = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 53),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0
}, Main)

local Logo = Create("TextLabel", {
    Position = UDim2.new(0, 17, 0, 7),
    Size = UDim2.new(0, 150, 0, 24),
    BackgroundTransparency = 1,
    Text = "NIEL HUB",
    TextColor3 = COLORS.Text,
    TextSize = 19,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Top)

local Version = Create("TextLabel", {
    Position = UDim2.new(0, 18, 0, 30),
    Size = UDim2.new(0, 150, 0, 15),
    BackgroundTransparency = 1,
    Text = "NORTHWIND  •  V1.0",
    TextColor3 = COLORS.Muted,
    TextSize = 9,
    Font = Enum.Font.Gotham
}, Top)

local Minimize = Create("TextButton", {
    Position = UDim2.new(1, -77, 0, 10),
    Size = UDim2.new(0, 28, 0, 28),
    BackgroundColor3 = COLORS.Card,
    Text = "—",
    TextColor3 = COLORS.Text,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Top)
Corner(Minimize, 8)

local Close = Create("TextButton", {
    Position = UDim2.new(1, -40, 0, 10),
    Size = UDim2.new(0, 28, 0, 28),
    BackgroundColor3 = COLORS.Card,
    Text = "×",
    TextColor3 = COLORS.Red,
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Top)
Corner(Close, 8)

-- STATUS
local Status = Create("TextLabel", {
    Position = UDim2.new(0, 16, 0, 61),
    Size = UDim2.new(1, -32, 0, 22),
    BackgroundTransparency = 1,
    Text = "● CONNECTING DATABASE...",
    TextColor3 = COLORS.Muted,
    TextSize = 11,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, Main)

-- SEARCH
local SearchBox = Create("TextBox", {
    Position = UDim2.new(0, 15, 0, 91),
    Size = UDim2.new(1, -30, 0, 35),
    BackgroundColor3 = COLORS.Panel,
    PlaceholderText = "Search scripts...",
    PlaceholderColor3 = COLORS.Muted,
    Text = "",
    TextColor3 = COLORS.Text,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, Main)
Corner(SearchBox, 9)
Stroke(SearchBox, COLORS.Purple, 0.8)

-- CATEGORY SIDEBAR
local Sidebar = Create("ScrollingFrame", {
    Position = UDim2.new(0, 15, 0, 138),
    Size = UDim2.new(0, 135, 1, -153),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.Purple,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Main)
Corner(Sidebar, 10)

local SideLayout = Create("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 9),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 8)
}, Sidebar)

-- SCRIPT LIST
local List = Create("ScrollingFrame", {
    Position = UDim2.new(0, 160, 0, 138),
    Size = UDim2.new(1, -175, 1, -153),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.Purple,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Main)
Corner(List, 10)

local ListLayout = Create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, List)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 9),
    PaddingLeft = UDim.new(0, 9),
    PaddingRight = UDim.new(0, 9),
    PaddingBottom = UDim.new(0, 9)
}, List)

local function ClearContainer(container)
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("GuiObject") and child ~= SideLayout and child ~= ListLayout then
            child:Destroy()
        end
    end
end

local function ShowDetail(item)
    local detail = Instance.new("Frame")
    detail.Name = "Detail"
    detail.Size = UDim2.new(1, -12, 0, 125)
    detail.BackgroundColor3 = COLORS.Card
    detail.BorderSizePixel = 0
    detail.Parent = List
    Corner(detail, 9)

    Create("TextLabel", {
        Position = UDim2.new(0, 12, 0, 9),
        Size = UDim2.new(1, -24, 0, 22),
        BackgroundTransparency = 1,
        Text = item.name,
        TextColor3 = COLORS.Text,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, detail)

    local places = #item.placeIds

    Create("TextLabel", {
        Position = UDim2.new(0, 12, 0, 36),
        Size = UDim2.new(1, -24, 0, 48),
        BackgroundTransparency = 1,
        Text = "ID: " .. item.id ..
            "\nCategory: " .. item.category ..
            "\nVersion: " .. item.version ..
            "\nPlace IDs: " .. tostring(places) ..
            "\nSource: " .. (item.source ~= "" and "Configured" or "Empty"),
        TextColor3 = COLORS.Muted,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    }, detail)

    local back = Create("TextButton", {
        Position = UDim2.new(1, -88, 1, -29),
        Size = UDim2.new(0, 76, 0, 22),
        BackgroundColor3 = COLORS.PurpleDark,
        Text = "BACK",
        TextColor3 = COLORS.Text,
        TextSize = 10,
        Font = Enum.Font.GothamBold
    }, detail)
    Corner(back, 6)

    back.MouseButton1Click:Connect(function()
        detail:Destroy()
    end)
end

local function RenderScripts()
    ClearContainer(List)

    local shown = 0

    for _, item in ipairs(Catalog) do
        local matchesCategory =
            SelectedCategory == "all" or item.categoryId == SelectedCategory

        local keyword = string.lower(SearchText)
        local matchesSearch =
            keyword == "" or
            string.find(string.lower(item.name), keyword, 1, true) or
            string.find(string.lower(item.id), keyword, 1, true)

        if matchesCategory and matchesSearch then
            shown += 1

            local Card = Create("TextButton", {
                Size = UDim2.new(1, -4, 0, 59),
                BackgroundColor3 = COLORS.Card,
                Text = "",
                AutoButtonColor = false
            }, List)
            Corner(Card, 9)

            Create("TextLabel", {
                Position = UDim2.new(0, 12, 0, 9),
                Size = UDim2.new(1, -40, 0, 20),
                BackgroundTransparency = 1,
                Text = item.name,
                TextColor3 = COLORS.Text,
                TextSize = 12,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left
            }, Card)

            Create("TextLabel", {
                Position = UDim2.new(0, 12, 0, 31),
                Size = UDim2.new(1, -40, 0, 16),
                BackgroundTransparency = 1,
                Text = item.category .. "  •  " .. item.id,
                TextColor3 = COLORS.Muted,
                TextSize = 9,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left
            }, Card)

            Create("TextLabel", {
                Position = UDim2.new(1, -28, 0, 17),
                Size = UDim2.new(0, 18, 0, 22),
                BackgroundTransparency = 1,
                Text = "›",
                TextColor3 = COLORS.Purple,
                TextSize = 23,
                Font = Enum.Font.GothamBold
            }, Card)

            Card.MouseEnter:Connect(function()
                Tween(Card, {BackgroundColor3 = COLORS.CardHover})
            end)

            Card.MouseLeave:Connect(function()
                Tween(Card, {BackgroundColor3 = COLORS.Card})
            end)

            Card.MouseButton1Click:Connect(function()
                ShowDetail(item)
                List.CanvasPosition = Vector2.new(0, 0)
            end)
        end
    end

    if shown == 0 then
        Create("TextLabel", {
            Size = UDim2.new(1, -4, 0, 65),
            BackgroundTransparency = 1,
            Text = "No scripts found.\nTry another search or category.",
            TextColor3 = COLORS.Muted,
            TextSize = 11,
            Font = Enum.Font.Gotham,
            TextWrapped = true
        }, List)
    end
end

local function RenderCategories()
    ClearContainer(Sidebar)

    local function AddCategory(id, name, count)
        local button = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = SelectedCategory == id and COLORS.PurpleDark or COLORS.Card,
            Text = "",
            AutoButtonColor = false
        }, Sidebar)
        Corner(button, 7)

        Create("TextLabel", {
            Position = UDim2.new(0, 8, 0, 0),
            Size = UDim2.new(1, -16, 1, 0),
            BackgroundTransparency = 1,
            Text = name .. "  (" .. tostring(count) .. ")",
            TextColor3 = COLORS.Text,
            TextSize = 10,
            Font = Enum.Font.GothamMedium,
            TextXAlignment = Enum.TextXAlignment.Left
        }, button)

        button.MouseButton1Click:Connect(function()
            SelectedCategory = id
            RenderCategories()
            RenderScripts()
        end)
    end

    AddCategory("all", "ALL SCRIPTS", #Catalog)

    for _, category in ipairs(Database.categories) do
        local count = 0

        for _, item in ipairs(Catalog) do
            if item.categoryId == category.id then
                count += 1
            end
        end

        AddCategory(category.id, category.name, count)
    end
end

local function Refresh()
    Status.Text = "● UPDATING DATABASE..."
    Status.TextColor3 = COLORS.Muted

    local success, err = FetchDatabase()

    if success then
        Status.Text = "● CONNECTED  •  " .. #Catalog .. " ACTIVE SCRIPTS"
        Status.TextColor3 = COLORS.Green

        SelectedCategory = "all"
        RenderCategories()
        RenderScripts()
    else
        Status.Text = "● DATABASE ERROR"
        Status.TextColor3 = COLORS.Red
        warn("[NIEL] " .. tostring(err))
    end
end

-- REFRESH BUTTON
local RefreshButton = Create("TextButton", {
    Position = UDim2.new(1, -94, 0, 61),
    Size = UDim2.new(0, 78, 0, 22),
    BackgroundColor3 = COLORS.PurpleDark,
    Text = "↻ REFRESH",
    TextColor3 = COLORS.Text,
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Main)
Corner(RefreshButton, 6)

RefreshButton.MouseButton1Click:Connect(Refresh)

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    SearchText = SearchBox.Text
    RenderScripts()
end)

-- MINIMIZE / RESTORE
local MiniButton = Create("TextButton", {
    Name = "NIEL_RESTORE",
    Size = UDim2.new(0, 115, 0, 38),
    Position = UDim2.new(0, 18, 0.5, 0),
    BackgroundColor3 = COLORS.Panel,
    Text = "NIEL HUB  +",
    TextColor3 = COLORS.Text,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    Visible = false,
    AutoButtonColor = false
}, Screen)
Corner(MiniButton, 10)
Stroke(MiniButton, COLORS.Purple, 0.35)

Minimize.MouseButton1Click:Connect(function()
    Main.Visible = false
    MiniButton.Visible = true
end)

MiniButton.MouseButton1Click:Connect(function()
    Main.Visible = true
    MiniButton.Visible = false
end)

Close.MouseButton1Click:Connect(function()
    Screen:Destroy()
end)

-- DRAG WINDOW
local dragging = false
local dragStart
local startPosition

Top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- START
Refresh()

print("[NIEL] Northwind Edition loaded.")
