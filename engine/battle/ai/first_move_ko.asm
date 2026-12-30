PrepareFirstMoveKOReplacement:
	call CanForecastTrainerSwitch
	ret nc
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	ret nz
	xor a
	call FindKOReserveWithSnapshot
	ret nc

StoreSwitchKOForecast:
	ld a, b
	swap a
	or c
	ld [wEnemyFirstKOMove], a
	ld a, b
	inc a
	ld [wEnemySwitchMonIndex], a
	scf
	ret

CanForecastTrainerSwitch:
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jp nz, RejectFirstMoveKO
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wBattleHasJustStarted]
	and a
	ret nz
	ld a, [wTrickRoomCount]
	cp 1
	jp z, RejectFirstMoveKO
	ld a, [wWeatherCount]
	cp 1
	jp z, RejectFirstMoveKO
	scf
	ret

PrepareReserveKOForecast:
	push af
	ld hl, wOTPartyMon1
	call GetPartyLocation
	call CheckSwitchReserveHP
	jr nc, .reject
	newfarcall GetMonSpeciesWord
	ld a, c
	bit 0, b
	jr z, .native
	newfarcall GetExtendedSwitchEffects
	bit SWITCH_IN_SUBSTITUTE_F - 8, b
	jr nz, .reject
	jr .item
.native
	cp DITTO
	jr z, .reject
	cp MIMIKYU
	jr z, .reject

.item
	inc hl
	ld b, [hl]
	newfarcall GetItemHeldEffect
	dec hl
	ld a, b
	cp HELD_FLAME_ORB
	jr z, .reject
	cp HELD_HEAVY_BOOTS
	jr z, .load
	ld a, [wEnemyScreens]
	and (1 << SCREENS_STICKY_WEB) | (1 << SCREENS_TOXIC_SPIKES)
	jr z, .load
	newfarcall GetMonSpeciesWord
	ld a, GROUND
	newfarcall DoesSpeciesWordHaveTypeAbilityImmunity
	jr nc, .reject

.load
	pop af
	call LoadReserveForKOForecast
	call SetEnemyTurn
	ld a, [wEnemyMonStatus]
	bit PAR, a
	jp nz, RejectFirstMoveKO
	ld hl, wEnemyMonType1
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1
	push de
	call GetPartyLocation
	pop de
	ld a, [wEnemyMonMaxHP]
	ld b, a
	ld a, [wEnemyMonMaxHP + 1]
	ld c, a
	call GetSwitchHazardDamage
	call SubtractForecastEnemyHP
	ret nc
	call PreviewReserveEntry
	scf
	ret
.reject
	pop af
	jp RejectFirstMoveKO

SubtractForecastEnemyHP:
	ld hl, wEnemyMonHP + 1
	ld a, [hl]
	sub c
	ld [hld], a
	ld a, [hl]
	sbc b
	jp c, RejectFirstMoveKO
	ld [hl], a
	inc hl
	or [hl]
	ret z
	scf
	ret

CopyEnemyPartyBattleFields:
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1Species
	call GetPartyLocation
	ld de, wEnemyMonSpecies
	ld bc, MON_OT_ID
	call CopyBytes
	ld bc, MON_DVS - MON_OT_ID
	add hl, bc
	ld de, wEnemyMonDVs
	ld bc, MON_POKERUS - MON_DVS
	call CopyBytes
	inc hl
	inc hl
	inc hl
	ld de, wEnemyMonLevel
	ld bc, PARTYMON_STRUCT_LENGTH - MON_LEVEL
	jp CopyBytes

CalculateIncomingEnemyStats:
	ld de, wEnemyMonMaxHP
	ld b, FALSE
	ld hl, wEnemyMonDVs - (MON_DVS - MON_STAT_EXP + 1)
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .calculate
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1StatExp - 1
	call GetPartyLocation
	ld b, TRUE
.calculate
	predef CalcMonStats
	ret

