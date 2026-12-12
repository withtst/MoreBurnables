-- MoreBurnables: extend the vanilla campfire/fireplace/BBQ fuel whitelist.
-- This file only adds fuel eligibility; vanilla items and vanilla durations are left untouched.

MoreBurnables = MoreBurnables or {}
local MB = MoreBurnables

MB.version = "0.1.2"
MB.installed = false

local WOOD = {
    ["Base.LargePlank"] = true,
    ["Base.LogStacks2"] = true,
    ["Base.LogStacks3"] = true,
    ["Base.LogStacks4"] = true,
    ["Base.Cork"] = true,
    ["Base.MasonsTrowel_Wood"] = true,
    ["Base.SpadeWood"] = true,
    ["Base.TrapStick"] = true,
    ["Base.TrapCrate"] = true,
    ["Base.SmokingPipe"] = true, -- carved from wood, but shares the ceramic pipe item
    ["Base.Hat_HockeyMask_Wood"] = true,
    ["Base.Cuirass_Wood"] = true,
    ["Base.GreaveWood_Left"] = true,
    ["Base.GreaveWood_Right"] = true,
    ["Base.Shoulderpad_Wood_L"] = true,
    ["Base.Shoulderpad_Wood_R"] = true,
    ["Base.ThighWood_L"] = true,
    ["Base.ThighWood_R"] = true,
    ["Base.VambraceWood_Left"] = true,
    ["Base.VambraceWood_Right"] = true,
    ["Base.BucketWood"] = true,
    ["Base.BucketLargeWood"] = true,
    ["Base.WoodenBarCastMold"] = true,
    ["Base.WoodenBenchAnvilMold"] = true,
    ["Base.WoodenBlacksmithAnvilMold"] = true,
    ["Base.WoodenBlockAnvilMold"] = true,
    ["Base.WoodenBrickMold"] = true,
    ["Base.WoodenCrudeBenchVisePartsMold"] = true,
    ["Base.WoodenIngotCastMold"] = true,
    ["Base.WoodenShingleMold"] = true,
    ["Base.WoodenTileMold"] = true,
}

local PAPER = {
    ["Base.Book_Prop"] = true,
    ["Base.BookFancy_Prop"] = true,
    ["Base.CigaretteCarton"] = true,
    ["Base.CigaretteRollingPapers"] = true,
}

-- Vanilla paper-like fuels already accepted by the base game. They are not
-- additions; they are listed so the whole item is consumed and no tissue box
-- or napkin bundle is left behind.
local PAPER_BEHAVIOR = {
    ["Base.Tissue"] = true,
    ["Base.ToiletPaper"] = true,
    ["Base.PaperNapkins"] = true,
    ["Base.PaperNapkins2"] = true,
    ["Base.TissueBox"] = true,
}

