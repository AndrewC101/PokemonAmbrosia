DEF DOUBLES_FIELD_ROWS EQU 13
DEF DOUBLES_PLAYER_ONE_TILE EQU $80
DEF DOUBLES_PLAYER_TWO_TILE EQU $a4
DEF DOUBLES_ENEMY_ONE_TILE EQU $00
DEF DOUBLES_ENEMY_TWO_TILE EQU $31
DEF DOUBLES_PIC_KEY_LENGTH EQU 4
DEF DOUBLES_SUBSTITUTE_TILE EQU $64
DEF DOUBLES_MINIMIZE_TILE EQU $6c

SECTION "Doubles battle display", ROMX

DoublesInvalidatePictures:
	xor a
	ld hl, wDoublesFieldReady
	newfarcall DoublesWrite
	ld hl, wDoublesPicKeys
	ld b, NUM_DOUBLES_SLOTS * DOUBLES_PIC_KEY_LENGTH
	xor a
	newfarcall DoublesFill
	ld hl, wDoublesHUDKeys
	ld b, NUM_DOUBLES_SLOTS * 3
	ld a, -1
	newfarjp DoublesFill

DoublesScreenReady::
	newfarcall IsDoublesBattle
	ret z
	ld a, [wBattleEnded]
	and a
	jr z, .ready
	xor a
	ret
.ready
	ld hl, wDoublesFieldReady
	newfarcall DoublesRead
	and a
	ret z
	ldh a, [rWBK]
	push af
	ld a, 1
	ldh [rWBK], a
	ld a, [wBattleMode]
	ld l, a
	pop af
	ldh [rWBK], a
	ld a, l
	and a
	ret

DoublesRenderField:
	call DoublesPaintField
	call SpeechTextbox
	jr DoublesCommitField

DoublesRefreshField:
	call DoublesPaintField
DoublesCommitField:
	call CopyTilemapAtOnce
	ld a, 1
	ldh [hBGMapMode], a
	jp LoadTilemapToTempTilemap

DoublesRestoreMenuField:
	call LoadStandardFont
	newfarcall LoadBattleFontsHPBar
	call DoublesInvalidatePictures
	jp DoublesRenderField

DoublesRestoreEvolutionField:
	newfarcall IsDoublesBattle
	ret z
	call DoublesRestoreMenuField
	scf
	ret

DoublesLeaveField:
	call DoublesInvalidatePictures
	call ClearScreen
	newfarcall FinishBattleAnim
	jp CopyTilemapAtOnce

DoublesPaintField:
	ldh a, [rWBK]
	push af
	ld a, 1
	ldh [rWBK], a
	call .render
	pop af
	ldh [rWBK], a
	ret
.render
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call DoublesLoadSpecialTiles
	hlcoord 0, 0
	lb bc, DOUBLES_FIELD_ROWS, SCREEN_WIDTH
	call ClearBox
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_AREA
	ld a, PAL_BATTLE_BG_TEXT
	call ByteFill
	xor a
.loop
	push af
	call DoublesLoadFieldPicture
	pop af
	push af
	call DoublesPlaceFieldPicture
	pop af
	inc a
	cp NUM_DOUBLES_SLOTS
	jr c, .loop
	ld a, TRUE
	ld hl, wDoublesFieldReady
	newfarcall DoublesWrite
	call DoublesRenderHUDs
	jp DoublesRefreshFieldColors

DoublesVisualArea:
	ld b, a
	newfarcall DoublesReadCrossSlot
	jr nc, .normal
	cp b
	jr z, .projected
	xor b
	bit DOUBLES_ENEMY_SLOT_F, a
	jr nz, .stored
.normal
	ld a, b
	newfarcall DoublesGetLoaded
	cp b
	jr nz, .stored
	and 1 << DOUBLES_ENEMY_SLOT_F
	rrca
	ret
.projected
	and 1 << DOUBLES_ENEMY_SLOT_F
	rrca
	xor 1
	ret
.stored
	ld a, -1
	ret

DoublesLiveAreaSlot:
	push af
	newfarcall DoublesReadCrossSlot
	jr nc, .ordinary
	ld b, a
	and 1 << DOUBLES_ENEMY_SLOT_F
	rrca
	xor 1
	ld c, a
	pop af
	cp c
	jr nz, .loaded
	ld a, b
	ret
