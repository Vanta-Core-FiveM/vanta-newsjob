-- The Weazel News job: duty, the blip, the building's door, and the van and helicopter garages.
-- Vehicles are spawned by the server (it checks the job, duty, grade and distance); menus are drawn by
-- the page (no qb-menu).

PlayerJob = {}
local blip = nil

--- Whether the local player is a reporter (and on duty, when needDuty). The server checks again.
function IsReporter(needDuty)
    return PlayerJob.name == Config.Job and (not needDuty or PlayerJob.onduty == true)
end

local function updateBlip()
    if IsReporter() and not blip then
        local c = Config.Garages.vehicle.coords
        blip = AddBlipForCoord(c.x, c.y, c.z)
        SetBlipSprite(blip, Config.Blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Config.Blip.scale)
        SetBlipAsShortRange(blip, true)
        SetBlipColour(blip, Config.Blip.colour)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(Lang:t('text.blip'))
        EndTextCommandSetBlipName(blip)
    elseif not IsReporter() and blip then
        RemoveBlip(blip)
        blip = nil
    end
end

local function setJob(job)
    PlayerJob = job or {}
    updateBlip()
    TriggerEvent('vanta-newsjob:client:JobChanged')
end

local function refreshJob()
    local data = Core.Functions.GetPlayerData() or {}
    setJob(data.job)
end

RegisterNetEvent('Vanta:Client:OnPlayerLoaded', function() SetTimeout(1000, refreshJob) end)
RegisterNetEvent('Vanta:Client:OnPlayerUnload', function() setJob({}) end)
RegisterNetEvent('Vanta:Client:OnJobUpdate', function(job) setJob(job) end)
RegisterNetEvent('Vanta:Client:SetDuty', function(duty)
    PlayerJob.onduty = duty == true
    TriggerEvent('vanta-newsjob:client:JobChanged')
end)
AddEventHandler('onClientResourceStart', function(resource)
    if resource == GetCurrentResourceName() and LocalPlayer.state.isLoggedIn then refreshJob() end
end)

-- ── Menus (drawn by the page) ──────────────────────────────────────────────

local menuCallback = nil

local function openMenu(title, items, onSelect)
    menuCallback = onSelect
    SetNuiFocus(true, true)
    Util.Ui('menu', { show = true, title = title, items = items })
end

local function closeMenu()
    menuCallback = nil
    SetNuiFocus(false, false)
    Util.Ui('menu', { show = false })
end

RegisterNUICallback('menuSelect', function(data, cb)
    local fn = menuCallback
    closeMenu()
    cb('ok')
    if fn and type(data) == 'table' and tonumber(data.index) then CreateThread(function() fn(tonumber(data.index)) end) end
end)

RegisterNUICallback('menuClose', function(_, cb)
    closeMenu()
    cb('ok')
end)

-- ── Vehicles ───────────────────────────────────────────────────────────────

local function setupVehicle(result)
    local timeout = GetGameTimer() + 5000
    while not NetworkDoesNetworkIdExist(result.netId) and GetGameTimer() < timeout do Wait(10) end
    local veh = NetToVeh(result.netId)
    if veh == 0 then return end
    SetEntityAsMissionEntity(veh, true, true)
    for _, fuel in ipairs({ 'vanta-fuel', 'LegacyFuel', 'cdn-fuel', 'ps-fuel', 'qb-fuel' }) do
        if GetResourceState(fuel) == 'started' then
            pcall(function() exports[fuel]:SetFuel(veh, 100.0) end)
            break
        end
    end
    if result.livery then
        -- vehicles without regular liveries use mod liveries, which count from 0
        local livery = GetVehicleLiveryCount(veh) < 0 and result.livery - 1 or result.livery
        Core.Functions.SetVehicleProperties(veh, { modLivery = livery })
    end
    SetVehicleEngineOn(veh, true, true, false)
end

local function storeOrOpen(kind)
    if IsPedInAnyVehicle(PlayerPedId(), false) then
        return TriggerServerEvent('vanta-newsjob:server:StoreVehicle')
    end
    local list = Core.Functions.TriggerCallback('vanta-newsjob:server:Garage', kind)
    if not list then return end
    local items = {}
    for i, v in ipairs(list) do items[i] = { label = v.label, sub = v.model } end
    openMenu(Lang:t(kind == 'heli' and 'text.helicopters' or 'text.vehicles'), items, function(index)
        local choice = list[index]
        if not choice then return end
        local result = Core.Functions.TriggerCallback('vanta-newsjob:server:TakeVehicle', kind, choice.model)
        if type(result) == 'table' and result.netId then setupVehicle(result) end
    end)
end

