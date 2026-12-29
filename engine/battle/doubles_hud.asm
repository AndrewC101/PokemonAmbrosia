DEF DOUBLES_NAME_TILE EQU $ec
DEF DOUBLES_DETAIL_TILE EQU $6d
DEF DOUBLES_NAME_TILES EQU 5
DEF DOUBLES_DETAIL_TILES EQU 2

SECTION "Doubles battle HUD", ROMX

DoublesDrawHudLabels:
	push af
	call DoublesUpdateHudName
	ld hl, sp + 1
	ld a, [hl]
	call DoublesUpdateHudDetail
	pop af
	push af
	newfarcall DoublesHudPosition
	pop af
	push af
	push hl
	call DoublesHudNameTile
	pop hl
	ld c, DOUBLES_NAME_TILES
	call DoublesPlaceHudText
	pop af
	push af
	newfarcall DoublesHudPosition
	ld a, b
	add SCREEN_WIDTH - DOUBLES_DETAIL_TILES
	call .advance
	pop af
	call DoublesHudDetailTile
	ld c, DOUBLES_DETAIL_TILES
	jp DoublesPlaceHudText
.advance
	add l
	ld l, a
	ret nc
	inc h
	ret

DoublesPlaceHudText:
	push hl
	push bc
.tiles
	ld [hli], a
	inc a
	dec c
	jr nz, .tiles
	pop bc
	pop hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld b, 0
	ld a, VRAM_BANK_1 | PAL_BATTLE_BG_TEXT
	jp ByteFill

DoublesUpdateHudName:
	push af
	newfarcall DoublesReadPartySlot
	ld d, a
	ld hl, sp + 1
	ld a, [hl]
	call DoublesHudKey
	newfarcall DoublesRead
	cp d
	jr z, .cached
	ld a, d
	newfarcall DoublesWrite
	pop af
	push af
	newfarcall DoublesSlotRecord
	ld bc, DOUBLES_MON_LENGTH + MOVE_LENGTH
	add hl, bc
	ldh a, [rWBK]
	push af
	ld a, BANK(wDoublesHUDText)
	ldh [rWBK], a
	ld de, wDoublesHUDText
	ld b, MON_NAME_LENGTH - 1
.copy
	newfarcall DoublesRead
	inc hl
	ld [de], a
	inc de
	cp '@'
	jr z, .upload
	dec b
	jr nz, .copy
	ld a, '@'
	ld [de], a
.upload
	ld hl, sp + 3
	ld a, [hl]
	call DoublesHudNameTile
	ld b, DOUBLES_NAME_TILES
	call DoublesUploadHudText
	pop af
	ldh [rWBK], a
.cached
	pop af
	ret

DoublesUpdateHudDetail:
	push af
	newfarcall DoublesReadSlotCondition
	push bc
	ld hl, sp + 3
	ld a, [hl]
	call DoublesHudKey
	inc hl
	pop bc
	newfarcall DoublesRead
	cp b
	jr nz, .changed
	inc hl
	newfarcall DoublesRead
	dec hl
	cp c
	jr z, .cached
.changed
	ld a, b
	newfarcall DoublesWrite
	inc hl
	ld a, c
	newfarcall DoublesWrite
	ldh a, [rWBK]
	push af
	ld a, BANK(wDoublesHUDText)
	ldh [rWBK], a
	ld a, c
	and SLP
	ld de, .sleep
	jr nz, .status
	bit PSN, c
	ld de, .poison
	jr nz, .status
	bit BRN, c
	ld de, .burn
	jr nz, .status
	bit FRZ, c
	ld de, .freeze
	jr nz, .status
	bit PAR, c
	ld de, .paralysis
	jr nz, .status
	ld a, b
	ld [wDoublesHUDText + 4], a
	ld hl, wDoublesHUDText
	ld a, ' '
	ld [hli], a
	ld [hli], a
	inc hl
	ld [hl], '@'
	ld hl, wDoublesHUDText
	ld de, wDoublesHUDText + 4
	lb bc, 1, 3
	call PrintNum
	jr .upload
