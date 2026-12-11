/*
 * ============================================================================
 *  PawnGuard for open.mp
 * ----------------------------------------------------------------------------
 *  A server-authoritative anti-cheat for open.mp (SA-MP compatible).
 *
 *  HOW IT WORKS
 *    - One central engine, AC_TriggerDetection(playerid, codeid, details[]),
 *      handles every detection using the 53 codes 000..052.
 *    - Each code has a trigger type: 0 = Disabled, 1 = Warning (admin alert),
 *      2 = Kick, 3 = BanEx. Change it with AC_SetCodeTriggerType(codeid, type).
 *    - A per-player / per-code anti-flood timer prevents alert and kick spam.
 *    - Players matching AC_IS_ADMIN are exempt from detection and receive
 *      warnings about other players. The default checks the RCON admin role.
 *    - Detection modules run from the hooked callbacks (OnPlayerUpdate,
 *      OnPlayerWeaponShot, OnPlayerGiveDamage, OnPlayerConnect, ...).
 *    - Money and weapons are kept server-authoritative through
 *      AC_GivePlayerMoney / AC_ResetPlayerMoney / AC_GivePlayerWeapon.
 *    - Call AC_SkipChecks(playerid, ms) (or AC_TeleportPlayer) before any
 *      server-side teleport to avoid false positives.
 *
 *  USAGE
 *        #include <open.mp>
 *        #include <PawnGuard>
 *
 *    Optional logging hook (implement in your gamemode for MySQL etc.):
 *        public AC_OnDetectionLog(playerid, codeid, triggerType, const details[])
 *
 *    Developer : TripleN
 *    Version   : 2.0.1-openmp
 * ============================================================================
 */

#if defined _ac_included
	#endinput
#endif
#define _ac_included

#pragma tabsize 4

#if !defined WEAPON
	#define WEAPON: _:
#endif
#if !defined BULLET_HIT_TYPE
	#define BULLET_HIT_TYPE: _:
#endif
#if !defined PLAYER_STATE
	#define PLAYER_STATE: _:
#endif
#if !defined SPECIAL_ACTION
	#define SPECIAL_ACTION: _:
#endif

#define AC_VERSION                        "2.0.1-openmp"

#define AC_MAX_CODES                      (53)
#define AC_MAX_CODE_LENGTH                (4)
#define AC_MAX_CODE_NAME_LENGTH           (34)
#define AC_MAX_TRIGGER_TYPES              (4)
#define AC_MAX_TRIGGER_TYPE_NAME_LENGTH   (9)
#define AC_IP_LENGTH                      (16)

#define AC_CODE_TRIGGER_TYPE_DISABLED     (0)
#define AC_CODE_TRIGGER_TYPE_WARNING      (1)
#define AC_CODE_TRIGGER_TYPE_KICK         (2)
#define AC_CODE_TRIGGER_TYPE_BAN          (3)

#if !defined AC_TRIGGER_ANTIFLOOD_TIME
	#define AC_TRIGGER_ANTIFLOOD_TIME     (20)
#endif
#if !defined AC_IS_ADMIN
	#define AC_IS_ADMIN(%0)               IsPlayerAdmin(%0)
#endif
#if !defined AC_ALERT_COLOUR
	#define AC_ALERT_COLOUR               (0xFF4040FF)
#endif

#if !defined AC_MAX_CONNECTIONS_PER_IP
	#define AC_MAX_CONNECTIONS_PER_IP     (4)
#endif
#if !defined AC_IP_TRACK_WINDOW
	#define AC_IP_TRACK_WINDOW            (60000)
#endif
#if !defined AC_MAX_CONNECTS_PER_WINDOW
	#define AC_MAX_CONNECTS_PER_WINDOW    (10)
#endif
#if !defined AC_MAX_IP_ENTRIES
	#define AC_MAX_IP_ENTRIES             (256)
#endif

#if !defined AC_SPAWN_GRACE
	#define AC_SPAWN_GRACE                (5000)
#endif
#if !defined AC_STATE_GRACE
	#define AC_STATE_GRACE                (1500)
#endif

#if !defined AC_MAX_MONEY
	#define AC_MAX_MONEY                  (999999999)
#endif
#if !defined AC_MAX_MONEY_GRANT
	#define AC_MAX_MONEY_GRANT            (1000000)
#endif
#if !defined AC_MONEY_TOLERANCE
	#define AC_MONEY_TOLERANCE            (100000)
#endif

#if !defined AC_MAX_WEAPON_AMMO
	#define AC_MAX_WEAPON_AMMO            (9999)
#endif
#if !defined AC_WEAPON_SYNC_GRACE
	#define AC_WEAPON_SYNC_GRACE          (1500)
#endif
#if !defined AC_RAPIDFIRE_WINDOW
	#define AC_RAPIDFIRE_WINDOW           (1000)
#endif
#if !defined AC_RAPIDFIRE_MAX_SHOTS
	#define AC_RAPIDFIRE_MAX_SHOTS        (40)
#endif
#if !defined AC_SILENT_AIM_ANGLE
	#define AC_SILENT_AIM_ANGLE           (60.0)
#endif
#if !defined AC_SILENT_AIM_MIN_DISTANCE
	#define AC_SILENT_AIM_MIN_DISTANCE    (25.0)
#endif
#if !defined AC_MAX_HIT_DISTANCE
	#define AC_MAX_HIT_DISTANCE           (200.0)
#endif
#if !defined AC_MAX_SINGLE_DAMAGE
	#define AC_MAX_SINGLE_DAMAGE          (100.0)
#endif

#if !defined AC_MAX_ONFOOT_SPEED
	#define AC_MAX_ONFOOT_SPEED           (12.0)
#endif
#if !defined AC_MAX_VEHICLE_SPEED
	#define AC_MAX_VEHICLE_SPEED          (2.5)
#endif
#if !defined AC_TELEPORT_DISTANCE
	#define AC_TELEPORT_DISTANCE          (120.0)
#endif
#if !defined AC_AIRBREAK_MAX_VERTICAL
	#define AC_AIRBREAK_MAX_VERTICAL      (0.05)
#endif
#if !defined AC_AIRBREAK_MIN_HORIZONTAL
	#define AC_AIRBREAK_MIN_HORIZONTAL    (0.15)
#endif
#if !defined AC_FLY_MIN_HEIGHT
	#define AC_FLY_MIN_HEIGHT             (25.0)
#endif
#if !defined AC_FLY_MAX_VERTICAL
	#define AC_FLY_MAX_VERTICAL           (0.05)
#endif
#if !defined AC_SPEED_TICKS_REQUIRED
	#define AC_SPEED_TICKS_REQUIRED       (5)
#endif
#if !defined AC_AIRBREAK_TICKS_REQUIRED
	#define AC_AIRBREAK_TICKS_REQUIRED    (10)
