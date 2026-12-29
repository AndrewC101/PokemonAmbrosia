DEF DOUBLES_AI_INVALID EQU $ff
DEF DOUBLES_AI_TARGETED EQU 0
DEF DOUBLES_AI_SPREAD EQU 1
DEF DOUBLES_AI_UNTARGETED EQU 2
DEF DOUBLES_AI_IMMUNE_PENALTY EQU 40
DEF DOUBLES_AI_KO_BONUS EQU 28
DEF DOUBLES_AI_OVERKILL_PENALTY EQU 60
DEF DOUBLES_AI_DAMAGE_CAP EQU 24
DEF DOUBLES_AI_SCORE_OFFSET EQU 48
DEF DOUBLES_AI_REPEAT_PROTECT EQU 25

SECTION "Doubles battle AI", ROMX

DoublesAIResetPlan:
	ld hl, wDoublesAIPlannedDamage
	ld b, wDoublesAIPlanEnd - wDoublesAIPlannedDamage
	xor a
.loop
	call DoublesAIWrite
	inc hl
	dec b
	jr nz, .loop
	ret

DoublesAIChooseAction:
	newfarcall CheckEnemyLockedIn
	jr nz, .locked
	ld hl, wDoublesAIScores
	ld b, 2 * NUM_MOVES
	ld a, DOUBLES_AI_INVALID
.fill
	call DoublesAIWrite
	inc hl
	dec b
	jr nz, .fill
	ld hl, wDoublesAIProtectChoice
	call DoublesAIWrite
	xor a
	ld hl, wDoublesAIBestKOChoices
	call DoublesAIWrite
	ld hl, wDoublesAIBestKOAccuracy
	call DoublesAIWrite
	ld hl, wDoublesAIBestSingleDamage
	call DoublesAIWrite
	inc hl
	call DoublesAIWrite
	ld hl, wDoublesAIFoes
	call DoublesAIWrite
	ld a, DOUBLES_PLAYER_LEFT
	call DoublesAICheckFoe
	ld a, DOUBLES_PLAYER_RIGHT
	call DoublesAICheckFoe

	ld a, DOUBLES_PLAYER_LEFT
	call DoublesAIScoreFoe
	ld a, DOUBLES_PLAYER_RIGHT
	call DoublesAIScoreFoe
	call DoublesAIRewardKOs
	call DoublesAIFoldSpreadScores
	call DoublesAIPickChoice
	jr nc, .struggle
	push af
	call DoublesAISetMove
	pop af
	push af
	call DoublesAIRecordPlan
	pop af
	jp DoublesAIChoiceTarget
.locked
	ld hl, wDoublesTargets
	newfarcall DoublesActorField
	cp DOUBLES_PLAYER_RIGHT + 1
	jr nc, .first_living
	newfarcall DoublesSlotAlive
	ret c
	jr .first_living
.struggle
	ld a, STRUGGLE
	ld [wCurEnemyMove], a
	xor a
	ld [wCurEnemyMoveNum], a
.first_living
	ld a, DOUBLES_PLAYER_LEFT
	newfarjp DoublesFirstLivingSlot

DoublesAIScoreFoe:
	newfarcall DoublesSlotAlive
	ret nc
	push af
	newfarcall DoublesLoadSlot
	newfarcall SaveSwitchForecast
	ld a, [wLastPlayerMove]
	and a
	jr nz, .observed
	ld a, SPLASH
.observed
	ld [wCurPlayerMove], a
	newfarcall AIGetPlayerMove
	call SetEnemyTurn
	newfarcall AIScoreTrainerMoves
	call DoublesAICheckProtectRisk
	ld hl, wDoublesAIProtectRisk
	call DoublesAIWrite
	ld hl, sp + 1
	ld a, [hl]
	add a
	add a
	ld hl, wDoublesAIChoice
	call DoublesAIWrite
	ld b, NUM_MOVES
.loop
	push bc
	call DoublesAIScorePair
	ld hl, wDoublesAIChoice
	call DoublesAIRead
	inc a
	call DoublesAIWrite
	pop bc
	dec b
	jr nz, .loop
	newfarcall RestoreSwitchForecast
	pop af
	newfarjp LoadDoublesBattler

