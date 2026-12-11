# PawnGuard

PawnGuard is a server-side Pawn anti-cheat for open.mp gamemodes, written by **TripleN**. Version **2.0.1-openmp** has 16 built-in detection codes for movement, combat, money, weapons and connections. Another 37 code slots are available for gamemode-specific checks. Players use their usual SA-MP-compatible client.

To install it, copy `PawnGuard.inc` to the compiler's include directory, add `#include <PawnGuard>` after `#include <open.mp>` in your gamemode, and rebuild the gamemode AMX. [Download the include](./PawnGuard.inc)

[Requirements](#requirements) · [Installation](#installation) · [Gamemode integration](#gamemode-integration) · [Detection codes](#detection-codes) · [Configuration](#configuration) · [Testing](#testing) · [Troubleshooting](#troubleshooting)

## Requirements

| Where | What to install | Purpose |
| --- | --- | --- |
| Build machine | Community Pawn compiler and the complete open.mp include directory | `pawncc` compiles the gamemode. `open.mp.inc` loads the SDK's Pawn types, natives, callbacks and standard libraries. Verified with compiler versions 3.10.10 and 3.10.11. |
| Build machine | `PawnGuard.inc` from this repository | This standalone file contains the full library. It can be copied into a project by itself. |
| Game server | open.mp server with its matching stock `components/` directory | Runs the compiled AMX and supplies the game APIs. The integration test used open.mp 1.4.0.2783 on Windows. |
| Optional | ColAndreas or an existing gamemode collision query | Supplies the elevation of the surface under the player for terrain-aware flight checks. See [Optional ground detection](#optional-ground-detection). |

Get the server and matching SDK from the open.mp distribution. Keep `open.mp.inc` together with its companion includes. The stock PawnGuard installation uses the two includes shown below and can run with an empty `pawn.legacy_plugins` list. [open.mp releases](https://github.com/openmultiplayer/open.mp/releases) · [open.mp standard library](https://github.com/openmultiplayer/omp-stdlib)

### Server components

Use the stock component bundle for your server version and OS. Windows packages use `.dll` files and Linux packages use `.so` files. On Windows, the demo gamemode, regression gamemode and live NPC integration test all ran with the seven stock components listed below.

| Component or server facility | How it is used |
| --- | --- |
| `Pawn` and open.mp core/player services | Load the AMX, deliver callbacks and provide player state, money, weapons, messages, logging, kicks and bans. |
| `Classes` | Provides spawn information. PawnGuard reads the class loadout to authorize the weapons and ammo a player spawns with. |
| `Vehicles` | Provides vehicle velocity, model and towing data for driver movement checks. |
| `Objects` | Provides object-related natives used to recognize a player surfing a mapped or player-specific object. |
| `LegacyNetwork` | Accepts SA-MP-compatible client connections and delivers player synchronization. Shot callbacks also depend on the server's lag compensation setting, `game.lag_compensation_mode`. |
| `Console` | Provides server console/RCON facilities. The default staff predicate is `IsPlayerAdmin`. |
| `Timers` | Used during verification to schedule callbacks. PawnGuard's own cooldowns and grace windows use tick counts inside callbacks. |

PawnGuard is compiled **into your gamemode**. Deploy the resulting AMX in `gamemodes/`. A database or logging plugin is an application dependency only when your own logging callback uses one.

## Installation

1. Copy `PawnGuard.inc` into the **include directory of the compiler you actually run**. A stock open.mp layout commonly uses `qawno/include/`. A project using `pawno` may use `pawno/include/` instead. Preserve the capitalization of `PawnGuard.inc` on Linux.
2. In the main gamemode, include `<open.mp>`, define any `AC_` configuration overrides, then include `<PawnGuard>` **before your gamemode callbacks**. Projects that previously renamed the library to `anticheat.inc` can replace their old include line with `#include <PawnGuard>`.
3. Build your existing gamemode or use the small example below. Copy its AMX to the server, select that gamemode in `config.json`, and restart or reload it.

A combined compiler and server installation uses this layout.

```text
openmp/
  config.json
  components/                    stock runtime components for this OS
  qawno/
    include/
      open.mp.inc                supplied with the complete SDK
      PawnGuard.inc              copied from this repository
  gamemodes/
    guard_demo.pwn               gamemode source on the build machine
    guard_demo.amx               compiled script loaded by the server
```

### Minimal playable gamemode

Save this as `gamemodes/guard_demo.pwn`. On an existing server, keep your own game classes and initialization code.

```pawn
#include <open.mp>
#include <PawnGuard>

main() {}

public OnGameModeInit()
{
    SetGameModeText("PawnGuard demo");
    AddPlayerClass(0, 1958.38, 1343.16, 15.37, 270.0,
        WEAPON_FIST, 0, WEAPON_FIST, 0, WEAPON_FIST, 0);
    return 1;
}
```

From the server root on Windows, using the stock directory layout, compile with PowerShell.

```powershell
.\qawno\pawncc.exe .\gamemodes\guard_demo.pwn "-iqawno/include" "-ogamemodes/guard_demo.amx"
```

On Linux, run this from the server root with `pawncc` on your `PATH`.

```sh
pawncc gamemodes/guard_demo.pwn -iqawno/include -ogamemodes/guard_demo.amx
```

In `config.json`, merge this setting into the existing `pawn` object. For a production gamemode, use its actual AMX basename. Other gamemode components and plugins keep their own configuration. [open.mp server configuration](https://open.mp/docs/server/config.json)

```json
{
  "pawn": {
    "main_scripts": ["guard_demo 1"]
  }
}
```

The first successful initialization prints this line in the server log. `53 codes` counts both built-in and reserved slots.

```text
[AC] PawnGuard v2.0.1-openmp ready (53 codes).
```

## Gamemode integration

| Server action | PawnGuard call | Behavior |
| --- | --- | --- |
| Pay a player or charge a fee | `AC_GivePlayerMoney(playerid, amount)` | Accepts positive payments and negative debits. Positive grants are limited by both the per-grant maximum and the remaining balance allowance. A successful call may award a smaller amount than requested. |
| Clear a balance | `AC_ResetPlayerMoney(playerid)` | Resets the wallet and updates the tracked balance when the native succeeds. |
| Give a weapon or more ammo | `AC_GivePlayerWeapon(playerid, weaponid, ammo)` | Grants the weapon, clamps the grant to the allowed range and tracks its slot. The tracker allows for carried ammo when replacing a weapon in the same slot. |
| Disarm a player | `AC_ResetPlayerWeapons(playerid)` | Clears the player's loadout and the corresponding allowances on success. |
| Approve an engine pickup or another inventory system's grant | `AC_AuthorizeWeapon(playerid, weaponid, ammo)` | Records the server-approved weapon and **total rounds after the change**. The pickup or inventory system supplies the item. Passing `42` authorizes a total of 42 rounds. |
| Move one player | `AC_TeleportPlayer(playerid, x, y, z, interior)` | Opens a grace window and calls `SetPlayerPos`. Omit `interior` or pass `-1` to keep the current interior. |
| Restore a wallet or run a multi-step scripted move | `AC_SkipChecks(playerid, milliseconds)` | Call immediately before the authorized change. It suppresses movement and money checks for this player. The default is 1,000 ms. |

**Money.** Spawn establishes the starting balance. Normal updates track spending and compare increases with the authorized balance. A payment that reaches the ceiling is capped before calling the game native. For example, with a ceiling of 1,000, payments of 800 and 300 from a zero balance leave the player at 1,000. A gamemode that must know the amount paid can compare `GetPlayerMoney` immediately before and after the successful grant.

**Weapons.** Spawn-class weapons and weapons authorized or granted by your gamemode create managed slots. PawnGuard samples those slots on eligible updates at intervals of at least 500 ms. It checks the weapon ID and consumable ammo, allows time for new grants to synchronize and accounts for rounds spent. Give it the approved total when another system changes a managed slot. Other slots remain under the gamemode's inventory policy.

**Movement.** Position and speed enforcement applies to the player on foot or driving. Passengers still receive money and inventory checks. Spawn and vehicle transitions provide automatic movement grace. For a scripted vehicle move, call `AC_SkipChecks` for the affected driver before moving the vehicle. The teleport allowance scales with elapsed time when a gap between samples exceeds one second.

### Hooked callbacks

PawnGuard chains `OnGameModeInit`, `OnPlayerConnect`, `OnPlayerDisconnect`, `OnPlayerSpawn`, `OnPlayerStateChange`, `OnPlayerUpdate`, `OnPlayerWeaponShot` and `OnPlayerGiveDamage` using Pawn's ALS callback pattern. Define your normal public callbacks after the include. PawnGuard initializes before your `OnGameModeInit` runs. Your gamemode's return value from `OnPlayerUpdate` is forwarded, and a zero return from your `OnPlayerWeaponShot` still vetoes the shot.

### Enforcement and logging

Players matching `AC_IS_ADMIN(playerid)` can spectate and use staff movement tools without triggering PawnGuard. This exemption covers built-in and custom detections. PawnGuard checks the player's current role, so granting or removing admin access takes effect during the session. Admins receive warnings about other players.

Use `AC_SetCodeTriggerType` in your gamemode's `OnGameModeInit` to select an action per code. For example, `AC_SetCodeTriggerType(AC_CODE_RAPID_FIRE, AC_CODE_TRIGGER_TYPE_KICK);` enables kicking for the rapid-fire code. All codes initially use Warning.

| Value | Constant | Effect |
| --- | --- | --- |
| 0 | `AC_CODE_TRIGGER_TYPE_DISABLED` | Suppresses this code's detection event. |
| 1 | `AC_CODE_TRIGGER_TYPE_WARNING` | Writes the detection to the server log and alerts connected staff matching `AC_IS_ADMIN`. |
| 2 | `AC_CODE_TRIGGER_TYPE_KICK` | Logs the detection and kicks the player. |
| 3 | `AC_CODE_TRIGGER_TYPE_BAN` | Logs the detection and calls `BanEx` with the reason. |

For players subject to enforcement, exceeding a connection limit causes a kick and an invalid bullet weapon ID from a human player causes the shot to be rejected, regardless of the reporting mode. Connection limits use the role available when PawnGuard handles `OnPlayerConnect`. When a server grants admin access at login, the exemption starts at login. The detection engine permits NPC warnings and suppresses its normal NPC kick/ban actions.

The cooldown applies per player and per code. An accepted detection is counted and logged once, then the optional `AC_OnDetectionLog` callback runs before the configured action. Implement this callback in the gamemode for staff auditing, database writes or file logging. The include supplies its forward declaration.

```pawn
public AC_OnDetectionLog(playerid, codeid, triggerType, const details[])
{
    new codeName[64], actionName[12];
    AC_GetCodeName(codeid, codeName, sizeof codeName);
    AC_GetTriggerTypeName(triggerType, actionName, sizeof actionName);
    printf("[STAFF] player=%d code=%s action=%s details=%s",
        playerid, codeName, actionName, details);
    return 1;
}
```

### Additional public API

| Function | Result |
| --- | --- |
| `AC_Init()` | Initializes defaults once. The gamemode hook calls it automatically. |
| `AC_SetCodeTriggerType(codeid, triggerType)` | Returns `true` for a valid code and mode. |
| `AC_GetCodeName(codeid, dest[], len = sizeof dest)` | Writes a label such as `000 - AirBreak (onfoot)`. Returns `false` for an invalid code. |
| `AC_GetTriggerTypeName(triggerType, dest[], len = sizeof dest)` | Writes `Disabled`, `Warning`, `Kick` or `Ban`. Returns `false` for an invalid mode. |
| `AC_TriggerDetection(playerid, codeid, const details[])` | Submits a custom event to the same logging, cooldown and enforcement rules. Returns `true` when the event is accepted. |

Money and weapon wrappers return a success flag. `AC_TeleportPlayer` returns the result of setting the position. `AC_SkipChecks` takes an optional duration and has no success return. For a custom detector, call `AC_TriggerDetection` with a reserved `AC_CODE_*` constant and a reason string.

## Detection codes

| Code | Constant | Built-in signal |
| --- | --- | --- |
| 000 | `AC_CODE_AIRBREAK_ONFOOT` | Sustained lateral displacement with little corresponding on-foot velocity. Uses surface clearance when available. |
| 002 | `AC_CODE_TELEPORT_ONFOOT` | On-foot position jump beyond the allowance for the sample interval. |
| 003 | `AC_CODE_TELEPORT_VEHICLE` | Equivalent position check for the driver. |
| 007 | `AC_CODE_FLYHACK_ONFOOT` | Sustained level movement with clearance above a known surface or supporting falling-animation evidence. |
| 008 | `AC_CODE_FLYHACK_VEHICLE` | Sustained level travel by a driven land vehicle with ground clearance or inconsistent velocity. Aircraft, boats and rail vehicles are exempt from this flight check. |
| 009 | `AC_CODE_SPEEDHACK_ONFOOT` | Horizontal on-foot velocity stays above its configured limit. |
| 010 | `AC_CODE_SPEEDHACK_VEHICLE` | The driver's vehicle velocity stays above its configured limit. |
| 014 | `AC_CODE_MONEY` | Balance above the ceiling, or a gain above the authorized balance and tolerance. |
| 015 | `AC_CODE_WEAPON` | A managed slot reports a different weapon after grant synchronization. |
| 016 | `AC_CODE_AMMO_ADD` | A managed weapon reports more rounds than the server allowance. |
| 026 | `AC_CODE_RAPID_FIRE` | The player's shot count exceeds the configured limit inside a shot window. |
| 028 | `AC_CODE_FAKE_KILL` | Direct damage while the attacker is wasted, excessive firearm hit distance or excessive single-hit damage. Fire and explosion damage use only the single-hit limit because they can reach a target after the attacker moves or dies. |
| 029 | `AC_CODE_PRO_AIM` | A sufficiently distant rifle hit disagrees with the shooter's horizontal camera direction. |
| 037 | `AC_CODE_RECONNECT` | Connection count from one IP exceeds the configured limit within its tracking window. |
| 047 | `AC_CODE_WEAPON_CRASHER` | The weapon-shot callback reports an invalid bullet weapon. |
| 051 | `AC_CODE_DDOS` | The number of simultaneous connections from one IP exceeds the configured cap. |

**Reserved for custom detectors** are `001`, `004–006`, `011–013`, `017–025`, `027`, `030–036`, `038–046`, `048–050` and `052`. The source declares their constants and display names alongside the built-in codes. [Code definitions](./PawnGuard.pwn)

## Configuration

Set compile-time overrides **before** `#include <PawnGuard>` and recompile the gamemode. Detection actions are set at runtime through `AC_SetCodeTriggerType`. PawnGuard recognizes RCON admins by default. To also recognize admins from your account system, use `#define AC_IS_ADMIN(%0) (IsPlayerAdmin(%0) || IsAccountAdmin(%0))`, replacing `IsAccountAdmin` with your gamemode's authenticated admin check.

```pawn
#include <open.mp>

#define AC_MAX_CONNECTIONS_PER_IP   (6)
#define AC_TRIGGER_ANTIFLOOD_TIME   (15)

#include <PawnGuard>
```

### Alerts, connections and grace

| Macro | Default | Meaning |
| --- | --- | --- |
| `AC_IS_ADMIN(%0)` | `IsPlayerAdmin(%0)` | Identifies players exempt from enforcement who receive warnings about other players. |
| `AC_ALERT_COLOUR` | `0xFF4040FF` | RGBA warning-message colour. |
| `AC_TRIGGER_ANTIFLOOD_TIME` | `20` seconds | Cooldown between accepted detections for one player and code. |
| `AC_MAX_CONNECTIONS_PER_IP` | `4` | Simultaneous connections allowed from one IP. Zero turns off this cap. |
| `AC_IP_TRACK_WINDOW` | `60000` ms | Length of an IP's connection-count window. |
| `AC_MAX_CONNECTS_PER_WINDOW` | `10` | Connections allowed from one IP in that window. |
| `AC_MAX_IP_ENTRIES` | `256` | Number of IP entries the connection-rate table can track. |
| `AC_SPAWN_GRACE` | `5000` ms | Automatic movement grace after spawn. |
| `AC_STATE_GRACE` | `1500` ms | Movement grace across driver/passenger transitions. Also used by `AC_TeleportPlayer`. |

### Economy, inventory and combat

| Macro | Default | Meaning |
| --- | --- | --- |
| `AC_MAX_MONEY` | `999999999` | Upper wallet balance. |
| `AC_MAX_MONEY_GRANT` | `1000000` | Maximum positive payment per wrapper call. |
| `AC_MONEY_TOLERANCE` | `100000` | Permitted increase above the tracked balance before a money report. |
| `AC_MAX_WEAPON_AMMO` | `9999` | Maximum rounds added by a single weapon grant. Negative grant ammo is clamped to zero. |
| `AC_WEAPON_SYNC_GRACE` | `1500` ms | Initial synchronization window after a managed weapon grant. |
| `AC_RAPIDFIRE_WINDOW` | `1000` ms | Shot-count window length. |
| `AC_RAPIDFIRE_MAX_SHOTS` | `40` | Shots allowed per window. |
| `AC_SILENT_AIM_ANGLE` | `60.0` degrees | Maximum horizontal camera-to-hit angle difference. |
| `AC_SILENT_AIM_MIN_DISTANCE` | `25.0` world units | Minimum distance for the rifle aim check. |
| `AC_MAX_HIT_DISTANCE` | `200.0` world units | Maximum distance between the attacker and target for a direct firearm hit. |
| `AC_MAX_SINGLE_DAMAGE` | `100.0` | Maximum reported damage for one hit. |

### Movement

Speed settings use values returned by the game velocity natives. Distances and surface heights use world coordinates. A tick in these three consecutive-update settings is an eligible player update.

| Macro | Default | Meaning |
| --- | --- | --- |
| `AC_MAX_ONFOOT_SPEED` | `12.0` | Horizontal on-foot velocity limit. |
| `AC_MAX_VEHICLE_SPEED` | `2.5` | Driver vehicle velocity magnitude limit. |
| `AC_TELEPORT_DISTANCE` | `120.0` | Base on-foot jump allowance. The vehicle allowance is twice this value. |
| `AC_AIRBREAK_MAX_VERTICAL` | `0.05` | On-foot near-level velocity tolerance. Also used to identify low reported horizontal velocity during displacement. |
| `AC_AIRBREAK_MIN_HORIZONTAL` | `0.15` | Horizontal movement threshold for airbreak and level-flight checks. |
| `AC_FLY_MIN_HEIGHT` | `25.0` | Minimum clearance above a surface returned by the optional ground query. |
| `AC_FLY_MAX_VERTICAL` | `0.05` | Near-level vertical velocity tolerance for vehicles. |
| `AC_SPEED_TICKS_REQUIRED` | `5` | Consecutive updates above the speed limit. |
| `AC_AIRBREAK_TICKS_REQUIRED` | `10` | Consecutive qualifying on-foot airbreak updates. |
| `AC_FLY_TICKS_REQUIRED` | `15` | Consecutive qualifying level-flight updates. |
| `AC_GET_GROUND_Z` | Optional | Name of the gamemode function that returns the supporting surface height. |

## Optional ground detection

Stock open.mp supplies position, velocity and animations. PawnGuard uses these signals by default. A collision provider lets it also identify level movement with matching velocity above a known supporting surface. The provider must account for bridges, roofs and mapped objects in the player's world. World elevation alone cannot establish clearance.

Define `AC_GET_GROUND_Z` to name a function with the signature `bool:WorldGroundZ(playerid, Float:x, Float:y, Float:z, &Float:surfaceZ)`. Return `true` with the nearest valid surface under the position. Return `false` when the world is outside your collision coverage or the query has no hit. PawnGuard then uses its stock movement checks.

### ColAndreas example

1. Install the ColAndreas Pawn include into your compiler's include directory.
2. Install the matching server binary for your OS in `plugins/`, and add its supplied plugin name to `pawn.legacy_plugins` in `config.json`. Use the basename provided by your release, for example `ColAndreas` or `ColAndreas_static`.
3. Install the collision database at `scriptfiles/colandreas/ColAndreas.cadb` and initialize it once with `CA_Init()`. Register custom collision geometry for the areas where you enable the query. [ColAndreas project](https://github.com/Pottus/ColAndreas)

This example covers the exterior of virtual world zero. In an existing gamemode, add the initialization line to your existing `OnGameModeInit`.

```pawn
#include <open.mp>
#include <colandreas>

new bool:WorldCollisionReady;

stock bool:WorldGroundZ(playerid, Float:x, Float:y, Float:z, &Float:surfaceZ)
{
    if (!WorldCollisionReady || GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
        return false;

    new Float:hitX, Float:hitY;
    return CA_RayCastLine(x, y, z, x, y, z - 1000.0, hitX, hitY, surfaceZ) != 0;
}

#define AC_GET_GROUND_Z WorldGroundZ
#include <PawnGuard>

public OnGameModeInit()
{
    WorldCollisionReady = (CA_Init() != 0);
    return 1;
}
```

## Testing

PawnGuard passed 39 regression checks on open.mp 1.4.0.2783. They covered elevated movement, driver and passenger handling, delayed updates, clock rollover, capped payouts, respawns, ammo spending, pickups, delayed weapon synchronization and damage that arrives after the attacker moves or dies.

An official SA-MP 0.3.7 NPC exercised connection, spawn, server grants, logging, cooldowns and disconnect on a local open.mp server. In a separate run, two NPCs replayed recorded on-foot and driving routes with zero alerts. PawnGuard normally exempts NPCs from movement and combat checks, so the test gamemode enabled player checks for those two clients. Shot and damage callbacks were invoked by script. The optional ColAndreas adapter was compile-tested with both compiler versions.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| `fatal error 100` for `PawnGuard` | Place `PawnGuard.inc` in the include directory searched by this compiler, or pass that directory with `-i`. Check filename capitalization. |
| Missing `open.mp`, unknown natives or callback tag errors | Install the complete open.mp SDK. Include `<open.mp>` first and compile with the matching community compiler. |
| AMX load failure or an unresolved native | Read the native name in the server log. Check the matching stock components. For a build using `CA_*` natives, verify the ColAndreas binary, platform and `pawn.legacy_plugins` entry. |
| No PawnGuard startup line | Check the compiled AMX name under `gamemodes/`, the `pawn.main_scripts` entry and the startup log for script load errors. |
| Console logs a warning but staff see no chat alert | Check `AC_IS_ADMIN`. The default recognizes RCON admins. Also check the selected enforcement mode and the per-code cooldown. |
| An approved pickup or account operation causes warnings | Apply the appropriate server wrapper, authorize the approved ammo total, or open a short grace window for a scripted balance restore. |
| Players on a shared IP are disconnected | Inspect codes `037` and `051`. The simultaneous cap and timed connection count are separate settings. |
| Weapon-shot checks are quiet | Confirm that the gamemode receives `OnPlayerWeaponShot` and that lag compensation is enabled on the server. [open.mp callback reference](https://open.mp/docs/scripting/callbacks/OnPlayerWeaponShot) |

## Source and distribution

`PawnGuard.pwn` is the editable library source. `PawnGuard.inc` is its byte-identical installable copy. After editing the source, refresh the include and rebuild your gamemode. [Source](./PawnGuard.pwn) · [Installable include](./PawnGuard.inc)

```powershell
Copy-Item .\PawnGuard.pwn .\PawnGuard.inc -Force
Get-FileHash .\PawnGuard.pwn, .\PawnGuard.inc -Algorithm SHA256
```
