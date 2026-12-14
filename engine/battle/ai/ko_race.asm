DEF KO_RACE_RECOMMENDATION_F EQU 3
DEF KO_RACE_RECOMMENDATION EQU 1 << KO_RACE_RECOMMENDATION_F
DEF KO_FORECAST_IMMEDIATE_SCORE EQU 4

FindVoluntaryKOForecast:
	call CanForecastTrainerSwitch
	ret nc
	ld a, SWITCH_IN_REQUIRE_QUARTER_HP

FindKOReserveWithSnapshot:
	push af
	call SaveSwitchForecast
	pop af
	call FindKOForecastReserve
	push af
	push bc
	call RestoreSwitchForecast
	pop bc
	pop af
	ret

FindKOForecastReserve:
	push af
	call CanForecastPlayerKO
	jr nc, .reject
	ld bc, 0
	ld de, 0
.loop
	ld a, [wOTPartyCount]
	cp b
	jr z, .done
	ld a, [wCurOTMon]
	cp b
	jr z, .next
	push bc
	push de
	ld hl, sp+5
	ld e, [hl]
	ld a, b
	call ScoreReserveKOForecast
	ld h, b
	pop de
	pop bc
	cp c
	jr c, .next
	jr z, .next
	ld c, a
	ld d, b
	ld e, h
	cp KO_FORECAST_IMMEDIATE_SCORE
	jr z, .done
.next
	inc b
	jr .loop
.done
	pop af
	ld a, c
	and a
	ret z
	ld b, d
	ld a, c
	cp KO_FORECAST_IMMEDIATE_SCORE
	ld a, e
	jr z, .immediate
	inc a
	or KO_RACE_RECOMMENDATION
	jr .store_move
.immediate
	inc a
.store_move
	ld c, a
	scf
	ret
.reject
	pop af
	jp RejectFirstMoveKO

ScoreReserveKOForecast:
	push de
	call PrepareReserveKOForecast
	pop de
	jr nc, .reject
	push de
	call GetKORaceIncomingDamage
	pop hl
	bit 7, l
	jr nz, .switch_turn
	jr c, .moves
	ld de, $ffff
	jr .moves
.switch_turn
	jr nc, .reject
	ld b, d
	ld c, e
	call SubtractForecastEnemyHP
	jr nc, .reject
.moves
	ld bc, 0
	ld h, 0
.loop
	push bc
	push de
	push hl
	ld a, b
	call ScoreKOForecastAttack
	pop hl
	pop de
	pop bc
	cp c
	jr c, .next
	jr z, .next
	ld c, a
	ld h, b
	cp KO_FORECAST_IMMEDIATE_SCORE
	jr z, .done
.next
	inc b
	ld a, b
	cp NUM_MOVES
	jr c, .loop
.done
	ld a, c
	ld b, h
	ret
.reject
	xor a
	ret

RecheckKORaceAttack:
	push af
	call GetKORaceIncomingDamage
	jr nc, .reject
	pop af
	call ScoreKOForecastAttack
	and a
	ret z
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	scf
	ret
.reject
	pop af
	jp RejectFirstMoveKO

ScoreKOForecastAttack:
	push de
	push af
	call LoadForecastableKOAttack
	jr nc, .reject_stacked
	call CalculateForecastEnemyDamage
	ld a, [wCurDamage]
	ld b, a
	ld a, [wCurDamage + 1]
	ld c, a
	ld hl, wBattleMonHP
	ld a, [hli]
	ld d, a
	ld e, [hl]
	call ScoreKORaceHitCount
	pop bc
	and a
	jr z, .reject_damage
	ld c, a

	ld hl, wEnemyMonPP
	ld e, b
	ld d, 0
	add hl, de
	ld a, [hl]
	and PP_MASK
	add c
	cp 4
	jr c, .reject_damage

	push bc
	call ForecastMoveOrder
	pop bc
	ld a, c
	jr nc, .count_replies
	cp 3
	jr z, .immediate
	scf
.count_replies
	adc 0
	pop de
	ld b, a
	ld a, d
	cp $ff
	jr z, .reject
	ld a, b
	ld hl, 0
.loop
	cp 4
	jr z, .check_hp
	add hl, de
	inc a
	jr .loop
.check_hp
	ld a, [wEnemyMonHP + 1]
	ld b, a
	ld a, l
	sub b
	ld a, [wEnemyMonHP]
	ld b, a
	ld a, h
	sbc b
	jr nc, .reject
	ld a, c
	ret
.immediate
	pop de
	ld a, KO_FORECAST_IMMEDIATE_SCORE
	ret
.reject_stacked
	pop af
.reject_damage
	pop de
.reject
	xor a
	ret

ScoreKORaceHitCount:
	ld hl, 0
	ld a, 3