.ordinary
	pop af
.loaded
	add a
	newfarjp DoublesGetLoaded

DoublesSlotRecord:
	ld hl, wDoublesBattlerStates
	ld bc, DOUBLES_BATTLER_LENGTH
	jp AddNTimes

DoublesReadPictureKey:
	push af
	call DoublesVisualArea
	cp -1
	jr z, .stored
	ld hl, wBattleMon
	and a
	jr z, .live
	ld hl, wEnemyMon
.live
	pop af
	ld a, [hl]
	push af
	ld bc, wBattleMonSpeciesHigh - wBattleMon
	add hl, bc
	ld a, [hl]
	push af
	ld bc, wBattleMonDVs - wBattleMonSpeciesHigh
	add hl, bc
	ld a, [hli]
	ld c, [hl]
	jr .done
.stored
	pop af
	call DoublesSlotRecord
	newfarcall DoublesRead
	push af
	ld bc, wBattleMonSpeciesHigh - wBattleMon
	add hl, bc
	newfarcall DoublesRead
	push af
	ld bc, wBattleMonDVs - wBattleMonSpeciesHigh
	add hl, bc
	newfarcall DoublesRead
	push af
	inc hl
	newfarcall DoublesRead
	ld c, a
	pop af
.done
	ld e, a
	ld d, c
	pop af
	ld b, a
	pop af
	ret

DoublesReadSlotHP:
	push af
	call DoublesVisualArea
	cp -1
	jr z, .stored
	ld hl, wBattleMonHP
	and a
	jr z, .live
	ld hl, wEnemyMonHP
.live
	pop af
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ret
.stored
	pop af
	call DoublesSlotRecord
	ld bc, wBattleMonHP - wBattleMon
	add hl, bc
	newfarcall DoublesRead
	ld b, a
	inc hl
	newfarcall DoublesRead
	ld c, a
	inc hl
	newfarcall DoublesRead
	ld d, a
	inc hl
	newfarcall DoublesRead
	ld e, a
	ret

DoublesSlotHasHP:
	push af
	call DoublesReadSlotHP
	ld a, b
	or c
	jr z, .fainted
	pop af
	scf
	ret
.fainted
	pop af
	and a
	ret

DoublesLoadFieldPicture:
	push af
	newfarcall DoublesReadPartySlot
	cp -1
	jr z, .empty
	pop af
	push af
	call DoublesReadPictureKey
	ld c, a
	pop af
	push af
	ld hl, wDoublesPicKeys
	add a
	add a
	newfarcall DoublesIndexed
	push hl
	newfarcall DoublesRead
	cp c
	jr nz, .changed
	inc hl
	newfarcall DoublesRead
	cp b
	jr nz, .changed
	inc hl
	newfarcall DoublesRead
	cp e
	jr nz, .changed
	inc hl
	newfarcall DoublesRead
	cp d
	jr nz, .changed
	pop hl
	pop af
	ret
.changed
	pop hl
	ld a, c
	newfarcall DoublesWrite
	inc hl
	ld a, b
	newfarcall DoublesWrite
	inc hl
	ld a, e
	newfarcall DoublesWrite
	inc hl
	ld a, d
	newfarcall DoublesWrite
	pop af
	call DoublesLoadPictureTiles
	ret
.empty
	pop af
	ret

DoublesLoadPictureTiles:
	push bc
	push de
	push af
	call DoublesGetGeometry
	ld bc, 2
	add hl, bc
	ld a, [hl]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, vTiles2
	bit 3, h
	jr z, .addr
	ld bc, vTiles0
.addr
	add hl, bc
	pop af
	pop de
	pop bc
	push af
	push hl
	push bc
	ld a, [wCurPartySpecies]
	push af
	ld a, [wCurSpecies]
	push af
	push de
	ld hl, sp + 0
	predef GetUnownLetter
	pop de
	ld hl, sp + 4
	ld a, [hli]
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	ld b, [hl]
	ld hl, sp + 6
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld a, 1
	ldh [rVBK], a
	ld hl, sp + 9
	bit DOUBLES_ENEMY_SLOT_F, [hl]
	jr nz, .enemy
	bit 0, b
	jr nz, .back_expanded
	predef GetMonBackpic
	jr .finish
