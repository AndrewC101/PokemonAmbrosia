SECTION "Doubles battler state code", ROMX

SaveDoublesBattler::
	ld c, 0
	jr CopyDoublesBattler

LoadDoublesBattler::
	ld c, 1
	jr CopyDoublesBattler

SaveDoublesAlly::
	ld c, 2
	jr CopyDoublesBattler

LoadDoublesAlly::
	ld c, 3
CopyDoublesBattler:
	cp NUM_DOUBLES_SLOTS
	jr nc, .invalid
	ld b, a
	ldh a, [rIE]
	push af
	xor a
	ldh [rIE], a
	ldh a, [rWBK]
	push af

	push bc
	ld hl, wDoublesBattlerStates
	ld a, b
	ld bc, DOUBLES_BATTLER_LENGTH
	call AddNTimes
	ld d, h
	ld e, l
	pop bc
	push bc
	ld a, b
	bit 1, c
	jr z, .core_side
	xor 1 << DOUBLES_ENEMY_SLOT_F
.core_side
	ld hl, DoublesPlayerBattlerFields
	bit DOUBLES_ENEMY_SLOT_F, a
	jr z, .copy_core
	ld hl, DoublesEnemyBattlerFields
.copy_core
	call CopyDoublesBattlerFields
	pop bc
	bit 1, c
	jr nz, .restore_banks

	push bc
	ld hl, wDoublesBattlerExtras
	ld a, b
	ld bc, DOUBLES_BATTLER_EXTRA_LENGTH
	call AddNTimes
	ld d, h
	ld e, l
	pop bc
	ld hl, DoublesPlayerExtraFields
	bit DOUBLES_ENEMY_SLOT_F, b
	jr z, .copy_extra
	ld hl, DoublesEnemyExtraFields
.copy_extra
	call CopyDoublesBattlerFields

.restore_banks
	pop af
	ldh [rWBK], a
	pop af
	ldh [rIE], a
	scf
	ret
.invalid
	and a
	ret

CopyDoublesBattlerFields:
	ld a, [hli]
	and a
	ret z
	ld b, a
	ld a, [hli]
	push hl
	ld h, [hl]
	ld l, a
	ld a, BANK(wDoublesBattlerStates)
	ldh [rWBK], a
	bit 4, h
	jr nz, .banked
	bit 0, c
	jr nz, .load_fixed
.save_fixed
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .save_fixed
	jr .next_field
.load_fixed
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .load_fixed
	jr .next_field
.banked
	bit 0, c
	jr nz, .load_banked
	ld a, 1
	ldh [rWBK], a
	ld a, [hli]
	push af
	ld a, BANK(wDoublesBattlerStates)
	ldh [rWBK], a
	pop af
	ld [de], a
	jr .next_byte
.load_banked
	ld a, BANK(wDoublesBattlerStates)
	ldh [rWBK], a
	ld a, [de]
	push af
	ld a, 1
	ldh [rWBK], a
	pop af
	ld [hli], a
.next_byte
	inc de
	dec b
	jr nz, .banked
.next_field
	pop hl
	inc hl
	jr CopyDoublesBattlerFields

MACRO doubles_battler_field
	assert \1 > 0 && \1 <= $ff
	assert BANK(\2) == 0 || BANK(\2) == 1
	dbw \1, \2
	REDEF doubles_field_bytes += \1
ENDM

MACRO doubles_battler_pair
	if doubles_enemy_fields
		doubles_battler_field \1, \3
	else
		doubles_battler_field \1, \2
	endc
ENDM