DoublesAICheckFoe:
	newfarcall DoublesSlotAlive
	ret nc
	ld b, 1
	and a
	jr z, .store
	inc b
.store
	ld hl, wDoublesAIFoes
	call DoublesAIRead
	or b
	jp DoublesAIWrite

DoublesAIScorePair:
	ld hl, wDoublesAIChoice
	call DoublesAIRead
	and NUM_MOVES - 1
	call DoublesAILegalMove
	ret nc
	newfarcall AIGetEnemyMove
	call SetEnemyTurn
	call DoublesAIClassifyMove
	ld hl, wDoublesAIKind
	call DoublesAIWrite
	cp DOUBLES_AI_UNTARGETED
	jr nz, .base
	ld hl, wDoublesAIFoes
	call DoublesAIRead
	cp 3
	jr nz, .base
	ld hl, wDoublesAIChoice
	call DoublesAIRead
	cp NUM_MOVES
	ret nc
.base
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cp PROTECT
	jr nz, .score
	ld a, [wEnemyTauntCount]
	and a
	ret nz
	ld a, [wEnemyMonItem]
	cp ASSAULT_VEST
	ret z
	ld hl, wDoublesAIChoice
	call DoublesAIRead
	ld hl, wDoublesAIProtectChoice
	call DoublesAIWrite
	ld de, 0
	jp DoublesAIStoreDamage
.score
	ld hl, wDoublesAIChoice
	call DoublesAIRead
	and NUM_MOVES - 1
	ld hl, wEnemyAIMoveScores
	newfarcall DoublesIndexed
	ld a, [hl]
	bit 7, a
	jr z, .scaled
	xor a
.scaled
	add DOUBLES_AI_SCORE_OFFSET
	ld hl, wDoublesAIRawScore
	call DoublesAIWrite
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	call DoublesAIIsProtectEffect
	jr nz, .protect_target
	ld a, [wEnemyProtectCount]
	and a
	jr z, .protect_target
	ld a, DOUBLES_AI_REPEAT_PROTECT
	call DoublesAIAdjustScore
.protect_target
	ld hl, wDoublesAIKind
	call DoublesAIRead
	cp DOUBLES_AI_TARGETED
	jr nz, .estimate
	ld hl, wDoublesAIFoes
	call DoublesAIRead
	cp 3
	jr nz, .estimate
	ld hl, wDoublesAIProtectRisk
	call DoublesAIRead
	call DoublesAIAdjustScore
.estimate
	call DoublesAIEstimateDamage
	ld hl, wDoublesAIRawScore
	call DoublesAIRead
	ld b, a
	ld hl, wDoublesAIChoice
	call DoublesAIRead
	ld hl, wDoublesAIScores
	newfarcall DoublesIndexed
	ld a, b
	jp DoublesAIWrite

DoublesAILegalMove:
	ld hl, wEnemyMonPP
	ld b, a
	newfarcall DoublesIndexed
	ld a, [hl]
	and PP_MASK
	ret z
	ld a, b
	ld hl, wEnemyMonMoves
	newfarcall DoublesIndexed
	ld a, [hl]
	and a
	ret z
	ld b, a
	ld a, [wEnemyDisabledMove]
	cp b
	jr z, .invalid
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr z, .valid
	ld a, [wLastEnemyMove]
	and a
	jr z, .valid
	cp b
	jr nz, .invalid
.valid
	ld a, b
	scf
	ret
.invalid
	and a
	ret

DoublesAIClassifyMove:
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	newfarcall DoublesCheckSpreadMove
	ld a, DOUBLES_AI_SPREAD
	ret c
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	newfarcall DoublesMoveCanTargetAlly
	ld a, DOUBLES_AI_TARGETED
	ret c
	ld a, DOUBLES_AI_UNTARGETED
	ret

DoublesAIIsProtectEffect:
	cp EFFECT_PROTECT
	ret z
	cp EFFECT_KINGS_SHIELD
	ret

DoublesAICheckProtectRisk:
	ld a, [wLastPlayerMove]
	and a
	jr z, .used_moves
	ld b, a
	newfarcall GetMoveEffect
	call DoublesAIIsProtectEffect
	jr z, .recent
.used_moves
	ld hl, wPlayerUsedMoves
	ld c, NUM_MOVES