.status
	ld h, d
	ld l, e
	ld de, wDoublesHUDText
	ld bc, 4
	call CopyBytes
.upload
	ld hl, sp + 3
	ld a, [hl]
	call DoublesHudDetailTile
	ld b, DOUBLES_DETAIL_TILES
	call DoublesUploadHudText
	pop af
	ldh [rWBK], a
.cached
	pop af
	ret
.sleep
	db "SLP@"
.poison
	db "PSN@"
.burn
	db "BRN@"
.freeze
	db "FRZ@"
.paralysis
	db "PAR@"

DoublesHudKey:
	ld hl, wDoublesHUDKeys
	ld bc, 3
	jp AddNTimes

DoublesHudNameTile:
	ld b, a
	add a
	add a
	add b
	add DOUBLES_NAME_TILE
	ret

DoublesHudDetailTile:
	add a
	add DOUBLES_DETAIL_TILE
	ret

DoublesUploadHudText:
	push af
	push bc
	ld hl, wDoublesHUDTiles
	ld bc, 5 tiles
	xor a
	call ByteFill
	ld de, wDoublesHUDText
	ld hl, wDoublesHUDTiles + 2
	ld b, 0
.loop
	ld a, [de]
	inc de
	cp '@'
	jr z, .upload
	call DoublesHudGlyph
	ld a, b
	xor 1
	ld b, a
	jr nz, .loop
	ld bc, 1 tiles
	add hl, bc
	ld b, 0
	jr .loop
.upload
	pop bc
	pop af
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, vTiles2
	bit 3, h
	jr z, .address
	ld de, vTiles0
.address
	add hl, de
	ld de, wDoublesHUDTiles
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld c, b
	ld b, BANK(@)
	call Request2bpp
	pop af
	ldh [rVBK], a
	ret

DoublesHudGlyph:
	push bc
	push de
	push hl
	call DoublesFindHudGlyph
	jr c, .missing
	ld d, h
	ld e, l
	pop hl
	push hl
	ld c, 5
.row
	ld a, [de]
	inc de
	bit 0, b
	jr z, .left
	swap a
.left
	or [hl]
	ld [hli], a
	ld [hli], a
	dec c
	jr nz, .row
.missing
	pop hl
	pop de
	pop bc
	ret

DoublesFindHudGlyph:
	cp 'A'
	jr c, .special
	cp 'Z' + 1
	jr c, .upper
	cp 'a'
	jr c, .special
	cp 'z' + 1
	jr c, .lower
	cp '0'
	jr nc, .digit
.special
	push bc
	ld b, a
	ld hl, .specials
.find
	ld a, [hli]
	cp -1
	jr z, .not_found
	cp b
	ld a, [hli]
	jr nz, .find
	pop bc
	jr .index
.not_found
	pop bc
	scf
	ret
.upper
	sub 'A'
	jr .index
.lower
	sub 'a'
	jr .index
.digit
	sub '0' - 26
.index
	push bc
	ld bc, 5
	ld hl, DoublesTinyFont
	call AddNTimes
	pop bc
	and a
	ret
.specials
	db "/", 36
	db ".", 38
	db "-", 39
	db "'", 40
	db "?", 41
	db "!", 42
	db "♂", 43
	db "♀", 44
	db ":", 45
	db "é", 4
	db -1

DoublesDrawHudBar:
	push de
	newfarcall DoublesHudPosition
	ld de, SCREEN_WIDTH
	add hl, de
	pop de
	ld a, e
	cp 10
	ld d, 4 + HP_RED
	jr c, .palette
	cp 24
	ld d, 4 + HP_YELLOW
	jr c, .palette
	ld d, 4 + HP_GREEN
.palette
	dec b
	dec b
	ld a, b
	cp 4
	jr nz, .draw
	ld a, e
	and a
	jr z, .draw
	add a
	add 2
	ld c, -1
.scale
	inc c
	sub 3
	jr nc, .scale
	ld e, c
.draw
	push hl
	push bc
	push de
