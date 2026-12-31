TryStartBattleWeather:
	ld hl, wBattleWeather
	cp [hl]
	ret z

TryChangeBattleWeather:
	ld c, a
	call IsBattleWeatherProtected
	jr nc, .apply
	ldh a, [hBattleTurn]
	ld hl, StrongWeatherBypassPokemon
	newfarcall BattleSideHasAbility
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
	ld de, 3
	call IsInArray
	jr nc, .done
	inc hl
	ld e, [hl]
	inc hl
	ld d, [hl]
	newfarcall IsDoublesBattle
	jr nz, .doubles
	newfarcall GetPlayerSpecies
	call .matches
	jr nz, .check_enemy
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	jr nz, .protected
.check_enemy
	newfarcall GetEnemySpecies
	call .matches
	jr nz, .unprotected
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	jr z, .unprotected
.protected
	scf
.done
	pop bc
	ret
.unprotected
	and a
	jr .done
.doubles
	ld a, DOUBLES_PLAYER_LEFT
.slot
	push af
	push de
	newfarcall DoublesActiveSlotSpecies
	pop de
	call .matches
	jr z, .found
	pop af
	inc a
	cp NUM_DOUBLES_SLOTS
	jr c, .slot
	jr .done
.found
	pop af
	jr .protected
.matches
	ld a, d
	cp b
	ret nz
	ld a, e
	cp c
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