.loop
	ld a, [hli]
	and a
	jr z, .no
	push hl
	push bc
	ld b, a
	newfarcall GetMoveEffect
	call DoublesAIIsProtectEffect
	pop bc
	pop hl
	jr z, .yes
	dec c
	jr nz, .loop
.no
	xor a
	ret
.yes
	call BattleRandom
	and 7
	sub 2
	ret
.recent
	ld a, -4
	ret

DoublesAIEstimateDamage:
	ld de, 0
	call DoublesAIStoreDamage
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ret z
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld b, a
	newfarcall BattleTargetHasTypeAbilityImmunity
	jp c, .immune
	newfarcall BattleCheckTypeMatchup
	ld a, [wTypeMatchup]
	and a
	jp z, .immune
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ret nz

	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	newfarcall IsDirectForecastDamageEffect
	ret nc
	newfarcall CalculateForecastEnemyDamage
	ld hl, wDoublesAIKind
	call DoublesAIRead
	cp DOUBLES_AI_SPREAD
	jr nz, .damage
	ld hl, wDoublesAIFoes
	call DoublesAIRead
	cp 3
	jr nz, .damage
	newfarcall DoublesScaleSpreadDamage
.damage
	ld a, [wCurDamage]
	ld d, a
	ld a, [wCurDamage + 1]
	ld e, a
	call DoublesAIReachesHP
	jr nc, .store
	push de
	newfarcall DoesPlayerHaveIntactFocusSashOrSturdy
	pop de
	jr nc, .store
	ld hl, wBattleMonHP
	ld a, [hli]
	ld d, a
	ld e, [hl]
	dec de
.store
	ld a, d
	or e
	ret z
	push de
	call DoublesAIAdjustForPlan
	pop de
	ret c
	call DoublesAIStoreDamage
	ld hl, wDoublesAIKind
	call DoublesAIRead
	cp DOUBLES_AI_SPREAD
	jr nz, .single
	ld hl, wDoublesAIFoes
	call DoublesAIRead
	cp 3
	ret z
	jr .reward
.single
	call DoublesAICompareSingleDamage
	jr nc, .reward
	ld a, d
	call DoublesAIWrite
	inc hl
	ld a, e
	call DoublesAIWrite
.reward
	call DoublesAIDamageBonus
	cpl
	inc a
	jp DoublesAIAdjustScore
.immune
	ld a, DOUBLES_AI_IMMUNE_PENALTY
	jp DoublesAIAdjustScore

DoublesAICompareSingleDamage:
	ld hl, wDoublesAIBestSingleDamage
	call DoublesAIRead
	cp d
	ret nz
	inc hl
	call DoublesAIRead
	dec hl
	cp e
	ret

DoublesAISpreadBonus:
	call DoublesAICompareSingleDamage
	jr z, DoublesAIDamageBonus
	jr c, .stronger
	call DoublesAIDamageBonus
	and a
	ret z
	dec a
	ret
.stronger
	call DoublesAIDamageBonus
	inc a
	ret

DoublesAIDamageBonus:
	ld a, d
	and a
	jr nz, .cap
	ld a, e
	srl a
	srl a
	srl a
	cp DOUBLES_AI_DAMAGE_CAP
	ret c
.cap
	ld a, DOUBLES_AI_DAMAGE_CAP
	ret

DoublesAIStoreDamage:
	ld hl, wDoublesAIChoice
	call DoublesAIRead
	add a
	ld hl, wDoublesAIDamage
	newfarcall DoublesIndexed
	ld a, d
	call DoublesAIWrite
	inc hl
	ld a, e
	jp DoublesAIWrite

DoublesAIAdjustForPlan:
	push de
	ld hl, wDoublesAIChoice
	call DoublesAIRead
	call DoublesAIChoiceTarget
	call DoublesAIPlanAddress
	call DoublesAIRead
	ld d, a
	inc hl
	call DoublesAIRead
	ld e, a
	call DoublesAIReachesHP
	jr nc, .not_yet
	pop de
	ld hl, wDoublesAIKind
	call DoublesAIRead
	cp DOUBLES_AI_TARGETED
	jr nz, .covered
	ld a, DOUBLES_AI_OVERKILL_PENALTY
	call DoublesAIAdjustScore
