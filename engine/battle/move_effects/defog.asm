BattleCommand_Defog:
	xor a
	ld b, a
	newfarcall TryChangeBattleWeather
	jp c, WeatherMoveBlocked
	newfarcall ClearFieldWeatherAndLock

; clear all screens
    ld a, 1
    ld hl, wPlayerSafeguardCount
    ld [hli], a
    ld [hli], a
    ld [hl], a
    ld hl, wEnemySafeguardCount
    ld [hli], a
    ld [hli], a
    ld [hl], a

; clear all hazards
    ld hl, wPlayerScreens
    res SCREENS_SPIKES, [hl]
	res SCREENS_STEALTH_ROCK, [hl]
	res SCREENS_TOXIC_SPIKES, [hl]
	res SCREENS_STICKY_WEB, [hl]
    ld hl, wEnemyScreens
    res SCREENS_SPIKES, [hl]
	res SCREENS_STEALTH_ROCK, [hl]
	res SCREENS_TOXIC_SPIKES, [hl]
	res SCREENS_STICKY_WEB, [hl]

; print message
	ld hl, ClearFieldText
	jp StdBattleTextbox