local FIBER = {
    ["Base.FabricRoll_Cotton"] = true,
    ["Base.FabricRoll_DenimBlack"] = true,
    ["Base.FabricRoll_DenimBlue"] = true,
    ["Base.FabricRoll_DenimDarkBlue"] = true,
    ["Base.DenimStripsBundle"] = true,
    ["Base.DenimStripsDirtyBundle"] = true,
    ["Base.RippedSheetsBundle"] = true,
    ["Base.RippedSheetsDirtyBundle"] = true,
    ["Base.RippedSheetsSterilizedBundle"] = true,
    ["Base.Rope"] = true,
    ["Base.RopeStack"] = true,
    ["Base.RopeBelt"] = true,
    ["Base.Thread"] = true,
    ["Base.Thread_Aramid"] = true,
    ["Base.Thread_Sinew"] = true,
    ["Base.DentalFloss"] = true,
    ["Base.FlaxBroken"] = true,
    ["Base.FlaxDried"] = true,
    ["Base.FlaxHeckled"] = true,
    ["Base.FlaxScutched"] = true,
    ["Base.FlaxTow"] = true,
    ["Base.HempBroken"] = true,
    ["Base.HempScutched"] = true,
    ["Base.Dogbane"] = true,
    ["Base.WoolRaw"] = true,
    ["Base.BurlapPiece"] = true,
    ["Base.CheeseCloth"] = true,
    ["Base.BathTowel"] = true,
    ["Base.DishCloth"] = true,
    ["Base.RagFilter"] = true,
    ["Base.AlcoholRippedSheets"] = true,
    ["Base.AlcoholedCottonBalls"] = true,
    ["Base.Bandeau_Burlap"] = true,
    ["Base.Briefs_Burlap"] = true,
    ["Base.Briefs_Rag"] = true,
    ["Base.Dress_Knees_Crafted_Burlap"] = true,
    ["Base.Dress_Long_Crafted_Burlap"] = true,
    ["Base.Gorget_Burlap"] = true,
    ["Base.LongJohns_Bottoms_Crafted_Burlap"] = true,
    ["Base.Shirt_NoSleeves_Crafted_Burlap"] = true,
    ["Base.Skirt_Knees_Crafted_Burlap"] = true,
    ["Base.Skirt_Long_Crafted_Burlap"] = true,
    ["Base.Trousers_Crafted_Burlap"] = true,
    ["Base.Tie_Full"] = true,
    ["Base.Tie_Worn"] = true,
    ["Base.Tie_BowTieFull"] = true,
    ["Base.Tie_BowTieWorn"] = true,
    ["Base.Tie_Full_Spiffo"] = true,
    ["Base.Tie_Worn_Spiffo"] = true,
    ["Base.Bikini_Pattern01"] = true,
    ["Base.Bikini_TINT"] = true,
    ["Base.SwimTrunks_Blue"] = true,
    ["Base.SwimTrunks_Green"] = true,
    ["Base.SwimTrunks_Red"] = true,
    ["Base.SwimTrunks_Yellow"] = true,
    ["Base.Swimsuit_TINT"] = true,
    ["Base.Shorts_BoxingBlue"] = true,
    ["Base.Shorts_BoxingRed"] = true,
    ["Base.Vest_Foreman"] = true,
    ["Base.Vest_HighViz"] = true,
    ["Base.Vest_Trucker"] = true,
    ["Base.Vest_Hunting_Camo"] = true,
    ["Base.Vest_Hunting_Grey"] = true,
    ["Base.Vest_Hunting_CamoGreen"] = true,
    ["Base.Vest_Hunting_Khaki"] = true,
    ["Base.Vest_Hunting_Orange"] = true,
    ["Base.Vest_CatcherVest"] = true,
    ["Base.Vest_CatcherVest_Blue"] = true,
    ["Base.Vest_CatcherVest_Green"] = true,
    ["Base.Vest_CatcherVest_Red"] = true,
    ["Base.Ghillie_Top"] = true,
    ["Base.Ghillie_Trousers"] = true,
    ["Base.Jacket_Fireman"] = true,
    ["Base.Trousers_Fireman"] = true,
}

local LEATHER = {
    ["Base.Gloves_BoxingBlue"] = true,
    ["Base.Gloves_BoxingRed"] = true,
}

local PLASTIC = {
    ["Base.ToiletBrush"] = true,
    ["Base.Toothbrush"] = true,
    ["Base.Toothbrush_Shiv"] = true,
    ["Base.Paintbrush"] = true,
    ["Base.PaintbrushCrafted"] = true,
    ["Base.Brush"] = true,
    ["Base.GrillBrush"] = true,
    ["Base.BastingBrush"] = true,
    ["Base.Comb"] = true,
    ["Base.Pipe"] = true,
    ["Base.PlasticCup"] = true,
    ["Base.PlasticFork"] = true,
    ["Base.PlasticKnife"] = true,
    ["Base.PlasticSpoon"] = true,
    ["Base.Spork"] = true,
    ["Base.CreditCard"] = true,
    ["Base.CreditCard_Stolen"] = true,
    ["Base.Dice"] = true,
    ["Base.Dice_4"] = true,
    ["Base.Dice_6"] = true,
    ["Base.Dice_8"] = true,
    ["Base.Dice_10"] = true,
    ["Base.Dice_12"] = true,
    ["Base.Dice_20"] = true,
    ["Base.Dice_00"] = true,
    ["Base.Cube"] = true,
    ["Base.Zipties"] = true,
    ["Base.GuitarPick"] = true,
    ["Base.RubberBand"] = true,
    ["Base.RubberHose"] = true,
    ["Base.Rubberducky"] = true,
    ["Base.RubberSpider"] = true,
    ["Base.Gloves_Dish"] = true,
    ["Base.Gloves_Surgical"] = true,
    ["Base.HazmatSuit"] = true,
    ["Base.PonchoGarbageBag"] = true,
    ["Base.PonchoGarbageBagDOWN"] = true,
    ["Base.PonchoTarp"] = true,
    ["Base.PonchoTarpDOWN"] = true,
    ["Base.PonchoGreen"] = true,
    ["Base.PonchoGreenDOWN"] = true,
    ["Base.PonchoYellow"] = true,
    ["Base.PonchoYellowDOWN"] = true,
    ["Base.Apron_Tarp"] = true,
    ["Base.Apron_Garbage"] = true,
    ["Base.Bandeau_Tarp"] = true,
    ["Base.Bandeau_Garbage"] = true,
    ["Base.Briefs_Tarp"] = true,
    ["Base.Dress_SmallTarpStrapless"] = true,
    ["Base.Hat_TarpHat"] = true,
    ["Base.Skirt_Knees_Tarp"] = true,
    ["Base.Skirt_Long_Tarp"] = true,
    ["Base.Skirt_Normal_Tarp"] = true,
    ["Base.Skirt_Short_Tarp"] = true,
    ["Base.Vest_Tarp"] = true,
    ["Base.Vest_Garbage"] = true,
    ["Base.Bag_CrudeTarpBag"] = true,
    ["Base.Bag_FannyPackBack_Tarp"] = true,
    ["Base.Bag_FannyPackFront_Tarp"] = true,
}