MACRO doubles_battler_core_fields
	doubles_battler_pair DOUBLES_MON_LENGTH, wBattleMon, wEnemyMon
	doubles_battler_pair MOVE_LENGTH, wPlayerMoveStruct, wEnemyMoveStruct
	doubles_battler_pair MON_NAME_LENGTH, wBattleMonNickname, wEnemyMonNickname
	doubles_battler_pair 1, wCurBattleMon, wCurOTMon
	doubles_battler_pair 1, wTempBattleMonSpecies, wTempEnemyMonSpecies
	if !DEF(DOUBLES_SUBSTATUS_OFFSET)
		DEF DOUBLES_SUBSTATUS_OFFSET EQU doubles_field_bytes
	endc
	doubles_battler_pair 5, wPlayerSubStatus1, wEnemySubStatus1
	if !DEF(DOUBLES_PERISH_OFFSET)
		DEF DOUBLES_PERISH_OFFSET EQU doubles_field_bytes + 5
		assert wPlayerPerishCount - wPlayerRolloutCount == 5
		assert wEnemyPerishCount - wEnemyRolloutCount == 5
	endc
	doubles_battler_pair 8, wPlayerRolloutCount, wEnemyRolloutCount
	doubles_battler_pair 2, wPlayerDamageTaken, wEnemyDamageTaken
	doubles_battler_pair 2 * NUM_BATTLE_STATS, wPlayerStats, wEnemyStats
	doubles_battler_pair NUM_LEVEL_STATS, wPlayerStatLevels, wEnemyStatLevels
	doubles_battler_pair 1, wPlayerTurnsTaken, wEnemyTurnsTaken
	doubles_battler_pair 1, wPlayerSubstituteHP, wEnemySubstituteHP
	doubles_battler_pair 1, wCurPlayerMove, wCurEnemyMove
	doubles_battler_pair 1, wCurMoveNum, wCurEnemyMoveNum
	doubles_battler_pair 1, wDisabledMove, wEnemyDisabledMove
	doubles_battler_pair 1, wLastPlayerCounterMove, wLastEnemyCounterMove
	if !DEF(DOUBLES_MINIMIZED_OFFSET)
		DEF DOUBLES_MINIMIZED_OFFSET EQU doubles_field_bytes
	endc
	doubles_battler_pair 1, wPlayerMinimized, wEnemyMinimized
	doubles_battler_pair 1, wPlayerIsSwitching, wEnemyIsSwitching
	doubles_battler_pair 1, wLastPlayerMove, wLastEnemyMove
	doubles_battler_pair 1, wPlayerFutureSightCount, wEnemyFutureSightCount
	doubles_battler_pair 2, wPlayerFutureSightDamage, wEnemyFutureSightDamage
	doubles_battler_pair 1, wPlayerTrappingMove, wEnemyTrappingMove
	doubles_battler_pair 1, wPlayerWrapCount, wEnemyWrapCount
	doubles_battler_pair 1, wPlayerCharging, wEnemyCharging
	doubles_battler_pair 1, wPlayerJustGotFrozen, wEnemyJustGotFrozen
ENDM

assert wBattleMonStructEnd - wBattleMon == DOUBLES_MON_LENGTH
assert wEnemyMonStructEnd - wEnemyMon == DOUBLES_MON_LENGTH
assert wPlayerSubStatus5 - wPlayerSubStatus1 == 4
assert wEnemySubStatus5 - wEnemySubStatus1 == 4
assert wPlayerProtectCount - wPlayerRolloutCount == 7
assert wEnemyProtectCount - wEnemyRolloutCount == 7
assert BANK(wDoublesBattlerStates) == BANK(wDoublesBattlerExtras)

DEF doubles_field_bytes = 0
DEF doubles_enemy_fields = 0
DoublesPlayerBattlerFields:
	doubles_battler_core_fields
	db 0
	assert doubles_field_bytes == DOUBLES_BATTLER_LENGTH

REDEF doubles_field_bytes = 0
REDEF doubles_enemy_fields = 1
DoublesEnemyBattlerFields:
	doubles_battler_core_fields
	db 0
	assert doubles_field_bytes == DOUBLES_BATTLER_LENGTH

REDEF doubles_field_bytes = 0
DoublesPlayerExtraFields:
	doubles_battler_field 1, wTempBattleMonSpeciesHigh
	doubles_battler_field NUM_MOVES, wPlayerUsedMoves
	db 0
	assert doubles_field_bytes <= DOUBLES_BATTLER_EXTRA_LENGTH

REDEF doubles_field_bytes = 0
DoublesEnemyExtraFields:
	doubles_battler_field NUM_EXP_STATS + 2, wEnemyMonBaseStats
	doubles_battler_field NUM_EXP_STATS + 2, wBackupEnemyMonBaseStats
	doubles_battler_field 2, wEnemyBackupDVs
	doubles_battler_field 1, wBattleParticipantsNotFainted
	doubles_battler_field 1, wBattleParticipantsIncludingFainted
	doubles_battler_field 2, wEnemyHPAtTimeOfPlayerSwitch
	doubles_battler_field 1, wEnemyItemState
	db 0
	assert doubles_field_bytes == DOUBLES_BATTLER_EXTRA_LENGTH

PURGE doubles_battler_field, doubles_battler_pair, doubles_battler_core_fields
PURGE doubles_field_bytes, doubles_enemy_fields
