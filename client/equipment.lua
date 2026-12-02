-- Handheld news gear: the camera, the microphone and the boom mic, and the camera's two overlays (news
-- lower third and film). The server decides who may pick gear up (job, duty, rate limit) and then sends
-- the same events qb-newsjob used: Cam:ToggleCam, Mic:ToggleMic and Mic:ToggleBMic.
-- The overlays are drawn by the page and only on this player's screen.

local GEAR = {
    cam = { model = 'prop_v_cam_01', dict = 'missfinale_c2mcs_1', clip = 'fin_c2_mcs_1_camman', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0), inVehicle = true },
    mic = { model = 'p_ing_microphonel_01', dict = 'missheistdocksprep1hold_cellphone', clip = 'hold_cellphone', bone = 60309, pos = vec3(0.055, 0.05, 0.0), rot = vec3(240.0, 0.0, 0.0) },
    bmic = { model = 'prop_v_bmike_01', dict = 'missfra1', clip = 'mcs2_crew_idle_m_boom', bone = 28422, pos = vec3(-0.08, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
}

local holding = nil   -- 'cam' | 'mic' | 'bmic'
local prop = nil
local filming = false -- a camera view is open
local editing = false -- the headline box is open
local headline = nil  -- the lower third's headline (this player's own)

local function putDown()
    local ped = PlayerPedId()
    if prop and DoesEntityExist(prop) then
        DetachEntity(prop, true, true)
        DeleteEntity(prop)
    end
    if holding then StopAnimTask(ped, GEAR[holding].dict, GEAR[holding].clip, 1.0) end
    prop, holding = nil, nil
    filming = false
end

local function pickUp(kind)
    local gear = GEAR[kind]
    local model = Util.LoadModel(gear.model)
    if not model or not Util.LoadAnimDict(gear.dict) then return end
    local ped = PlayerPedId()
    local here = GetEntityCoords(ped)
    prop = CreateObject(model, here.x, here.y, here.z - 5.0, true, true, false)
    SetModelAsNoLongerNeeded(model)
    AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, gear.bone), gear.pos.x, gear.pos.y, gear.pos.z,
        gear.rot.x, gear.rot.y, gear.rot.z, true, true, false, true, 0, true)
    TaskPlayAnim(ped, gear.dict, gear.clip, 8.0, -8.0, -1, 50, 0, false, false, false) -- 50 = upper body, loop
    holding = kind
    if kind == 'cam' then
        BeginTextCommandDisplayHelp('STRING')
        AddTextComponentSubstringPlayerName(Lang:t('info.cam_help'))
        EndTextCommandDisplayHelp(0, false, true, 5000)
    end
end

local function toggle(kind)
    if not IsReporter(true) then return end
    local was = holding
    putDown()
    if was ~= kind then pickUp(kind) end -- one piece of gear at a time
end

RegisterNetEvent('Cam:ToggleCam', function() toggle('cam') end)
RegisterNetEvent('Mic:ToggleMic', function() toggle('mic') end)
RegisterNetEvent('Mic:ToggleBMic', function() toggle('bmic') end)

-- put the gear down when leaving the job or going off duty
AddEventHandler('vanta-newsjob:client:JobChanged', function()
    if holding and not IsReporter(true) then putDown() end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if filming then RenderScriptCams(false, false, 0, true, false) ClearTimecycleModifier() end
    putDown()
end)

-- While holding gear: keep the animation going, no weapons, and drop it when it can't be held.
CreateThread(function()
    while true do
        if holding then
            local ped = PlayerPedId()
            local gear = GEAR[holding]
            local meta = (Core.Functions.GetPlayerData() or {}).metadata or {}
            if IsEntityDead(ped) or meta.ishandcuffed or meta.isdead or meta.inlaststand
                or (not gear.inVehicle and IsPedInAnyVehicle(ped, false)) or not DoesEntityExist(prop) then
                putDown()
            else
                if not IsEntityPlayingAnim(ped, gear.dict, gear.clip, 3) and Util.LoadAnimDict(gear.dict) then
                    TaskPlayAnim(ped, gear.dict, gear.clip, 8.0, -8.0, -1, 50, 0, false, false, false)
                end
                DisablePlayerFiring(PlayerId(), true)
                DisableControlAction(0, 25, true) -- aim
                DisableControlAction(0, 44, true) -- cover
                DisableControlAction(0, 37, true) -- weapon wheel
                SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true)
            end
            Wait(0)
        else
            Wait(250)
        end
    end
end)

-- ── Camera view ────────────────────────────────────────────────────────────

local C = Config.Camera
local fov = (C.FovMax + C.FovMin) * 0.5

local function hideHud()
    HideHelpTextThisFrame()
    HideHudAndRadarThisFrame()
    for _, id in ipairs({ 1, 2, 3, 4, 6, 7, 8, 9, 11, 12, 13, 15, 18, 19 }) do HideHudComponentThisFrame(id) end
end

