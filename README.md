# vanta-newsjob

The Weazel News job for [Vanta Core](https://github.com/Vanta-Core-FiveM/vanta-core). Forked from qb-newsjob.

- **Duty:** reporters (`reporter` job) sign on and off in the newsroom. The building's street door takes anyone up
  to the newsroom and back.
- **News van and helicopter:** on-duty reporters take a Rumpo from the garage or a Frogger / Conada from the
  helipad, in the Weazel livery, with keys. The van comes with a camera, a microphone and a boom mic in its trunk.
  Drive back to the spot to store it. Each reporter has one vehicle out at a time; taking another returns the first.
- **Gear:** use the `newscam`, `newsmic` or `newsbmic` item (or `/newscam`, `/newsmic`, `/newsbmic` with
  `Config.UseableItems = false`) to pick it up or put it down. One piece at a time; it's put down when you're
  downed, cuffed, go off duty or (mic and boom mic) get in a vehicle.
- **Camera views:** holding the camera, **E** opens the news view (LIVE badge, clock, BREAKING NEWS lower third
  and a ticker) and **M** the film view (letterbox and REC). Scroll to zoom, **G** to type your own headline,
  **Backspace** to leave. The overlays are drawn by the Vanta UI and only on the camera operator's screen.
- **Publishing:** stories are written in the Weazel News app of
  [vanta-phone](https://github.com/Vanta-Core-FiveM/vanta-phone), where only reporters can post. This resource
  exports `CanPublish(src)` for it (see below).

Menus and overlays use the Vanta UI. No qb-menu, PolyZone, LegacyFuel or scaleforms needed.

## Requirements

- [vanta-core](https://github.com/Vanta-Core-FiveM/vanta-core) (the `reporter` job and the three items are in its
  shared files)

### Optional

- [vanta-inventory](https://github.com/Vanta-Core-FiveM/vanta-inventory): the van's trunk gear. Without it the
  van comes empty.
- [vanta-vehiclekeys](https://github.com/Vanta-Core-FiveM/vanta-vehiclekeys) (or qb-vehiclekeys): keys to the van
  and helicopter, given by the server.
- [vanta-target](https://github.com/Vanta-Core-FiveM/vanta-target): the door, newsroom and garages use target.
  Without it, or with `setr UseTarget false`, they use [E] prompts.
- [vanta-weathersync](https://github.com/Vanta-Core-FiveM/vanta-weathersync): the clock in the camera views.
- A fuel resource (LegacyFuel, cdn-fuel, ps-fuel or qb-fuel): vehicles come out full.

## Installation

Put this folder in your `resources` directory and add, after `vanta-core`:

```cfg
ensure vanta-newsjob
```

It also answers to the `qb-newsjob` name. Settings are in `config.lua`: places, garages (each vehicle with the
lowest grade that may take it and its livery), the trunk gear, cooldowns and the camera.

### For other resources

```lua
exports['vanta-newsjob']:IsReporter(source, needDuty) -- a reporter (and on duty, when needDuty)
exports['vanta-newsjob']:CanPublish(source)           -- an on-duty reporter: may speak for Weazel News now
exports['vanta-newsjob']:IsNewsVehicle(vehicle)       -- a van or helicopter this resource spawned
```

The server still sends the qb-newsjob client events `Cam:ToggleCam`, `Mic:ToggleMic` and `Mic:ToggleBMic` after
its checks, so anything listening for them keeps working.

## Security

The server decides everything that matters; a client can only ask.

- **Vehicles:** the server checks the job, that you're on duty, your grade, that you're within
  `Config.GarageDistance` of that garage, and a cooldown. It picks the model from its own garage list (the client
  only names one, which must be on the list), spawns it at the garage spot, makes the plate and gives the keys.
- **Storing:** only a vehicle this resource spawned, only from the driver's seat, only at its own kind of garage,
  and only by an on-duty reporter. The keys are taken back and the trunk emptied.
- **Trunk gear:** added by the server when it spawns the van, skipping anything you already carry, and at most once
  every `Config.GearRefill` minutes per character.
- **Gear:** the items (or commands) check the job, duty and a short cooldown on the server.

### Changes from qb-newsjob

- **Any reporter could fill any trunk with cameras and microphones, as often as they liked:**
  `qb-newsjob:server:addVehicleItems` took the plate from the client and added the gear to that trunk every time
  it was called, with no duty, distance or cooldown check. Gone; the server fills the van's trunk itself when it
  spawns it, once.
- **The garage spawned whatever the client asked for, wherever it asked:** the van and helicopter came from the
  client-side `QBCore:Server:SpawnVehicle` callback, with the model and coordinates sent by the client; the job,
  grade and distance checks were only on the client. (Vanta Core makes that callback admin-only, so the qb garage
  didn't work at all.) Now a server callback checks job, duty, grade, distance and cooldown and spawns from its own list.
- The plate was made on the client and the keys were claimed with the client event `vehiclekeys:client:SetOwner`.
  The server now sets the plate and gives the keys.
- Storing deleted any vehicle you were in whose plate your client remembered; now the server checks it's a news
  vehicle you're driving at the garage.
- The gear items and commands didn't check duty and had no cooldown.
- Fixed: a new blip was added every time the job data changed (and never removed when you left the job);
  `LegacyFuel` was required (a script error without it); the anim calls with a number for the dictionary; the
  camera's anim dictionary wasn't loaded before first use; the camera turned the reporter to face north when it
  opened; the news view's scaleform calls weren't closed properly; garages only worked for grades 0 to 4 exactly;
  props were left behind when the resource stopped; the Dutch locale's off-colour ticker.
- Replaced: qb-menu with a Vanta UI menu, the security-camera and breaking-news scaleforms with Vanta UI overlays
  (with a headline you can type), the per-frame 3D text and markers with target or [E] prompts (`lib/zones.lua`).
- Removed the unused `camera:Activate` event.

## Testing

```sh
lua tools/test_server.lua
```

Runs the server code against fake natives (126 checks: the old trunk and spawn holes, the garage list and every
check on taking out and storing vehicles, plates, keys, trunk gear and its refill time, grades, one vehicle per
reporter, the gear items and commands, the exports, cleanup when a reporter leaves, the client files compiling and
every text key existing). `node --check html/app.js` checks the page's script; open `html/index.html?news`,
`?film`, `?headline` or `?menu` in a browser to see sample screens.

## Credits

Based on qb-newsjob by Kakarot and the QBCore Framework team; their history is kept in this repository's git log.

## License

GPL-3.0, like qb-newsjob (see LICENSE).
