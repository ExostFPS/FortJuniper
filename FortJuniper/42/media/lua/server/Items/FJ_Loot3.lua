-- Local B42 room tables. All choices refer to vanilla ProceduralDistributions.
local profiles = {
  -- Parent / military crate / military locker / metal shelves
  security={"security",{"SecurityStorage","ArmyStorageElectronics"},{"SecurityLockers","ArmyBunkerLockers"},{"SecurityStorage","OfficeShelfSupplies"}},
  office={"office",{"OfficeShelfSupplies","ArmyStorageElectronics"},{"LockerArmyBedroom"},{"OfficeShelfSupplies","ArmySurplusLiterature"}},
  armytent={"armytent",{"ArmySurplusBackpacks","ArmySurplusFootwear","ArmyBunkerStorage"},{"LockerArmyBedroom","ArmyBunkerLockers"},{"ArmySurplusOutfit","ArmySurplusHeadwear","ArmySurplusSnacks"}},
  medicalstorage={"medicalstorage",{"ArmyStorageMedical","ArmyBunkerMedical","MedicalStorageTools"},{"HospitalLockers","MedicalStorageOutfit"},{"MedicalStorageDrugs","MedicalClinicTools","MedicalStorageTools"}},
  armystorage={"armystorage",{"ArmyStorageAmmunition","ArmyStorageGuns","ArmySurplusCases"},{"ArmyStorageGuns","ArmyBunkerLockers"},{"ArmyStorageAmmunition","ArmySurplusAmmoBoxes","ArmyStorageOutfit"}},
  issue={"armystorage",{"ArmyStorageOutfit","ArmySurplusBackpacks","ArmySurplusCases"},{"ArmyStorageOutfit","ArmyBunkerLockers"},{"ArmySurplusTools","ArmySurplusMisc","ArmySurplusFootwear"}},
  mechanic={"mechanic",{"ArmyHangarMechanics","ArmyHangarTools","MechanicTools"},{"MechanicOutfit","ArmyHangarOutfit"},{"MechanicShelfTools","MechanicShelfBrakes","MechanicShelfElectric","MechanicShelfWheels","MechanicShelfSuspension"}},
  kitchen={"kitchen",{"ArmyBunkerKitchen","KitchenCannedFood","ArmySurplusWater"},{"ArmySurplusSnacks"},{"KitchenDryFood","KitchenCannedFood","ArmyBunkerKitchen"}},
  armysurplus={"armysurplus",{"ArmyBunkerStorage","ArmySurplusWater","ArmySurplusBackpacks"},{"ArmySurplusOutfit","ArmySurplusFootwear"},{"ArmySurplusMisc","ArmySurplusHeadwear","ArmySurplusTools"}},
  outpost={"security",{"ArmyStorageAmmunition","ArmyStorageMedical","ArmyStorageElectronics"},{"ArmyStorageGuns","SecurityLockers"},{"ArmySurplusWater","SecurityStorage"}},
  comms={"office",{"ArmyStorageElectronics","ElectronicStoreHAMRadio"},{"ArmyBunkerLockers"},{"ElectronicStoreHAMRadio","RadioFactoryComponents","ArmyStorageElectronics"}},
  bunker={"armystorage",{"ArmyBunkerStorage","ArmySurplusWater","ArmyStorageMedical"},{"ArmyBunkerLockers"},{"ArmyBunkerStorage","ArmySurplusSnacks","ArmySurplusTools"}},
}
local function clone(t)
  if type(t)~="table" then return t end
  local copy={}
  for k,v in pairs(t) do copy[k]=clone(v) end
  return copy
end
local function pool(names)
  local choices={}
  for _,n in ipairs(names) do
    local base=ProceduralDistributions.list[n]
    if base and base.items then
      local id="FJ_"..n
      local p=clone(base)
      p.rolls=math.max(4,base.rolls or 0)
      ProceduralDistributions.list[id]=p
      table.insert(choices,{name=id,min=0,max=99,weightChance=100})
    else
      print("[Fort Juniper] Missing pool "..n)
    end
  end
  if #choices==0 then return {rolls=0,items={}} end
  return {procedural=true,procList=choices}
end
Events.OnPreDistributionMerge.Add(function()
  local rooms=Distributions[1]
  for suffix,p in pairs(profiles) do
    local r=clone(rooms[p[1]] or {})
    r.militarycrate=pool(p[2])
    r.militarylocker=pool(p[3])
    r.metal_shelves=pool(p[4])
    if suffix=="mechanic" then r.toolcabinet=pool({"ArmyHangarTools","MechanicTools","GarageMechanics"}) end
    if suffix=="armytent" then r.locker=pool({"LockerArmyBedroom","ArmySurplusOutfit"}) end
    if suffix=="medicalstorage" then r.medicine=pool({"MedicalCabinet","MedicalStorageDrugs"}) end
    if suffix=="comms" then r.desk=pool({"ArmyStorageElectronics","OfficeDesk"}) end
    if suffix=="kitchen" then r.counter=pool({"KitchenCannedFood","KitchenDishes","KitchenPots","ArmyBunkerKitchen"}) end
    rooms["fj"..suffix]=r
  end
end)