#endif
#if !defined AC_FLY_TICKS_REQUIRED
	#define AC_FLY_TICKS_REQUIRED         (15)
#endif

#define AC_CODE_AIRBREAK_ONFOOT           (0)
#define AC_CODE_AIRBREAK_VEHICLE          (1)
#define AC_CODE_TELEPORT_ONFOOT           (2)
#define AC_CODE_TELEPORT_VEHICLE          (3)
#define AC_CODE_TELEPORT_VEHICLE_MIX      (4)
#define AC_CODE_TELEPORT_VEHICLE_PLAYER   (5)
#define AC_CODE_TELEPORT_PICKUPS          (6)
#define AC_CODE_FLYHACK_ONFOOT            (7)
#define AC_CODE_FLYHACK_VEHICLE           (8)
#define AC_CODE_SPEEDHACK_ONFOOT          (9)
#define AC_CODE_SPEEDHACK_VEHICLE         (10)
#define AC_CODE_HEALTH_VEHICLE            (11)
#define AC_CODE_HEALTH_ONFOOT             (12)
#define AC_CODE_ARMOUR                    (13)
#define AC_CODE_MONEY                     (14)
#define AC_CODE_WEAPON                    (15)
#define AC_CODE_AMMO_ADD                  (16)
#define AC_CODE_AMMO_INFINITE             (17)
#define AC_CODE_SPECIAL_ACTIONS           (18)
#define AC_CODE_GODMODE_ONFOOT            (19)
#define AC_CODE_GODMODE_VEHICLE           (20)
#define AC_CODE_INVISIBLE                 (21)
#define AC_CODE_LAGCOMP                   (22)
#define AC_CODE_TUNING                    (23)
#define AC_CODE_PARKOUR                   (24)
#define AC_CODE_QUICK_TURN                (25)
#define AC_CODE_RAPID_FIRE                (26)
#define AC_CODE_FAKE_SPAWN                (27)
#define AC_CODE_FAKE_KILL                 (28)
#define AC_CODE_PRO_AIM                   (29)
#define AC_CODE_CJ_RUN                    (30)
#define AC_CODE_CARSHOT                   (31)
#define AC_CODE_CARJACK                   (32)
#define AC_CODE_UNFREEZE                  (33)
#define AC_CODE_AFK_GHOST                 (34)
#define AC_CODE_FULL_AIMING               (35)
#define AC_CODE_FAKE_NPC                  (36)
#define AC_CODE_RECONNECT                 (37)
#define AC_CODE_HIGH_PING                 (38)
#define AC_CODE_DIALOG                    (39)
#define AC_CODE_SANDBOX                   (40)
#define AC_CODE_INVALID_VERSION           (41)
#define AC_CODE_RCON                      (42)
#define AC_CODE_TUNING_CRASHER            (43)
#define AC_CODE_SEAT_CRASHER              (44)
#define AC_CODE_DIALOG_CRASHER            (45)
#define AC_CODE_ATTACH_CRASHER            (46)
#define AC_CODE_WEAPON_CRASHER            (47)
#define AC_CODE_ONE_SLOT                  (48)
#define AC_CODE_FLOOD_CALLBACKS           (49)
#define AC_CODE_FLOOD_SEAT                (50)
#define AC_CODE_DDOS                      (51)
#define AC_CODE_NOPS                      (52)

forward bool:AC_TriggerDetection(playerid, codeid, const details[]);
forward AC_OnDetectionLog(playerid, codeid, triggerType, const details[]);

new AC_CODE[AC_MAX_CODES][AC_MAX_CODE_LENGTH] =
{
	"000", "001", "002", "003", "004", "005", "006", "007", "008", "009",
	"010", "011", "012", "013", "014", "015", "016", "017", "018", "019",
	"020", "021", "022", "023", "024", "025", "026", "027", "028", "029",
	"030", "031", "032", "033", "034", "035", "036", "037", "038", "039",
	"040", "041", "042", "043", "044", "045", "046", "047", "048", "049",
	"050", "051", "052"
};

new AC_CODE_NAME[AC_MAX_CODES][AC_MAX_CODE_NAME_LENGTH] =
{
	"AirBreak (onfoot)",
	"AirBreak (in vehicle)",
	"Teleport (onfoot)",
	"Teleport (in vehicle)",
	"Teleport (into/between vehicles)",
	"Teleport (vehicle to player)",
	"Teleport (pickups)",
	"FlyHack (onfoot)",
	"FlyHack (in vehicle)",
	"SpeedHack (onfoot)",
	"SpeedHack (in vehicle)",
	"Health hack (in vehicle)",
	"Health hack (onfoot)",
	"Armour hack",
	"Money hack",
	"Weapon hack",
	"Ammo hack (add)",
	"Ammo hack (infinite)",
	"Special actions hack",
	"GodMode from bullets (onfoot)",
	"GodMode from bullets (in vehicle)",
	"Invisible hack",
	"Lagcomp-spoof",
	"Tuning hack",
	"Parkour mod",
	"Quick turn",
	"Rapid fire",
	"FakeSpawn",
	"FakeKill",
	"Pro Aim",
	"CJ run",
	"CarShot",
	"CarJack",
	"UnFreeze",
	"AFK Ghost",
	"Full Aiming",
	"Fake NPC",
	"Reconnect",
	"High ping",
	"Dialog hack",
	"Sandbox",
	"Invalid version",
	"Rcon hack",
	"Tuning crasher",
	"Invalid seat crasher",
	"Dialog crasher",
	"Attached object crasher",
	"Weapon Crasher",
	"Connects to one slot",
	"Flood callback functions",
	"Flood change seat",
	"DDos",
	"NOP's"
};

new AC_TRIGGER_TYPE_NAME[AC_MAX_TRIGGER_TYPES][AC_MAX_TRIGGER_TYPE_NAME_LENGTH] =
{
	"Disabled",
	"Warning",
	"Kick",
	"Ban"
};

new AC_CODE_TRIGGER_TYPE[AC_MAX_CODES];

new AC_CODE_TRIGGERED_COUNT[AC_MAX_CODES];

new AC_LastTriggerTick[MAX_PLAYERS][AC_MAX_CODES];

enum E_AC_GRACE
{
	AC_GraceStart,
	AC_GraceDuration
}
new AC_MoveGrace[MAX_PLAYERS][E_AC_GRACE];
new AC_MoneyGrace[MAX_PLAYERS][E_AC_GRACE];
new bool:AC_HasLastPos[MAX_PLAYERS];
new Float:AC_LastX[MAX_PLAYERS];
new Float:AC_LastY[MAX_PLAYERS];
new Float:AC_LastZ[MAX_PLAYERS];
new AC_LastMoveTick[MAX_PLAYERS];
new AC_SpeedTicks[MAX_PLAYERS];
new AC_AirTicks[MAX_PLAYERS];
new AC_FlyTicks[MAX_PLAYERS];

