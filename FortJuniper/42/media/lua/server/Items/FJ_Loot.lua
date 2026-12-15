-- Fort Juniper. Register once per distribution rebuild, before the vanilla merge.
-- Server-side ItemPicker handles discovery, sandbox rarity, respawn and replication.
local profiles = {
    -- Vanilla room, crate pools, locker pools, metal shelf pools.
    security = {"security", {"SecurityStorage","ArmySurplusWater"}, {"SecurityLockers"}, {"SecurityStorage","OfficeShelfSupplies"}},
    office = {"office", {"OfficeShelfSupplies","ArmyStorageElectronics"}, {"LockerArmyBedroom"}, {"OfficeShelfSupplies"}},
    armytent = {"armytent", {"ArmySurplusMisc","ArmySurplusFootwear"}, {"LockerArmyBedroom"}, {"ArmySurplusOutfit","ArmySurplusSnacks"}},
    medicalstorage = {"medicalstorage", {"ArmyStorageMedical","MedicalStorageTools"}, {"MedicalStorageOutfit"}, {"MedicalClinicTools","MedicalClinicDrugs"}},
    armystorage = {"armystorage", {"ArmyStorageOutfit","ArmyStorageMedical","ArmyStorageElectronics","ArmyStorageAmmunition"}, {"ArmyStorageOutfit","ArmyStorageGuns"}, {"ArmySurplusTools","ArmySurplusMisc","ArmyStorageElectronics"}},
    mechanic = {"mechanic", {"MechanicShelfTools","ArmySurplusTools"}, {"MechanicOutfit"}, {"MechanicShelfTools","MechanicShelfElectric","MechanicShelfWheels"}},
    kitchen = {"kitchen", {"ArmySurplusWater","KitchenCannedFood"}, {"ArmySurplusSnacks"}, {"KitchenDryFood","KitchenCannedFood"}},
    armysurplus = {"armysurplus", {"ArmySurplusTools","ArmySurplusWater","ArmySurplusBackpacks"}, {"ArmySurplusOutfit","ArmySurplusFootwear"}, {"ArmySurplusMisc","ArmySurplusHeadwear","ArmySurplusSnacks"}},
    outpost = {"security", {"ArmySurplusWater","ArmySurplusSnacks","ArmyStorageMedical"}, {"SecurityLockers","ArmyStorageGuns"}, {"ArmySurplusMisc","SecurityStorage"}},
    comms = {"office", {"ArmyStorageElectronics","ArmySurplusTools"}, {"LockerArmyBedroom"}, {"OfficeShelfSupplies","ArmyStorageElectronics"}},
}

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for k,v in pairs(value) do result[k] = copy(v) end
    return result
end

local function sparse(names)
    local pools = ProceduralDistributions.list
    local choices = {}
    for _,name in ipairs(names) do
        local source = pools[name]
        if source and source.items then
            local key = "FJ_" .. name
            local pool = copy(source)
            pool.rolls = 1
            pool.junk = nil
            for i = 2, #pool.items, 2 do
                if type(pool.items[i]) == "number" then pool.items[i] = pool.items[i] * 0.55 end
            end
            pools[key] = pool
            local limited = name == "ArmyStorageGuns" or name == "ArmyStorageAmmunition"
            table.insert(choices, { name = key, min = 0, max = limited and 1 or 99, weightChance = limited and 15 or 100 })
        else
            print("[Fort Juniper] Missing vanilla loot pool " .. name)
        end
    end
    if #choices == 0 then return { rolls = 0, items = {} } end
    return { procedural = true, procList = choices }
end

local function register()
    local rooms = Distributions[1]
    for suffix,profile in pairs(profiles) do
        local room = copy(rooms[profile[1]] or {})
        room.militarycrate = sparse(profile[2])
        room.militarylocker = sparse(profile[3])
        room.metal_shelves = sparse(profile[4])
        rooms["fj" .. suffix] = room
    end
end
Events.OnPreDistributionMerge.Add(register)

