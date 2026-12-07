# PawnGuard

**Server-authoritative anti-cheat library for open.mp (SA-MP compatible).**

PawnGuard is a drop-in Pawn include that detects common cheats — airbreak, fly/speed hacks,
teleports, silent aim, rapid fire, fake damage, money/ammo cheats and connection floods — and
enforces them per detection code as **Warning**, **Kick** or **Ban**.

It hooks all the callbacks it needs by itself (classic ALS pattern), so you do **not** write any
callback code. Every detection flows through a single engine, `AC_TriggerDetection`, which keeps
logging, anti-flood and enforcement in one place.

---

## Features

- **53 detection code slots** (`000`–`052`) with human-readable names.
- **4 per-code enforcement modes** — `Disabled`, `Warning` (admin alert), `Kick`, `BanEx`.
- **Central engine** — `AC_TriggerDetection()` handles logging, anti-flood and enforcement for every check.
- **Per-player / per-code anti-flood** so alerts and kicks never spam.
- **Movement checks** — airbreak, flyhack, speedhack and teleport detection (on foot and in vehicle).
- **Combat checks** — silent aim ("Pro Aim"), rapid fire, fake damage and invalid weapon ids.
- **Server-authoritative economy** — money tracking plus `AC_GivePlayerMoney` / `AC_GivePlayerWeapon` wrappers.
- **Connection protection** — per-IP connection limit and rapid-reconnect / connect flood detection.
- **Grace windows** — spawn, teleport and vehicle-entry grace to avoid false positives.
- **Optional logging hook** — implement `AC_OnDetectionLog` for MySQL or file logging.

---

## Requirements