new AC_ExpectedMoney[MAX_PLAYERS];
new bool:AC_MoneyTracked[MAX_PLAYERS];

new AC_GrantedAmmo[MAX_PLAYERS][_:MAX_WEAPONS];
new AC_SlotWeapon[MAX_PLAYERS][_:MAX_WEAPON_SLOTS];
new AC_PreGrantWeapon[MAX_PLAYERS][_:MAX_WEAPON_SLOTS];
new AC_PreGrantAmmo[MAX_PLAYERS][_:MAX_WEAPON_SLOTS];
new AC_SlotGrace[MAX_PLAYERS][_:MAX_WEAPON_SLOTS][E_AC_GRACE];
new AC_LastInventoryTick[MAX_PLAYERS];
new AC_LastShotTick[MAX_PLAYERS];
new AC_LastWeapon[MAX_PLAYERS];
new AC_ShotWindowStart[MAX_PLAYERS];
new AC_ShotCount[MAX_PLAYERS];

new AC_IPEntry[AC_MAX_IP_ENTRIES][AC_IP_LENGTH];
new AC_IPEntryCount[AC_MAX_IP_ENTRIES];
new AC_IPEntryReset[AC_MAX_IP_ENTRIES];
new bool:AC_IPEntryUsed[AC_MAX_IP_ENTRIES];

new bool:AC_Initialized = false;

static stock Float:AC_AbsFloat(Float:value)
{
	return (value < 0.0) ? -value : value;
}

static stock Float:AC_PlayerDistance(playerid, otherid)
{
	new Float:x1, Float:y1, Float:z1;
	new Float:x2, Float:y2, Float:z2;
	GetPlayerPos(playerid, x1, y1, z1);
	GetPlayerPos(otherid, x2, y2, z2);
	return VectorSize(x2 - x1, y2 - y1, z2 - z1);
}

static stock Float:AC_AngleDiff(Float:a, Float:b)
{
	new Float:diff = a - b;
	while (diff > 180.0)  diff -= 360.0;
	while (diff < -180.0) diff += 360.0;
	return (diff < 0.0) ? -diff : diff;
}

static stock bool:AC_IsValidBulletWeapon(weaponid)
{
	switch (weaponid)
	{
		case 22 .. 34, 38: return true;
	}
	return false;
}

static stock bool:AC_IsFirearm(weaponid)
{
	switch (weaponid)
	{
		case 22 .. 38: return true;
	}
	return false;
}

static stock AC_SafeCopy(dest[], size, const source[])
{
	new i = 0;
	while (source[i] != '\0' && i < (size - 1))
	{
		dest[i] = source[i];
		i++;
	}
	dest[i] = '\0';
}

static stock AC_SendAdminAlert(const message[])
{
	for (new i = 0; i < MAX_PLAYERS; i++)
	{
		if (IsPlayerConnected(i) && AC_IS_ADMIN(i))
		{
			SendClientMessage(i, AC_ALERT_COLOUR, message);
		}
	}
}

static stock AC_CountIP(const ip[], exclude = INVALID_PLAYER_ID)
{
	new count = 0;
	new buffer[AC_IP_LENGTH];

	for (new i = 0; i < MAX_PLAYERS; i++)
	{
		if (i == exclude) continue;
		if (!IsPlayerConnected(i)) continue;

		GetPlayerIp(i, buffer, sizeof buffer);
		if (!strcmp(buffer, ip, false))
		{
			count++;
		}
	}
	return count;
}

static stock bool:AC_TrackIPConnect(const ip[])
{
	new now = GetTickCount();

	for (new i = 0; i < AC_MAX_IP_ENTRIES; i++)
	{
		if (AC_IPEntryUsed[i] && (now - AC_IPEntryReset[i]) > AC_IP_TRACK_WINDOW)
		{
			AC_IPEntryUsed[i] = false;
			AC_IPEntryCount[i] = 0;
		}
	}

	for (new i = 0; i < AC_MAX_IP_ENTRIES; i++)
	{
		if (AC_IPEntryUsed[i] && !strcmp(AC_IPEntry[i], ip, false))
		{
			AC_IPEntryCount[i]++;
			return (AC_IPEntryCount[i] > AC_MAX_CONNECTS_PER_WINDOW);
		}
	}

	for (new i = 0; i < AC_MAX_IP_ENTRIES; i++)
	{
		if (!AC_IPEntryUsed[i])
		{
			AC_IPEntryUsed[i] = true;
			strmid(AC_IPEntry[i], ip, 0, AC_IP_LENGTH - 1, AC_IP_LENGTH);
			AC_IPEntry[i][AC_IP_LENGTH - 1] = '\0';
			AC_IPEntryCount[i] = 1;
			AC_IPEntryReset[i] = now;
			return false;
		}
	}
	return false;
}

static stock AC_GraceRemaining(grace[E_AC_GRACE], now)
{
	new elapsed = now - grace[AC_GraceStart];
	if (elapsed >= 0 && elapsed < grace[AC_GraceDuration])
	{
		return grace[AC_GraceDuration] - elapsed;
	}
	grace[AC_GraceDuration] = 0;
	return 0;
}

static stock AC_StartGrace(grace[E_AC_GRACE], now, ms)
{
	if (ms <= 0 || AC_GraceRemaining(grace, now) >= ms) return;
	grace[AC_GraceStart] = now;
	grace[AC_GraceDuration] = ms;
}

static stock AC_ResetMovement(playerid)
{
	AC_HasLastPos[playerid] = false;
	AC_SpeedTicks[playerid] = 0;
	AC_AirTicks[playerid] = 0;
	AC_FlyTicks[playerid] = 0;
}

static stock AC_ClearWeaponState(playerid)
{
	for (new slot = 0; slot < _:MAX_WEAPON_SLOTS; slot++)
	{
		AC_GrantedAmmo[playerid][AC_SlotWeapon[playerid][slot]] = 0;
		AC_SlotWeapon[playerid][slot] = 0;
		AC_PreGrantWeapon[playerid][slot] = 0;
		AC_SlotGrace[playerid][slot][AC_GraceDuration] = 0;
	}
	AC_LastInventoryTick[playerid] = 0;
}