.covered
	scf
	ret
.not_yet
	pop hl
	add hl, de
	ld d, h
	ld e, l
	call DoublesAIReachesHP
	ret nc
	newfarcall GetDoublesKOAccuracy
	and a
	ret z
	ld b, a
	ld hl, wDoublesAIBestKOAccuracy
	call DoublesAIRead
	cp b
	jr z, .eligible
	ret nc
	ld a, b
	call DoublesAIWrite
	xor a
	ld hl, wDoublesAIBestKOChoices
	call DoublesAIWrite
.eligible
	ld hl, wDoublesAIChoice
	call DoublesAIRead
	newfarcall DoublesSlotMask
	ld b, a
	ld hl, wDoublesAIBestKOChoices
	call DoublesAIRead
	or b
	jp DoublesAIWrite

DoublesAIRewardKOs:
	ld hl, wDoublesAIBestKOChoices
	call DoublesAIRead
	ld b, a
	ld hl, wDoublesAIScores
.loop
	ld a, b
	and a
	ret z
	srl b
	jr nc, .next
	call DoublesAIRead
	sub DOUBLES_AI_KO_BONUS
	jr nc, .store
	xor a
.store
	call DoublesAIWrite
.next
	inc hl
	jr .loop

DoublesAIReachesHP:
	push hl
	ld hl, wBattleMonHP + 1
	ld a, e
	sub [hl]
	dec hl
	ld a, d
	sbc [hl]
	pop hl
	ccf
	ret

DoublesAIAdjustScore:
	ld b, a
	ld hl, wDoublesAIRawScore
	call DoublesAIRead
	bit 7, b
	jr z, .penalty
	add b
	jr c, .store
	xor a
	jr .store
.penalty
	add b
	jr nc, .store
	ld a, DOUBLES_AI_INVALID - 1
.store
	jp DoublesAIWrite

DoublesAIFoldSpreadScores:
	ld hl, wDoublesAIFoes
	call DoublesAIRead
	cp 3
	ret nz
	ld c, 0
.loop
	push bc
	ld a, c
	ld hl, wEnemyMonMoves
	newfarcall DoublesIndexed
	ld a, [hl]
	newfarcall DoublesCheckSpreadMove
	pop bc
	jr nc, .next
	push bc
	call .fold
	pop bc
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .loop
	ret

.fold
	ld a, c
	ld hl, wDoublesAIScores
	newfarcall DoublesIndexed
	call DoublesAIRead
	cp DOUBLES_AI_INVALID
	ret z
	ld b, a
	push hl
	ld de, NUM_MOVES
	add hl, de
	call DoublesAIRead
	push af
	ld a, c
	call DoublesAILoadDamage
	push de
	ld a, c
	add NUM_MOVES
	call DoublesAILoadDamage
	pop hl
	push hl
	push de
	call .bonus
	pop de
	pop hl
	ld c, a
	pop af
	push bc
	ld c, a
	ld a, l
	sub e
	ld a, h
	sbc d
	jr nc, .left
	ld a, h
	or l
	ld a, c
	ld c, b
	ld de, -NUM_MOVES
	jr .total
.left
	ld a, d
	or e
	ld a, b
	ld de, NUM_MOVES
.total
	jr z, .one
	cp c
	jr c, .one
	ld a, c
.one
	pop bc
	sub c
	jr nc, .store
	xor a
.store
	pop hl
	bit 7, d
	jr z, .write
	ld bc, NUM_MOVES
	add hl, bc
.write
	call DoublesAIWrite
	add hl, de
	ld a, DOUBLES_AI_INVALID
	jp DoublesAIWrite

.bonus
	ld a, h
	or l
	jr z, .sum
	ld a, d
	or e
	jr z, .sum
	ld a, c
	newfarcall DoublesSlotMask
	ld c, a
	swap a
	or c
	ld c, a
	push hl
	ld hl, wDoublesAIBestKOChoices
	call DoublesAIRead
	pop hl
	and c
	ld a, DOUBLES_AI_DAMAGE_CAP + 1
	ret nz
.sum
	add hl, de
	ld d, h
	ld e, l
	jp DoublesAISpreadBonus

DoublesAIPickChoice:
	ld b, 2 * NUM_MOVES
	ld c, DOUBLES_AI_INVALID
	ld hl, wDoublesAIScores
