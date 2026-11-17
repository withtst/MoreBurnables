-- Fix fuel-action item handling and optionally remove the add-fuel progress bar.
-- Whitelisted drainables (towel, cloth, thread, paper, rolls, ...) must be consumed
-- as a whole item instead of being "used", which can leave a wet towel or other state.

MoreBurnables = MoreBurnables or {}
local MB = MoreBurnables

local function getOption(name, default)
    local page = SandboxVars and SandboxVars.MoreBurnables
    if page == nil then return default end
    local value = page[name]
    if value == nil then return default end
    return value
end

local function removeItem(character, item)
    character:removeFromHands(item)
    character:getInventory():Remove(item)
    sendRemoveItemFromContainer(character:getInventory(), item)
end

local function batchEnabled()
    return MB.isEnabled() and getOption("BatchAddFuel", true) ~= false
end

local function fuelTarget(action, campfireAction)
    if campfireAction then
        if isClient() then
            action.campfire:updateFromIsoObject()
            if not action.campfire:getObject() then return nil end
            return action.campfire, action.campfire.fuelAmt
        end
        local target = SCampfireSystem.instance:getLuaObjectAt(action.campfire.x, action.campfire.y, action.campfire.z)
        if target then return target, target.fuelAmt end
    elseif action.fireplace and action.fireplace:getObjectIndex() ~= -1 then
        return action.fireplace, action.fireplace:getFuelAmount()
    end
end

