SECTION "Doubles battle animation positions", ROMX

DoublesPrepareAnimationPositions:
	newfarcall DoublesScreenReady
	ret z
	xor a
	newfarcall DoublesLiveAreaSlot
	call DoublesAnimationCenter
	ld a, b
	sub 40
	ld [wDoublesAnimPlayerX], a
	ld a, c
	sub 72
	ld [wDoublesAnimPlayerY], a

	ld a, 1
	newfarcall DoublesLiveAreaSlot
	call DoublesAnimationCenter
	ld a, b
	sub 124
	ld [wDoublesAnimEnemyX], a
	ld a, c
	sub 28
	ld [wDoublesAnimEnemyY], a
	ret

DoublesAnimationCenter:
	ld hl, .centers
	add a
	newfarcall DoublesIndexed
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ret
.centers
	db 24, 80
	db 72, 80
	db 76, 28
	db 132, 28

DoublesPositionAnimObject:
	ld a, [wDoublesFieldReady]
	and a
	ret z
	ld a, [wBattleEnded]
	and a
	ret nz
	push bc
	push de
	push hl
	ld hl, BATTLEANIMSTRUCT_OAMFLAGS
	add hl, bc
	bit BATTLEANIMSTRUCT_OAMFLAGS_FIX_COORDS_F, [hl]
	jr z, .done
	ld a, [wBattleAnimTempXCoord]
	ld b, a
	ld a, [wBattleAnimTempXOffset]
	add b
	sub 48
	jr nc, .weight
	xor a
.weight
	cp 64
	jr c, .fraction
	ld a, 64
.fraction
	srl a
	srl a
	srl a
	ld e, a
	ld a, [wDoublesAnimPlayerX]
	ld b, a
	ld a, [wDoublesAnimEnemyX]
	ld c, a
	call DoublesInterpolateOffset
	ld hl, wBattleAnimTempXCoord
	add [hl]
	ld [hl], a
	ld a, [wDoublesAnimPlayerY]
	ld b, a
	ld a, [wDoublesAnimEnemyY]
	ld c, a
	call DoublesInterpolateOffset
	ld hl, wBattleAnimTempYCoord
	add [hl]
	ld [hl], a
.done
	pop hl
	pop de
	pop bc
	ret

DoublesInterpolateOffset:
	ld a, c
	ld l, a
	add a
	sbc a
	ld h, a
	ld c, b
	ld a, b
	add a
	sbc a
	ld b, a
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc b
	ld h, a
	push bc
	ld b, h
	ld c, l
	ld hl, 0
	ld a, e
	call AddNTimes
	pop bc
rept 3
	sra h
	rr l
endr
	add hl, bc
	ld a, l
	ret

DoublesSkipAnimCommand:
	ld a, [wDoublesFieldReady]
	and a
	ret z
	ld a, [wBattleAnimByte]
	ld hl, .commands
	ld de, 1
	jp IsInArray
.commands
	db anim_battlergfx_1row_command, anim_battlergfx_2row_command
	db anim_transform_command, anim_updateactorpic_command
	db anim_raisesub_command, anim_dropsub_command
	db anim_minimize_command, anim_minimizeopp_command, anim_beatup_command, -1

DoublesHandleBackgroundEffect:
	newfarcall DoublesScreenReady
	ret z
	ld hl, BG_EFFECT_STRUCT_FUNCTION
	add hl, bc
	ld a, [hl]
	cp BATTLE_BG_EFFECT_BATTLEROBJ_1ROW
	jr z, .reserve_object
	cp BATTLE_BG_EFFECT_BATTLEROBJ_2ROW
	jr z, .reserve_object
	push bc
	ld hl, .shared
	ld de, 1
	call IsInArray
	pop bc
	ccf
	ret

.reserve_object
	ld hl, wLastAnimObjectIndex
	inc [hl]
	scf
	ret

.shared
	db BATTLE_BG_EFFECT_FLASH_INVERTED, BATTLE_BG_EFFECT_FLASH_WHITE
	db BATTLE_BG_EFFECT_WHITE_HUES, BATTLE_BG_EFFECT_BLACK_HUES
	db BATTLE_BG_EFFECT_ALTERNATE_HUES, BATTLE_BG_EFFECT_RAPID_FLASH
	db BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW
	db BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW
	db BATTLE_BG_EFFECT_CYCLE_BGPALS_INVERTED
	db BATTLE_BG_EFFECT_SHAKE_SCREEN_X, BATTLE_BG_EFFECT_SHAKE_SCREEN_Y
	db -1

DoublesRefreshAfterAnimation:
	newfarcall DoublesScreenReady
	ret z
	newfarjp DoublesRefreshField

DoublesHideBattler:
	push af
	newfarcall DoublesScreenReady
	jr z, .normal
	pop af
	newfarcall DoublesLiveAreaSlot
	newfarcall DoublesClearFieldPicture
	call WaitBGMap
	scf
	ret
.normal
	pop af
	and a
	ret

BattleAnimClearHud:
	newfarcall BattleAnimDelayFrame
	call WaitTop
	call ClearActorHud
	ld a, $1
	ldh [hBGMapMode], a
	newfarcall BattleAnimDelayFrame
	newfarcall BattleAnimDelayFrame
	newfarcall BattleAnimDelayFrame
	call WaitTop
	ret

ClearActorHud:
	newfarcall DoublesScreenReady
	ret nz
	ldh a, [hBattleTurn]
	and a
	jr z, .player

	hlcoord 1, 0
	lb bc, 4, 10
	call ClearBox
	ret

.player
	hlcoord 9, 7
	lb bc, 5, 11
	call ClearBox
	ret

