TryStartBattleWeather:
	ld hl, wBattleWeather
	cp [hl]
	ret z

TryChangeBattleWeather:
	ld c, a
	ld a, [wLinkMode]
	and a
	jr nz, .unlocked
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_weather
	ld a, [wStrongWeather]
	and a
	jr z, .unlocked

	ld a, [wBattleMonSpecies]
	ld hl, StrongWeatherBypassPokemon
	call CheckStrongWeatherSpecies
	jr nc, .blocked

.unlocked
	xor a
	jr .apply

.enemy_weather
	ld a, [wEnemyMonSpecies]
	ld hl, StrongWeatherSourcePokemon
	call CheckStrongWeatherSpecies
	ld a, 0
	adc a, 0

.apply
	ld [wStrongWeather], a
	ld a, c
	ld [wBattleWeather], a
	ld a, b
	ld [wWeatherCount], a
	or 1
	ret

.blocked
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
	ret z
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