.back_expanded
	ld a, [wCurPartySpecies]
	newfarcall GetExtendedBackpic
	jr .finish
.enemy
	bit 0, b
	jr nz, .front_expanded
	predef GetMonFrontpic
	jr .finish
.front_expanded
	ld a, [wCurPartySpecies]
	newfarcall GetExtendedFrontpic
.finish
	xor a
	ldh [rVBK], a
	pop af
	ld [wCurSpecies], a
	pop af
	ld [wCurPartySpecies], a
	add sp, 6
	ret

DoublesPlaceFieldPicture:
	push af
	call DoublesSlotShown
	jr z, .empty
	newfarcall DoublesReadPartySlot
	cp -1
	jr z, .empty
	pop af
	call DoublesSlotHasHP
	jr nc, DoublesClearFieldPicture
	push af
	call DoublesSlotOffField
	jr nz, .hidden
	pop af
	push af
	call DoublesSlotShape
	and a
	jr nz, .special
	pop af
	call DoublesGetGeometry
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ldh [hGraphicStartTile], a
	ld a, [hli]
	ld b, a
	ld c, a
	ld a, [hl]
	push af
	push bc
	push de
	ld h, d
	ld l, e
	xor a
	ld [wBoxAlignment], a
	predef PlaceGraphic
	pop hl
	pop bc
	pop af
	ld de, wAttrmap - wTilemap
	add hl, de
	jp FillBoxWithByte
.special
	ld c, a
	pop af
	jp DoublesPlaceSpecialPicture
.hidden
	pop af
	jr DoublesClearFieldPicture
.empty
	pop af
	ret

DoublesSlotShown:
	push af
	newfarcall DoublesSlotMask
	ld b, a
	ld hl, wDoublesShown
	newfarcall DoublesRead
	and b
	pop bc
	ld a, b
	ret

DoublesClearFieldPicture:
	call DoublesGetGeometry
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	inc hl
	ld b, [hl]
	ld c, b
	ld h, d
	ld l, e
	push bc
	push hl
	call ClearBox
	pop hl
	pop bc
	ld de, wAttrmap - wTilemap
	add hl, de
	ld a, PAL_BATTLE_BG_TEXT
	jp FillBoxWithByte

DoublesSlotOffField:
	push af
	call DoublesVisualArea
	cp -1
	jr z, .stored
	and a
	ld a, [wPlayerSubStatus3]
	jr z, .read
	ld a, [wEnemySubStatus3]
.read
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ld b, a
	pop af
	ld a, b
	and a
	ret
.stored
	pop af
	call DoublesSlotRecord
	ld bc, DOUBLES_SUBSTATUS_OFFSET + 2
	add hl, bc
	newfarcall DoublesRead
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ret

DoublesGetGeometry:
	ld hl, DoublesFieldGeometry
	ld bc, 10
	jp AddNTimes

DoublesHudPosition:
	call DoublesGetGeometry
	ld bc, 6
	add hl, bc
	ld a, [hli]
	ld d, [hl]
	inc hl
	ld b, [hl]
	ld h, d
	ld l, a
	ret

DoublesRevealGeometry:
	push bc
	call DoublesGetGeometry
	inc hl
	inc hl
	ld a, [hli]
	ld b, [hl]
	inc hl
	ld c, [hl]
	inc hl
	pop de
	add e
	ld d, a
	ld a, e
	assert TILEMAP_WIDTH == 32
	swap a
	add a
	add [hl]
	ld l, a
	ld h, HIGH(vBGMap0)
	jr nc, .address
	inc h
.address
	ld e, b
	ret

MACRO doubles_picture
	dwcoord \1, \2
	db \3, \4, VRAM_BANK_1 | \5
	db \2 * TILEMAP_WIDTH + \1
ENDM