.scan
	call DoublesAIRead
	cp c
	jr nc, .next
	ld c, a
.next
	inc hl
	dec b
	jr nz, .scan
	ld hl, wDoublesAIProtectChoice
	call DoublesAIRead
	cp DOUBLES_AI_INVALID
	jr z, .normal
	ld b, a
	ld a, c
	cp DOUBLES_AI_INVALID
	jr z, .protect
	ld hl, wDoublesAIPlannedProtect
	call DoublesAIRead
	and a
	jr nz, .tie
	ld hl, wDoublesAIBestKOChoices
	call DoublesAIRead
	and a
	jr nz, .tie
	ld a, [wLastEnemyMove]
	cp PROTECT
	jr z, .tie
	ld a, [wEnemyProtectCount]
	and a
	jr nz, .tie
	push bc
	call BattleRandom
	pop bc
	cp 50 percent + 1
	jr nc, .tie
.protect
	ld a, b
	scf
	ret
.normal
	ld a, c
	cp DOUBLES_AI_INVALID
	jr z, .no_choice
.tie
	push bc
	call BattleRandom
	and 2 * NUM_MOVES - 1
	pop bc
	ld b, a
	ld hl, wDoublesAIScores
	newfarcall DoublesIndexed
	call DoublesAIRead
	cp c
	jr nz, .tie
	ld a, b
	scf
	ret
.no_choice
	and a
	ret

DoublesAISetMove:
	and NUM_MOVES - 1
	ld [wCurEnemyMoveNum], a
	ld hl, wEnemyMonMoves
	newfarcall DoublesIndexed
	ld a, [hl]
	ld [wCurEnemyMove], a
	ret

DoublesAIRecordPlan:
	push af
	ld a, [wCurEnemyMove]
	cp PROTECT
	jr nz, .damage
	pop af
	ld hl, wDoublesAIPlannedProtect
	ld a, TRUE
	jp DoublesAIWrite
.damage
	newfarcall DoublesCheckSpreadMove
	jr c, .spread
	pop af
	jr DoublesAIAddPlan
.spread
	pop af
	push af
	call DoublesAIAddPlan
	pop af
	xor NUM_MOVES
DoublesAIAddPlan:
	push af
	call DoublesAIChoiceTarget
	newfarcall DoublesSlotAlive
	jr nc, .empty
	pop af
	push af
	call DoublesAILoadDamage
	pop af
	call DoublesAIChoiceTarget
	call DoublesAIPlanAddress
	inc hl
	call DoublesAIRead
	add e
	ld e, a
	dec hl
	call DoublesAIRead
	adc d
	jr nc, .store
	ld a, $ff
	ld e, a
.store
	call DoublesAIWrite
	inc hl
	ld a, e
	jp DoublesAIWrite
.empty
	pop af
	ret

DoublesAILoadDamage:
	add a
	ld hl, wDoublesAIDamage
	newfarcall DoublesIndexed
	call DoublesAIRead
	ld d, a
	inc hl
	call DoublesAIRead
	ld e, a
	ret

DoublesAIChoiceTarget:
	cp NUM_MOVES
	ld a, DOUBLES_PLAYER_LEFT
	ret c
	inc a
	ret

DoublesAIPlanAddress:
	add a
	ld hl, wDoublesAIPlannedDamage
	newfarjp DoublesIndexed

DoublesAIRead:
	push bc
	ldh a, [rIE]
	push af
	xor a
	ldh [rIE], a
	ldh a, [rWBK]
	ld b, a
	ld a, BANK(wDoublesAIScores)
	ldh [rWBK], a
	ld c, [hl]
	ld a, b
	ldh [rWBK], a
	pop af
	ldh [rIE], a
	ld a, c
	pop bc
	ret

DoublesAIWrite:
	push bc
	ld c, a
	ldh a, [rIE]
	push af
	xor a
	ldh [rIE], a
	ldh a, [rWBK]
	ld b, a
	ld a, BANK(wDoublesAIScores)
	ldh [rWBK], a
	ld [hl], c
	ld a, b
	ldh [rWBK], a
	pop af
	ldh [rIE], a
	ld a, c
	pop bc
	ret