.tile
	ld a, e
	sub TILE_WIDTH
	jr c, .partial
	ld e, a
	ld a, $6a
	jr .write
.partial
	ld a, $62
	add e
	ld e, 0
.write
	ld [hli], a
	dec b
	jr nz, .tile
	pop de
	pop bc
	pop hl
	ld a, d
	ld de, wAttrmap - wTilemap
	add hl, de
	ld c, b
	ld b, 0
	jp ByteFill

DoublesAnimateHudBar:
	ld a, [wWhichHPBar]
	xor 1
	newfarcall DoublesLiveAreaSlot
	push af
	ld hl, wHPBuffer2
	call .pixels
	ld a, e
	push af
	ld hl, wHPBuffer3
	call .pixels
	call CheckIfFastBattlesIsOn
	jr nz, .instant
	ld d, e
	pop bc
	pop af
	ld c, a
.step
	ld a, b
	cp d
	jr z, .last
	jr c, .grow
	dec b
	ld a, b
	cp d
	jr z, .last
	dec b
	jr .draw
.grow
	inc b
	ld a, b
	cp d
	jr z, .last
	inc b
.draw
	push bc
	push de
	ld e, b
	ld a, c
	call DoublesDrawHudBar
	call CopyTilemapAtOnce
	pop de
	pop bc
	jr .step
.last
	ld a, c
	ld e, d
	jp DoublesDrawHudBar
.instant
	pop af
	pop af
	jp DoublesDrawHudBar
.pixels
	ld c, [hl]
	inc hl
	ld b, [hl]
	ld hl, wHPBuffer1
	ld e, [hl]
	inc hl
	ld d, [hl]
	newfarjp ComputeHPBarPixels

DEF DOUBLES_POWER_TILE EQU DOUBLES_DETAIL_TILE + NUM_DOUBLES_SLOTS * DOUBLES_DETAIL_TILES
DEF DOUBLES_PP_TILE EQU DOUBLES_POWER_TILE + 4
assert DOUBLES_PP_TILE + 4 <= $80

DoublesDrawMoveInfo:
	newfarcall DoublesScreenReady
	ret z
	xor a
	ldh [hBGMapMode], a
	call SetPlayerTurn
	ld hl, wMenuCursorY
	dec [hl]
	ld a, WILDMON
	ld [wMonType], a
	newfarcall GetMaxPPOfMove
	ld a, [wTempPP]
	push af
	ld hl, wMenuCursorY
	ld a, [hl]
	inc [hl]
	ld hl, wBattleMonMoves
	newfarcall DoublesIndexed
	ld a, [hl]
	ld [wCurPlayerMove], a
	newfarcall DrawDoublesMoveIcons
	newfarcall UpdateMoveData
	ld a, [wMenuCursorY]
	dec a
	ld hl, wBattleMonPP
	newfarcall DoublesIndexed
	ld a, [hl]
	and PP_MASK
	ld b, a
	pop af
	ld c, a
	ldh a, [rWBK]
	push af
	ld a, BANK(wDoublesHUDText)
	ldh [rWBK], a
	push bc
	ld de, wDoublesHUDText
	ld hl, .power
	ld bc, 9
	call CopyBytes
	ld a, [wPlayerMoveStructPower]
	cp 2
	jr c, .no_power
	ld hl, wDoublesHUDText + 4
	ld de, wPlayerMoveStructPower
	lb bc, 1, 3
	call PrintNum
.no_power
	ld a, DOUBLES_POWER_TILE
	ld b, 4
	call DoublesUploadHudText
	ld de, wDoublesHUDText
	ld hl, .pp
	ld bc, 9
	call CopyBytes
	pop bc
	ld a, b
	ld [wDoublesHUDText + 9], a
	ld a, c
	ld [wDoublesHUDText + 10], a
	ld hl, wDoublesHUDText + 3
	ld de, wDoublesHUDText + 9
	lb bc, 1, 2
	call PrintNum
	ld hl, wDoublesHUDText + 6
	ld de, wDoublesHUDText + 10
	lb bc, 1, 2
	call PrintNum
	ld a, DOUBLES_PP_TILE
	ld b, 4
	call DoublesUploadHudText
	pop af
	ldh [rWBK], a
	hlcoord 1, 16
	ld a, DOUBLES_POWER_TILE
	ld c, 4
	call DoublesPlaceHudText
	hlcoord 1, 17
	ld a, DOUBLES_PP_TILE
	ld c, 4
	call DoublesPlaceHudText
	ld a, [wSwappingMove]
	and a
	jr z, .done
	dec a
	hlcoord 6, 14
	ld bc, SCREEN_WIDTH
	call AddNTimes
	ld [hl], '▷'
