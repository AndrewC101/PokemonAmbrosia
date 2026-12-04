TryStartBattleWeather:
	ld hl, wBattleWeather
	cp [hl]
	ret z

TryChangeBattleWeather:
	ld c, a
	call IsBattleWeatherProtected
	jr nc, .apply
	ldh a, [hBattleTurn]
	and a
	ld a, [wBattleMonSpecies]
	jr z, .check_bypass
	ld a, [wEnemyMonSpecies]

.check_bypass
	push bc
	ld hl, StrongWeatherBypassPokemon
	ld de, 1
	call IsInArray
	pop bc
	jr nc, .blocked

.apply
	ld a, c
	ld [wBattleWeather], a
	ld a, b
	ld [wWeatherCount], a
	or 1
	ret

.blocked
	scf
	ret

IsBattleWeatherProtected:
	ld a, [wBattleMode]
	and a
	ret z

	ld a, [wBattleWeather]
	push bc
	ld hl, StrongWeatherProtectors
	ld de, 2
	call IsInArray
	pop bc
	ret nc

	inc hl
	ld d, [hl]
	ld a, [wBattleMonSpecies]
	cp d
	jr nz, .check_enemy
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	jr nz, .protected

.check_enemy
	ld a, [wEnemyMonSpecies]
	cp d
	jr nz, .unprotected
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	ret z

.protected
	scf
	ret

.unprotected
	and a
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