-- Only IDs cross the network. Re-resolve and validate the entire batch at both
-- validation and completion; never trust a client-supplied total or stale list.
local function resolveBatch(action, campfireAction)
    if type(action.batchIds) ~= "table" or not batchEnabled() then return nil end
    if not action.character or action.character:isDead() then return nil end
    local count = #action.batchIds
    if count == 0 or count > 1024 then return nil end
    local keys = 0
    for key in pairs(action.batchIds) do
        if type(key) ~= "number" or key < 1 or key > count or key ~= math.floor(key) then return nil end
        keys = keys + 1
    end
    if keys ~= count then return nil end
    local target, current = fuelTarget(action, campfireAction)
    if not target or type(current) ~= "number" then return nil end
    local inventory = action.character:getInventory():getItems()
    local byId = {}
    for i = 0, inventory:size() - 1 do
        local item = inventory:get(i)
        byId[item:getID()] = item
    end
    local seen, items, total = {}, {}, 0
    for _, id in ipairs(action.batchIds) do
        if type(id) ~= "number" or seen[id] then return nil end
        local item = byId[id]
        if not item or not ISCampingMenu.isValidFuel(item) or ISCampingMenu.getFuelItemUses(item) ~= 1 then return nil end
        local duration = ISCampingMenu.getFuelDurationForItem(item)
        if type(duration) ~= "number" or duration <= 0 or duration ~= duration then return nil end
        seen[id] = true
        items[#items + 1] = item
        total = total + duration
    end
    if current + total > getCampingFuelMax() then return nil end
    return items, total, target
end

local function completeBatch(action, campfireAction)
    local items, total, target = resolveBatch(action, campfireAction)
    if not items then return false end
    action.character:stopOrTriggerSound(action.sound)
    for _, item in ipairs(items) do
        item:setJobDelta(0.0)
        removeItem(action.character, item)
    end
    target:addFuel(total)
    if not campfireAction then target:sendObjectChange(IsoObjectChange.STATE) end
    return true
end

-- Collect stackable/single-use fuel items that can be handled by one action.
-- Items with multiple uses (lighter fluid, wallpaper, steel wool) fall back to
-- the vanilla per-use path.
local function collectFuelItems(playerObj, fuelType, limit, currentFuel)
    local containers = ISInventoryPaneContextMenu.getContainers(playerObj)
    local items = ArrayList.new()
    local total = 0
    local maxFuel = getCampingFuelMax()
    local stop = false

    for i = 1, containers:size() do
        if stop then break end
        local container = containers:get(i - 1)
        local list = container:getItems()
        for j = 1, list:size() do
            local item = list:get(j - 1)
            if (fuelType == nil or item:getFullType() == fuelType) and ISCampingMenu.isValidFuel(item) then
                if not limit or items:size() < limit then
                    if ISCampingMenu.getFuelItemUses(item) ~= 1 then
                        return nil
                    end
                    local duration = ISCampingMenu.getFuelDurationForItem(item)
                    if duration and duration > 0 and (currentFuel + total + duration) <= maxFuel then
                        items:add(item)
                        total = total + duration
                        if limit and items:size() >= limit then
                            stop = true
                            break
                        end
                    end
                end
            end
        end
    end
    return items, total
end

local function queueBatch(playerObj, target, timedAction, items, totalFuel)
    if not items or items:size() == 0 or totalFuel <= 0 then return end
    if items:size() > 1024 then return end
    ISCampingMenu.toPlayerInventory(playerObj, items)
    if not ISCampingMenu.walkToCampfire(playerObj, target:getSquare()) then return end
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        if playerObj:isEquipped(item) then
            ISTimedActionQueue.add(ISUnequipAction:new(playerObj, item, 50))
        end
    end
    local ids = {}
    for i = 0, items:size() - 1 do ids[#ids + 1] = items:get(i):getID() end
    local action = timedAction:new(playerObj, target, items:get(0), totalFuel, ids)
    ISTimedActionQueue.add(action)
end

function MB.installFuelActions()
    if MB.fuelActionsInstalled then return end
    if not MB.installed or not MB.getClass then return end
    if not ISAddFuelAction or not ISBBQAddFuel then return end

    MB.originalCampfireComplete = ISAddFuelAction.complete
    MB.originalBBQComplete = ISBBQAddFuel.complete
    MB.originalCampfireDuration = ISAddFuelAction.getDuration
    MB.originalBBQDuration = ISBBQAddFuel.getDuration
    MB.originalCampfireNew = ISAddFuelAction.new
    MB.originalBBQNew = ISBBQAddFuel.new
    MB.originalCampfireValid = ISAddFuelAction.isValid
    MB.originalBBQValid = ISBBQAddFuel.isValid

    -- NetTimedAction serializes the constructor's named fields, not fields
    -- added after construction. Keep every original parameter name intact.
    function ISAddFuelAction:new(character, campfire, item, fuelAmt, batchIds)
        local o = MB.originalCampfireNew(self, character, campfire, item, fuelAmt)
        o.batchIds = batchIds
        return o
    end
    function ISBBQAddFuel:new(character, fireplace, item, fuelAmt, batchIds)
        local o = MB.originalBBQNew(self, character, fireplace, item, fuelAmt)
        o.batchIds = batchIds
        return o
    end
    function ISAddFuelAction:isValid()
        if self.batchIds then return resolveBatch(self, true) ~= nil end
        return MB.originalCampfireValid(self)
    end
    function ISBBQAddFuel:isValid()
        if self.batchIds then return resolveBatch(self, false) ~= nil end
        return MB.originalBBQValid(self)
    end

    function ISAddFuelAction:complete()
        if self.batchIds then return completeBatch(self, true) end
        if MB.getClass(self.item) ~= nil and self.item:IsDrainable() then
            self.character:stopOrTriggerSound(self.sound)
            self.item:setJobDelta(0.0)
            removeItem(self.character, self.item)
            local campfire = SCampfireSystem.instance:getLuaObjectAt(self.campfire.x, self.campfire.y, self.campfire.z)
            if campfire then campfire:addFuel(self.fuelAmt) end
            return true
        end
        return MB.originalCampfireComplete(self)
    end

    function ISBBQAddFuel:complete()
        if self.batchIds then return completeBatch(self, false) end
        if MB.getClass(self.item) ~= nil and self.item:IsDrainable() then
            self.character:stopOrTriggerSound(self.sound)
            self.item:setJobDelta(0.0)
            removeItem(self.character, self.item)
            if self.fireplace then
                self.fireplace:addFuel(self.fuelAmt)
                self.fireplace:sendObjectChange(IsoObjectChange.STATE)
            end
            return true
        end
        return MB.originalBBQComplete(self)
    end

    function ISAddFuelAction:getDuration()
        if MB.isEnabled() and getOption("InstantAddFuel", true) ~= false then return 1 end
        return MB.originalCampfireDuration(self)
    end

    function ISBBQAddFuel:getDuration()
        if MB.isEnabled() and getOption("InstantAddFuel", true) ~= false then return 1 end
        return MB.originalBBQDuration(self)
    end

    if ISCampingMenu and ISCampingMenu.onAddAllFuel and ISCampingMenu.onAddMultipleFuel then
        MB.originalOnAddAllFuel = ISCampingMenu.onAddAllFuel
        MB.originalOnAddMultipleFuel = ISCampingMenu.onAddMultipleFuel

        function ISCampingMenu.onAddAllFuel(playerObj, target, timedAction, currentFuel)
            if not batchEnabled() or (timedAction ~= ISAddFuelAction and timedAction ~= ISBBQAddFuel) then
                return MB.originalOnAddAllFuel(playerObj, target, timedAction, currentFuel)
            end
            local items, total = collectFuelItems(playerObj, nil, nil, currentFuel or 0)
            if not items or items:size() > 1024 then
                return MB.originalOnAddAllFuel(playerObj, target, timedAction, currentFuel)
            end
            queueBatch(playerObj, target, timedAction, items, total)
        end

        function ISCampingMenu.onAddMultipleFuel(playerObj, target, fuelType, timedAction, currentFuel, count)
            if not batchEnabled() or (timedAction ~= ISAddFuelAction and timedAction ~= ISBBQAddFuel) then
                return MB.originalOnAddMultipleFuel(playerObj, target, fuelType, timedAction, currentFuel, count)
            end
            local items, total = collectFuelItems(playerObj, fuelType, count, currentFuel or 0)
            if not items or items:size() > 1024 then
                return MB.originalOnAddMultipleFuel(playerObj, target, fuelType, timedAction, currentFuel, count)
            end
            queueBatch(playerObj, target, timedAction, items, total)
        end
    end

    MB.fuelActionsInstalled = true
    print("[MoreBurnables] fuel action patches installed")
end

function MB.uninstallFuelActions()
    Events.OnGameBoot.Remove(MB.installFuelActions)
    Events.OnGameStart.Remove(MB.installFuelActions)
    Events.OnServerStarted.Remove(MB.installFuelActions)
    if not MB.fuelActionsInstalled then return end
    ISAddFuelAction.complete = MB.originalCampfireComplete
    ISBBQAddFuel.complete = MB.originalBBQComplete
    ISAddFuelAction.getDuration = MB.originalCampfireDuration
    ISBBQAddFuel.getDuration = MB.originalBBQDuration
    ISAddFuelAction.new = MB.originalCampfireNew
    ISBBQAddFuel.new = MB.originalBBQNew
    ISAddFuelAction.isValid = MB.originalCampfireValid
    ISBBQAddFuel.isValid = MB.originalBBQValid
    if MB.originalOnAddAllFuel then ISCampingMenu.onAddAllFuel = MB.originalOnAddAllFuel end
    if MB.originalOnAddMultipleFuel then ISCampingMenu.onAddMultipleFuel = MB.originalOnAddMultipleFuel end
    MB.fuelActionsInstalled = false
end

Events.OnGameBoot.Add(MB.installFuelActions)
Events.OnGameStart.Add(MB.installFuelActions)
Events.OnServerStarted.Add(MB.installFuelActions)
if ISAddFuelAction and ISBBQAddFuel and MB.getClass then
    MB.installFuelActions()
end