- [open.mp](https://open.mp) server (SA-MP compatible).
- Pawn compiler — the open.mp / community compiler (`3.10.10` or newer).

---

## Installation

1. Put the file in your `include/` folder as **`anticheat.inc`** (rename `anticheat.pwn` → `anticheat.inc`).
2. In your gamemode, include **open.mp first**, then PawnGuard:

```pawn
#include <open.mp>
#include <anticheat>
```

> **Important:** PawnGuard must be included **after** `<open.mp>`. It relies on the open.mp
> natives and tags and does not include the standard library itself.

3. Done. The library hooks every callback it needs — no other setup required.

---

## Quick start

```pawn
// Any server-side teleport: suppress checks so it is not flagged as a teleport hack.
AC_TeleportPlayer(playerid, 0.0, 0.0, 3.0);

// Give money / weapons through the wrappers so the trackers stay in sync.
AC_GivePlayerMoney(playerid, 5000);
AC_GivePlayerWeapon(playerid, WEAPON_DEAGLE, 50);

// Change how a specific detection is enforced (default is Warning for every code).
AC_SetCodeTriggerType(AC_CODE_SPEEDHACK_ONFOOT, AC_CODE_TRIGGER_TYPE_KICK);
AC_SetCodeTriggerType(AC_CODE_PRO_AIM, AC_CODE_TRIGGER_TYPE_BAN);
```

---

## Enforcement modes

| Constant | Value | Behaviour |
| --- | --- | --- |
| `AC_CODE_TRIGGER_TYPE_DISABLED` | `0` | Detection is ignored. |
| `AC_CODE_TRIGGER_TYPE_WARNING` | `1` | Logs to console and alerts admins only. |
| `AC_CODE_TRIGGER_TYPE_KICK` | `2` | Kicks the player. |
| `AC_CODE_TRIGGER_TYPE_BAN` | `3` | `BanEx` the player with the detection reason. |

Every code starts as **Warning**. Connection floods (`DDos`, `Reconnect`) are always kicked as a
hard mitigation, regardless of the configured mode.

---

## Configuration

All tunables are wrapped in `#if !defined(...)`, so you can override them **before** including the
library:

```pawn
#define AC_TRIGGER_ANTIFLOOD_TIME   (10)   // seconds
#define AC_MAX_CONNECTIONS_PER_IP   (2)
#define AC_SILENT_AIM_ANGLE         (45.0)

#include <open.mp>
#include <anticheat>
```

| Macro | Default | Description |
| --- | --- | --- |
| `AC_TRIGGER_ANTIFLOOD_TIME` | `20` | Seconds between enforcement actions (per player, per code). |
| `AC_IS_ADMIN(%0)` | `IsPlayerAdmin(%0)` | Who receives warning alerts. |
| `AC_ALERT_COLOUR` | `0xFF4040FF` | Colour used for alert messages. |
| `AC_MAX_CONNECTIONS_PER_IP` | `4` | Max simultaneous connections per IP (`0` disables). |
| `AC_IP_TRACK_WINDOW` | `60000` | Reconnect-count window in ms. |
| `AC_MAX_CONNECTS_PER_WINDOW` | `10` | Max connects from one IP inside the window. |
| `AC_MAX_IP_ENTRIES` | `256` | IP tracker table size. |
| `AC_SPAWN_GRACE` | `5000` | Movement-check grace after spawn (ms). |
| `AC_STATE_GRACE` | `1500` | Grace after entering a vehicle (ms). |
| `AC_MAX_MONEY` | `999999999` | Absolute money ceiling. |
| `AC_MAX_MONEY_GRANT` | `1000000` | Max amount accepted by `AC_GivePlayerMoney`. |
| `AC_MONEY_TOLERANCE` | `100000` | Allowed unaccounted money delta before flagging. |
| `AC_MAX_WEAPON_AMMO` | `9999` | Max ammo accepted per weapon grant. |
| `AC_RAPIDFIRE_WINDOW` | `1000` | Rapid-fire window in ms. |
| `AC_RAPIDFIRE_MAX_SHOTS` | `40` | Shots per window before flagging (minigun-safe). |
| `AC_SILENT_AIM_ANGLE` | `60.0` | Max aim-vs-hit angle in degrees. |
| `AC_SILENT_AIM_MIN_DISTANCE` | `25.0` | Minimum distance to run the aim check. |
| `AC_MAX_HIT_DISTANCE` | `200.0` | Max believable firearm hit distance. |
| `AC_MAX_SINGLE_DAMAGE` | `100.0` | Max believable single-hit damage. |
| `AC_MAX_ONFOOT_SPEED` | `12.0` | On-foot horizontal speed threshold. |
| `AC_MAX_VEHICLE_SPEED` | `2.5` | Vehicle velocity magnitude threshold. |
| `AC_TELEPORT_DISTANCE` | `120.0` | Position jump flagged as teleport. |
| `AC_AIRBREAK_MAX_VERTICAL` | `0.05` | Max vertical velocity for airbreak/fly. |
| `AC_AIRBREAK_MIN_HORIZONTAL` | `0.15` | Min horizontal motion for airbreak/fly. |
| `AC_FLY_MIN_HEIGHT` | `25.0` | Height above which fly checks apply. |
| `AC_FLY_MAX_VERTICAL` | `0.05` | Max vertical velocity for vehicle fly. |
| `AC_SPEED_TICKS_REQUIRED` | `5` | Consecutive over-speed updates before flagging. |
| `AC_AIRBREAK_TICKS_REQUIRED` | `10` | Consecutive airbreak updates before flagging. |
| `AC_FLY_TICKS_REQUIRED` | `15` | Consecutive fly updates before flagging. |

---

## Public API

| Function | Returns | Description |
| --- | --- | --- |
| `AC_Init()` | – | Initialise defaults (called automatically). |
| `AC_SetCodeTriggerType(codeid, triggerType)` | `bool` | Set enforcement mode for a code. |
| `AC_GetCodeName(codeid, dest[], len)` | `bool` | Fill `dest` with `"000 - AirBreak (onfoot)"`. |
| `AC_GetTriggerTypeName(triggerType, dest[], len)` | `bool` | Fill `dest` with `"Disabled"`/`"Warning"`/`"Kick"`/`"Ban"`. |
| `AC_SkipChecks(playerid, milliseconds = 1000)` | – | Suppress movement/money checks for a player. |
| `AC_TeleportPlayer(playerid, Float:x, Float:y, Float:z, interior = -1)` | `bool` | Teleport with checks suppressed. |
| `AC_GivePlayerMoney(playerid, amount)` | `bool` | Server-authoritative money grant. |
| `AC_ResetPlayerMoney(playerid)` | `bool` | Server-authoritative money reset. |
| `AC_GivePlayerWeapon(playerid, WEAPON:weaponid, ammo)` | `bool` | Server-authoritative weapon/ammo grant. |
| `AC_TriggerDetection(playerid, codeid, const details[])` | `bool` | Central engine — call manually for custom checks. |

`codeid` values are the `AC_CODE_*` constants (see below). `triggerType` is one of the
`AC_CODE_TRIGGER_TYPE_*` constants.

---

## Detections

The following codes are actively detected by the built-in modules. Default mode is **Warning**.

| Code | Constant | Detection | Trigger |
| --- | --- | --- | --- |
| `000` | `AC_CODE_AIRBREAK_ONFOOT` | AirBreak (onfoot) | Sustained high-altitude horizontal motion with near-zero vertical speed. |
| `002` | `AC_CODE_TELEPORT_ONFOOT` | Teleport (onfoot) | Position jump beyond `AC_TELEPORT_DISTANCE` in one update. |
| `003` | `AC_CODE_TELEPORT_VEHICLE` | Teleport (in vehicle) | Same jump while driving. |
| `007` | `AC_CODE_FLYHACK_ONFOOT` | FlyHack (onfoot) | High altitude + low vertical speed + horizontal motion. |
| `008` | `AC_CODE_FLYHACK_VEHICLE` | FlyHack (in vehicle) | Same, using vehicle velocity. |
| `009` | `AC_CODE_SPEEDHACK_ONFOOT` | SpeedHack (onfoot) | Horizontal speed above `AC_MAX_ONFOOT_SPEED` for N ticks. |
| `010` | `AC_CODE_SPEEDHACK_VEHICLE` | SpeedHack (in vehicle) | Vehicle speed above `AC_MAX_VEHICLE_SPEED` for N ticks. |
| `014` | `AC_CODE_MONEY` | Money hack | Money over `AC_MAX_MONEY`, or unaccounted jump over tolerance. |
| `015` | `AC_CODE_WEAPON` | Weapon hack | Invalid weapon id passed to `AC_GivePlayerWeapon`. |
| `016` | `AC_CODE_AMMO_ADD` | Ammo hack (add) | Over-ammo grant above `AC_MAX_WEAPON_AMMO`. |
| `026` | `AC_CODE_RAPID_FIRE` | Rapid fire | More than `AC_RAPIDFIRE_MAX_SHOTS` shots inside the window. |
| `028` | `AC_CODE_FAKE_KILL` | FakeKill | Damage while wasted, hit beyond max distance, or single hit over max damage. |
| `029` | `AC_CODE_PRO_AIM` | Pro Aim (silent aim) | Camera direction disagrees with the hit direction on rifles/sniper. |
| `037` | `AC_CODE_RECONNECT` | Reconnect | Too many connects from one IP inside the window. |
| `047` | `AC_CODE_WEAPON_CRASHER` | Weapon Crasher | Firing an invalid / illegal weapon id. |
| `051` | `AC_CODE_DDOS` | DDos | More than `AC_MAX_CONNECTIONS_PER_IP` live connections from one IP. |

### Reserved code slots

All other codes are defined and named but have no built-in detector yet — they are reserved for
your own modules:

`001`, `004`, `005`, `006`, `011`, `012`, `013`, `017`–`025`, `027`, `030`–`036`, `038`–`046`,
`048`–`050`, `052`.

Wire up your own checks with:

```pawn
new details[64];
format(details, sizeof details, "custom reason: ...");
AC_TriggerDetection(playerid, AC_CODE_LAGCOMP, details);
```

---

## Logging hook

Implement this public in your gamemode to persist detections (e.g. MySQL). It is called for every
triggered detection before enforcement:

```pawn
public AC_OnDetectionLog(playerid, codeid, triggerType, const details[])
{
    new name[MAX_PLAYER_NAME + 1], ip[16];
    GetPlayerName(playerid, name, sizeof name);
    GetPlayerIp(playerid, ip, sizeof ip);

    // Example: mysql_format(...) / INSERT INTO ac_logs ...
    printf("[AC LOG] %s (%s) code=%d type=%d %s", name, ip, codeid, triggerType, details);
    return 1;
}
```

---

## Hooked callbacks

PawnGuard chains (ALS) the following callbacks. If your gamemode also defines them, **both** run:

`OnGameModeInit`, `OnPlayerConnect`, `OnPlayerDisconnect`, `OnPlayerSpawn`,
`OnPlayerStateChange`, `OnPlayerUpdate`, `OnPlayerWeaponShot`, `OnPlayerGiveDamage`.

> Because of the ALS chaining, include PawnGuard **before** the rest of your callbacks (but after
> `<open.mp>`) so your definitions get renamed and chained correctly.

---

## Best practices

- Send **all** server money changes through `AC_GivePlayerMoney` / `AC_ResetPlayerMoney`.
- Send **all** server weapon grants through `AC_GivePlayerWeapon`.
- Call `AC_SkipChecks(playerid, ms)` (or use `AC_TeleportPlayer`) around any scripted teleport,
  spawn, or cutscene move.
- Tune thresholds per gamemode — strict values cause false positives on custom movement.
- Start every code on **Warning**, watch the logs, then move noisy codes to **Kick**/**Ban**.

---

## Author

- **Developer:** `TripleN`
- **Version:** `Not Available`

## A Final Note 
- **I created this a while ago, but I'm not sure if it's working properly. Please test it and check**
