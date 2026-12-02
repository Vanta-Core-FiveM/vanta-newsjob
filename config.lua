Config = {}

-- vanta-target interactions (on by default; `setr UseTarget false` in server.cfg for [E] prompts)
Config.UseTarget = GetConvar('UseTarget', 'true') ~= 'false' and GetResourceState('vanta-target') ~= 'missing'

Config.Job = 'reporter'              -- the Weazel News job (vanta-core/shared/jobs.lua)
Config.UseableItems = true           -- false: /newscam, /newsmic and /newsbmic instead of the items

-- ── Server checks ──────────────────────────────────────────────────────────
Config.GarageDistance = 10.0         -- how close to a garage spot you must be to take out or store a vehicle
Config.VehicleCooldown = 10          -- seconds between taking out vehicles
Config.UseCooldown = 1               -- seconds between picking up / putting down gear
Config.PlatePrefix = 'WZNW'          -- plates are this + 4 digits (8 characters, like every GTA plate)

-- ── Places ─────────────────────────────────────────────────────────────────
Config.Locations = {
    main = vector4(-597.89, -929.95, 24.0, 271.5),     -- street door of the Weazel News building
    inside = vector4(-77.46, -833.77, 243.38, 67.5),   -- the newsroom (you arrive here; also where you go on / off duty)
    outside = vector4(-598.25, -929.86, 23.86, 86.5),  -- where you come out
}

Config.Blip = { sprite = 225, colour = 1, scale = 0.6 } -- shown to reporters at the vehicle garage

-- Garages. `grade` is the lowest job grade that can take the vehicle. `livery` is set on the vehicle.
Config.Garages = {
    vehicle = {
        coords = vector4(-552.24, -925.61, 23.86, 242.5),
        trunkItems = true, -- the van comes with the gear below in its trunk (needs vanta-inventory)
        vehicles = {
            { model = 'rumpo', label = 'Rumpo', livery = 2, grade = 0 },
        },
    },
    heli = {
        coords = vector4(-583.08, -930.55, 36.83, 89.26),
        vehicles = {
            { model = 'frogger', label = 'Frogger', grade = 0 },
            { model = 'conada', label = 'Conada', livery = 5, grade = 0 },
        },
    },
}

-- Put in the van's trunk when it's taken out (skipped for anything the reporter already carries)
Config.VehicleItems = {
    { name = 'newscam', amount = 1 },
    { name = 'newsmic', amount = 1 },
    { name = 'newsbmic', amount = 1 },
}
Config.TrunkSize = { slots = 30, maxweight = 120000 }
Config.GearRefill = 30 -- minutes before the same character's next van comes with gear again

-- ── Camera ─────────────────────────────────────────────────────────────────
Config.Camera = {
    FovMax = 70.0,
    FovMin = 5.0,
    ZoomSpeed = 10.0,
    TurnSpeed = 8.0,
    HeadlineLength = 80, -- characters a reporter can type into the lower third
}
