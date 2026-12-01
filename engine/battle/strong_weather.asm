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
	jr .apply

.unlocked
	xor a
.apply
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