static stock AC_ResetPlayerState(playerid)
{
	if (playerid < 0 || playerid >= MAX_PLAYERS) return;

	for (new i = 0; i < AC_MAX_CODES; i++)
	{
		AC_LastTriggerTick[playerid][i] = 0;
	}

	AC_MoveGrace[playerid][AC_GraceDuration] = 0;
	AC_MoneyGrace[playerid][AC_GraceDuration] = 0;
	AC_ResetMovement(playerid);

	AC_ExpectedMoney[playerid] = 0;
	AC_MoneyTracked[playerid]  = false;

	AC_LastShotTick[playerid]    = 0;
	AC_LastWeapon[playerid]      = 0;
	AC_ShotWindowStart[playerid] = 0;
	AC_ShotCount[playerid]       = 0;

	AC_ClearWeaponState(playerid);
}

stock AC_Init()
{
	if (AC_Initialized) return;

	for (new i = 0; i < AC_MAX_CODES; i++)
	{
		AC_CODE_TRIGGER_TYPE[i] = AC_CODE_TRIGGER_TYPE_WARNING;
	}
	for (new i = 0; i < AC_MAX_IP_ENTRIES; i++)
	{
		AC_IPEntryUsed[i] = false;
	}

	AC_Initialized = true;
	printf("[AC] PawnGuard v%s ready (%d codes).", AC_VERSION, AC_MAX_CODES);
}

stock bool:AC_SetCodeTriggerType(codeid, triggerType)
{
	if (codeid < 0 || codeid >= AC_MAX_CODES) return false;
	if (triggerType < AC_CODE_TRIGGER_TYPE_DISABLED || triggerType > AC_CODE_TRIGGER_TYPE_BAN) return false;

	AC_CODE_TRIGGER_TYPE[codeid] = triggerType;
	return true;
}

stock bool:AC_GetCodeName(codeid, dest[], len = sizeof dest)
{
	if (codeid < 0 || codeid >= AC_MAX_CODES) return false;
	format(dest, len, "%s - %s", AC_CODE[codeid], AC_CODE_NAME[codeid]);
	return true;
}

stock bool:AC_GetTriggerTypeName(triggerType, dest[], len = sizeof dest)
{
	if (triggerType < 0 || triggerType >= AC_MAX_TRIGGER_TYPES) return false;
	AC_SafeCopy(dest, len, AC_TRIGGER_TYPE_NAME[triggerType]);
	return true;
}

stock AC_SkipChecks(playerid, milliseconds = 1000)
{
	if (playerid < 0 || playerid >= MAX_PLAYERS) return;
	new now = GetTickCount();
	if (milliseconds > 0)
	{
		AC_StartGrace(AC_MoveGrace[playerid], now, milliseconds);
		AC_StartGrace(AC_MoneyGrace[playerid], now, milliseconds);
		AC_MoneyTracked[playerid] = false;
	}
	else
	{
		AC_MoveGrace[playerid][AC_GraceDuration] = 0;
		AC_MoneyGrace[playerid][AC_GraceDuration] = 0;
	}
	AC_ResetMovement(playerid);
}

stock AC_TeleportPlayer(playerid, Float:x, Float:y, Float:z, interior = -1)
{
	AC_SkipChecks(playerid, AC_STATE_GRACE);
	if (interior >= 0)
	{
		SetPlayerInterior(playerid, interior);
	}
	return SetPlayerPos(playerid, x, y, z);
}

static stock AC_BalanceAfterGrant(balance, amount)
{
	if (amount > 0 && balance > AC_MAX_MONEY - amount) return AC_MAX_MONEY;
	if (amount < 0 && balance < cellmin - amount) return cellmin;
	return min(balance + amount, AC_MAX_MONEY);
}

stock bool:AC_GivePlayerMoney(playerid, amount)
{
	if (!IsPlayerConnected(playerid)) return false;
	new actual = GetPlayerMoney(playerid);
	new expected = AC_MoneyTracked[playerid] ? min(actual, AC_ExpectedMoney[playerid]) : actual;
	new delta = AC_BalanceAfterGrant(actual, min(amount, AC_MAX_MONEY_GRANT)) - actual;
	if (!GivePlayerMoney(playerid, delta)) return false;

	AC_ExpectedMoney[playerid] = AC_BalanceAfterGrant(expected, delta);
	AC_MoneyTracked[playerid] = true;
	return true;
}

stock bool:AC_ResetPlayerMoney(playerid)
{
	if (!IsPlayerConnected(playerid) || !ResetPlayerMoney(playerid)) return false;
	AC_ExpectedMoney[playerid] = 0;
	AC_MoneyTracked[playerid] = true;
	return true;
}

static stock WEAPON_SLOT:AC_WeaponSlot(WEAPON:weaponid)
{
	new id = _:weaponid;
	if (id < 0 || id >= _:MAX_WEAPONS || (id >= 19 && id <= 21)) return UNKNOWN_WEAPON_SLOT;
	return GetWeaponSlot(weaponid);
}

static stock AC_SetSlotAllowance(playerid, WEAPON_SLOT:slot, WEAPON:weaponid, ammo)
{
	AC_GrantedAmmo[playerid][AC_SlotWeapon[playerid][_:slot]] = 0;
	AC_SlotWeapon[playerid][_:slot] = _:weaponid;
	AC_PreGrantWeapon[playerid][_:slot] = 0;
	AC_GrantedAmmo[playerid][_:weaponid] = (weaponid == WEAPON_FIST) ? 0 : ammo;
	AC_StartGrace(AC_SlotGrace[playerid][_:slot], GetTickCount(), AC_WEAPON_SYNC_GRACE);
}

stock bool:AC_AuthorizeWeapon(playerid, WEAPON:weaponid, ammo)
{
	if (!IsPlayerConnected(playerid) || ammo < 0) return false;
	new WEAPON_SLOT:slot = AC_WeaponSlot(weaponid);
	if (_:slot < 0 || _:slot >= _:MAX_WEAPON_SLOTS) return false;
	AC_SetSlotAllowance(playerid, slot, weaponid, ammo);
	return true;
}

static stock AC_SpawnWeaponState(playerid)
{
	AC_ClearWeaponState(playerid);
	new team, skin, Float:x, Float:y, Float:z, Float:angle;
	new WEAPON:weapons[3], rounds[3];
	if (!GetSpawnInfo(playerid, team, skin, x, y, z, angle,
		weapons[0], rounds[0], weapons[1], rounds[1], weapons[2], rounds[2])) return;
	for (new i = 0; i < sizeof weapons; i++)
	{
		if (weapons[i] == WEAPON_FIST || rounds[i] < 0) continue;
		new WEAPON_SLOT:slot = AC_WeaponSlot(weapons[i]);
		if (_:slot < 0 || _:slot >= _:MAX_WEAPON_SLOTS) continue;
		new carried = AC_GrantedAmmo[playerid][AC_SlotWeapon[playerid][_:slot]];
		AC_SetSlotAllowance(playerid, slot, weapons[i], min(carried, cellmax - rounds[i]) + rounds[i]);
	}
}