local RATIO = {
    wood = 0.66,
    paper = 0.25,
    fiber = 0.25,
    leather = 0.20,
    footwear = 0.20,
    wallet = 0.20,
    plastic = 0.30,
}

local SPECIAL_RATIO = {
    ["Base.SmokingPipe"] = 0.35,
}

local FALLBACK_WEIGHT = {
    wood = 0.5,
    paper = 0.2,
    fiber = 0.3,
    leather = 0.5,
    footwear = 0.5,
    wallet = 0.2,
    plastic = 0.2,
}

local function getOption(name, default)
    local page = SandboxVars and SandboxVars.MoreBurnables
    if page == nil then return default end
    local value = page[name]
    if value == nil then return default end
    return value
end

function MB.isEnabled()
    return getOption("Enabled", true) ~= false
end

function MB.fixTaggedFuel()
    return getOption("FixTaggedFuel", true) ~= false
end

function MB.allowLeather()
    return getOption("AllowLeather", true) ~= false
end

function MB.allowFootwear()
    return getOption("AllowFootwear", true) ~= false
end

function MB.allowPlastic()
    return getOption("AllowPlastic", true) ~= false
end

function MB.getMultiplier()
    local percent = tonumber(getOption("FuelPercent", 100)) or 100
    if percent < 25 then percent = 25 end
    if percent > 300 then percent = 300 end
    return percent / 100
end

function MB.isLeather(item)
    local lower = string.lower(item:getFullType())
    if string.find(lower, "_wet", 1, true) then return false end
    if item:IsClothing() then
        local fabric = item:getFabricType()
        if fabric and string.lower(fabric) == "leather" then return true end
    end
    if string.find(lower, "leather", 1, true) then return true end
    if string.find(lower, "hide", 1, true) then return true end
    return false
end

function MB.getClass(item)
    if not MB.isEnabled() then return nil end
    local full = item:getFullType()
    local lower = string.lower(full)

    if string.sub(lower, 1, 9) == "base.mov_" then return nil end
    if lower == "base.hidetent" then return nil end

    if string.sub(lower, 1, 11) == "base.shoes_" then
        if MB.allowFootwear() then return "footwear" end
        return nil
    end
    if string.sub(lower, 1, 11) == "base.wallet" then
        if MB.allowLeather() then return "wallet" end
        return nil
    end

    if WOOD[full] then return "wood" end
    if PAPER[full] or PAPER_BEHAVIOR[full] or string.match(full, "^Base%.Book.*Set$") then return "paper" end
    if FIBER[full] then return "fiber" end
    if string.match(full, "^Base%.Wooden.*Mold$") then return "wood" end
    if LEATHER[full] and MB.allowLeather() then return "leather" end
    if MB.allowLeather() and MB.isLeather(item) then return "leather" end
    if MB.allowPlastic() and PLASTIC[full] then return "plastic" end
    return nil
