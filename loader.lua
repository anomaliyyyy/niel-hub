
--========================================
-- NIEL HUB
-- Version: 3.3.0
-- DATA MANAGER
--========================================

local NIEL = {
    Name = "NIEL",
    Version = "3.3.0",
    DatabaseURL = "https://raw.githubusercontent.com/anomaliyyyy/niel-hub/refs/heads/main/scripts.json"
}

local HttpService = game:GetService("HttpService")

local function Log(message)
    print("[NIEL] " .. tostring(message))
end

-- DOWNLOAD DATABASE
local function GetDatabase()
    local response = game:HttpGet(NIEL.DatabaseURL)
    local database = HttpService:JSONDecode(response)

    assert(type(database) == "table", "Invalid database")
    assert(type(database.categories) == "table", "Categories missing")

    return database
end

-- BUILD CATALOG
local function BuildCatalog(database)
    local catalog = {}
    local categoryStats = {}

    for _, category in ipairs(database.categories) do
        local count = 0

        for _, item in ipairs(category.scripts or {}) do
            if item.enabled == true then
                count += 1

                table.insert(catalog, {
                    id = item.id,
                    name = item.name,
                    category = category.name,
                    categoryId = category.id,
                    version = item.version or "1.0",
                    placeIds = item.placeIds or {},
                    source = item.source or ""
                })
            end
        end

        categoryStats[category.id] = {
            name = category.name,
            active = count
        }
    end

    return catalog, categoryStats
end

-- SEARCH
local function Search(catalog, keyword)
    local results = {}
    keyword = string.lower(tostring(keyword or ""))

    for _, item in ipairs(catalog) do
        if string.find(string.lower(item.name), keyword, 1, true) then
            table.insert(results, item)
        end
    end

    return results
end

-- CATEGORY FILTER
local function Filter(catalog, categoryId)
    local results = {}

    for _, item in ipairs(catalog) do
        if item.categoryId == categoryId then
            table.insert(results, item)
        end
    end

    return results
end

-- FIND BY ID
local function FindById(catalog, scriptId)
    for _, item in ipairs(catalog) do
        if item.id == scriptId then
            return item
        end
    end

    return nil
end

-- STATISTICS
local function GetStats(catalog, categoryStats)
    local total = #catalog
    local categories = 0

    for _ in pairs(categoryStats) do
        categories += 1
    end

    return {
        totalScripts = total,
        totalCategories = categories,
        categories = categoryStats
    }
end

-- DISPLAY
local function Display(catalog, stats)
    print("")
    print("================================")
    print("          NIEL HUB")
    print("================================")

    Log("Version: " .. NIEL.Version)
    Log("Active scripts: " .. stats.totalScripts)
    Log("Categories: " .. stats.totalCategories)

    print("")
    print("-------- CATEGORY STATS --------")

    for id, data in pairs(stats.categories) do
        print(data.name .. " [" .. id .. "]: " .. data.active)
    end

    print("")
    print("---------- SCRIPT LIST ---------")

    for index, item in ipairs(catalog) do
        print(index .. ". " .. item.name)
        print("   ID: " .. item.id)
        print("   Folder: " .. item.category)
    end

    print("================================")
end

-- START
local success, result = pcall(function()
    Log("Starting Data Manager...")

    local database = GetDatabase()
    local catalog, categoryStats = BuildCatalog(database)
    local stats = GetStats(catalog, categoryStats)

    Display(catalog, stats)

    return {
        database = database,
        catalog = catalog,
        stats = stats,

        Search = function(keyword)
            return Search(catalog, keyword)
        end,

        Filter = function(categoryId)
            return Filter(catalog, categoryId)
        end,

        FindById = function(scriptId)
            return FindById(catalog, scriptId)
        end
    }
end)

if success then
    _G.NIEL = result
    Log("Data Manager READY!")
else
    warn("[NIEL ERROR] " .. tostring(result))
end
