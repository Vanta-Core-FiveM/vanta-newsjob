-- vanta-newsjob server. Decides who may take out a news van or helicopter (job, duty, grade, distance to the
-- garage, cooldown), spawns it, gives the keys and fills the van's trunk with gear, stores it again, and lets
-- on-duty reporters pick up the camera and microphones. Clients only ask.

Core = exports['vanta-core']:GetCoreObject()
AddEventHandler('Vanta:Server:UpdateObject', function() Core = exports['vanta-core']:GetCoreObject() end)

News = {} -- the functions below, also used by tools/test_server.lua

local function notify(src, key, kind) Core.Functions.Notify(src, Lang:t(key), kind) end
local function now() return GetGameTimer() end

local function started(name) return GetResourceState(name) == 'started' end
local function inventoryName()
    local name = Core.Config and Core.Config.Integrations and Core.Config.Integrations.Inventory or 'vanta-inventory'
    return started(name) and name or nil
end
local function keysResource()
    for _, name in ipairs({ 'vanta-vehiclekeys', 'qb-vehiclekeys' }) do
        if started(name) then return name end
    end
end

local function coordsOf(src)
    local ped = GetPlayerPed(src)
    return ped ~= 0 and GetEntityCoords(ped) or nil
end

local function distance(a, b)
    if not a or not b then return math.huge end
    return #(vector3(a.x, a.y, a.z) - vector3(b.x, b.y, b.z))
end

--- Whether this player is a reporter (and on duty, when needDuty).
function News.IsReporter(src, needDuty)
    local Player = Core.Functions.GetPlayer(src)
    local job = Player and Player.PlayerData.job
    if not job or job.name ~= Config.Job then return false end
    return not needDuty or job.onduty == true
end

local function gradeOf(src)
    local job = Core.Functions.GetPlayer(src).PlayerData.job
    return tonumber(job.grade and job.grade.level) or 0
end

local lastAction = {}
local function rateLimit(src, kind, seconds)
    local t = lastAction[src] or {}
    if t[kind] and now() - t[kind] < seconds * 1000 then return false end
    t[kind] = now()
    lastAction[src] = t
    return true
end

-- ── Vehicles ───────────────────────────────────────────────────────────────

local spawned = {} -- [vehicle entity] = { owner = src, plate = 'WZNW1234', kind = 'vehicle'|'heli' }
local active = {}  -- [src] = vehicle entity: each reporter has at most one news vehicle out

--- The vehicles of a garage this player's grade allows, as { model = { label, livery } }.
local function allowed(kind, grade)
    local garage = Config.Garages[kind]
    local list = {}
    for _, v in ipairs(garage and garage.vehicles or {}) do
        if grade >= (v.grade or 0) then list[v.model] = v end
    end
    return list
end

--- Checks job, duty and distance for a garage. Returns the garage or nil (and tells the player why).
local function atGarage(src, kind)
    local garage = type(kind) == 'string' and Config.Garages[kind]
    if not garage then return nil end
    if not News.IsReporter(src) then return notify(src, 'error.not_reporter', 'error') end
    if not News.IsReporter(src, true) then return notify(src, 'error.off_duty', 'error') end
    if distance(coordsOf(src), garage.coords) > Config.GarageDistance then return notify(src, 'error.too_far', 'error') end
    return garage
end

local function trunkOf(plate) return 'trunk-' .. plate end

--- Removes a news vehicle: deletes it, takes the owner's keys back and empties its trunk, so the gear in it
--- can't pile up by taking vans out again and again.
local function removeVehicle(veh)
    local info = spawned[veh]
    if not info then return end
    spawned[veh] = nil
    if active[info.owner] == veh then active[info.owner] = nil end
    if DoesEntityExist(veh) then DeleteEntity(veh) end
    local keys = keysResource()
    if keys then pcall(function() exports[keys]:RemoveKeys(info.owner, info.plate) end) end
    local inv = inventoryName()
    if inv then
        pcall(function()
            exports[inv]:ClearStash(trunkOf(info.plate))
            exports[inv]:RemoveInventory(trunkOf(info.plate))
        end)
    end
end

local function newPlate()
    for _ = 1, 20 do
        local plate = Config.PlatePrefix .. tostring(math.random(1000, 9999))
        local taken = false
        for _, info in pairs(spawned) do
            if info.plate == plate then taken = true break end
        end
        if not taken then return plate end
    end
    return Config.PlatePrefix .. tostring(math.random(1000, 9999))
end

local gearGiven = {} -- [citizenid] = os.time() of the last van that came with gear

--- Puts the gear in a fresh van's trunk, skipping anything the reporter already carries. Only once per
--- Config.GearRefill minutes per character, so taking vans out over and over doesn't farm cameras.
local function fillTrunk(src, plate)
    local inv = inventoryName()
    if not inv then return false end
    local cid = Core.Functions.GetPlayer(src).PlayerData.citizenid
    if gearGiven[cid] and os.time() - gearGiven[cid] < Config.GearRefill * 60 then return false end
    local trunk = trunkOf(plate)
    local added = false
    pcall(function()
        exports[inv]:ClearStash(trunk) -- a plate can repeat; never hand out what an old van left behind
        exports[inv]:CreateInventory(trunk, { label = 'Trunk ' .. plate, slots = Config.TrunkSize.slots, maxweight = Config.TrunkSize.maxweight })
        for slot, item in ipairs(Config.VehicleItems) do
            if not exports[inv]:HasItem(src, item.name) then
                added = exports[inv]:AddItem(trunk, item.name, item.amount or 1, slot, {}, 'vanta-newsjob:van') or added
            end
        end
    end)
    if added then gearGiven[cid] = os.time() end
    return added