end

local function canBurnState(item, includeEquipped)
    if not includeEquipped and (item:isFavorite() or item:isEquipped()) then return false end
    if item:IsClothing() and item:getWetness() > 0 then return false end
    if instanceof(item, "InventoryContainer") and not item:getInventory():isEmpty() then return false end
    local fluid = item:getFluidContainer()
    if fluid and fluid:getAmount() > 0 then return false end
    if item:IsDrainable() and item:getCurrentUses() <= 0 then return false end
    return true
end

function MB.getDurationHours(item, class)
    local weight = item:getActualWeight()
    if not weight or weight <= 0.01 then
        weight = FALLBACK_WEIGHT[class] or 0.2
    end
    local ratio = SPECIAL_RATIO[item:getFullType()] or RATIO[class] or 0.25
    local hours = weight * ratio * MB.getMultiplier()
    if hours < (1 / 60) then hours = 1 / 60 end
    return hours
end

function MB.install()
    if MB.installed then return end
    if not ISCampingMenu then return end
    if type(ISCampingMenu.shouldBurn) ~= "function"
        or type(ISCampingMenu.isValidFuel) ~= "function"
        or type(ISCampingMenu.getFuelDurationForItemInHours) ~= "function"
        or type(ISCampingMenu.getFuelItemUses) ~= "function" then
        return
    end

    MB.originalShouldBurn = ISCampingMenu.shouldBurn
    MB.originalIsValidFuel = ISCampingMenu.isValidFuel
    MB.originalDuration = ISCampingMenu.getFuelDurationForItemInHours
    MB.originalGetFuelItemUses = ISCampingMenu.getFuelItemUses

    function ISCampingMenu.shouldBurn(item, includeEquipped)
        if not MB.isEnabled() then
            return MB.originalShouldBurn(item, includeEquipped)
        end

        if item:hasTag(ItemTag.IS_FIRE_FUEL) and MB.fixTaggedFuel() then
            if MB.isLeather(item) and not MB.allowLeather() then
                return MB.originalShouldBurn(item, includeEquipped)
            end
            return canBurnState(item, includeEquipped)
        end

        if MB.getClass(item) ~= nil then
            return canBurnState(item, includeEquipped)
        end

        return MB.originalShouldBurn(item, includeEquipped)
    end

    function ISCampingMenu.isValidFuel(item)
        if MB.originalIsValidFuel(item) then return true end
        if MB.getClass(item) == nil then return false end
        return ISCampingMenu.shouldBurn(item) == true
    end

    function ISCampingMenu.getFuelDurationForItemInHours(item)
        local class = MB.getClass(item)
        if class ~= nil then
            return MB.getDurationHours(item, class)
        end

        local originalHours = MB.originalDuration(item)
        if MB.originalIsValidFuel(item) then
            if originalHours and originalHours > 0 then return originalHours end
            if item:hasTag(ItemTag.IS_FIRE_FUEL) then
                return MB.getDurationHours(item, "fiber")
            end
            return originalHours
        end
        return originalHours
    end

    function ISCampingMenu.getFuelItemUses(item)
        if MB.getClass(item) ~= nil then return 1 end
        return MB.originalGetFuelItemUses(item)
    end

    MB.installed = true
    print("[MoreBurnables] v" .. MB.version .. " installed")
end

function MB.uninstall()
    Events.OnGameBoot.Remove(MB.install)
    Events.OnGameStart.Remove(MB.install)
    Events.OnServerStarted.Remove(MB.install)
    if MB.uninstallFuelActions then MB.uninstallFuelActions() end
    if MB.uninstallNoSurfaceChop then MB.uninstallNoSurfaceChop() end
    if MB.installed then
        ISCampingMenu.shouldBurn = MB.originalShouldBurn
        ISCampingMenu.isValidFuel = MB.originalIsValidFuel
        ISCampingMenu.getFuelDurationForItemInHours = MB.originalDuration
        ISCampingMenu.getFuelItemUses = MB.originalGetFuelItemUses
        MB.installed = false
    end
end

Events.OnGameBoot.Add(MB.install)
Events.OnGameStart.Add(MB.install)
Events.OnServerStarted.Add(MB.install)
if ISCampingMenu then
    MB.install()
end
