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
    return getOption("BatchAddFuel", true) ~= false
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
    ISCampingMenu.toPlayerInventory(playerObj, items)
    if not ISCampingMenu.walkToCampfire(playerObj, target:getSquare()) then return end
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        if playerObj:isEquipped(item) then
            ISTimedActionQueue.add(ISUnequipAction:new(playerObj, item, 50))
        end
    end
    local action = timedAction:new(playerObj, target, items:get(0), totalFuel)
    action.batchItems = items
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

    function ISAddFuelAction:complete()
        if self.batchItems then
            self.character:stopOrTriggerSound(self.sound)
            for i = 0, self.batchItems:size() - 1 do
                local item = self.batchItems:get(i)
                item:setJobDelta(0.0)
                removeItem(self.character, item)
            end
            local campfire = SCampfireSystem.instance:getLuaObjectAt(self.campfire.x, self.campfire.y, self.campfire.z)
            if campfire then campfire:addFuel(self.fuelAmt) end
            return true
        end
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
        if self.batchItems then
            self.character:stopOrTriggerSound(self.sound)
            for i = 0, self.batchItems:size() - 1 do
                local item = self.batchItems:get(i)
                item:setJobDelta(0.0)
                removeItem(self.character, item)
            end
            if self.fireplace then
                self.fireplace:addFuel(self.fuelAmt)
                self.fireplace:sendObjectChange(IsoObjectChange.STATE)
            end
            return true
        end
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
        if getOption("InstantAddFuel", true) ~= false then return 1 end
        return MB.originalCampfireDuration(self)
    end

    function ISBBQAddFuel:getDuration()
        if getOption("InstantAddFuel", true) ~= false then return 1 end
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
            if not items then
                return MB.originalOnAddAllFuel(playerObj, target, timedAction, currentFuel)
            end
            queueBatch(playerObj, target, timedAction, items, total)
        end

        function ISCampingMenu.onAddMultipleFuel(playerObj, target, fuelType, timedAction, currentFuel, count)
            if not batchEnabled() or (timedAction ~= ISAddFuelAction and timedAction ~= ISBBQAddFuel) then
                return MB.originalOnAddMultipleFuel(playerObj, target, fuelType, timedAction, currentFuel, count)
            end
            local items, total = collectFuelItems(playerObj, fuelType, count, currentFuel or 0)
            if not items then
                return MB.originalOnAddMultipleFuel(playerObj, target, fuelType, timedAction, currentFuel, count)
            end
            queueBatch(playerObj, target, timedAction, items, total)
        end
    end

    MB.fuelActionsInstalled = true
    print("[MoreBurnables] fuel action patches installed")
end

Events.OnGameBoot.Add(MB.installFuelActions)
Events.OnGameStart.Add(MB.installFuelActions)
Events.OnServerStarted.Add(MB.installFuelActions)
if ISAddFuelAction and ISBBQAddFuel and MB.getClass then
    MB.installFuelActions()
end