stock bool:AC_GivePlayerWeapon(playerid, WEAPON:weaponid, ammo)
{
	if (!IsPlayerConnected(playerid)) return false;
	new WEAPON_SLOT:slot = AC_WeaponSlot(weaponid);
	if (_:slot < 0 || _:slot >= _:MAX_WEAPON_SLOTS) return false;

	// GTA can carry ammunition into a replacement weapon in the same slot.
	new previous = AC_SlotWeapon[playerid][_:slot], carried;
	new WEAPON:held, rounds;
	if (!GetPlayerWeaponData(playerid, slot, held, rounds) || rounds < 0) held = WEAPON_FIST;
	if (previous != 0)
	{
		carried = AC_GrantedAmmo[playerid][previous];
		new bool:knownPending = _:held == AC_PreGrantWeapon[playerid][_:slot] && rounds <= AC_PreGrantAmmo[playerid][_:slot];
		if (!knownPending && (_:held != previous || rounds > carried)) held = WEAPON_FIST;
	}
	else if (held != WEAPON_FIST)
	{
		carried = rounds;
	}

	ammo = clamp(ammo, 0, AC_MAX_WEAPON_AMMO);
	if (!GivePlayerWeapon(playerid, weaponid, ammo)) return false;
	AC_SetSlotAllowance(playerid, slot, weaponid, min(carried, cellmax - ammo) + ammo);
	if (held != WEAPON_FIST && (held != weaponid || ammo > 0))
	{
		AC_PreGrantWeapon[playerid][_:slot] = _:held;
		AC_PreGrantAmmo[playerid][_:slot] = rounds;
	}
	return true;
}

stock bool:AC_ResetPlayerWeapons(playerid)
{
	if (!IsPlayerConnected(playerid) || !ResetPlayerWeapons(playerid)) return false;
	AC_ClearWeaponState(playerid);
	return true;
}

stock bool:AC_TriggerDetection(playerid, codeid, const details[])
{
	new triggerType, now;
	new name[MAX_PLAYER_NAME + 1];
	new ip[AC_IP_LENGTH];
	new safeDetails[128];

	if (!AC_Initialized) AC_Init();

	if (playerid < 0 || playerid >= MAX_PLAYERS) return false;
	if (!IsPlayerConnected(playerid) || AC_IS_ADMIN(playerid)) return false;
	if (codeid < 0 || codeid >= AC_MAX_CODES) return false;

	triggerType = AC_CODE_TRIGGER_TYPE[codeid];
	if (triggerType == AC_CODE_TRIGGER_TYPE_DISABLED) return false;
	if (IsPlayerNPC(playerid) && triggerType != AC_CODE_TRIGGER_TYPE_WARNING) return false;

	now = GetTickCount();
	if (AC_LastTriggerTick[playerid][codeid] != 0
		&& (now - AC_LastTriggerTick[playerid][codeid]) < (AC_TRIGGER_ANTIFLOOD_TIME * 1000))
	{
		return false;
	}
	AC_LastTriggerTick[playerid][codeid] = now;

	GetPlayerName(playerid, name, sizeof name);
	GetPlayerIp(playerid, ip, sizeof ip);
	AC_SafeCopy(safeDetails, sizeof safeDetails, details);

	AC_CODE_TRIGGERED_COUNT[codeid]++;

	printf("[AC PawnGuard] %s (id=%d ip=%s) -> %s %s | %s",
		name, playerid, ip, AC_CODE[codeid], AC_CODE_NAME[codeid], safeDetails);

	if (funcidx("AC_OnDetectionLog") != -1)
	{
		CallLocalFunction("AC_OnDetectionLog", "iiis", playerid, codeid, triggerType, safeDetails);
	}

	switch (triggerType)
	{
		case AC_CODE_TRIGGER_TYPE_WARNING:
		{
			new message[168];
			format(message, sizeof message, "[AC] %s (id=%d) - %s %s: %s",
				name, playerid, AC_CODE[codeid], AC_CODE_NAME[codeid], safeDetails);
			AC_SendAdminAlert(message);
		}
		case AC_CODE_TRIGGER_TYPE_KICK:
		{
			new message[100];
			format(message, sizeof message, "Kicked by PawnGuard: %s", AC_CODE_NAME[codeid]);
			SendClientMessage(playerid, AC_ALERT_COLOUR, message);
			Kick(playerid);
		}
		case AC_CODE_TRIGGER_TYPE_BAN:
		{
			new reason[100];
			format(reason, sizeof reason, "AC %s %s: %s",
				AC_CODE[codeid], AC_CODE_NAME[codeid], safeDetails);
			BanEx(playerid, reason);
		}
	}
	return true;
}

static stock AC_CheckMoney(playerid, now)
{
	new money = GetPlayerMoney(playerid);
	if (AC_GraceRemaining(AC_MoneyGrace[playerid], now) > 0)
	{
		AC_ExpectedMoney[playerid] = min(money, AC_MAX_MONEY);
		AC_MoneyTracked[playerid] = true;
		return;
	}
	if (!AC_MoneyTracked[playerid])
	{
		AC_ExpectedMoney[playerid] = min(money, AC_MAX_MONEY);
		AC_MoneyTracked[playerid] = true;
	}
	if (money > AC_MAX_MONEY)
	{
		new details[64];
		format(details, sizeof details, "money %d above maximum %d", money, AC_MAX_MONEY);
		AC_TriggerDetection(playerid, AC_CODE_MONEY, details);
	}
	else if (money <= AC_ExpectedMoney[playerid])
	{
		AC_ExpectedMoney[playerid] = money;
	}
	else if (AC_ExpectedMoney[playerid] <= cellmax - AC_MONEY_TOLERANCE
		&& money > AC_ExpectedMoney[playerid] + AC_MONEY_TOLERANCE)
	{
		new details[64];
		format(details, sizeof details, "balance %d, authorized %d", money, AC_ExpectedMoney[playerid]);
		AC_TriggerDetection(playerid, AC_CODE_MONEY, details);
	}
}