LoadReserveForKOForecast:
	ld [wCurPartyMon], a
	call CopyEnemyPartyBattleFields
	ld a, [wEnemyMonSpecies]
	ld [wTempEnemyMonSpecies], a
	newfarcall GetEnemyMonBaseData
	ld a, [wBaseType1]
	ld [wEnemyMonType1], a
	ld a, [wBaseType2]
	ld [wEnemyMonType2], a
	xor a
	ld [wEnemyDisabledMove], a
	ld [wEnemySubStatus5], a
	ld a, BASE_STAT_LEVEL
	ld hl, wEnemyStatLevels
	ld bc, NUM_LEVEL_STATS
	call ByteFill
	ld a, [wInBattleTowerBattle]
	bit IN_BATTLE_TOWER_BATTLE_F, a
	jr nz, .status
	ld a, [wEnemyMonLevel]
	ld [wCurPartyLevel], a
	newfarcall GetTrainerDVs
	newfarcall SetUpSelfDVs
	ld hl, wEnemyMonDVs
	ld [hl], b
	inc hl
	ld [hl], c
	call CalculateIncomingEnemyStats
.status
	newfarcall ApplyStatusEffectOnEnemyStats
	newfarjp ApplyStatusEffectOnEnemyStats

RecheckFirstMoveKOMove:
	ld a, [wEnemyFirstKOMove]
	and a
	ret z
	ld b, a
	xor a
	ld [wEnemyFirstKOMove], a
	ld a, b
	swap a
	and $f
	ld c, a
	ld a, [wCurOTMon]
	cp c
	jp nz, RejectFirstMoveKO
	ld a, [wEnemyMonStatus]
	and SLP | (1 << FRZ) | (1 << PAR)
	ret nz
	ld a, [wEnemySubStatus1]
	bit SUBSTATUS_IN_LOVE, a
	jp nz, RejectFirstMoveKO
	ld a, [wEnemySubStatus3]
	bit SUBSTATUS_CONFUSED, a
	jp nz, RejectFirstMoveKO
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	jp nz, RejectFirstMoveKO
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	ret z

	ld a, b
	and $f
	ld c, a
	and KO_RACE_RECOMMENDATION - 1
	dec a
	ld b, a
	push bc
	call SaveSwitchForecast
	call CanForecastPlayerKO
	pop bc
	push bc
	jr nc, .restore
	bit KO_RACE_RECOMMENDATION_F, c
	ld a, b
	jr nz, .race
	call ForecastFirstMoveKO
	jr .restore
.race
	call RecheckKORaceAttack
.restore
	push af
	call RestoreSwitchForecast
	pop af
	pop bc
	ret nc
	ld [wCurEnemyMove], a
	ld a, b
	ld [wCurEnemyMoveNum], a
	scf
	ret

CanForecastPlayerKO:
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	ret z
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jp nz, RejectFirstMoveKO
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_DESTINY_BOND, a
	jp nz, RejectFirstMoveKO
	ld a, [wPlayerSubStatus3]
	and (1 << SUBSTATUS_FLYING) | (1 << SUBSTATUS_UNDERGROUND)
	ret nz
	scf
	ret

ForecastFirstMoveKO:
	push af
	newfarcall DoesPlayerHaveIntactFocusSashOrSturdy
	pop bc
	jp c, RejectFirstMoveKO
	ld a, b
	call LoadForecastableKOAttack
	ret nc
	call ForecastMoveOrder
	ret nc
	call CalculateForecastEnemyDamage
	ld hl, wBattleMonHP + 1
	ld a, [wCurDamage + 1]
	sub [hl]
	dec hl
	ld a, [wCurDamage]
	sbc [hl]
	jr c, RejectFirstMoveKO
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	scf
	ret

LoadForecastableKOAttack:
	cp NUM_MOVES
	jr nc, RejectFirstMoveKO
	ld c, a
	ld b, 0
	ld hl, wEnemyMonPP
	add hl, bc
	ld a, [hl]
	and PP_MASK
	ret z
	ld hl, wEnemyMonMoves
	add hl, bc
	ld a, [hl]
	and a
	ret z
	ld b, a
	ld a, [wEnemyDisabledMove]
	cp b
	jr z, RejectFirstMoveKO
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr z, .load_move
	ld a, [wLastEnemyMove]
	and a
	jr z, .load_move
	cp b
	jr nz, RejectFirstMoveKO
