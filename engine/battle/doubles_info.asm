SECTION "Doubles battle data", ROMX

DoublesOpenBottom:
	hlcoord 0, 17
	ld [hl], '│'
	hlcoord 19, 17
	ld [hl], '│'
	hlcoord 1, 17
	lb bc, 1, TEXTBOX_INNERW
	jp ClearBox

DoublesBattleData:
	ld a, [wCurSpecies]
	push af
	ld a, [wMonType]
	push af
	ld a, DOUBLES_PLAYER_LEFT
	newfarcall DoublesGetLoaded
	push af
	newfarcall SaveDoublesBattler
	ld a, DOUBLES_ENEMY_LEFT
	newfarcall DoublesGetLoaded
	push af
	newfarcall SaveDoublesBattler
	xor a
	ld [wTrainerInfoPage], a
	ld b, a
	ld a, DOUBLES_ENEMY_LEFT
	newfarcall DoublesFirstLivingSlot
	ld c, a
.draw
	push bc
	call DoublesDrawBattleData
	hlcoord 0, 15
	lb bc, 1, SCREEN_WIDTH
	call ClearBox
	call CopyTilemapAtOnce
	pop bc
.input
	push bc
	call DelayFrame
	call GetJoypad
	pop bc
	ldh a, [hJoyPressed]
	ld d, a
	and A_BUTTON | B_BUTTON
	jr nz, .exit
	bit D_LEFT_F, d
	jr nz, .left
	bit D_RIGHT_F, d
	jr nz, .right
	bit SELECT_F, d
	jr z, .input
	ld a, [wTrainerInfoPage]
	cp 4
	jr z, .input
	cp 2
	jr nc, .foe
	ld a, b
	xor 1 << DOUBLES_ENEMY_SLOT_F
	ld b, a
	jr .sound
.foe
	ld a, c
	xor 1
	newfarcall DoublesSlotAlive
	jr nc, .input
	ld c, a
	jr .sound
.left
	newfarcall DecreasePage
	jr .sound
.right
	newfarcall IncreasePage
.sound
	push bc
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	pop bc
	jr .draw
.exit
	pop af
	newfarcall LoadDoublesBattler
	pop af
	newfarcall LoadDoublesBattler
	pop af
	ld [wMonType], a
	pop af
	ld [wCurSpecies], a
	xor a
	ret

DoublesDrawBattleData:
	push bc
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 0
	ld bc, SCREEN_AREA
	ld a, ' '
	call ByteFill
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_AREA
	ld a, PAL_BATTLE_BG_TEXT
	call ByteFill
	newfarcall UpdatePageText
	hlcoord 1, 16
	ld [hl], '◀'
	hlcoord 18, 16
	ld [hl], '▶'
	pop bc
	ld a, [wTrainerInfoPage]
	cp 4
	jr z, .field
	cp 2
	jr nc, .foe
	ld a, b
	push af
	call DoublesDataColumn
	pop af
	push af
	inc a
	call DoublesDataColumn
	pop af
	ld de, .team
	and a
	jr z, .hint
	ld de, .foes
	jr .hint
.field
	newfarjp FieldInfoBox
.foe
	ld a, c
	push af
	newfarcall LoadDoublesBattler
	ld a, [wTrainerInfoPage]
	cp 2
	jr nz, .ability
	newfarcall FeoDetailsPageInfoBox
	jr .name
.ability
	newfarcall EnemyAbilityInfoBox
.name
	pop af
	push af
	hlcoord 13, 1
	call DoublesDataName
	pop af
	xor 1
	newfarcall DoublesSlotAlive
	ret nc
	ld de, .next
.hint
	hlcoord 0, 17
	jp PlaceString
.team
	db " Team    SELECT Foes@"
.foes
	db " Foes    SELECT Team@"
.next
	db " SELECT: Switch foe @"

DoublesDataColumn:
	push af
	hlcoord 0, 0
	bit 0, a
	jr z, .box
	hlcoord 10, 0
.box
	lb bc, 14, 8
	call Textbox
	pop af
	newfarcall DoublesSlotAlive
	jr c, .occupied
	hlcoord 4, 7
	bit 0, a
	jr z, .empty
	hlcoord 14, 7
.empty
	ld [hl], '-'
	ret
.occupied
	push af
	hlcoord 2, 0
	bit 0, a
	jr z, .header
	hlcoord 12, 0
.header
	call DoublesDataName
	pop af
	push af
	newfarcall LoadDoublesBattler
	pop af
	lb bc, 1, 2
	bit 0, a
	jr z, .column
	ld b, 11
.column
	ld d, a
	ld a, [wTrainerInfoPage]
	and a
	jr nz, .stats
	ld hl, wPlayerStatLevels
	bit DOUBLES_ENEMY_SLOT_F, d
	jr z, .stages
	ld hl, wEnemyStatLevels
.stages
	ld de, StatTexts.attack
	newfarjp StatChangesInfoBoxLoop
.stats
	ld hl, wBattleMonMaxHP
	bit DOUBLES_ENEMY_SLOT_F, d
	jr z, .values
	ld hl, wEnemyMonMaxHP
.values
	ld de, StatTexts
	newfarjp StatsInfoBoxLoop

DoublesDataName:
	push hl
	push af
	newfarcall DoublesUpdateHudName
	pop af
	newfarcall DoublesHudNameTile
	pop hl
	ld c, DOUBLES_NAME_TILES
	newfarjp DoublesPlaceHudText