DoublesFieldGeometry:
	doubles_picture 0, 7, DOUBLES_PLAYER_ONE_TILE, 6, 0
	dwcoord 12, 9
	db 8, 7
	doubles_picture 6, 7, DOUBLES_PLAYER_TWO_TILE, 6, 2
	dwcoord 12, 11
	db 8, 7
	doubles_picture 6, 0, DOUBLES_ENEMY_ONE_TILE, 7, 1
	dwcoord 0, 1
	db 6, 7
	doubles_picture 13, 0, DOUBLES_ENEMY_TWO_TILE, 7, 3
	dwcoord 0, 3
	db 6, 7
	assert DOUBLES_ENEMY_ONE_TILE + 49 == DOUBLES_ENEMY_TWO_TILE
	assert DOUBLES_ENEMY_TWO_TILE + 49 <= $80
	assert DOUBLES_PLAYER_ONE_TILE + 36 == DOUBLES_PLAYER_TWO_TILE
	assert DOUBLES_PLAYER_TWO_TILE + 36 <= $100

DoublesRenderHUDs:
	xor a
.loop
	push af
	call DoublesRenderSlotHUD
	pop af
	inc a
	cp NUM_DOUBLES_SLOTS
	jr c, .loop
	ret

DoublesRenderSlotHUD:
	call DoublesSlotShown
	ret z
	newfarcall DoublesSlotAlive
	ret nc
	push af
	newfarcall DoublesDrawHudLabels
	pop af
	push af
	call DoublesReadSlotHP
	newfarcall ComputeHPBarPixels
	pop af
	newfarjp DoublesDrawHudBar

DoublesReadSlotCondition:
	push af
	call DoublesVisualArea
	cp -1
	jr z, .stored
	ld hl, wBattleMonLevel
	and a
	jr z, .live
	ld hl, wEnemyMonLevel
.live
	pop af
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ret
.stored
	pop af
	call DoublesSlotRecord
	ld bc, wBattleMonLevel - wBattleMon
	add hl, bc
	newfarcall DoublesRead
	ld b, a
	inc hl
	newfarcall DoublesRead
	ld c, a
	ret

DoublesRefreshFieldColors:
	ld hl, PartyMenuBGPalette + 1 colors
	ld de, wBGPals1 palette 7
	newfarcall LoadPalette_White_Col1_Col2_Black
	ld de, wBGPals1 palette 4
	ld hl, HPBarPals
	newfarcall LoadPalette_White_Col1_Col2_Black
	ld hl, HPBarPals + 2 colors
	newfarcall LoadPalette_White_Col1_Col2_Black
	ld hl, HPBarPals + 4 colors
	newfarcall LoadPalette_White_Col1_Col2_Black
	xor a
.loop
	push af
	call DoublesLoadSlotColors
	pop af
	inc a
	cp NUM_DOUBLES_SLOTS
	jr c, .loop

	xor a
	call DoublesCopyActorObjPalette
	ld a, 1
	call DoublesCopyActorObjPalette
	newfarcall LoadBattleObjectPals
	newfarcall ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

DoublesCopyActorObjPalette:
	push af
	call DoublesLiveAreaSlot
	call DoublesGetPicturePaletteAddress
	pop af
	xor 1
	add a
	add a
	add a
	ld e, a
	ld d, 0
	push hl
	ld hl, wOBPals1
	add hl, de
	ld d, h
	ld e, l
	pop hl
	newfarjp LoadHLPaletteIntoDE

DoublesLoadSlotColors:
	push af
	newfarcall DoublesReadPartySlot
	cp -1
	jr z, .empty
	ld c, a
	pop af
	push af
	call DoublesGetPhysicalParty
	ld hl, wPartyMon1PokerusStatus
	bit DOUBLES_ENEMY_SLOT_F, a
	jr z, .record
	ld hl, wOTPartyMon1PokerusStatus
.record
	ld a, c
	call GetPartyLocation
	pop af
	push hl
	push af
	call DoublesReadPictureKey
	push af
	push bc
	ld hl, sp + 5
	ld a, [hl]
	call DoublesGetPicturePaletteAddress
	ld d, h
	ld e, l
	pop bc
	pop af
	pop hl
	pop hl
	push af
	push bc
	push de
	push hl
	ld bc, MON_DVS - MON_POKERUS
	add hl, bc
	ld a, [hli]
	ld b, a
	ld c, [hl]
	pop hl
	pop de
	pop af
	bit 0, a
	jr nz, .extended
	pop af
	newfarjp LoadMonRecordPalette
.extended
	pop af
	newfarjp LoadExtendedRecordPalette
.empty
	pop af
	ret

