
--========================================
-- NIEL HUB
-- Version: 3.2.0
-- Search & Catalog Core
--========================================

local NIEL = {
    Name = "NIEL",
    Version = "3.2.0",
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
    assert(type(database.categories) == "table", "Categories not found")

    return database
end

-- BUILD CATALOG
local function BuildCatalog(database)
    local catalog = {}

    for _, category in ipairs(database.categories) do
        if type(category.scripts) == "table" then
            for _, scriptData in ipairs(category.scripts) do
                if scriptData.enabled == true then
                    table.insert(catalog, {
                        id = scriptData.id,
                        name = scriptData.name,
                        category = category.name,
                        categoryId = category.id,
                        version = scriptData.version or "1.0",
                        placeIds = scriptData.placeIds or {},
                        source = scriptData.source or ""
                    })
                end
            end
        end
    end

    return catalog
end

-- SEARCH BY NAME
local function SearchCatalog(catalog, keyword)
    local results = {}
    keyword = string.lower(tostring(keyword or ""))

    for _, item in ipairs(catalog) do
        if string.find(string.lower(item.name), keyword, 1, true) then
            table.insert(results, item)
        end
    end

    return results
end

-- FILTER BY CATEGORY
local function FilterCategory(catalog, categoryId)
    local results = {}

    for _, item in ipairs(catalog) do
        if item.categoryId == categoryId then
            table.insert(results, item)
        end
    end

    return results
end

-- DISPLAY CATALOG
local function DisplayCatalog(catalog)
    print("")
    print("========== NIEL CATALOG ==========")

    for index, item in ipairs(catalog) do
        print("")
        print("[" .. index .. "] " .. item.name)
        print("ID       : " .. item.id)
        print("CATEGORY : " .. item.category)
        print("VERSION  : " .. item.version)
    end

    print("")
    Log("Total active scripts: " .. #catalog)
    print("==================================")
end

-- START
local success, result = pcall(function()
    Log("Starting " .. NIEL.Name .. " " .. NIEL.Version)

    local database = GetDatabase()
    local catalog = BuildCatalog(database)

    DisplayCatalog(catalog)

    -- TEST SEARCH
    local searchResults = SearchCatalog(catalog, "farm")
    Log("Search test 'farm': " .. #searchResults .. " result(s)")

    return {
        database = database,
        catalog = catalog,
        Search = function(keyword)
            return SearchCatalog(catalog, keyword)
        end,
        Filter = function(categoryId)
            return FilterCategory(catalog, categoryId)
        end
    }
end)

if success then
    _G.NIEL = result
    Log("Catalog ready!")
else
    warn("[NIEL ERROR] " .. tostring(result))
end
