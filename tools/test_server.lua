-- Tests for vanta-newsjob's server, run with stock Lua 5.4 against fake natives and a fake Vanta Core.
-- Usage (from the repo root): lua tools/test_server.lua
local failures, passes = 0, 0
local realPrint = print
local function check(name, cond, detail)
    if cond then passes = passes + 1 else
        failures = failures + 1
        realPrint('FAIL ' .. name .. (detail ~= nil and (': ' .. tostring(detail)) or ''))
    end
end
print = function() end

local function loadFile(path)
    local f = assert(io.open(path, 'rb'))
    local src = f:read('a'):gsub('`([^`\n]*)`', "joaat('%1')"):gsub('([%w_%.%[%]\'"]+)%s*([%+%-%*/])=%s*', '%1 = %1 %2 ')
    f:close()
    assert(load(src, '@' .. path, 't', _G))()
end

-- ── natives ──
local V = {}
V.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V) end
V.__len = function(v) return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z) end
function vector3(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end
function vector4(x, y, z, w) return setmetatable({ x = x, y = y, z = z, w = w }, V) end
function joaat(s) local h = 0 for i = 1, #s do h = (h * 31 + s:lower():byte(i)) % 4294967296 end return h end
local now = 0
function GetGameTimer() return now end
function CreateThread() end
function SetTimeout(_, fn) fn() end
function GetConvar(_, d) return d end
function GetCurrentResourceName() return 'vanta-newsjob' end
local nextPlate = 1000
math.random = function(a, b)
    if a == 1000 and b == 9999 then nextPlate = nextPlate + 1 return nextPlate end
    return a or 0.0
end

local ents = {}
local nextEnt = 100
function DoesEntityExist(e) return ents[e] ~= nil end
function GetEntityCoords(e) return ents[e].coords end
function DeleteEntity(e) ents[e] = nil end
function NetworkGetNetworkIdFromEntity(e) return e + 5000 end
function SetVehicleNumberPlateText(e, plate) ents[e].plate = plate end
function GetVehiclePedIsIn(ped) for id, e in pairs(ents) do if e.type == 2 then for _, p in pairs(e.seats) do if p == ped then return id end end end end return 0 end
function GetPedInVehicleSeat(e, seat) return ents[e].seats[seat] or 0 end

local online = {}
function GetPlayers() local l = {} for id in pairs(online) do l[#l + 1] = tostring(id) end return l end
function GetPlayerPed(id) id = tonumber(id) return online[id] and (1000 + id) or 0 end

local sent = {}
function TriggerClientEvent(name, target, ...) sent[#sent + 1] = { name = name, target = target, args = { ... } } end
function TriggerEvent() end
local net, handlers = {}, {}
function RegisterNetEvent(name, fn) net[name] = fn end
function AddEventHandler(name, fn) handlers[name] = fn end
local resources = { ['vanta-inventory'] = 'started', ['vanta-vehiclekeys'] = 'started' }
function GetResourceState(name) return resources[name] or 'missing' end

-- ── fake core, inventory and keys ──
local players, callbacks, commands, notes, usable = {}, {}, {}, {}, {}
local items = {}  -- [src] = { name = count }
local stashes = {} -- [identifier] = { [slot] = { name, amount } }
local keys = {}   -- [src] = { [plate] = true }
local inventory = {
    HasItem = function(_, src, name) return (items[src] or {})[name] ~= nil and items[src][name] > 0 end,
    CreateInventory = function(_, id) stashes[id] = stashes[id] or {} end,
    AddItem = function(_, id, name, amount, slot)
        if type(id) ~= 'string' or not stashes[id] then return false end
        stashes[id][slot] = { name = name, amount = amount }
        return true
    end,
    ClearStash = function(_, id) if stashes[id] then stashes[id] = {} end end,
    RemoveInventory = function(_, id) stashes[id] = nil end,
}
local vehiclekeys = {
    GiveKeys = function(_, src, plate) keys[src] = keys[src] or {} keys[src][plate] = true return true end,
    RemoveKeys = function(_, src, plate) if keys[src] then keys[src][plate] = nil end end,
}
local Core = { Functions = {}, Commands = {}, Config = { Integrations = { Inventory = 'vanta-inventory' } }, Shared = { Items = {} } }
function Core.Functions.GetPlayer(id) return players[id] end
function Core.Functions.Notify(id, text, kind) notes[#notes + 1] = { id = id, text = text, kind = kind } end
function Core.Functions.CreateCallback(name, fn) callbacks[name] = fn end
function Core.Functions.CreateUseableItem(name, fn) usable[name] = fn end
function Core.Commands.Add(name, _, _, _, fn, perm) commands[name] = { fn = fn, perm = perm } end
local spawnCalls = {}
function Core.Functions.SpawnVehicle(src, model, coords, warp)
    nextEnt = nextEnt + 1
    ents[nextEnt] = { type = 2, model = model, coords = vector3(coords.x, coords.y, coords.z), seats = { [-1] = warp and GetPlayerPed(src) or nil } }
    spawnCalls[#spawnCalls + 1] = { src = src, model = model, coords = coords }
    return nextEnt
end
exports = setmetatable({}, {
    __call = function(_, name, fn) _G['export_' .. name] = fn end,
    __index = function(_, name)
        if name == 'vanta-core' then return { GetCoreObject = function() return Core end } end
        if name == 'vanta-inventory' then return inventory end
        if name == 'vanta-vehiclekeys' then return vehiclekeys end
    end,
})

local function join(id, pos, job)
    online[id] = true
    local p = { PlayerData = { citizenid = 'C' .. id, metadata = {}, job = job or { name = 'unemployed', onduty = false, grade = { level = 0 } } }, Functions = {} }
    players[id] = p
    ents[1000 + id] = { type = 1, coords = pos }
    items[id] = {}
    return p
end
local function reporter(onduty, grade) return { name = 'reporter', onduty = onduty, grade = { level = grade or 0 } } end

local function from(src, name, ...) _G.source = src net[name](...) _G.source = nil end
local function call(name, src, ...)
    local r = 'no reply'
    callbacks[name](src, function(v) r = v end, ...)
    return r
end
local function take(src, kind, model) return call('vanta-newsjob:server:TakeVehicle', src, kind, model) end
local function lastNote(id) for i = #notes, 1, -1 do if notes[i].id == id then return notes[i].text end end end
local function sentTo(id, name) local n = 0 for _, s in ipairs(sent) do if s.target == id and s.name == name then n = n + 1 end end return n end
local function count(t) local n = 0 for _ in pairs(t or {}) do n = n + 1 end return n end
local function walk(id, pos) ents[1000 + id].coords = pos end
local function seat(veh, id) ents[veh].seats[-1] = id and (1000 + id) or nil end

loadFile('../vanta-core/shared/locale.lua')
loadFile('locales/en.lua')
loadFile('config.lua')
loadFile('server/main.lua')

local G = Config.Garages
local VAN = vector3(G.vehicle.coords.x, G.vehicle.coords.y, G.vehicle.coords.z)
local PAD = vector3(G.heli.coords.x, G.heli.coords.y, G.heli.coords.z)
local FAR = vector3(0, 0, 0)

join(1, VAN, reporter(true))         -- on-duty reporter at the van garage
join(2, VAN)                         -- a civilian at the van garage
join(3, VAN, reporter(false))        -- an off-duty reporter
join(4, FAR, reporter(true))         -- an on-duty reporter across the map
join(5, PAD, reporter(true))         -- an on-duty reporter at the helipad

-- ── the old holes ──
check('the old addVehicleItems event is gone (qb filled any trunk you had keys to, as often as you liked)',
    net['qb-newsjob:server:addVehicleItems'] == nil)
check('no client-chosen vehicle spawning (qb used QBCore:Server:SpawnVehicle with the model and coords from the client)',
    callbacks['QBCore:Server:SpawnVehicle'] == nil)

-- ── garage menu ──
check('a civilian gets no garage list', call('vanta-newsjob:server:Garage', 2, 'vehicle') == nil and lastNote(2) == Lang:t('error.not_reporter'))
now = now + 5000
check('an off-duty reporter gets none', call('vanta-newsjob:server:Garage', 3, 'vehicle') == nil and lastNote(3) == Lang:t('error.off_duty'))
check('nor one across the map', call('vanta-newsjob:server:Garage', 4, 'vehicle') == nil and lastNote(4) == Lang:t('error.too_far'))
local list = call('vanta-newsjob:server:Garage', 1, 'vehicle')
check('an on-duty reporter at the garage gets the list', type(list) == 'table' and list[1] and list[1].model == 'rumpo')
check('a made-up garage is refused', call('vanta-newsjob:server:Garage', 1, 'boat') == nil)
now = now + 5000
local helis = call('vanta-newsjob:server:Garage', 5, 'heli')
check('the helipad lists the helicopters', type(helis) == 'table' and #helis == 2)

-- ── taking vehicles out ──
check('a civilian can\'t take a van', take(2, 'vehicle', 'rumpo') == nil and #spawnCalls == 0)
check('an off-duty reporter can\'t', take(3, 'vehicle', 'rumpo') == nil and #spawnCalls == 0)
check('nor from across the map', take(4, 'vehicle', 'rumpo') == nil and #spawnCalls == 0)
check('a model that isn\'t in the garage is refused', take(1, 'vehicle', 'rhino') == nil and #spawnCalls == 0)
check('a helicopter can\'t be taken from the van garage', take(1, 'vehicle', 'frogger') == nil and #spawnCalls == 0)
check('a model that isn\'t a string is refused', take(1, 'vehicle', { model = 'rumpo' }) == nil and #spawnCalls == 0)
check('nor a garage that isn\'t a string', take(1, { coords = FAR }, 'rumpo') == nil and #spawnCalls == 0)

local r = take(1, 'vehicle', 'rumpo')
local van = spawnCalls[1] and nextEnt
check('a van for an on-duty reporter at the garage', type(r) == 'table' and r.netId == van + 5000 and r.livery == 2)
check('spawned by the server at the garage spot, not where the client said', spawnCalls[1] and spawnCalls[1].coords == G.vehicle.coords)
local plate = ents[van] and ents[van].plate
check('with a server-made 8-character plate', plate and #plate == 8 and plate:sub(1, 4) == Config.PlatePrefix)
check('keys from the server', keys[1] and keys[1][plate])
local trunk = stashes['trunk-' .. plate]
check('the gear is in the trunk', trunk and trunk[1].name == 'newscam' and trunk[2].name == 'newsmic' and trunk[3].name == 'newsbmic')
check('and the reporter is told', lastNote(1) == Lang:t('success.gear_in_trunk'))

check('taking another one right away is refused (cooldown)', take(1, 'vehicle', 'rumpo') == nil and #spawnCalls == 1)

-- a second van returns the first one and empties its trunk
now = now + Config.VehicleCooldown * 1000
r = take(1, 'vehicle', 'rumpo')
local van2 = nextEnt
local plate2 = ents[van2].plate
check('a second van returns the first', r and not ents[van] and ents[van2])
check('the first van\'s trunk is emptied and its keys taken back', stashes['trunk-' .. plate] == nil and not keys[1][plate])
check('a second van soon after comes without gear (no farming cameras)', count(stashes['trunk-' .. plate2]) == 0)
check('plates don\'t repeat while the vans are out', plate2 ~= plate)

-- gear the reporter already carries isn't added again, once the refill time has passed
local realTime = os.time
os.time = function() return realTime() + Config.GearRefill * 60 + 1 end
items[5].newscam = 1
now = now + 5000
take(5, 'heli', 'conada')
local heli = nextEnt
check('helicopters come without trunk gear', count(stashes['trunk-' .. ents[heli].plate]) == 0 and spawnCalls[#spawnCalls].model == 'conada')
G.heli.trunkItems = true
now = now + Config.VehicleCooldown * 1000
take(5, 'heli', 'frogger')
local heliTrunk = stashes['trunk-' .. ents[nextEnt].plate]
check('gear already carried isn\'t added again', heliTrunk and heliTrunk[1] == nil and heliTrunk[2] and heliTrunk[2].name == 'newsmic')
G.heli.trunkItems = nil
os.time = realTime
heli = nextEnt

-- ── grades ──
G.vehicle.vehicles[#G.vehicle.vehicles + 1] = { model = 'burrito3', label = 'Burrito', grade = 2 }
join(6, VAN, reporter(true, 0))
check('a vehicle above your grade isn\'t listed', #call('vanta-newsjob:server:Garage', 6, 'vehicle') == 1)
check('nor can it be taken', take(6, 'vehicle', 'burrito3') == nil)
players[6].PlayerData.job.grade.level = 2
now = now + Config.VehicleCooldown * 1000
check('at that grade it can', take(6, 'vehicle', 'burrito3') ~= nil)
table.remove(G.vehicle.vehicles)

-- ── storing ──
from(2, 'vanta-newsjob:server:StoreVehicle')
check('storing on foot does nothing', ents[van2] ~= nil and lastNote(2) == Lang:t('error.not_news_vehicle'))
nextEnt = nextEnt + 1
local other = nextEnt
ents[other] = { type = 2, plate = 'CIVCAR01', coords = VAN, seats = { [-1] = 1002 } }
from(2, 'vanta-newsjob:server:StoreVehicle')
check('a car that isn\'t a news vehicle can\'t be stored (deleted)', ents[other] ~= nil)
ents[other] = nil
ents[van2].seats[0] = 1002
from(2, 'vanta-newsjob:server:StoreVehicle')
check('a passenger can\'t store it', ents[van2] ~= nil and lastNote(2) == Lang:t('error.not_driver'))
ents[van2].seats[0] = nil
seat(van2, 2)
now = now + 5000
from(2, 'vanta-newsjob:server:StoreVehicle')
check('a civilian driving it can\'t store it', ents[van2] ~= nil)
seat(van2, 1)
walk(1, FAR)
now = now + 5000
from(1, 'vanta-newsjob:server:StoreVehicle')
check('nor away from the garage', ents[van2] ~= nil and lastNote(1) == Lang:t('error.too_far'))
walk(1, PAD)
now = now + 5000
from(1, 'vanta-newsjob:server:StoreVehicle')
check('nor a van at the helipad', ents[van2] ~= nil)
walk(1, VAN)
now = now + 5000
from(1, 'vanta-newsjob:server:StoreVehicle')
check('the driver stores it at the garage', ents[van2] == nil and lastNote(1) == Lang:t('success.stored'))
check('and the keys and trunk go with it', not keys[1][plate2] and stashes['trunk-' .. plate2] == nil)

-- ── gear ──
local function use(src, name) usable[name](src, { name = name }) end
check('the items are usable on the server', usable.newscam and usable.newsmic and usable.newsbmic)
use(2, 'newscam')
check('a civilian can\'t pick up the camera', sentTo(2, 'Cam:ToggleCam') == 0)
use(3, 'newscam')
check('nor an off-duty reporter', sentTo(3, 'Cam:ToggleCam') == 0 and lastNote(3) == Lang:t('error.off_duty'))
use(1, 'newscam')
check('an on-duty reporter can', sentTo(1, 'Cam:ToggleCam') == 1)
use(1, 'newsmic')
check('but not spam it', sentTo(1, 'Mic:ToggleMic') == 0)
now = now + Config.UseCooldown * 1000
use(1, 'newsmic')
now = now + Config.UseCooldown * 1000
use(1, 'newsbmic')
check('the microphones', sentTo(1, 'Mic:ToggleMic') == 1 and sentTo(1, 'Mic:ToggleBMic') == 1)

-- the command version (Config.UseableItems = false) goes through the same checks
Config.UseableItems = false
loadFile('server/main.lua')
check('commands when items are off', commands.newscam and commands.newsmic and commands.newsbmic and commands.newscam.perm == 'user')
commands.newscam.fn(2, {})
check('/newscam refuses civilians', sentTo(2, 'Cam:ToggleCam') == 0)
now = now + 5000
commands.newscam.fn(1, {})
check('/newscam works for an on-duty reporter', sentTo(1, 'Cam:ToggleCam') == 2)
Config.UseableItems = true

-- ── exports and cleanup ──
check('IsReporter export', _G.export_IsReporter(1) and _G.export_IsReporter(3) and not _G.export_IsReporter(2))
check('CanPublish only on duty', _G.export_CanPublish(1) and not _G.export_CanPublish(3) and not _G.export_CanPublish(2))

-- the reloaded server starts with no vehicles; take one, then leave the game
now = now + 60000
take(1, 'vehicle', 'rumpo')
local left = nextEnt
check('IsNewsVehicle export', _G.export_IsNewsVehicle(left) and not _G.export_IsNewsVehicle(other))
seat(left, nil)
_G.source = 1
handlers.playerDropped()
_G.source = nil
check('an empty van is removed when its reporter leaves', ents[left] == nil)
now = now + 60000
take(5, 'heli', 'frogger')
local flown = nextEnt
seat(flown, 4)
_G.source = 5
handlers.playerDropped()
_G.source = nil
check('but not while someone else is flying it', ents[flown] ~= nil)

-- ── without vanta-inventory or keys the vehicles still work ──
resources['vanta-inventory'], resources['vanta-vehiclekeys'] = nil, nil
now = now + 60000
check('no inventory or keys resource: still spawns', take(1, 'vehicle', 'rumpo') ~= nil)
resources['vanta-inventory'], resources['vanta-vehiclekeys'] = 'started', 'started'

-- ── the client files and locales at least compile ──
for _, file in ipairs({ 'lib/client.lua', 'lib/zones.lua', 'client/main.lua', 'client/equipment.lua', 'fxmanifest.lua',
    'locales/de.lua', 'locales/es.lua', 'locales/fr.lua', 'locales/nl.lua', 'locales/pt-br.lua' }) do
    local f = assert(io.open(file, 'rb'))
    local src = f:read('a'):gsub('`([^`\n]*)`', "joaat('%1')")
    f:close()
    local ok, err = load(src, '@' .. file, 't', {})
    check(file .. ' compiles', ok ~= nil, err)
end

-- ── every text key exists ──
for _, file in ipairs({ 'server/main.lua', 'client/main.lua', 'client/equipment.lua' }) do
    local f = assert(io.open(file, 'rb'))
    local src = f:read('a')
    f:close()
    for key in src:gmatch("Lang:t%('([%w_%.]+)'") do
        if key:sub(-1) ~= '.' then check('English has ' .. key, Lang:t(key) ~= key) end
    end
    for key in src:gmatch("'([%w]+%.[%w_]+)'") do
        if key:match('^error%.') or key:match('^success%.') or key:match('^info%.') or key:match('^text%.') or key:match('^overlay%.') then
            check('English has ' .. key, Lang:t(key) ~= key)
        end
    end
end

realPrint(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