local function turn(cam, zoom)
    local x, y = GetDisabledControlNormal(0, 220), GetDisabledControlNormal(0, 221)
    if x == 0.0 and y == 0.0 then return end
    local rot = GetCamRot(cam, 2)
    local z = rot.z + x * -1.0 * C.TurnSpeed * (zoom + 0.1)
    local pitch = math.max(math.min(20.0, rot.x + y * -1.0 * C.TurnSpeed * (zoom + 0.1)), -89.5)
    SetCamRot(cam, pitch, 0.0, z, 2)
end

local function zoom(cam, inVehicle)
    -- on foot the mouse wheel; in a vehicle the wheel is the radio, so the weapon-wheel scroll keys
    local zoomIn, zoomOut = 241, 242
    if inVehicle then zoomIn, zoomOut = 17, 16 end
    if IsControlJustPressed(0, zoomIn) then fov = math.max(fov - C.ZoomSpeed, C.FovMin) end
    if IsControlJustPressed(0, zoomOut) then fov = math.min(fov + C.ZoomSpeed, C.FovMax) end
    local current = GetCamFov(cam)
    if math.abs(fov - current) < 0.1 then fov = current end
    SetCamFov(cam, current + (fov - current) * 0.05)
end

local function clock()
    if GetResourceState('vanta-weathersync') == 'started' then
        local ok, h, m = pcall(function() return exports['vanta-weathersync']:getTime() end)
        if ok and h then return ('%02d:%02d'):format(h, m or 0) end
    end
    return ('%02d:%02d'):format(GetClockHours(), GetClockMinutes())
end

local function overlay(mode)
    Util.Ui('overlay', {
        show = mode ~= nil,
        mode = mode,
        clock = clock(),
        headline = headline or Lang:t('overlay.headline'),
        text = {
            brand = Lang:t('overlay.brand'), live = Lang:t('overlay.live'), rec = Lang:t('overlay.rec'),
            breaking = Lang:t('overlay.breaking'), ticker = Lang:t('overlay.ticker'),
            hint = Lang:t(mode == 'film' and 'overlay.hint_film' or 'overlay.hint_news'),
        },
    })
end

RegisterNUICallback('headline', function(data, cb)
    cb('ok')
    if type(data) == 'table' and type(data.text) == 'string' then
        local text = data.text:gsub('[%c]', ' '):gsub('^%s+', ''):gsub('%s+$', '')
        headline = text ~= '' and text:sub(1, C.HeadlineLength) or nil
    end
    editing = false
    SetNuiFocus(false, false)
    if filming then overlay('news') end
end)

local function editHeadline()
    editing = true
    SetNuiFocus(true, true)
    Util.Ui('headline', {
        show = true, value = headline or '', max = C.HeadlineLength,
        text = { title = Lang:t('overlay.edit_title'), save = Lang:t('overlay.save'), cancel = Lang:t('overlay.cancel') },
    })
end

local function film(mode)
    filming = true
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    local heading = GetEntityHeading(ped)
    local cam = CreateCam('DEFAULT_SCRIPTED_FLY_CAMERA', true)
    AttachCamToEntity(cam, ped, 0.0, 0.0, 1.0, true)
    SetCamRot(cam, 2.0, 1.0, heading, 2)
    SetCamFov(cam, fov)
    RenderScriptCams(true, false, 0, true, false)
    SetTimecycleModifier('default')
    SetTimecycleModifierStrength(0.3)
    overlay(mode)

    local nextClock = GetGameTimer() + 1000
    while filming and holding == 'cam' and not IsEntityDead(ped) and GetVehiclePedIsIn(ped, false) == vehicle do
        if not editing then
            if IsControlJustPressed(0, 177) then -- backspace
                PlaySoundFrontend(-1, 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET', false)
                break
            end
            if mode == 'news' and IsControlJustPressed(0, 47) then editHeadline() end -- G
            local zoomValue = (1.0 / (C.FovMax - C.FovMin)) * (fov - C.FovMin)
            turn(cam, zoomValue)
            zoom(cam, vehicle ~= 0)
            -- on foot the reporter turns with the camera
            if vehicle == 0 then SetEntityHeading(ped, GetCamRot(cam, 2).z) end
        end
        hideHud()
        if GetGameTimer() > nextClock then
            nextClock = GetGameTimer() + 1000
            Util.Ui('clock', { clock = clock() })
        end
        Wait(0)
    end

    if editing then
        editing = false
        SetNuiFocus(false, false)
        Util.Ui('headline', { show = false })
    end
    filming = false
    overlay(nil)
    ClearTimecycleModifier()
    fov = (C.FovMax + C.FovMin) * 0.5
    RenderScriptCams(false, false, 0, true, false)
    DestroyCam(cam, false)
end

-- E: news view (lower third), M: film view (letterbox)
CreateThread(function()
    while true do
        if holding == 'cam' and not filming then
            if IsControlJustReleased(1, 38) then film('news')
            elseif IsControlJustReleased(1, 244) then film('film') end
            Wait(0)
        else
            Wait(250)
        end
    end
end)