DoublesGetPicturePaletteAddress:
	call DoublesGetGeometry
	ld bc, 4
	add hl, bc
	ld a, [hl]
	and 7
	add a
	add a
	add a
	ld c, a
	ld b, 0
	ld hl, wBGPals1
	add hl, bc
	ret

DoublesGetPhysicalParty:
	push bc
	ld b, a
	newfarcall DoublesReadCrossSlot
	jr nc, .ordinary
	cp b
	jr z, .flip
	xor b
	bit DOUBLES_ENEMY_SLOT_F, a
	jr z, .ordinary
	newfarcall DoublesReadCrossSlot
	newfarcall DoublesReadPartySlot
	cp c
	jr nz, .ordinary
.flip
	ld a, b
	xor 1 << DOUBLES_ENEMY_SLOT_F
	pop bc
	ret
.ordinary
	ld a, b
	pop bc
	ret

DoublesDrawHUDIfReady:
	push hl
	call DoublesScreenReady
	pop hl
	ret z
	push hl
	push de
	push bc
	ldh a, [rWBK]
	push af
	ld a, 1
	ldh [rWBK], a
	call DoublesRenderHUDs
	call CopyTilemapAtOnce
	pop af
	ldh [rWBK], a
	pop bc
	pop de
	pop hl
	scf
	ret

DoublesRefreshColorsIfReady:
	call DoublesScreenReady
	ret z
	ldh a, [rWBK]
	push af
	ld a, 1
	ldh [rWBK], a
	call DoublesRefreshFieldColors
	pop af
	ldh [rWBK], a
	scf
	ret

DoublesDrawMoveFrame:
	call DoublesMoveMenuActive
	ret z
	hlcoord 0, 13
	lb bc, 3, TEXTBOX_INNERW
	call Textbox
	newfarcall DoublesOpenBottom
	hlcoord 5, 14
	lb bc, 4, 1
	ld a, '│'
	call FillBoxWithByte
	scf
	ret

DoublesMoveListOrigin:
	call DoublesMoveMenuActive
	ret z
	hlcoord 7, 14
	scf
	ret

DoublesMoveCursorOrigin:
	push af
	call DoublesMoveMenuActive
	jr z, .normal
	pop af
	ld a, 14
	ld b, 6
	ret
.normal
	pop af
	ret

CloseBattleMoveMenu:
	call SafeLoadTempTilemapToTilemap
	call DoublesScreenReady
	jr nz, .doubles
	call UpdateBattleHuds
	jp WaitBGMap
.doubles
	hlcoord 0, 16, wAttrmap
	ld bc, 2 * SCREEN_WIDTH
	ld a, PAL_BATTLE_BG_TEXT
	call ByteFill
	jp CopyTilemapAtOnce

DoublesMoveMenuActive:
	ld a, [wMoveSelectionMenuType]
	cp 2
	jr c, .battle
	xor a
	ret
.battle
	jp DoublesScreenReady

BattleSizedTextScroll::
	newfarcall DoublesScreenReady
	hlcoord TEXTBOX_INNERX, TEXTBOX_INNERY
	decoord TEXTBOX_INNERX, TEXTBOX_INNERY - 1
	ld a, TEXTBOX_INNERH - 1
	jr z, .col
	hlcoord TEXTBOX_INNERX, TEXTBOX_INNERY + 1
	decoord TEXTBOX_INNERX, TEXTBOX_INNERY
	dec a

.col
	push af
	ld c, TEXTBOX_INNERW

.row
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .row

	inc de
	inc de
	inc hl
	inc hl
	pop af
	dec a
	jr nz, .col

	hlcoord TEXTBOX_INNERX, TEXTBOX_INNERY + 2
	ld a, ' '
	ld bc, TEXTBOX_INNERW
	call ByteFill
	ld c, 5
	call DelayFrames
	ret


DoublesLoadSpecialTiles:
	call DoublesScreenReady
	ret nz
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles2 tile DOUBLES_SUBSTITUTE_TILE
	ld de, MonsterSpriteGFX
	lb bc, BANK(MonsterSpriteGFX), 8
	call Request2bpp
	ld hl, vTiles2 tile DOUBLES_MINIMIZE_TILE
	ld de, MinimizePic
	lb bc, BANK(MinimizePic), 1
	call Request2bpp
	pop af
	ldh [rVBK], a
	ret

