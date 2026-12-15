-- Native parking stall distributions. The game handles spawning and persistence.
-- Keep these pools private to Fort Juniper so no other map gets our weights.
require "VehicleZoneDefinition"

local active = getActivatedMods()
local function enabled(id)
    return active:contains(id) or active:contains("\\" .. id)
end

local function pool(name, rate, choices)
    local vehicles = {}
    for id, weight in pairs(choices) do
        vehicles[id] = {index = -1, spawnChance = weight}
    end
    VehicleZoneDistribution[name] = {
        vehicles = vehicles,
        specialCar = false,
        chanceToSpawnNormal = 0,
        chanceToSpawnSpecial = 0,
        chanceToSpawnBurnt = 0,
        spawnRate = rate,
        chanceToSpawnKey = 45,
        randomAngle = false,
    }
end

local patrol = {
    ["Base.PickUpVan_Camo"] = 75,
    ["Base.OffRoad"] = 25,
}
if enabled("92amgeneralM998") then
    patrol["Base.PickUpVan_Camo"] = 20
    patrol["Base.92amgeneralM998"] = 55
end
pool("fjpatrol", 42, patrol)

local cargo = {
    ["Base.PickUpTruck_Camo"] = 80,
    ["Base.StepVan"] = 20,
}
if enabled("83amgeneralM923") then
    cargo["Base.PickUpTruck_Camo"] = 25
    cargo["Base.83amgeneralM923"] = 55
end
pool("fjcargo", 38, cargo)

pool("fjmedic", 45, {
    ["Base.VanAmbulance"] = 80,
    ["Base.PickUpVan_Camo"] = 20,
})