.load_move
	ld a, b
	newfarcall AIGetEnemyMove
	jp IsForecastableKOAttack

ClearForecastDamageFlags:
	xor a
	ld [wCriticalHit], a
	ld [wHalfDamage], a
	ld [wTypeModifier], a
	ld [wAttackMissed], a
	ret

CalculateForecastEnemyDamage:
	call ClearForecastDamageFlags
	newfarjp AIMinDamageCalc

RejectFirstMoveKO:
	and a
	ret

IsForecastableKOAttack:
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ret z
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_ALWAYS_HIT
	jr z, .qualifies
	call IsDirectForecastDamageEffect
	ret nc
	ld a, [wEnemyMoveStruct + MOVE_ACC]
	cp 100 percent
	jr nz, RejectFirstMoveKO
	ld a, [wPlayerEvaLevel]
	cp BASE_STAT_LEVEL + 1
	jr nc, RejectFirstMoveKO
	ld a, [wEnemyAccLevel]
	cp BASE_STAT_LEVEL
	jr c, RejectFirstMoveKO
	ld a, [wBattleMonItem]
	ld b, a
	newfarcall GetItemHeldEffect
	ld a, b
	cp HELD_BRIGHTPOWDER
	jr z, RejectFirstMoveKO
.qualifies
	scf
	ret

IsDirectForecastDamageEffect:
	cp EFFECT_SOLARBEAM
	jr nz, IsDirectNonSolarEffect
	ld a, 1
	newfarjp CanSkipSolarBeamCharge

IsDirectPlayerForecastDamageEffect:
	cp EFFECT_SOLARBEAM
	jr nz, IsDirectNonSolarEffect
	xor a
	newfarjp CanSkipSolarBeamCharge

IsDirectNonSolarEffect:
	ld hl, UnforecastableKOMoveEffects
	ld de, 1
	call IsInArray
	ccf
	ret

UnforecastableKOMoveEffects:
	db EFFECT_SELFDESTRUCT, EFFECT_FLY, EFFECT_SKY_ATTACK, EFFECT_FUTURE_SIGHT
	db EFFECT_COUNTER, EFFECT_MIRROR_COAT, EFFECT_OHKO, EFFECT_FALSE_SWIPE
	db EFFECT_HYPER_BEAM, EFFECT_DREAM_EATER
	db -1

ForecastMoveOrder:
	ld c, BASE_PRIORITY
	ld de, wBattleMonMoves
	ld hl, wBattleMonPP
	ld b, NUM_MOVES
.loop
	ld a, [hli]
	and PP_MASK
	jr z, .next
	ld a, [de]
	and a
	jr z, .next
	push bc
	push de
	push hl
	call GetSwitchThreatPriority
	pop hl
	pop de
	pop bc
	cp c
	jr c, .next
	ld c, a
.next
	inc de
	dec b
	jr nz, .loop

.check_enemy
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	push bc
	newfarcall GetEnemyMovePriority
	pop bc
	cp c
	jp c, RejectFirstMoveKO
	jr nz, .moves_first

	ld a, [wBattleMonItem]
	ld b, a
	newfarcall GetItemHeldEffect
	ld a, b
	cp HELD_QUICK_CLAW
	jp z, RejectFirstMoveKO
	newfarcall DoesAIOutSpeedPlayer
	jp z, RejectFirstMoveKO
	ret
.moves_first
	scf
	ret

GetSwitchThreatPriority:
	push af
	newfarcall AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	jr z, .status
	pop af
	newfarjp GetPlayerMovePriority
.status
	pop af
	xor a
	ret

SaveSwitchForecast:
	ld c, 0
	jr CopySwitchForecastSnapshot

RestoreSwitchForecast:
	ld c, 1

CopySwitchForecastSnapshot:
	ldh a, [rIE]
	push af
	xor a
	ldh [rIE], a
	ld hl, SwitchForecastSnapshotFields
	ld de, wSwitchForecastSnapshot