.loop
	push af
	add hl, bc
	ld a, l
	sub e
	ld a, h
	sbc d
	jr nc, .win
	pop af
	dec a
	jr nz, .loop
	ret
.win
	pop af
	ret

GetKORaceIncomingDamage:
	call CanForecastKORace
	ret nc
	ld hl, wEnemyMonHP
	ld a, [hli]
	ld b, a
	ld c, [hl]
	push bc
	ld hl, wEnemyMonMaxHP
	ld a, [hli]
	cp b
	jr nz, .forecast
	ld a, [hl]
	cp c
	jr nz, .forecast
	ld a, b
	or a
	jr nz, .below_full_hp
	ld a, c
	cp 2
	jr c, .forecast
.below_full_hp
	ld hl, wEnemyMonHP + 1
	ld a, [hl]
	sub 1
	ld [hld], a
	ld a, [hl]
	sbc 0
	ld [hl], a
.forecast
	call .scan
	pop bc
	ld hl, wEnemyMonHP
	ld [hl], b
	inc hl
	ld [hl], c
	ret

.scan
	ld bc, 0
	ld de, 0
.loop
	ld hl, wBattleMonPP
	push bc
	ld c, b
	ld b, 0
	add hl, bc
	ld a, [hl]
	and PP_MASK
	jr z, .skip
	ld hl, wBattleMonMoves
	add hl, bc
	ld a, [hl]
	and a
	jr z, .skip
	push de
	newfarcall AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	cp 2
	jr c, .unsupported
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	call IsDirectForecastDamageEffect
	jr nc, .unsupported
	call ClearForecastDamageFlags
	call SetPlayerTurn
	newfarcall PlayerAttackDamage
	newfarcall BattleCommand_DamageCalc
	newfarcall BattleCommand_Stab
	pop de
	pop bc
	inc c
	ld a, [wCurDamage + 1]
	cp e
	ld a, [wCurDamage]
	sbc d
	jr c, .next
	ld a, [wCurDamage + 1]
	ld e, a
	ld a, [wCurDamage]
	ld d, a
	jr .next
.skip
	pop bc
.next
	inc b
	ld a, b
	cp NUM_MOVES
	jr c, .loop
	ld a, c
	and a
	ret z
	scf
	ret
.unsupported
	pop de
	pop bc
	jp RejectFirstMoveKO

CanForecastKORace:
	ld a, [wBattleWeather]
	cp WEATHER_SANDSTORM
	jp z, RejectFirstMoveKO
	cp WEATHER_HAIL
	jp z, RejectFirstMoveKO
	ld a, [wWeatherCount]
	call IsKORaceFieldStable
	ret nc
	ld a, [wTrickRoomCount]
	call IsKORaceFieldStable
	ret nc
	ld a, [wEnemyScreens]
	bit SCREENS_REFLECT, a
	jr z, .light_screen
	ld a, [wEnemyReflectCount]
	call IsKORaceFieldStable
	ret nc
.light_screen
	ld a, [wEnemyScreens]
	bit SCREENS_LIGHT_SCREEN, a
	jr z, .status
	ld a, [wEnemyLightScreenCount]
	call IsKORaceFieldStable
	ret nc
.status
	ld a, [wBattleMonStatus]
	ld b, a
	ld a, [wEnemyMonStatus]
	or b
	and (1 << BRN) | (1 << PSN)
	ret nz
	ld a, [wPlayerSubStatus1]
	and (1 << SUBSTATUS_CURSE) | (1 << SUBSTATUS_PERISH) | (1 << SUBSTATUS_NIGHTMARE)
	ret nz
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_LEECH_SEED, a
	jp nz, RejectFirstMoveKO
	ld a, [wPlayerWrapCount]
	and a
	ret nz
	ld a, [wBattleMonSpecies]
	ld c, a
	ld hl, Core_RegeneratorPokemon
.regenerator
	ld a, BANK(Core_RegeneratorPokemon)
	call GetFarByte
	cp -1
	jr z, .items
	cp c
	jp z, RejectFirstMoveKO
	inc hl
	jr .regenerator
.items
	ld a, [wBattleMonItem]
	call CheckKORaceItem
	ret nc
	ld a, [wEnemyMonItem]
CheckKORaceItem:
	ld b, a
	newfarcall GetItemHeldEffect
	ld a, b
	cp HELD_LEFTOVERS
	jp z, RejectFirstMoveKO
	cp HELD_BERRY
	jp z, RejectFirstMoveKO
	cp HELD_GOLD_BERRY
	jp z, RejectFirstMoveKO
	cp HELD_LIFE_ORB
	jp z, RejectFirstMoveKO
	scf
	ret

IsKORaceFieldStable:
	and a
	jr z, .stable
	cp 4
	jr c, .unstable
.stable
	scf
	ret
.unstable
	and a
	ret