static stock AC_CheckWeapons(playerid, now)
{
	new elapsed = now - AC_LastInventoryTick[playerid];
	if (elapsed >= 0 && elapsed < 500) return;
	AC_LastInventoryTick[playerid] = now;

	for (new slot = 0; slot < _:MAX_WEAPON_SLOTS; slot++)
	{
		new expected = AC_SlotWeapon[playerid][slot];
		if (!expected || AC_GraceRemaining(AC_SlotGrace[playerid][slot], now) > 0) continue;
		new WEAPON:held, ammo;
		if (!GetPlayerWeaponData(playerid, WEAPON_SLOT:slot, held, ammo)) continue;
		if (held == WEAPON_FIST) continue;
		// An older inventory update can arrive after the grant's grace period.
		if (_:held == AC_PreGrantWeapon[playerid][slot] && ammo >= 0 && ammo <= AC_PreGrantAmmo[playerid][slot]) continue;
		new details[80];
		if (_:held != expected)
		{
			format(details, sizeof details, "slot %d holds %d, authorized %d", slot, _:held, expected);
			AC_TriggerDetection(playerid, AC_CODE_WEAPON, details);
			continue;
		}
		AC_PreGrantWeapon[playerid][slot] = 0;
		// Melee and wearable items do not have a consumable round count.
		if (slot < _:WEAPON_SLOT_PISTOL || slot > _:WEAPON_SLOT_EQUIPMENT || ammo < 0) continue;
		if (ammo > AC_GrantedAmmo[playerid][expected])
		{
			format(details, sizeof details, "weapon %d has %d rounds, authorized %d",
				expected, ammo, AC_GrantedAmmo[playerid][expected]);
			AC_TriggerDetection(playerid, AC_CODE_AMMO_ADD, details);
		}
		else
		{
			AC_GrantedAmmo[playerid][expected] = ammo;
		}
	}
}

static stock bool:AC_CheckWeaponShot(playerid, weaponid, hittype, hitid, Float:fX, Float:fY, Float:fZ)
{
	new now;

	if (!IsPlayerConnected(playerid)) return true;
	if (IsPlayerNPC(playerid) || AC_IS_ADMIN(playerid)) return true;

	if (!AC_IsValidBulletWeapon(weaponid))
	{
		new details[48];
		format(details, sizeof details, "fired invalid weapon id %d", weaponid);
		AC_TriggerDetection(playerid, AC_CODE_WEAPON_CRASHER, details);
		return false;
	}

	now = GetTickCount();

	if (AC_ShotWindowStart[playerid] == 0 || (now - AC_ShotWindowStart[playerid]) > AC_RAPIDFIRE_WINDOW)
	{
		AC_ShotWindowStart[playerid] = now;
		AC_ShotCount[playerid] = 0;
	}
	AC_ShotCount[playerid]++;

	if (AC_ShotCount[playerid] > AC_RAPIDFIRE_MAX_SHOTS)
	{
		new details[64];
		format(details, sizeof details, "%d shots in %dms (weapon %d)",
			AC_ShotCount[playerid], AC_RAPIDFIRE_WINDOW, weaponid);
		AC_TriggerDetection(playerid, AC_CODE_RAPID_FIRE, details);
		AC_ShotCount[playerid] = 0;
		AC_ShotWindowStart[playerid] = now;
	}

	AC_LastShotTick[playerid] = now;
	AC_LastWeapon[playerid] = weaponid;

	if (hittype == _:BULLET_HIT_TYPE_PLAYER && hitid != playerid && IsPlayerConnected(hitid)
		&& (weaponid == 30 || weaponid == 31 || weaponid == 33 || weaponid == 34))
	{
		new Float:sx, Float:sy, Float:sz;
		new Float:hx, Float:hy, Float:hz;
		new Float:dx, Float:dy, Float:dz;
		new Float:distance;

		GetPlayerPos(playerid, sx, sy, sz);
		GetPlayerPos(hitid, hx, hy, hz);

		hx += fX; hy += fY; hz += fZ;

		dx = hx - sx;
		dy = hy - sy;
		dz = hz - sz;
		distance = VectorSize(dx, dy, dz);

		if (distance > AC_SILENT_AIM_MIN_DISTANCE)
		{
			new Float:camX, Float:camY, Float:camZ;
			new Float:targetAngle, Float:camAngle, Float:delta;

			GetPlayerCameraFrontVector(playerid, camX, camY, camZ);

			if (VectorSize(camX, camY, 0.0) > 0.1)
			{
				targetAngle = atan2(dy, dx);
				camAngle = atan2(camY, camX);
				delta = AC_AngleDiff(camAngle, targetAngle);

				if (delta > AC_SILENT_AIM_ANGLE)
				{
					new details[80];
					format(details, sizeof details, "aim off by %.1f deg (w=%d d=%.1f)",
						delta, weaponid, distance);
					AC_TriggerDetection(playerid, AC_CODE_PRO_AIM, details);
				}
			}
		}
	}
	return true;
}

static stock AC_CheckDamage(playerid, damagedid, Float:amount, weaponid)
{
	if (!IsPlayerConnected(playerid) || !IsPlayerConnected(damagedid)) return;
	if (playerid == damagedid) return;
	if (IsPlayerNPC(playerid) || AC_IS_ADMIN(playerid)) return;

	// open.mp reports all fire and explosions by cause, even when damage arrives later.
	new bool:delayedDamage = weaponid == _:WEAPON_FLAMETHROWER || weaponid == _:REASON_EXPLOSION;
	if (!delayedDamage && GetPlayerState(playerid) == PLAYER_STATE_WASTED)
	{
		new details[64];
		format(details, sizeof details, "damage %.1f while wasted (w=%d)", amount, weaponid);
		AC_TriggerDetection(playerid, AC_CODE_FAKE_KILL, details);
		return;
	}

	if (!delayedDamage && AC_IsFirearm(weaponid))
	{
		new Float:distance = AC_PlayerDistance(playerid, damagedid);
		if (distance > AC_MAX_HIT_DISTANCE)
		{
			new details[80];
			format(details, sizeof details, "hit at %.1f units (max %.1f)", distance, AC_MAX_HIT_DISTANCE);
			AC_TriggerDetection(playerid, AC_CODE_FAKE_KILL, details);
		}
	}

	if (amount > AC_MAX_SINGLE_DAMAGE)
	{
		new details[64];
		format(details, sizeof details, "single hit %.1f damage (w=%d)", amount, weaponid);
		AC_TriggerDetection(playerid, AC_CODE_FAKE_KILL, details);
	}
}

static stock bool:AC_Sustained(bool:condition, &count, required)
{
	if (!condition)
	{
		count = 0;
		return false;
	}
	if (++count < required) return false;
	count = 0;
	return true;
}

static stock bool:AC_LandVehicle(vehicleModel)
{
	// Aircraft, hovercraft, boats and rail vehicles have different movement physics.
	switch (vehicleModel)
	{
		case 417, 425, 447, 460, 464, 465, 469, 476, 487, 488, 497, 501,
			511, 512, 513, 519, 520, 548, 553, 563, 577, 592, 593,
			430, 446, 452, 453, 454, 472, 473, 484, 493, 539, 595,
			449, 537, 538, 569, 570, 590: return false;
	}
	return vehicleModel >= 400 && vehicleModel <= 611;
}