.field
	ld a, [hli]
	and a
	jr z, .done
	ld b, a
	ld a, [hli]
	inc hl
	push hl
	dec hl
	ld h, [hl]
	ld l, a
	ld a, h
	cp $d0
	jr c, .unbanked
	cp $e0
	jr nc, .unbanked
.byte
	bit 0, c
	jr nz, .restore
	ld a, [hl]
	push af
	ld a, BANK(wSwitchForecastSnapshot)
	ldh [rWBK], a
	pop af
	ld [de], a
	ld a, 1
	ldh [rWBK], a
	jr .next
.restore
	ld a, BANK(wSwitchForecastSnapshot)
	ldh [rWBK], a
	ld a, [de]
	push af
	ld a, 1
	ldh [rWBK], a
	pop af
	ld [hl], a
.next
	inc hl
	inc de
	dec b
	jr nz, .byte
	pop hl
	jr .field
.unbanked
	ld a, BANK(wSwitchForecastSnapshot)
	ldh [rWBK], a
	bit 0, c
	jr nz, .restore_unbanked
.save_unbanked
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .save_unbanked
	jr .unbanked_done
.restore_unbanked
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .restore_unbanked
.unbanked_done
	ld a, 1
	ldh [rWBK], a
	pop hl
	jr .field
.done
	pop af
	ldh [rIE], a
	ret

DEF switch_forecast_snapshot_size = 0
MACRO switch_forecast_field
	dbw \2, \1
	REDEF switch_forecast_snapshot_size += \2
ENDM

SwitchForecastSnapshotFields:
	DEF SWITCH_FORECAST_ENEMY_MON_LENGTH EQU 14 + 2 * NUM_MOVES + 2 * NUM_BATTLE_STATS
	assert wEnemyMonStructEnd - wEnemyMon == SWITCH_FORECAST_ENEMY_MON_LENGTH
	switch_forecast_field wEnemyMon, SWITCH_FORECAST_ENEMY_MON_LENGTH
	switch_forecast_field wBattleMonStats, 2 * NUM_BATTLE_STATS
	switch_forecast_field wEnemyMoveStruct, MOVE_LENGTH
	switch_forecast_field wPlayerMoveStruct, MOVE_LENGTH
	switch_forecast_field wCurBaseData, BASE_DATA_SIZE
	switch_forecast_field wTempEnemyMonSpecies, 1
	switch_forecast_field wCurPartyMon, 1
	switch_forecast_field wCurPartyLevel, 1
	switch_forecast_field wCurPartySpecies, 1
	switch_forecast_field wCurSpecies, 1
	switch_forecast_field wNamedObjectIndex, 1
	switch_forecast_field wMonType, 1
	switch_forecast_field wTempMonDVs, 2
	switch_forecast_field wEnemyDisabledMove, 1
	switch_forecast_field wEnemySubStatus5, 1
	switch_forecast_field wEnemyStatLevels, NUM_LEVEL_STATS
	switch_forecast_field wPlayerStatLevels, NUM_LEVEL_STATS
	assert wEnemyReflectCount + 1 - wPlayerScreens == 9
	switch_forecast_field wPlayerScreens, 9
	switch_forecast_field wBattleWeather, 2
	switch_forecast_field wTrickRoomCount, 1
	switch_forecast_field wCurDamage, 2
	switch_forecast_field wCurType, 1
	switch_forecast_field wTypeMatchup, 1
	switch_forecast_field wTypeModifier, 1
	switch_forecast_field wCriticalHit, 1
	switch_forecast_field wAttackMissed, 1
	switch_forecast_field wHalfDamage, 1
	switch_forecast_field hBattleTurn, 1
	switch_forecast_field hEnemyMonSpeed, 2
	switch_forecast_field hProduct, SWITCH_TYPE_MATH_LENGTH
	db 0
assert switch_forecast_snapshot_size <= wSwitchForecastSnapshotEnd - wSwitchForecastSnapshot
PURGE switch_forecast_field, switch_forecast_snapshot_size