-- ── The building's door ────────────────────────────────────────────────────

local function teleport(coords)
    local ped = PlayerPedId()
    DoScreenFadeOut(500)
    while not IsScreenFadedOut() do Wait(10) end
    SetEntityCoords(ped, coords.x, coords.y, coords.z, false, false, false, false)
    SetEntityHeading(ped, coords.w)
    Wait(100)
    DoScreenFadeIn(1000)
end

local function toggleDuty() TriggerServerEvent('Vanta:ToggleDuty') end

-- ── Zones ──────────────────────────────────────────────────────────────────

local prompt = nil -- { e = fn, g = fn|nil } while standing in an [E] zone

CreateThread(function()
    while true do
        if prompt then
            if IsControlJustReleased(0, 38) then CreateThread(prompt.e) end
            if prompt.g and IsReporter() and IsControlJustReleased(0, 47) then CreateThread(prompt.g) end
            Wait(0)
        else
            Wait(250)
        end
    end
end)

--- [E] prompt fallback (UseTarget off). who: 'all' | 'reporter' | 'duty'
local function zone(center, size, who, textFn, onE, onG)
    local allowed = function()
        return who == 'all' or IsReporter(who == 'duty')
    end
    Zones.AddBox(center, size, size, { minZ = center.z - 2, maxZ = center.z + 2 }, function()
        if not allowed() then return end
        prompt = { e = onE, g = onG }
        exports['vanta-core']:DrawText(textFn(), 'left')
    end, function()
        prompt = nil
        exports['vanta-core']:HideText()
    end)
end

local function target(name, center, size, options, distance)
    local list = {}
    for i, o in ipairs(options) do
        list[i] = {
            icon = o.icon,
            label = o.label,
            action = function() CreateThread(o.action) end,
            canInteract = function()
                return (o.who == 'all' or IsReporter(o.who == 'duty')) and (o.inVehicle == nil or o.inVehicle == IsPedInAnyVehicle(PlayerPedId(), false))
            end,
        }
    end
    exports['vanta-target']:AddBoxZone(name, vector3(center.x, center.y, center.z), size, size,
        { name = name, heading = center.w or 0.0, minZ = center.z - 2, maxZ = center.z + 2 },
        { options = list, distance = distance or 2.0 })
end

CreateThread(function()
    if Config.UseTarget then while GetResourceState('vanta-target') ~= 'started' do Wait(100) end end -- target points need it running
    local L = Config.Locations
    local enter = function() teleport(L.inside) end
    local leave = function() teleport(L.outside) end
    local van = function() storeOrOpen('vehicle') end
    local heli = function() storeOrOpen('heli') end
    local vanSpot, heliSpot = Config.Garages.vehicle.coords, Config.Garages.heli.coords

    if Config.UseTarget then
        target('vanta_news_door', L.main, 1.5, { { icon = 'fas fa-door-open', label = Lang:t('text.enter'), action = enter, who = 'all' } })
        target('vanta_news_inside', L.inside, 1.5, {
            { icon = 'fas fa-door-open', label = Lang:t('text.go_outside'), action = leave, who = 'all' },
            { icon = 'fas fa-clipboard', label = Lang:t('text.duty'), action = toggleDuty, who = 'reporter' },
        })
        -- garage spots: target the spot on foot to take one out, or from the driver's seat to store it
        target('vanta_news_garage', vanSpot, 5.0, {
            { icon = 'fas fa-van-shuttle', label = Lang:t('text.take_vehicle'), action = van, who = 'duty', inVehicle = false },
            { icon = 'fas fa-square-parking', label = Lang:t('text.store'), action = van, who = 'duty', inVehicle = true },
        }, 4.0)
        target('vanta_news_heli', heliSpot, 5.0, {
            { icon = 'fas fa-helicopter', label = Lang:t('text.take_heli'), action = heli, who = 'duty', inVehicle = false },
            { icon = 'fas fa-square-parking', label = Lang:t('text.store'), action = heli, who = 'duty', inVehicle = true },
        }, 4.0)
    else
        zone(L.main, 1.5, 'all', function() return Lang:t('text.enter_button') end, enter)
        zone(L.inside, 1.5, 'all', function()
            return Lang:t(IsReporter() and 'text.inside_duty_button' or 'text.inside_button')
        end, leave, toggleDuty)
        local garageText = function(key)
            return function() return Lang:t(IsPedInAnyVehicle(PlayerPedId(), false) and 'text.store_button' or key) end
        end
        zone(vanSpot, 5.0, 'duty', garageText('text.vehicle_button'), van)
        zone(heliSpot, 5.0, 'duty', garageText('text.heli_button'), heli)
    end
end)