static stock bool:AC_AirborneEvidence(playerid, Float:x, Float:y, Float:z, bool:driving, bool:drifting)
{
	#if defined AC_GET_GROUND_Z
		new Float:surface;
		if (AC_GET_GROUND_Z(playerid, x, y, z, surface)) return (z - surface > AC_FLY_MIN_HEIGHT);
	#else
		#pragma unused x, y, z
	#endif

	// Stock open.mp has no terrain query. Use a velocity discrepancy or a falling animation.
	if (drifting) return true;
	if (driving) return false;
	static lastAnimation[MAX_PLAYERS], bool:falling[MAX_PLAYERS];
	new animation = GetPlayerAnimationIndex(playerid);
	if (animation <= 0) return false;
	if (animation != lastAnimation[playerid])
	{
		new library[16], name[32];
		falling[playerid] = GetAnimationName(animation, library, sizeof library, name, sizeof name)
			&& !strcmp(library, "PED", true) && (!strcmp(name, "FALL_fall", true) || !strcmp(name, "FALL_glide", true));
		lastAnimation[playerid] = animation;
	}
	return falling[playerid];
}

static stock AC_CheckMovement(playerid, PLAYER_STATE:pstate, now)
{
	if (IsPlayerNPC(playerid)) return;
	if ((pstate != PLAYER_STATE_ONFOOT && pstate != PLAYER_STATE_DRIVER)
		|| AC_GraceRemaining(AC_MoveGrace[playerid], now) > 0)
	{
		AC_ResetMovement(playerid);
		return;
	}

	new Float:x, Float:y, Float:z;
	if (!GetPlayerPos(playerid, x, y, z)) return;
	new elapsed = now - AC_LastMoveTick[playerid];
	new Float:dx = x - AC_LastX[playerid], Float:dy = y - AC_LastY[playerid], Float:dz = z - AC_LastZ[playerid];
	new bool:hadSample = AC_HasLastPos[playerid];
	AC_LastX[playerid] = x;
	AC_LastY[playerid] = y;
	AC_LastZ[playerid] = z;
	AC_LastMoveTick[playerid] = now;
	AC_HasLastPos[playerid] = true;
	if (!hadSample || elapsed < 0) return;

	new bool:driving = (pstate == PLAYER_STATE_DRIVER);
	new Float:limit = driving ? (2.0 * AC_TELEPORT_DISTANCE) : AC_TELEPORT_DISTANCE;
	if (elapsed > 1000)
	{
		limit *= float(elapsed) / 1000.0;
		AC_SpeedTicks[playerid] = AC_AirTicks[playerid] = AC_FlyTicks[playerid] = 0;
	}
	new Float:step = VectorSize(dx, dy, dz);
	if (step > limit)
	{
		new details[80];
		format(details, sizeof details, "jump %.1f units in %d ms", step, elapsed);
		AC_TriggerDetection(playerid, driving ? AC_CODE_TELEPORT_VEHICLE : AC_CODE_TELEPORT_ONFOOT, details);
		return;
	}

	new vehicleid, Float:vx, Float:vy, Float:vz;
	if (driving)
	{
		vehicleid = GetPlayerVehicleID(playerid);
		if (!GetVehicleVelocity(vehicleid, vx, vy, vz)) return;
	}
	else if (!GetPlayerVelocity(playerid, vx, vy, vz)) return;

	new Float:horizontal = VectorSize(vx, vy, 0.0);
	new Float:moveSpeed = driving ? VectorSize(vx, vy, vz) : horizontal;
	new Float:maxSpeed = driving ? AC_MAX_VEHICLE_SPEED : AC_MAX_ONFOOT_SPEED;
	if (AC_Sustained(moveSpeed > maxSpeed, AC_SpeedTicks[playerid], AC_SPEED_TICKS_REQUIRED))
	{
		new details[48];
		format(details, sizeof details, "speed %.2f", moveSpeed);
		AC_TriggerDetection(playerid, driving ? AC_CODE_SPEEDHACK_VEHICLE : AC_CODE_SPEEDHACK_ONFOOT, details);
	}

	new Float:travel = VectorSize(dx, dy, 0.0);
	// GTA velocity units correspond to about 50 world units per second.
	new bool:drifting = elapsed > 0 && elapsed <= 1000 && horizontal < AC_AIRBREAK_MAX_VERTICAL
		&& travel > 0.25 && travel > (AC_AIRBREAK_MIN_HORIZONTAL * 0.05 * float(elapsed));
	new Float:maxVertical = driving ? AC_FLY_MAX_VERTICAL : AC_AIRBREAK_MAX_VERTICAL;
	new bool:airborne = false;
	if (AC_AbsFloat(vz) < maxVertical && (drifting || horizontal > AC_AIRBREAK_MIN_HORIZONTAL))
	{
		if (driving)
		{
			new cab = GetVehicleCab(vehicleid);
			if ((cab == 0 || cab == INVALID_VEHICLE_ID) && AC_LandVehicle(GetVehicleModel(vehicleid)))
				airborne = AC_AirborneEvidence(playerid, x, y, z, true, drifting);
		}
		else if (GetPlayerSpecialAction(playerid) != SPECIAL_ACTION_USEJETPACK
			&& GetPlayerWeapon(playerid) != WEAPON_PARACHUTE
			&& GetPlayerSurfingVehicleID(playerid) == INVALID_VEHICLE_ID
			&& GetPlayerSurfingObjectID(playerid) == INVALID_OBJECT_ID
			&& GetPlayerSurfingPlayerObjectID(playerid) == INVALID_OBJECT_ID)
		{
			airborne = AC_AirborneEvidence(playerid, x, y, z, false, drifting);
		}
	}
	if (AC_Sustained(!driving && airborne && drifting, AC_AirTicks[playerid], AC_AIRBREAK_TICKS_REQUIRED))
		AC_TriggerDetection(playerid, AC_CODE_AIRBREAK_ONFOOT, "sustained travel without matching velocity");
	if (AC_Sustained(airborne && (driving || !drifting), AC_FlyTicks[playerid], AC_FLY_TICKS_REQUIRED))
		AC_TriggerDetection(playerid, driving ? AC_CODE_FLYHACK_VEHICLE : AC_CODE_FLYHACK_ONFOOT, "sustained level motion in air");
}

public OnGameModeInit()
{
	AC_Init();
	if (funcidx("AC_OnGameModeInit") != -1)
		return CallLocalFunction("AC_OnGameModeInit", "");
	return 1;
}