.done
	call CopyTilemapAtOnce
	scf
	ret
.power
	db "POW   - @"
.pp
	db "PP   /  @"

DoublesTinyFont:
	db %01000000, %10100000, %11100000, %10100000, %10100000
	db %11000000, %10100000, %11000000, %10100000, %11000000
	db %01100000, %10000000, %10000000, %10000000, %01100000
	db %11000000, %10100000, %10100000, %10100000, %11000000
	db %11100000, %10000000, %11000000, %10000000, %11100000
	db %11100000, %10000000, %11000000, %10000000, %10000000
	db %01100000, %10000000, %10100000, %10100000, %01100000
	db %10100000, %10100000, %11100000, %10100000, %10100000
	db %11100000, %01000000, %01000000, %01000000, %11100000
	db %00100000, %00100000, %00100000, %10100000, %01000000
	db %10100000, %10100000, %11000000, %10100000, %10100000
	db %10000000, %10000000, %10000000, %10000000, %11100000
	db %10100000, %11100000, %11100000, %10100000, %10100000
	db %11000000, %10100000, %10100000, %10100000, %10100000
	db %01000000, %10100000, %10100000, %10100000, %01000000
	db %11000000, %10100000, %11000000, %10000000, %10000000
	db %01000000, %10100000, %10100000, %11000000, %01100000
	db %11000000, %10100000, %11000000, %10100000, %10100000
	db %01100000, %10000000, %01000000, %00100000, %11000000
	db %11100000, %01000000, %01000000, %01000000, %01000000
	db %10100000, %10100000, %10100000, %10100000, %11100000
	db %10100000, %10100000, %10100000, %10100000, %01000000
	db %10100000, %10100000, %11100000, %11100000, %10100000
	db %10100000, %10100000, %01000000, %10100000, %10100000
	db %10100000, %10100000, %01000000, %01000000, %01000000
	db %11100000, %00100000, %01000000, %10000000, %11100000
	db %11100000, %10100000, %10100000, %10100000, %11100000
	db %01000000, %11000000, %01000000, %01000000, %11100000
	db %11000000, %00100000, %01000000, %10000000, %11100000
	db %11000000, %00100000, %01000000, %00100000, %11000000
	db %10100000, %10100000, %11100000, %00100000, %00100000
	db %11100000, %10000000, %11000000, %00100000, %11000000
	db %01100000, %10000000, %11100000, %10100000, %11100000
	db %11100000, %00100000, %01000000, %01000000, %01000000
	db %11100000, %10100000, %11100000, %10100000, %11100000
	db %11100000, %10100000, %11100000, %00100000, %11000000
	db %00100000, %00100000, %01000000, %10000000, %10000000
	db %10000000, %11000000, %11100000, %11000000, %10000000
	db %00000000, %00000000, %00000000, %00000000, %01000000
	db %00000000, %00000000, %11100000, %00000000, %00000000
	db %01000000, %01000000, %00000000, %00000000, %00000000
	db %11000000, %00100000, %01000000, %00000000, %01000000
	db %01000000, %01000000, %01000000, %00000000, %01000000
	db %01100000, %00100000, %11100000, %10100000, %11100000
	db %11100000, %10100000, %11100000, %01000000, %11100000
	db %00000000, %01000000, %00000000, %01000000, %00000000
	db %00000000, %01000000, %11100000, %01000000, %00000000
	assert @ - DoublesTinyFont == 47 * 5
