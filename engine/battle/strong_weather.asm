TryStartBattleWeather:
	ld hl, wBattleWeather
	cp [hl]
	ret z

TryChangeBattleWeather:
	ld c, a
	ld a, [wDifficulty]
	cp DIFFICULTY_HARD
	jr nz, .unlocked
	ld a, [wLinkMode]
	and a
	jr nz, .unlocked
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_weather
	ld a, [wStrongWeather]
	and a
	jr z, .unlocked

	push bc
	ld a, [wBattleMonSpecies]
	ld hl, StrongWeatherBypassPokemon
	ld de, 1
	call IsInArray
	pop bc
	jr nc, .blocked

.unlocked
	xor a
	jr .apply

.enemy_weather
	ld a, c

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

PrintStrongWeatherBlocked:
	ld hl, StrongWeatherBlockedText
	jp StdBattleTextbox