public OnPlayerConnect(playerid)
{
	new ip[AC_IP_LENGTH];
	new count;
	new maxPerIp = AC_MAX_CONNECTIONS_PER_IP;

	AC_ResetPlayerState(playerid);
	if (!AC_Initialized) AC_Init();

	new bool:checkLimits = !(AC_IS_ADMIN(playerid));
	GetPlayerIp(playerid, ip, sizeof ip);

	if (checkLimits && maxPerIp > 0)
	{
		count = AC_CountIP(ip, playerid);
		if (count >= maxPerIp)
		{
			new details[96];
			format(details, sizeof details, "%d live connections from %s", count + 1, ip);
			AC_TriggerDetection(playerid, AC_CODE_DDOS, details);
			Kick(playerid);
		}
	}

	// Count every connection for other players sharing the same IP.
	if (AC_TrackIPConnect(ip) && checkLimits)
	{
		new details[96];
		format(details, sizeof details, "rapid reconnects from %s", ip);
		AC_TriggerDetection(playerid, AC_CODE_RECONNECT, details);
		Kick(playerid);
	}

	if (funcidx("AC_OnPlayerConnect") != -1)
		return CallLocalFunction("AC_OnPlayerConnect", "i", playerid);
	return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
	AC_ResetPlayerState(playerid);

	if (funcidx("AC_OnPlayerDisconnect") != -1)
		return CallLocalFunction("AC_OnPlayerDisconnect", "ii", playerid, reason);
	return 1;
}

public OnPlayerSpawn(playerid)
{
	AC_StartGrace(AC_MoveGrace[playerid], GetTickCount(), AC_SPAWN_GRACE);
	AC_ResetMovement(playerid);
	AC_SpawnWeaponState(playerid);
	AC_ExpectedMoney[playerid] = min(GetPlayerMoney(playerid), AC_MAX_MONEY);
	AC_MoneyTracked[playerid] = true;

	if (funcidx("AC_OnPlayerSpawn") != -1)
		return CallLocalFunction("AC_OnPlayerSpawn", "i", playerid);
	return 1;
}

public OnPlayerStateChange(playerid, PLAYER_STATE:newstate, PLAYER_STATE:oldstate)
{
	AC_ResetMovement(playerid);
	if (newstate == PLAYER_STATE_DRIVER || newstate == PLAYER_STATE_PASSENGER
		|| oldstate == PLAYER_STATE_DRIVER || oldstate == PLAYER_STATE_PASSENGER)
		AC_StartGrace(AC_MoveGrace[playerid], GetTickCount(), AC_STATE_GRACE);

	if (funcidx("AC_OnPlayerStateChange") != -1)
		return CallLocalFunction("AC_OnPlayerStateChange", "iii", playerid, _:newstate, _:oldstate);
	return 1;
}

public OnPlayerUpdate(playerid)
{
	if (IsPlayerConnected(playerid))
	{
		new PLAYER_STATE:pstate = GetPlayerState(playerid);
		if (AC_IS_ADMIN(playerid))
		{
			// Start a new movement sample and shot window when staff duty ends.
			AC_ResetMovement(playerid);
			AC_ShotWindowStart[playerid] = 0;
		}
		else if (pstate == PLAYER_STATE_ONFOOT
			|| pstate == PLAYER_STATE_DRIVER
			|| pstate == PLAYER_STATE_PASSENGER)
		{
			new now = GetTickCount();
			AC_CheckMoney(playerid, now);
			AC_CheckWeapons(playerid, now);
			AC_CheckMovement(playerid, pstate, now);
		}
	}

	if (funcidx("AC_OnPlayerUpdate") != -1)
		return CallLocalFunction("AC_OnPlayerUpdate", "i", playerid);
	return 1;
}

public OnPlayerWeaponShot(playerid, WEAPON:weaponid, BULLET_HIT_TYPE:hittype, hitid, Float:fX, Float:fY, Float:fZ)
{
	new bool:allow = AC_CheckWeaponShot(playerid, _:weaponid, _:hittype, hitid, fX, fY, fZ);

	if (funcidx("AC_OnPlayerWeaponShot") != -1)
	{
		new result = CallLocalFunction("AC_OnPlayerWeaponShot", "iiiifff",
			playerid, _:weaponid, _:hittype, hitid, fX, fY, fZ);
		if (result == 0) allow = false;
	}

	return allow ? 1 : 0;
}

public OnPlayerGiveDamage(playerid, damagedid, Float:amount, WEAPON:weaponid, bodypart)
{
	AC_CheckDamage(playerid, damagedid, amount, _:weaponid);

	if (funcidx("AC_OnPlayerGiveDamage") != -1)
		return CallLocalFunction("AC_OnPlayerGiveDamage", "iifii",
			playerid, damagedid, amount, _:weaponid, bodypart);
	return 1;
}

#if defined _ALS_OnGameModeInit
	#undef OnGameModeInit
#else
	#define _ALS_OnGameModeInit
#endif
#define OnGameModeInit AC_OnGameModeInit
forward AC_OnGameModeInit();

#if defined _ALS_OnPlayerConnect
	#undef OnPlayerConnect
#else
	#define _ALS_OnPlayerConnect
#endif
#define OnPlayerConnect AC_OnPlayerConnect
forward AC_OnPlayerConnect(playerid);

#if defined _ALS_OnPlayerDisconnect
	#undef OnPlayerDisconnect
#else
	#define _ALS_OnPlayerDisconnect
#endif
#define OnPlayerDisconnect AC_OnPlayerDisconnect
forward AC_OnPlayerDisconnect(playerid, reason);

#if defined _ALS_OnPlayerSpawn
	#undef OnPlayerSpawn
#else
	#define _ALS_OnPlayerSpawn
#endif
#define OnPlayerSpawn AC_OnPlayerSpawn
forward AC_OnPlayerSpawn(playerid);

#if defined _ALS_OnPlayerStateChange
	#undef OnPlayerStateChange
#else
	#define _ALS_OnPlayerStateChange
#endif
#define OnPlayerStateChange AC_OnPlayerStateChange
forward AC_OnPlayerStateChange(playerid, PLAYER_STATE:newstate, PLAYER_STATE:oldstate);

#if defined _ALS_OnPlayerUpdate
	#undef OnPlayerUpdate
#else
	#define _ALS_OnPlayerUpdate
#endif
#define OnPlayerUpdate AC_OnPlayerUpdate
forward AC_OnPlayerUpdate(playerid);

#if defined _ALS_OnPlayerWeaponShot
	#undef OnPlayerWeaponShot
#else
	#define _ALS_OnPlayerWeaponShot
#endif
#define OnPlayerWeaponShot AC_OnPlayerWeaponShot
forward AC_OnPlayerWeaponShot(playerid, WEAPON:weaponid, BULLET_HIT_TYPE:hittype, hitid, Float:fX, Float:fY, Float:fZ);

#if defined _ALS_OnPlayerGiveDamage
	#undef OnPlayerGiveDamage
#else
	#define _ALS_OnPlayerGiveDamage
#endif
#define OnPlayerGiveDamage AC_OnPlayerGiveDamage
forward AC_OnPlayerGiveDamage(playerid, damagedid, Float:amount, WEAPON:weaponid, bodypart);
