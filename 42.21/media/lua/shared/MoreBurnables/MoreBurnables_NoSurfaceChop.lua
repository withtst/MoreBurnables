-- Remove the "requires a surface/table" flag from the two firewood-chopping recipes.
-- The recipes keep their inputs, outputs, light requirement and timed action.

MoreBurnables = MoreBurnables or {}
local MB = MoreBurnables

local function getOption(name, default)
    local page = SandboxVars and SandboxVars.MoreBurnables
    if page == nil then return default end
    local value = page[name]
    if value == nil then return default end
    return value
end

local function patchRecipe(recipe)
    if not recipe then return false end
    -- CraftRecipe:setTags() ignores its argument and only re-wraps the
    -- recipe's internal categoryTags list. Mutate getModTags() in place.
    local tags = recipe:getModTags()
    if not tags then return false end
    MB.noSurfaceOriginal = MB.noSurfaceOriginal or {}
    if not MB.noSurfaceOriginal[recipe] then
        local saved = {}
        for i = 0, tags:size() - 1 do saved[#saved + 1] = tostring(tags:get(i)) end
        MB.noSurfaceOriginal[recipe] = saved
    end

    local hasInHand = false
    local removedSurface = false
    for i = tags:size() - 1, 0, -1 do
        local tag = tostring(tags:get(i))
        local lower = string.lower(tag)
        if lower == "anysurfacecraft" then
            tags:remove(tag)
            removedSurface = true
        elseif lower == "inhandcraft" then
            hasInHand = true
        end
    end
    if not hasInHand then tags:add("InHandCraft") end
    -- Refreshes unmodifiableCategoryTags; the argument is ignored.
    recipe:setTags(tags)

    if recipe:isAnySurfaceCraft() then
        print("[MoreBurnables] no-surface chop warning: " .. tostring(recipe:getName()) .. " still reports AnySurfaceCraft")
    end
    if not recipe:isInHandCraftCraft() then
        print("[MoreBurnables] no-surface chop warning: " .. tostring(recipe:getName()) .. " is not InHandCraft")
    end
    return removedSurface or not hasInHand
end

function MB.installNoSurfaceChop()
    if MB.noSurfaceChopInstalled then return end
    if getOption("NoTableChop", true) == false then return end
    if not getScriptManager then return end
    local manager = getScriptManager()
    if not manager then return end

    local names = { "ChopLog", "ChopLargeBranch" }
    local patched = 0
    local ok, err = pcall(function()
        for _, name in ipairs(names) do
            local recipe = manager:getCraftRecipe(name) or manager:getCraftRecipe("Base." .. name)
            if patchRecipe(recipe) then
                patched = patched + 1
                print("[MoreBurnables] no-surface chop applied: " .. name)
            end
        end
    end)

    if not ok then
        print("[MoreBurnables] no-surface chop failed: " .. tostring(err))
        return
    end
    if patched > 0 then
        MB.noSurfaceChopInstalled = true
    end
end

function MB.uninstallNoSurfaceChop()
    Events.OnGameBoot.Remove(MB.installNoSurfaceChop)
    Events.OnGameStart.Remove(MB.installNoSurfaceChop)
    Events.OnServerStarted.Remove(MB.installNoSurfaceChop)
    for recipe, saved in pairs(MB.noSurfaceOriginal or {}) do
        local tags = recipe:getModTags()
        for i = tags:size() - 1, 0, -1 do tags:remove(tags:get(i)) end
        for _, tag in ipairs(saved) do tags:add(tag) end
        recipe:setTags(tags)
    end
    MB.noSurfaceOriginal = {}
    MB.noSurfaceChopInstalled = false
end

Events.OnGameBoot.Add(MB.installNoSurfaceChop)
Events.OnGameStart.Add(MB.installNoSurfaceChop)
Events.OnServerStarted.Add(MB.installNoSurfaceChop)
if getScriptManager and getScriptManager() then
    MB.installNoSurfaceChop()
end
