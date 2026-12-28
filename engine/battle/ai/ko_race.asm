DEF KO_RACE_RECOMMENDATION_F EQU 3
DEF KO_RACE_RECOMMENDATION EQU 1 << KO_RACE_RECOMMENDATION_F
DEF KO_FORECAST_IMMEDIATE_SCORE EQU 4 * 4
DEF KO_FORECAST_HARD_ENTRY_F EQU 7

FindMatchupHardSwitch:
	call CanForecastTrainerSwitch
	ret nc
	call SaveSwitchForecast
	call CanForecastPlayerKO
	jr nc, .stay
	call GetKORaceIncomingDamage
	jr nc, .stay
	call ScoreKOForecastMoves
	and a
	jr nz, .stay
	call RestoreSwitchForecast
	jr FindVoluntaryKOForecast
.stay
	call RestoreSwitchForecast
	and a
	ret

FindVoluntaryKOForecast:
	call CanForecastTrainerSwitch
	ret nc
	ld a, 1 << KO_FORECAST_HARD_ENTRY_F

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
	call HasForecastedIdenticalReserve
	pop de
	pop bc
	jr c, .next
	push bc
	push de
	push bc
	call RestoreSwitchForecast
	pop bc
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
	jr nc, .immediate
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

HasForecastedIdenticalReserve:
	ld a, b
	and a
	ret z
	push bc
	ld hl, wOTPartyMon1
	call GetPartyLocation
	ld d, h
	ld e, l
	pop bc
	ld hl, wOTPartyMon1
	ld c, 0
.loop
	ld a, [wCurOTMon]
	cp c
	jr z, .next
	ld a, [de]
	cp [hl]
	jr nz, .next
	push hl
	push de
	push bc
	ld c, PARTYMON_STRUCT_LENGTH
	call CompareBytes
	pop bc
	pop de
	pop hl
	jr z, .same
.next
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	inc c
	ld a, c
	cp b
	jr c, .loop
	and a
	ret
.same
	scf
	ret

ScoreReserveKOForecast:
	push de
	call PrepareReserveKOForecast
	pop de
	jr nc, .reject
	push de
	call GetKORaceIncomingDamage
	pop hl
	bit KO_FORECAST_HARD_ENTRY_F, l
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
	jr ScoreKOForecastMoves
.reject
	xor a
	ret

ScoreKOForecastMoves:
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
.next
	inc b
	ld a, b
	cp NUM_MOVES
	jr c, .loop
.done
	ld a, c
	ld b, h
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
	jp nc, .reject_stacked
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
	cp 3
	jr nz, .hits_ready
	newfarcall DoesPlayerHaveIntactFocusSashOrSturdy
	ld a, 3
	jr nc, .hits_ready
	dec a
.hits_ready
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
	ld a, [wSwitchThreatPriority]
	cp $ff
	jr z, .unmeasured
	ld c, a
	call ForecastMoveOrder.check_enemy
	jr .move_order
.unmeasured
	call ForecastMoveOrder
.move_order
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
	ld d, h
	ld e, l
	ld hl, wEnemyMonHP + 1
	ld a, [hld]
	sub e
	ld e, a
	ld a, [hl]
	sbc d
	jr c, .reject
	ld h, a
	ld l, e
	or e
	jr z, .reject
	ld a, c
	jr RankKOForecast
.immediate
	pop de
	ld hl, wEnemyMonHP
	ld a, [hli]
	ld l, [hl]
	ld h, a
	ld a, 4
	jr RankKOForecast
.reject_stacked
	pop af
.reject_damage
	pop de
.reject
	xor a
	ret

RankKOForecast:
	add a
	add a
	ld b, a
	add hl, hl
	ld a, [wEnemyMonMaxHP + 1]
	sub l
	ld a, [wEnemyMonMaxHP]
	sbc h
	jr nc, .evasion
	inc b
	inc b
.evasion
	ld a, [wEnemyEvaLevel]
	cp BASE_STAT_LEVEL + 1
	jr c, .done
	inc b
.done
	ld a, b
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
	ret z
	push af
	ld a, [wSwitchPlayerRecovery]
	add e
	ld e, a
	jr nc, .recovered
	inc d
.recovered
	pop af
	jr .loop
.win
	pop af
	ret

GetKORaceIncomingDamage:
	ld a, $ff
	ld [wSwitchThreatPriority], a
	xor a
	ld [wSwitchPlayerRecovery], a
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
	call AddForecastWeatherChip
	push de
	ld a, [wBattleMonItem]
	ld b, a
	newfarcall GetItemHeldEffect
	ld a, b
	cp HELD_LEFTOVERS
	jr nz, .finish
	ld hl, wBattleMonMaxHP
	call GetForecastSixteenthMaxHP
	ld a, c
	ld [wSwitchPlayerRecovery], a
.finish
	pop de
	scf
	ret

.scan
	ld bc, 0
	ld de, 0
	ld a, BASE_PRIORITY
	ld [wSwitchThreatPriority], a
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
	and a
	jr z, .skip_move
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	call IsDirectForecastDamageEffect
	jr nc, .skip_move
	ld a, [wPlayerMoveStruct + MOVE_ANIM]
	ld hl, wDisabledMove
	cp [hl]
	jr z, .skip_move
	ld b, a
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr z, .priority
	ld a, [wLastPlayerMove]
	and a
	jr z, .priority
	cp b
	jr nz, .skip_move
.priority
	ld a, b
	newfarcall GetPlayerMovePriority
	ld hl, wSwitchThreatPriority
	cp [hl]
	jr c, .damage
	ld [hl], a
.damage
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
	scf
	ret
.skip_move
	pop de
	pop bc
	jr .next

CanForecastKORace:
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
	call GetNativePlayerSpecies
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