end

--- Spawns a garage vehicle for a reporter. Returns { netId, livery } or nil.
function News.TakeVehicle(src, kind, model)
    if type(model) ~= 'string' then return nil end
    local garage = atGarage(src, kind)
    if not garage then return nil end
    local choice = allowed(kind, gradeOf(src))[model]
    if not choice then return nil end
    if not rateLimit(src, 'vehicle', Config.VehicleCooldown) then return notify(src, 'error.slow_down', 'error') end

    -- one news vehicle per reporter: the old one goes back to the garage
    if active[src] then
        removeVehicle(active[src])
        notify(src, 'info.replaced', 'primary')
    end

    local veh = Core.Functions.SpawnVehicle(src, choice.model, garage.coords, true)
    if not veh or veh == 0 or not DoesEntityExist(veh) then return notify(src, 'error.spawn_failed', 'error') end
    local plate = newPlate()
    SetVehicleNumberPlateText(veh, plate)
    spawned[veh] = { owner = src, plate = plate, kind = kind }
    active[src] = veh

    -- keys come from the server (vanta-vehiclekeys refuses keys a client asks for on its own)
    local keys = keysResource()
    if keys then pcall(function() exports[keys]:GiveKeys(src, plate) end) end

    if garage.trunkItems and fillTrunk(src, plate) then notify(src, 'success.gear_in_trunk', 'success') end
    return { netId = NetworkGetNetworkIdFromEntity(veh), livery = choice.livery }
end

--- Stores the news vehicle the reporter is driving, at a garage of the same kind.
function News.StoreVehicle(src)
    local ped = GetPlayerPed(src)
    if ped == 0 then return false end
    local veh = GetVehiclePedIsIn(ped, false)
    local info = veh ~= 0 and spawned[veh]
    if not info then
        notify(src, 'error.not_news_vehicle', 'error')
        return false
    end
    if GetPedInVehicleSeat(veh, -1) ~= ped then
        notify(src, 'error.not_driver', 'error')
        return false
    end
    if not rateLimit(src, 'store', 2) or not atGarage(src, info.kind) then return false end
    removeVehicle(veh)
    notify(src, 'success.stored', 'success')
    return true
end

Core.Functions.CreateCallback('vanta-newsjob:server:Garage', function(source, cb, kind)
    if not rateLimit(source, 'garage', 1) or not atGarage(source, kind) then return cb(nil) end
    local list = {}
    for _, v in ipairs(Config.Garages[kind].vehicles) do
        if gradeOf(source) >= (v.grade or 0) then list[#list + 1] = { model = v.model, label = v.label } end
    end
    cb(list)
end)

Core.Functions.CreateCallback('vanta-newsjob:server:TakeVehicle', function(source, cb, kind, model)
    cb(News.TakeVehicle(source, kind, model))
end)

RegisterNetEvent('vanta-newsjob:server:StoreVehicle', function()
    News.StoreVehicle(source)
end)

-- ── Gear: camera, microphone, boom mic ─────────────────────────────────────

local GEAR = {
    newscam = { event = 'Cam:ToggleCam', help = 'info.cmd_cam' },
    newsmic = { event = 'Mic:ToggleMic', help = 'info.cmd_mic' },
    newsbmic = { event = 'Mic:ToggleBMic', help = 'info.cmd_bmic' },
}

--- Picks up or puts down a piece of gear, for an on-duty reporter. The client events are the ones
--- qb-newsjob used, so anything that listened for them still works.
function News.UseGear(src, name)
    local gear = GEAR[name]
    if not gear then return false end
    if not News.IsReporter(src) then
        notify(src, 'error.not_reporter', 'error')
        return false
    end
    if not News.IsReporter(src, true) then
        notify(src, 'error.off_duty', 'error')
        return false
    end
    if not rateLimit(src, 'gear', Config.UseCooldown) then return false end
    TriggerClientEvent(gear.event, src)
    return true
end

if Config.UseableItems then
    for name in pairs(GEAR) do
        Core.Functions.CreateUseableItem(name, function(source) News.UseGear(source, name) end)
    end
else
    for name, gear in pairs(GEAR) do
        Core.Commands.Add(name, Lang:t(gear.help), {}, false, function(source) News.UseGear(source, name) end, 'user')
    end
end

-- ── Cleanup and exports ────────────────────────────────────────────────────

AddEventHandler('playerDropped', function()
    local src = source
    local veh = active[src]
    -- leave a van someone else is driving; otherwise don't litter the street with empty ones
    if veh and (not DoesEntityExist(veh) or GetPedInVehicleSeat(veh, -1) == 0) then removeVehicle(veh) end
    for v, info in pairs(spawned) do
        if info.owner == src then spawned[v] = nil end
    end
    active[src], lastAction[src] = nil, nil
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for veh in pairs(spawned) do
        if DoesEntityExist(veh) then DeleteEntity(veh) end
    end
end)

-- For vanta-phone and others: whether someone may speak for Weazel News right now.
exports('IsReporter', function(src, needDuty) return News.IsReporter(src, needDuty) end)
exports('CanPublish', function(src) return News.IsReporter(src, true) end)
exports('IsNewsVehicle', function(veh) return spawned[veh] ~= nil end)
