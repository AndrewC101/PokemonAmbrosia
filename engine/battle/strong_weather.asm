TryStartSwitchInWeather:
	ld hl, wBattleWeather
	cp [hl]
	jr nz, TryChangeBattleWeather

	newfarcall GetCurrentMonCore
	ld hl, StrongWeatherSourcePokemon
	call CheckStrongWeatherSpecies
	jr nc, .same_weather
	ld a, 1
	ld [wStrongWeather], a
.same_weather
	xor a
	ret

TryStartBattleWeather:
	ld hl, wBattleWeather
	cp [hl]
	ret z

TryChangeBattleWeather:
	ld c, a
	ldh a, [hBattleTurn]
	and a
	ld a, [wBattleMonSpecies]
	jr z, .check_lock
	ld a, [wEnemyMonSpecies]

.check_lock
	ld d, a
	ld a, [wStrongWeather]
	and a
	ld a, d
	jr z, .check_source
	push af
	ld hl, StrongWeatherBypassPokemon
	call CheckStrongWeatherSpecies
	jr nc, .blocked
	pop af

.check_source
	ld hl, StrongWeatherSourcePokemon
	call CheckStrongWeatherSpecies
	ld a, 0
	adc a, 0
	ld [wStrongWeather], a
	ld a, c
	ld [wBattleWeather], a
	ld a, b
	ld [wWeatherCount], a
	or 1
	ret

.blocked
	pop af
	scf
	ret

CheckStrongWeatherSpecies:
	push bc
	ld de, 1
	call IsInArray
	pop bc
	ret

TryClearBattleWeather:
	call HasWeatherToClear
	jr z, .clear_field
	xor a
	ld b, a
	call TryChangeBattleWeather
	ret c
.clear_field
	newfarcall ClearFieldWeatherAndLock
	ld a, 1
	and a
	ret

ClearDefogSwitchWeather:
	call HasWeatherToClear
	jr nz, .clear_weather
	newfarcall GetCurrentMonCore
	cp RAYQUAZA
	jr nz, .no_weather
	xor a
	ld b, a
	call TryChangeBattleWeather
.no_weather
	xor a
	ret

.clear_weather
	call TryClearBattleWeather
	ret nc
	call PrintStrongWeatherBlocked
	xor a
	ret

HasWeatherToClear:
	ld a, [wBattleWeather]
	and a
	ret nz
	ld a, [wFieldWeather]
	cp WEATHER_UNSET
	ret z
	and a
	ret

PrintStrongWeatherBlocked:
	ld hl, StrongWeatherBlockedText
	jp StdBattleTextbox
