-- Only seed original map objects during first generation. Never clear inventories.
if isClient() then return end
local sites = {
    [132987]=2,
    [132988]=2,
    [132999]=1,
    [133000]=1,
    [133243]=1,
    [133499]=1,
    [134267]=1,
    [134524]=2,
    [134533]=1,
    [134780]=1,
    [134781]=1,
    [135040]=1,
    [135041]=1,
    [136572]=1,
    [136828]=1,
    [136832]=1,
    [137088]=1,
    [138880]=1,
    [139136]=1,
    [139137]=1,
    [139904]=1,
    [140160]=1,
    [140248]=1,
    [140504]=1,
    [144274]=1,
    [144530]=1,
    [227025]=1,
    [227281]=1,
    [34234]=1,
    [34490]=1,
    [166127]=1,
    [166128]=1,
    [166383]=1,
    [166384]=1,
    [167152]=1,
    [167408]=1,
    [167595]=1,
    [167851]=1,
    [173446]=1,
    [173459]=1,
    [173702]=1,
    [173715]=1,
    [182175]=1,
    [182431]=1,
    [184991]=1,
    [185247]=1,
    [188581]=1,
    [188837]=1,
    [189349]=1,
    [189605]=1,
}
local kits = {
    {"Hammer","Screwdriver","Pliers","Saw"},
    {"Wrench","PipeWrench","LugWrench","TirePump"},
    {"HandTorch","Screwdriver","Pliers","Wrench"},
    {"Screwdriver","Saw","WeldingMask","Hammer"}
}
local stock = {
    {"NailsBox","ScrewsBox","Glue","Twine","DuctTape"},
    {"DuctTape","Wire","Rope","Tarp","Battery"},
    {"Battery","Wire","DuctTape","Twine","ScrewsBox"},
    {"Bandage","AlcoholWipes","Disinfectant","Soap2","Thread","Needle"}
}
local function seed(obj)
    local square = obj:getSquare()
    if not square then return end
    local x,y,z = square:getX()-4864,square:getY()-6656,square:getZ()
    if x<0 or x>=256 or y<0 or y>=256 or z < -2 or z > 1 then return end
    local mask = sites[(z+2)*65536+x*256+y]
    if not mask or (mask==1 and obj:getSprite():getName()=="carpentry_01_17") then return end
    local box = obj:getContainer()
    if not box or box:getType()~="crate" or box:isExplored() or not box:getItems():isEmpty() then return end
    local k = ZombRand(#kits)+1
    local tools,goods = kits[k],stock[k]
    local function add(id) box:AddItem("Base."..id) end
    add(tools[ZombRand(#tools)+1])
    local start = ZombRand(#goods)
    for i=0,1+ZombRand(3) do add(goods[1+(start+i)%#goods]) end
    box:setExplored(true)
end
MapObjects.OnNewWithSprite("carpentry_01_16",seed,5)
MapObjects.OnNewWithSprite("carpentry_01_17",seed,5)


-- Place reading material on the two vanilla low table surfaces.
local function loungeMagazines(obj)
    local sq = obj:getSquare()
    if not sq or sq:getX() ~= 5060 or (sq:getZ() ~= 1 and sq:getZ() ~= 2) then return end
    local y = sq:getY()
    if y ~= 6826 and y ~= 6827 then return end
    local height = obj:getSurfaceOffsetNoTable() / 96
    if y == 6826 then
        sq:SpawnWorldInventoryItem("Base.Magazine", 0.42, 0.61, height)
    else
        sq:SpawnWorldInventoryItem("Base.Magazine", 0.33, 0.25, height)
        sq:SpawnWorldInventoryItem("Base.Magazine", 0.65, 0.56, height)
    end
end
MapObjects.OnNewWithSprite("furniture_tables_low_01_1", loungeMagazines, 5)
MapObjects.OnNewWithSprite("furniture_tables_low_01_0", loungeMagazines, 5)

-- B1 recreation room, north-facing oak shelves along the south wall.
local recBooks = {
    [4986] = {"Book_Military", "Book_MilitaryHistory", "Paperback_MilitaryHistory", "Magazine_Military"},
    [4987] = {"BookFirstAid1", "BookFirstAid2", "BookCarpentry1", "Magazine"},
    [4988] = {"BookMechanic1", "BookElectrician1", "BookMechanic2", "Magazine_Military"},
    [4989] = {"Paperback_Military", "Book_MilitaryHistory", "Magazine_Military", "Magazine"},
}
MapObjects.OnNewWithSprite("furniture_shelving_01_43", function(obj)
    local sq = obj:getSquare()
    if not sq or sq:getZ() ~= -1 or sq:getY() ~= 6858 then return end
    local items = recBooks[sq:getX()]
    if not items then return end
    local box = obj:getContainer()
    if not box or box:getType() ~= "shelves" or box:isExplored() or not box:getItems():isEmpty() then return end
    for i = 1, #items do box:AddItem("Base." .. items[i]) end
    box:setExplored(true)
end, 5)