DoublesSlotShape:
	push af
	call DoublesVisualArea
	cp -1
	jr z, .stored
	ld hl, wPlayerSubStatus4
	ld de, wPlayerMinimized
	and a
	jr z, .live
	ld hl, wEnemySubStatus4
	ld de, wEnemyMinimized
.live
	pop af
	bit SUBSTATUS_SUBSTITUTE, [hl]
	jr nz, .substitute
	ld a, [de]
	jr .minimized
.stored
	pop af
	call DoublesSlotRecord
	ld bc, DOUBLES_SUBSTATUS_OFFSET + 3
	add hl, bc
	newfarcall DoublesRead
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .substitute
	ld bc, DOUBLES_MINIMIZED_OFFSET - (DOUBLES_SUBSTATUS_OFFSET + 3)
	add hl, bc
	newfarcall DoublesRead
.minimized
	and a
	ret z
	ld a, 2
	ret
.substitute
	ld a, 1
	ret

DoublesPlaceSpecialPicture:
	push af
	push bc
	call DoublesClearFieldPicture
	pop bc
	pop af
	push bc
	push af
	call DoublesGetGeometry
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	inc hl
	ld a, [hl]
	ld h, d
	ld l, e
	ld bc, SCREEN_WIDTH
	dec a
	dec a
	call AddNTimes
	inc hl
	inc hl
	pop af
	pop bc
	dec c
	jr nz, .minimized
	push hl
	bit DOUBLES_ENEMY_SLOT_F, a
	ld a, DOUBLES_SUBSTITUTE_TILE
	jr nz, .draw
	add 4
.draw
	ld [hli], a
	inc a
	ld [hl], a
	ld bc, SCREEN_WIDTH - 1
	add hl, bc
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	pop hl
	ld bc, wAttrmap - wTilemap
	add hl, bc
	lb bc, 2, 2
	jr .attributes
.minimized
	inc hl
	ld [hl], DOUBLES_MINIMIZE_TILE
	ld bc, wAttrmap - wTilemap
	add hl, bc
	lb bc, 1, 1
.attributes
	ld a, VRAM_BANK_1 | PAL_BATTLE_BG_TEXT
	jp FillBoxWithByte

DoublesSetFieldMarker:
	push af
	hlcoord 5, 1
	ld [hl], ' '
	hlcoord 5, 3
	ld [hl], ' '
	hlcoord 19, 9
	ld [hl], ' '
	hlcoord 19, 11
	ld [hl], ' '
	pop af
	cp NUM_DOUBLES_SLOTS
	ret nc
	ld hl, .positions
	add a
	newfarcall DoublesIndexed
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld [hl], '▶'
	ret
.positions
	dwcoord 19, 9
	dwcoord 19, 11
	dwcoord 5, 1
	dwcoord 5, 3

SECTION "Doubles slot entrances", ROMX

DoublesRevealSlot:
	push af
	newfarcall DoublesPaintField
	call DelayFrame
	call CopyTilemapAtOnce
	pop af
	ld b, a
	ld c, 6
	bit DOUBLES_ENEMY_SLOT_F, b
	jr z, .sound
	inc c
.sound
	push bc
	ld de, SFX_BALL_POOF
	call PlaySFX
	pop bc
.row
	dec c
	push bc
	ld a, b
	call .draw_row
	call DelayFrame
	pop bc
	ld a, c
	and a
	jr nz, .row
	ld a, b
	newfarcall DoublesSlotMask
	ld b, a
	ld hl, wDoublesShown
	newfarcall DoublesRead
	or b
	newfarcall DoublesWrite
	newfarjp DoublesRefreshField

.draw_row
	newfarcall DoublesRevealGeometry
.before_vblank
	ldh a, [rLY]
	cp LY_VBLANK - 1
	jr nz, .before_vblank
	di
.wait
	ldh a, [rLY]
	cp LY_VBLANK
	jr nz, .wait
.tiles
	ld a, 1
	ldh [rVBK], a
	ld [hl], c
	xor a
	ldh [rVBK], a
	ld a, d
	ld [hli], a
	add b
	ld d, a
	dec e
	jr nz, .tiles
	ei
	ret
