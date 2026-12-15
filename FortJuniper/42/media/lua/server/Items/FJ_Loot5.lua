-- Fort Juniper: server-side room profiles. Keep live B42 list names so
-- VFExpansion1 and other mods can finish their own post-merge injections.
local profiles = {
  -- Parent / military crate / military locker / metal shelves
  lab={"laboratory",{"ScienceMisc","TestingLab","MedicalStorageTools"},{"LaboratoryLockers","MedicalStorageOutfit"},{"LaboratoryBooks","ScienceMisc","TestingLab","MedicalOfficeBooks"}},
  isolation={"medicalstorage",{"HospitalRoomCleaning","MedicalClinicTools","ArmyBunkerMedical"},{"HospitalLockers","MedicalClinicOutfit"},{"HospitalRoomShelves","MedicalStorageDrugs","HospitalRoomCounter"}},
  security={"security",{"SecurityStorage","ArmyStorageElectronics"},{"SecurityLockers","ArmyBunkerLockers"},{"SecurityStorage","OfficeShelfSupplies"}},
  office={"office",{"OfficeShelfSupplies","ArmyStorageElectronics"},{"LockerArmyBedroom"},{"OfficeShelfSupplies","ArmySurplusLiterature","OfficeDrawers"}},
  armytent={"armytent",{"ArmySurplusBackpacks","ArmySurplusFootwear","ArmyBunkerStorage"},{"LockerArmyBedroom","ArmyBunkerLockers"},{"ArmySurplusOutfit","ArmySurplusHeadwear","ArmySurplusSnacks","GigamartBreakfast"}},
  medicalstorage={"medicalstorage",{"ArmyStorageMedical","ArmyBunkerMedical","MedicalStorageTools"},{"HospitalLockers","MedicalStorageOutfit"},{"MedicalStorageDrugs","MedicalClinicTools","MedicalStorageTools"}},
  armystorage={"armystorage",{"ArmyStorageAmmunition","ArmyStorageGuns","ArmySurplusCases","GunStoreBodyArmor"},{"ArmyStorageGuns","ArmyBunkerLockers","SWATStorageGuns"},{"ArmyStorageAmmunition","ArmySurplusAmmoBoxes","ArmyStorageGuns","GunStoreAccessories","ArmyStorageOutfit","ArmySurplusHeadwear"}},
  issue={"armystorage",{"ArmyStorageOutfit","ArmySurplusHeadwear","ArmySurplusBackpacks","ArmySurplusCases","GunStoreBodyArmor"},{"ArmyStorageOutfit","ArmySurplusHeadwear","ArmyBunkerLockers"},{"ArmySurplusTools","ArmySurplusMisc","ArmySurplusCots","ArmySurplusFootwear"}},
  mechanic={"mechanic",{"ArmyHangarMechanics","ArmyHangarTools","MechanicTools"},{"MechanicOutfit","ArmyHangarOutfit"},{"MechanicShelfTools","MechanicShelfBrakes","MechanicShelfElectric","MechanicShelfWheels","MechanicShelfSuspension","MechanicShelfBooks","MechanicShelfMisc"}},
  kitchen={"kitchen",{"ArmyBunkerKitchen","KitchenCannedFood","ArmySurplusWater"},{"ArmySurplusSnacks","GigamartBreakfast"},{"KitchenDryFood","KitchenCannedFood","ArmyBunkerKitchen"}},
  armysurplus={"armysurplus",{"ArmyBunkerStorage","ArmySurplusWater","ArmySurplusBackpacks"},{"ArmySurplusOutfit","ArmySurplusFootwear"},{"ArmySurplusMisc","ArmySurplusCots","ArmySurplusHeadwear","ArmySurplusTools"}},
  outpost={"security",{"ArmyStorageAmmunition","ArmyStorageMedical","ArmyStorageElectronics"},{"ArmyStorageGuns","SecurityLockers"},{"ArmySurplusWater","SecurityStorage","SecurityDesk"}},
  comms={"office",{"ArmyStorageElectronics","ElectronicStoreHAMRadio"},{"ArmyBunkerLockers"},{"ElectronicStoreHAMRadio","RadioFactoryComponents","ElectronicStoreComputers","ArmyStorageElectronics"}},
  bunker={"armystorage",{"ArmyBunkerStorage","ArmySurplusWater","ArmyStorageMedical"},{"ArmyBunkerLockers"},{"ArmyBunkerStorage","ArmySurplusSnacks","GigamartBreakfast","ArmySurplusTools"}},
}
local function clone(t)
  if type(t)~="table" then return t end
  local copy={}
  for k,v in pairs(t) do copy[k]=clone(v) end
  return copy
end
local live={
  ArmyStorageGuns=true,ArmyStorageAmmunition=true,ArmyBunkerStorage=true,
  ArmyBunkerLockers=true,LockerArmyBedroom=true,SecurityLockers=true,
  SecurityStorage=true,SWATStorageGuns=true,GunStoreAccessories=true
}
local function pool(names)
  local choices={}
  for _,n in ipairs(names) do
    local base=ProceduralDistributions.list[n]
    if base and base.items then
      local id=n
      -- Never snapshot a VFE target, even if another mod changes its roll count.
      if (base.rolls or 0)<4 and not live[n] then
        id="FJ_"..n
        local p=clone(base)
        p.rolls=4
        ProceduralDistributions.list[id]=p
      end
      table.insert(choices,{name=id,min=0,max=99,weightChance=100})
    else
      print("[Fort Juniper] Missing pool "..n)
    end
  end
  if #choices==0 then return {rolls=0,items={}} end
  return {procedural=true,procList=choices}
end
Events.OnPreDistributionMerge.Add(function()
  -- VFE prepends a table containing cases. Locate the base room table
  -- independently of its position in the merge stack.
  local rooms=SuburbsDistributions
  for _,t in ipairs(Distributions) do
    if t.armystorage and t.medicalstorage and t.laboratory and t.office then rooms=t break end
  end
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
    if suffix=="lab" or suffix=="isolation" then
      r.medicine=pool({"MedicalCabinet","MedicalStorageDrugs"})
      r.fridge=pool({"FridgeMedical","HospitalRoomFridge"})
      r.counter=pool(suffix=="lab" and {"TestingLab","ScienceMisc","MedicalOfficeCounter"} or {"HospitalRoomCounter","MedicalClinicTools"})
      r.locker=pool(suffix=="lab" and {"LaboratoryLockers"} or {"HospitalLockers"})
      r.desk=pool({"MedicalOfficeDesk","MedicalOfficeBooks"})
    end
    if suffix=="medicalstorage" then r.counter=pool({"MedicalOfficeCounter","MedicalClinicDrugs"}) end
    if suffix=="office" then r.desk=pool({"OfficeDesk","OfficeDeskStressed","OfficeDeskSecretary"}) end
    if suffix=="security" or suffix=="outpost" then r.desk=pool({"SecurityDesk","ArmyStorageElectronics"}) end
    if suffix=="armystorage" then r.locker=pool({"ArmyStorageGuns","ArmyBunkerLockers"}) end
    if suffix=="mechanic" then r.counter=pool({"MechanicTools","MechanicShelfBooks"}) end
    rooms["fj"..suffix]=r
  end
end)

