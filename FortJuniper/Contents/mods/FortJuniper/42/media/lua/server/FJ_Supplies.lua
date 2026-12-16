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
    [166129]=1,
    [166130]=1,
    [166385]=1,
    [166386]=1,
    [167154]=1,
    [167410]=1,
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

