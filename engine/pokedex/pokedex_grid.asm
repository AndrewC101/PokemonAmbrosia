
DEF DEXGRID_COLS        EQU 5
DEF DEXGRID_ROWS        EQU 3
DEF DEXGRID_CELLS       EQU DEXGRID_COLS * DEXGRID_ROWS
DEF DEXGRID_CELL_W      EQU 30
DEF DEXGRID_STRIP_W     EQU 19
DEF DEXGRID_TOP_W       EQU 12
DEF DEXGRID_TOP_X       EQU 64
DEF DEXGRID_OVERLAY_W   EQU 5

DEF DEXGRID_NUMROW_TILE  EQU $00
DEF DEXGRID_OVERLAY_TILE EQU $39
DEF DEXGRID_TOP_TILE     EQU $80
DEF DEXGRID_SCROLL_TILE  EQU $c8
DEF DEXGRID_STATIC_TILE  EQU $d1

DEF PAL_DEXGRID_GRID     EQU 0
DEF PAL_DEXGRID_PIC      EQU 1
DEF PAL_DEXGRID_TYPES    EQU 2
DEF PAL_DEXGRID_TRACK     EQU 3
DEF PAL_DEXGRID_CURSOR_TRACK  EQU 4
DEF PAL_DEXGRID_CELL     EQU 5
DEF DEXGRID_REDRAW_CURSOR EQU 0
DEF DEXGRID_REDRAW_ALL    EQU 1
DEF DEXGRID_REDRAW_DOWN   EQU 2
DEF DEXGRID_REDRAW_UP     EQU 3

DEF DEXGRID_SEEN_F       EQU 0
DEF DEXGRID_CAUGHT_F     EQU 1
DEF DEXGRID_EXTENDED_F   EQU 2
DEF DEXGRID_OBJ_PALS     EQU 7
DEF DEXGRID_PIC_OBJ_PAL  EQU 7

DEF DEXGRID_PIC_SHIFT    EQU POKEDEX_SCX + 2
DEF DEXGRID_PIC_OBJ_TILE EQU DEXGRID_CELLS * 4
DEF DEXGRID_PIC_OBJ_X    EQU 8 - DEXGRID_PIC_SHIFT
DEF DEXGRID_PIC_OBJ_Y    EQU 8
DEF DEXGRID_PIC_SPRITES  EQU 4

DEF DEXGRID_NAME_X       EQU 9 * 8 - POKEDEX_SCX
DEF DEXGRID_TYPE1_X      EQU 9 * 8 - POKEDEX_SCX
DEF DEXGRID_TYPE2_X      EQU 13 * 8 - POKEDEX_SCX

DEF DEXGRID_THUMB_TOP    EQU 69
DEF DEXGRID_THUMB_RANGE  EQU 55

DexGridShrTable:
FOR DEXGRID_S, 8
	FOR DEXGRID_V, 256
		db DEXGRID_V >> DEXGRID_S
	ENDR
ENDR
DexGridShlTable:
FOR DEXGRID_S, 8
	FOR DEXGRID_V, 256
		db (DEXGRID_V << (8 - DEXGRID_S)) & $ff
	ENDR
ENDR

Pokedex_ResetGrid::
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDexGridTopRow)
	ldh [rSVBK], a
	xor a
	ld [wDexGridTopRow], a
	pop af
	ldh [rSVBK], a
	ret

Pokedex_InitGridScreen::
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDexGridIndex)
	ldh [rSVBK], a
	call .Init
	pop af
	ldh [rSVBK], a
	ret

.Init:
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	ld a, 7
	ld [wDexListingHeight], a
	xor a
	ldh [hSCY], a
	ld a, $a7
	ldh [hWX], a
	ld a, $90
	ldh [hWY], a

	newfarcall DexListingIndex
	newfarcall DexClampIndex
	call DexGrid_StoreIndex
	call DexGrid_ScrollToIndex

	call DexGrid_LoadStaticGFX
	call DexGrid_SetStaticPalettes
	call DexGrid_DrawCounts
	ld a, TRUE
	ld [wDexGridFullTilemap], a
	ld a, DEXGRID_REDRAW_ALL
	call DexGrid_Redraw

	ldh a, [rLCDC]
	set rLCDC_SPRITE_SIZE, a
	ldh [rLCDC], a

	ld hl, wJumptableIndex
	inc [hl]
	ret

Pokedex_UpdateGridScreen::
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDexGridIndex)
	ldh [rSVBK], a
	call .Update
	pop af
	ldh [rSVBK], a
	ret

.Update:
	ld hl, hJoyPressed
	ld a, [hl]
	and PAD_B
	jp nz, .b
	ld a, [hl]
	and PAD_A
	jr nz, .a
	ld a, [hl]
	and PAD_SELECT
	jr nz, .select
	ld a, [hl]
	and PAD_START
	jr nz, .start

	ld a, [wDexGridTopRow]
	ld [wDexGridPrevTopRow], a
	call DexGrid_HandleDPad
	jr c, .moved
	ld a, [wDexGridTopPending]
	and a
	ret z
	jp DexGrid_DrawTopHalf

.moved
	ld a, [wDexGridPrevTopRow]
	ld hl, wDexGridTopRow
	sub [hl]
	ld a, DEXGRID_REDRAW_CURSOR
	jr z, .redraw
	ld a, [wDexGridPrevTopRow]
	inc a
	cp [hl]
	ld a, DEXGRID_REDRAW_DOWN
	jr z, .redraw
	ld a, [wDexGridPrevTopRow]
	dec a
	cp [hl]
	ld a, DEXGRID_REDRAW_UP
	jr z, .redraw
	ld a, DEXGRID_REDRAW_ALL
.redraw
	jp DexGrid_Redraw

.a
	call DexGrid_GetIndexSpecies
	and a
	ret z
	ld b, a
	call DexGrid_IsSeen
	ret z
	ld a, BANK(wCurPartySpecies)
	ldh [rSVBK], a
	ld a, b
	ld [wTempSpecies], a
	ld [wCurPartySpecies], a
	ld a, BANK(wDexGridIndex)
	ldh [rSVBK], a
	ld a, TRUE
	ld [wDexGridToEntry], a
	ld a, DEXSTATE_DEX_ENTRY_SCR
	ld [wJumptableIndex], a
	ld a, DEXSTATE_MAIN_SCR
	ld [wPrevDexEntryJumptableIndex], a
	ret

.select
	ld a, DEXSTATE_OPTION_SCR
	jr .other_screen

.start
	ld a, DEXSTATE_SEARCH_SCR
.other_screen
	push af
	call DexGrid_Leave
	pop af
	ld [wJumptableIndex], a
	xor a
	ldh [hSCX], a
	ld a, $a7
	ldh [hWX], a
	jp DelayFrame

.b
	call DexGrid_Leave
	ld a, DEXSTATE_EXIT
	ld [wJumptableIndex], a
	ret

DexGrid_Leave:
	call ClearPalettes
	call DelayFrame
	ldh a, [rLCDC]
	res rLCDC_SPRITE_SIZE, a
	ldh [rLCDC], a
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	xor a
	call ByteFill
	call ClearSprites
	newfarjp Pokedex_LoadInversedFont

DexGrid_LoadIndex:
	ld a, [wDexGridIndex]
	ld l, a
	ld a, [wDexGridIndex + 1]
	ld h, a
	ret

DexGrid_StoreIndex:
	ld a, l
	ld [wDexGridIndex], a
	ld a, h
	ld [wDexGridIndex + 1], a
	ret

DexGrid_DivMod5:
	ld c, -1
.loop
	inc c
	sub DEXGRID_COLS
	jr nc, .loop
	add DEXGRID_COLS
	ret

DexGrid_DivModIndex:
	push hl
	push de
	ld de, -DEXGRID_COLS
	ld c, -1
.loop
	inc c
	add hl, de
	jr c, .loop
	ld a, l
	add DEXGRID_COLS
	pop de
	pop hl
	ret

DexGrid_NumRows:
	ld a, [wDexListingEnd]
	ld l, a
	ld a, [wDexListingEnd + 1]
	ld h, a
	or l
	jr z, .none
	dec hl
	call DexGrid_DivModIndex
	ld a, c
	inc a
	ret
.none
	inc a
	ret

DexGrid_MaxTopRow:
	call DexGrid_NumRows
	sub DEXGRID_ROWS
	ret nc
	xor a
	ret

DexGrid_ScrollToIndex:
	call DexGrid_LoadIndex
	call DexGrid_DivModIndex
	ld hl, wDexGridTopRow
	ld a, c
	cp [hl]
	jr c, .set
	ld a, [hl]
	add DEXGRID_ROWS - 1
	cp c
	jr nc, .clamp
	ld a, c
	sub DEXGRID_ROWS - 1
.set
	ld [hl], a
.clamp
	call DexGrid_MaxTopRow
	ld hl, wDexGridTopRow
	cp [hl]
	ret nc
	ld [hl], a
	ret

DexGrid_HandleDPad:
	ld a, [wDexListingEnd]
	ld hl, wDexListingEnd + 1
	or [hl]
	ret z
	call DexGrid_LoadIndex
	call DexGrid_DivModIndex
	ld e, a
	ldh a, [hJoyLast]
	bit B_PAD_RIGHT, a
	jr nz, .right
	bit B_PAD_LEFT, a
	jr nz, .left
	bit B_PAD_UP, a
	jr nz, .up
	bit B_PAD_DOWN, a
	jr nz, .down
	and a
	ret

.right
	ld a, e
	cp DEXGRID_COLS - 1
	jr nc, .no
	inc hl
	newfarcall DexIndexInRange
	jr nc, .no
	jr .moved
.left
	ld a, e
	and a
	ret z
	dec hl
	jr .moved
.up
	ld de, -DEXGRID_COLS
	add hl, de
	jr nc, .no
	jr .moved
.down
	push hl
	push bc
	call DexGrid_NumRows
	pop bc
	pop hl
	dec a
	cp c
	jr z, .no
	jr c, .no
	ld de, DEXGRID_COLS
	add hl, de
	newfarcall DexClampIndex
.moved
	call DexGrid_StoreIndex
	call DexGrid_ScrollToIndex
	scf
	ret
.no
	and a
	ret

DexGrid_SetListingFromIndex:
	call DexGrid_LoadIndex
	newfarjp DexSetListingIndex

DexGrid_GetIndexSpecies:
	call DexGrid_LoadIndex
	jr DexGrid_GetListSpecies

DexGrid_GetCellSpecies:
	ld e, a
	ld d, 0
	ld a, [wDexGridTopRow]
	ld l, a
	ld h, 0
	ld c, a
	ld b, 0
	add hl, hl
	add hl, hl
	add hl, bc
	add hl, de
DexGrid_GetListSpecies:
	newfarcall DexReadVisibleEntry
	push af
	ld a, b
	ld [wExpandedDex], a
	pop af
	ret

DexGrid_IsSeen:
	push hl
	ld hl, Pokedex_CheckSeen
	jr DexGrid_CheckFlag

DexGrid_IsCaught:
	push hl
	ld hl, Pokedex_CheckCaught
DexGrid_CheckFlag:
	push de
	push bc
	ld c, a
	ldh a, [rSVBK]
	ld b, a
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	ld a, c
	ld [wTempSpecies], a
	push bc
	ld a, BANK(Pokedex_CheckSeen)
	rst FarCall
	pop bc
	ld a, b
	ldh [rSVBK], a
	pop bc
	pop de
	pop hl
	ret

DexGrid_CountFlags:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	call CountSetBits
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	ret

DexGrid_CountBothFlags:
	push de
	ld b, wEndPokedexSeen - wPokedexSeen
	call DexGrid_CountFlags
	pop hl
	push af
	ld b, (MAX_EXTENDED_SPECIES + 7) / 8
	call DexGrid_CountFlags
	pop bc
	add b
	ld l, a
	ld a, 0
	adc a
	ld h, a
	ret

DexGrid_GetName:
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wNamedObjectIndex)
	ldh [rSVBK], a
	ld a, b
	ld [wNamedObjectIndex], a
	newfarcall GetDexPokemonName
	ld hl, wDexGridName
	ld c, MON_NAME_LENGTH
.loop
	ld a, BANK(wStringBuffer1)
	ldh [rSVBK], a
	ld a, [de]
	inc de
	ld b, a
	ld a, BANK(wDexGridName)
	ldh [rSVBK], a
	ld [hl], b
	inc hl
	dec c
	jr nz, .loop
	pop af
	ldh [rSVBK], a
	ret

DexGrid_GetTypeIndexes:
	ld a, [wDexGridSpecies]
	ld [wCurSpecies], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBaseType1)
	ldh [rSVBK], a
	newfarcall GetDexBaseData
	ld a, [wBaseType1]
	ld d, a
	ld a, [wBaseType2]
	ld e, a
	pop af
	ldh [rSVBK], a
	ld c, e
	predef GetMonTypeIndex
	ld b, c
	ld c, d
	predef GetMonTypeIndex
	ret

DexGrid_LoadStaticGFX:
	ld a, 1
	ldh [rVBK], a
	ld de, DexGridStaticGFX
	ld hl, vTiles1 tile (DEXGRID_STATIC_TILE - $80)
	lb bc, BANK(DexGridStaticGFX), DEXGRID_NUM_STATIC_TILES
	call Get2bpp
	xor a
	ldh [rVBK], a
	ret

DexGrid_SetStaticPalettes:
	ld hl, DexGridPalGrid
	ld de, wBGPals1 palette PAL_DEXGRID_GRID
	call .copy
	ld hl, DexGridPalTrack
	ld de, wBGPals1 palette PAL_DEXGRID_TRACK
	call .copy
	ld hl, DexGridPalCursorTrack
	ld de, wBGPals1 palette PAL_DEXGRID_CURSOR_TRACK
	call .copy
	ld hl, DexGridPalCell
	ld de, wBGPals1 palette PAL_DEXGRID_CELL
	call .copy

	ld hl, wCurPokedexColor
	ld a, BANK(wCurPokedexColor)
	call GetFarWRAMByte
	cp DEXCOLOR_MEWTWO + 1
	jr c, .valid_theme
	xor a
.valid_theme
	ld hl, DexGridThemeColors
	ld bc, COLOR_SIZE
	call AddNTimes
	push hl
	ld de, wBGPals1 palette PAL_DEXGRID_GRID color 2
	ld bc, COLOR_SIZE
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	pop hl
	push hl
	ld de, wBGPals1 palette PAL_DEXGRID_TRACK color 2
	ld bc, COLOR_SIZE
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	pop hl
	push hl
	ld de, wBGPals1 palette PAL_DEXGRID_CURSOR_TRACK color 1
	ld bc, COLOR_SIZE
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	pop hl
	push hl
	ld de, wBGPals1 palette PAL_DEXGRID_CURSOR_TRACK color 2
	ld bc, COLOR_SIZE
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	pop hl
	ld de, wBGPals1 palette PAL_DEXGRID_CELL color 2
	ld bc, COLOR_SIZE
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

.copy
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

DexGrid_SetMonPalettes:
	call DexGrid_IsCursorSeen
	jr z, .unseen
	ld a, [wDexGridSpecies]
	ld de, wBGPals1 palette PAL_DEXGRID_PIC
	newfarcall LoadDexGridMonPalette

	ld hl, DexGridPalTypesBase
	ld de, wBGPals1 palette PAL_DEXGRID_TYPES
	call DexGrid_SetStaticPalettes.copy
	call DexGrid_GetTypeIndexes
	push bc
	ld de, wBGPals1 palette PAL_DEXGRID_TYPES + 2
	newfarcall LoadMonBaseTypePal
	pop bc
	ld c, b
	ld de, wBGPals1 palette PAL_DEXGRID_TYPES + 4
	newfarcall LoadMonBaseTypePal
	jr .pic_sprites

.unseen
	ld hl, DexGridPalUnseen
	ld de, wBGPals1 palette PAL_DEXGRID_PIC
	call DexGrid_SetStaticPalettes.copy
	ld hl, DexGridPalTypesBase
	ld de, wBGPals1 palette PAL_DEXGRID_TYPES
	call DexGrid_SetStaticPalettes.copy
.pic_sprites
	ld hl, wBGPals1 palette PAL_DEXGRID_PIC
	ld de, wOBPals1 palette DEXGRID_PIC_OBJ_PAL
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

DexGrid_Redraw:
	ld [wDexGridReloadIcons], a
	ld a, [wDexGridT0]
	ld [wDexGridOldT0], a
	ld a, [wDexGridTCount]
	ld [wDexGridOldTCount], a
	ld a, [wDexGridCursorRow]
	ld [wDexGridOldCursorRow], a
	call DexGrid_CursorCell
	call DexGrid_DivMod5
	ld [wDexGridCellCol], a
	ld a, c
	ld [wDexGridCursorRow], a
	call DexGrid_ComputeT0
	call DexGrid_SetListingFromIndex

	ld a, [wDexGridReloadIcons]
	and a
	jr z, .cursor
	call DexGrid_BuildCellCache
	call DexGrid_RenderStrips
	call DexGrid_DrawScrollbar
	call DexGrid_LoadIcons
	ld a, TRUE
	ldh [hOAMUpdate], a
	call DexGrid_UpdateOAM
.cursor
	call DexGrid_DrawPatches
	ld a, [wDexGridFullTilemap]
	and a
	jr nz, .entry
	call DexGrid_BuildTilemap
	ld a, [wDexGridReloadIcons]
	and a
	jr z, .commit
	lb de, $e4, $e4
	call DmgToCgbObjPals
	xor a
	ldh [hOAMUpdate], a
.commit
	call DelayFrame
	call DexGrid_CommitGrid
	ld a, TRUE
	ld [wDexGridTopPending], a
	ret

.entry
	ld a, TRUE
	call DexGrid_BuildTilemap
	call DexGrid_CommitGrid
	call DexGrid_DrawTopHalf
	ld a, $e4
	call DmgToCgbBGPals
	lb de, $e4, $e4
	call DmgToCgbObjPals
	xor a
	ldh [hSCX], a
	ld b, 3 | 1 << 2
	newfarcall _SafeCopyTilemapAtOnce
	xor a
	ld [wDexGridFullTilemap], a
	ret

DexGrid_ComputeT0:
	call DexGrid_CellLeft
	ld b, a
	srl a
	srl a
	srl a
	ld [wDexGridT0], a
	ld c, a
	ld a, b
	add DEXGRID_CELL_W
	srl a
	srl a
	srl a
	sub c
	inc a
	ld [wDexGridTCount], a
	ret

DexGrid_DrawTopHalf:
	xor a
	ld [wDexGridTopPending], a
	call DexGrid_GetIndexSpecies
	ld [wDexGridSpecies], a
	ld a, b
	ld [wDexGridSpeciesHigh], a
	call DexGrid_PrepareFrontpic
	call DexGrid_ShiftPic
	call DexGrid_SetMonPalettes
	call DexGrid_DrawTop
	ld a, [wDexGridFullTilemap]
	and a
	call nz, .upload_text
	call DexGrid_WaitLowerScreen
	ld a, BANK(sScratch)
	call OpenSRAM
	ld a, [wDexGridPicSource]
	ld e, a
	ld a, [wDexGridPicSource + 1]
	ld d, a
	ld hl, vTiles2
	lb bc, BANK(DexGrid_Redraw), 7 * 7
	call Get2bpp
	ld de, sDexGridPicSprite
	ld hl, vTiles0 tile DEXGRID_PIC_OBJ_TILE
	ld c, 2 * DEXGRID_PIC_SPRITES
	call DexGrid_Upload
	call CloseSRAM
	ld a, [wDexGridFullTilemap]
	and a
	ret nz
	call .upload_text
	lb de, $e4, $e4
	call DmgToCgbObjPals
	ld a, $e4
	jp DmgToCgbBGPals

.upload_text
	ld de, wDexGridTopA
	ld hl, vTiles1 tile (DEXGRID_TOP_TILE - $80 + DEXGRID_TOP_W)
	ld c, 2 * DEXGRID_TOP_W
	jp DexGrid_Upload

DexGrid_ShiftPic:
	ld a, BANK(sScratch)
	call OpenSRAM
	ld a, [wDexGridPicSource]
	ld l, a
	ld a, [wDexGridPicSource + 1]
	ld h, a
	push hl
	ld de, sDexGridPicSprite
	ld bc, 7 tiles
	call CopyBytes
	ld h, d
	ld l, e
	ld bc, 1 tiles
	xor a
	call ByteFill
	pop hl
	ld bc, 6 * 7 tiles
.loop
	push bc
	ld e, [hl]
	ld d, HIGH(DexGridShlTable) + 8 - DEXGRID_PIC_SHIFT
	ld a, [de]
	ld c, a
	push hl
	ld de, 7 tiles
	add hl, de
	ld e, [hl]
	pop hl
	ld d, HIGH(DexGridShrTable) + 8 - DEXGRID_PIC_SHIFT
	ld a, [de]
	or c
	ld [hli], a
	pop bc
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ld b, 7 tiles
.last
	ld e, [hl]
	ld d, HIGH(DexGridShlTable) + 8 - DEXGRID_PIC_SHIFT
	ld a, [de]
	ld [hli], a
	dec b
	jr nz, .last
	jp CloseSRAM

DexGrid_WaitLowerScreen:
.loop
	ldh a, [rLY]
	cp 8 * 8
	jr c, .loop
	cp 80
	jr nc, .loop
	ret

DexGrid_PrepareEntryPic::
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDexGridIndex)
	ldh [rSVBK], a
	call DexGrid_GetIndexSpecies
	ld [wDexGridSpecies], a
	ld a, b
	ld [wDexGridSpeciesHigh], a
	call DexGrid_PrepareFrontpic
	ld a, [wDexGridPicSource]
	ld e, a
	ld a, [wDexGridPicSource + 1]
	ld d, a
	pop af
	ldh [rSVBK], a
	ret

DexGrid_CommitEntryPic::
	call DexGrid_WaitLowerScreen
	ld a, BANK(sScratch)
	call OpenSRAM
	ld hl, vTiles2
	lb bc, BANK(DexGrid_Redraw), 7 * 7
	call Get2bpp
	jp CloseSRAM

DexGrid_PrepareFrontpic:
	call DexGrid_IsCursorSeen
	jr z, .question_mark
	ld a, [wDexGridSpecies]
	ld [wCurSpecies], a
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wCurPartySpecies)
	ldh [rSVBK], a
	ld a, b
	ld [wCurPartySpecies], a
	ld a, [wFirstUnownSeen]
	ld [wUnownLetter], a
	ld a, [wExpandedDex]
	and a
	jr z, .native
	ld a, [wCurPartySpecies]
	newfarcall PrepareExtendedFrontpic
	jr .copy_picture
.native
	newfarcall PrepareFrontpic
.copy_picture
	ld h, d
	ld l, e
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld a, BANK(sScratch)
	call OpenSRAM
	ld de, sScratch
	ld bc, 7 * 7 tiles
	call CopyBytes
	call CloseSRAM
	pop af
	ldh [rSVBK], a
	ld hl, sScratch
	jr .done

.question_mark
	ld a, BANK(sScratch)
	call OpenSRAM
	newfarcall LoadQuestionMarkPic
	call CloseSRAM
	ld hl, sScratch
.done
	ld a, l
	ld [wDexGridPicSource], a
	ld a, h
	ld [wDexGridPicSource + 1], a
	ret

DexGrid_CommitGrid:
	ld a, [wDexGridReloadIcons]
	and a
	jr z, .restore
	ld de, wDexGridCleanStrips
	ld hl, vTiles2 tile DEXGRID_NUMROW_TILE
	ld c, DEXGRID_ROWS * DEXGRID_STRIP_W
	call DexGrid_Upload
	ld de, wDexGridScroll
	ld hl, vTiles1 tile (DEXGRID_SCROLL_TILE - $80)
	ld c, 9
	call DexGrid_Upload
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDexGridIcons)
	ldh [rSVBK], a
	ld de, wDexGridIcons
	ld hl, vTiles0
	ld c, DEXGRID_CELLS * 4
	call DexGrid_Upload
	pop af
	ldh [rSVBK], a
	jr .patches

.restore
	ld a, [wDexGridOldCursorRow]
	call .restore_row
	ld a, [wDexGridOldCursorRow]
	inc a
	call .restore_row

.patches
	ld a, [wDexGridCursorRow]
	ld de, wDexGridPatch
	call .upload_patch
	ld a, [wDexGridCursorRow]
	inc a
	cp DEXGRID_ROWS
	jr nc, .overlay
	ld de, wDexGridPatch + DEXGRID_OVERLAY_W tiles
	call .upload_patch
.overlay
	ld de, wDexGridOverlay
	ld hl, vTiles2 tile DEXGRID_OVERLAY_TILE
	ld c, 3 * DEXGRID_OVERLAY_W
	call DexGrid_Upload
	ld a, [wDexGridPushOld]
	cp -1
	call nz, DexGrid_PushOverlayRows
	ld a, [wDexGridPushNew]
	cp -1
	ret z
	jp DexGrid_PushOverlayRows

.restore_row
	cp DEXGRID_ROWS
	ret nc
	ld hl, wDexGridOldT0
	call DexGrid_StripTileIndex
	push hl
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, wDexGridCleanStrips
	add hl, de
	ld d, h
	ld e, l
	pop hl
	call .vram_tile
	ld a, [wDexGridOldTCount]
	ld c, a
	jp DexGrid_Upload

.upload_patch
	push de
	ld hl, wDexGridT0
	call DexGrid_StripTileIndex
	call .vram_tile
	pop de
	ld a, [wDexGridTCount]
	ld c, a
	jp DexGrid_Upload

.vram_tile
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, vTiles2 tile DEXGRID_NUMROW_TILE
	add hl, bc
	ret

DexGrid_StripTileIndex:
	ld c, [hl]
	ld b, 0
	ld hl, 0
	push bc
	ld bc, DEXGRID_STRIP_W
	call AddNTimes
	pop bc
	add hl, bc
	ret

DexGrid_DrawPatches:
	call DexGrid_CursorCell
	call DexGrid_DivMod5
	ld [wDexGridCellCol], a
	ld a, 2
	ld [wDexGridColor], a
	ld a, [wDexGridCursorRow]
	ld de, wDexGridPatch
	call .copy
	ld hl, wDexGridPatch
	call .edges
	call DexGrid_CursorSides
	ld a, [wDexGridCursorRow]
	inc a
	cp DEXGRID_ROWS
	ret nc
	ld de, wDexGridPatch + DEXGRID_OVERLAY_W tiles
	call .copy
	ld hl, wDexGridPatch + DEXGRID_OVERLAY_W tiles

.edges
	ld a, [wDexGridTCount]
	call DexGrid_SetCanvas
	call DexGrid_OverlayLeft
	ld d, a
	ld e, 0
	ld b, DEXGRID_CELL_W + 1
	call DexGrid_HLine
	inc e
	ld b, DEXGRID_CELL_W + 1
	jp DexGrid_HLine

.copy
	push de
	ld hl, wDexGridT0
	call DexGrid_StripTileIndex
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, wDexGridCleanStrips
	add hl, bc
	pop de
	ld a, [wDexGridTCount]
	swap a
	ld c, a
	ld b, 0
	jp CopyBytes

DexGrid_BuildCellCache:
	xor a
.loop
	ld [wDexGridCell], a
	call DexGrid_GetCellSpecies
	ld b, a
	ld c, 0
	ld a, [wExpandedDex]
	and a
	jr z, .native
	set DEXGRID_EXTENDED_F, c
.native
	ld a, b
	and a
	jr z, .store
	call DexGrid_IsSeen
	jr z, .store
	set DEXGRID_SEEN_F, c
	ld a, b
	call DexGrid_IsCaught
	jr z, .store
	set DEXGRID_CAUGHT_F, c
.store
	ld a, [wDexGridCell]
	ld e, a
	ld d, 0
	ld hl, wDexGridCellMon
	add hl, de
	ld [hl], b
	ld hl, wDexGridCellFlags
	add hl, de
	ld [hl], c
	ld a, [wDexGridCell]
	inc a
	cp DEXGRID_CELLS
	jr c, .loop
	ret

DexGrid_CellInfo:
	push hl
	push de
	ld e, a
	ld d, 0
	ld hl, wDexGridCellFlags
	add hl, de
	ld c, [hl]
	xor a
	bit DEXGRID_EXTENDED_F, c
	jr z, .set_high
	inc a
.set_high
	ld [wExpandedDex], a
	ld hl, wDexGridCellMon
	add hl, de
	ld a, [hl]
	pop de
	pop hl
	ret

DexGrid_Upload:
	ld a, 1
	ldh [rVBK], a
	ldh a, [hROMBank]
	ld b, a
	call Get2bpp
	xor a
	ldh [rVBK], a
	ret

DexGrid_SetCanvas:
	push hl
	ld [wDexGridCanvasW], a
	ld a, l
	ld [wDexGridCanvas], a
	ld a, h
	ld [wDexGridCanvas + 1], a
	ld a, [wDexGridCanvasW]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld a, l
	ld [wDexGridStride], a
	ld a, h
	ld [wDexGridStride + 1], a
	pop hl
	ret

MACRO dexgrid_apply_row
	ld a, [wDexGridRowMask]
	ld e, a
	ld a, [de]
	cpl
	ld c, a
	ld a, [wDexGridRowLo]
	ld e, a
	ld a, [de]
	ld b, a
	ld a, c
	and [hl]
	or b
	ld [hli], a
	ld a, [wDexGridRowHi]
	ld e, a
	ld a, [de]
	ld b, a
	ld a, c
	and [hl]
	or b
	ld [hl], a
ENDM

DexGrid_PutRow:
	push bc
	push de
	push hl
	ld a, [wDexGridCanvas]
	ld l, a
	ld a, [wDexGridCanvas + 1]
	ld h, a
	ld a, d
	and %11111000
	ld c, a
	ld b, 0
	sla c
	rl b
	add hl, bc
	ld a, e
	and %111
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, e
	and %11111000
	jr z, .got_row
	rrca
	rrca
	rrca
	ld e, a
	ld a, [wDexGridStride]
	ld c, a
	ld a, [wDexGridStride + 1]
	ld b, a
.row_loop
	add hl, bc
	dec e
	jr nz, .row_loop
.got_row
	ld a, d
	and %111
	ld c, a
	add HIGH(DexGridShrTable)
	ld d, a
	push bc
	dexgrid_apply_row
	pop bc
	ld a, c
	and a
	jr z, .done
	add HIGH(DexGridShlTable)
	ld d, a
	ld a, [wDexGridRowMask]
	ld e, a
	ld a, [de]
	and a
	jr z, .done
	ld bc, 1 tiles - 1
	add hl, bc
	dexgrid_apply_row
.done
	pop hl
	pop de
	pop bc
	ret

DexGrid_SetRowColor:
	push bc
	ld [wDexGridRowMask], a
	ld b, a
	ld a, [wDexGridColor]
	ld c, a
	xor a
	bit 0, c
	jr z, .lo
	ld a, b
.lo
	ld [wDexGridRowLo], a
	xor a
	bit 1, c
	jr z, .hi
	ld a, b
.hi
	ld [wDexGridRowHi], a
	pop bc
	ret

DexGrid_HLine:
	push de
	push hl
.loop
	ld a, d
	and %111
	ld c, a
	ld a, 8
	sub c
	cp b
	jr c, .got_n
	ld a, b
.got_n
	ld c, a
	push bc
	ld b, 0
	ld hl, .LeadingOnes
	add hl, bc
	ld a, [hl]
	call DexGrid_SetRowColor
	call DexGrid_PutRow
	pop bc
	ld a, d
	add c
	ld d, a
	ld a, b
	sub c
	ld b, a
	jr nz, .loop
	pop hl
	pop de
	ret

.LeadingOnes:
	db %00000000, %10000000, %11000000, %11100000, %11110000
	db %11111000, %11111100, %11111110, %11111111

DexGrid_BlitGlyph:
	ld a, e
	and %111
	jr z, .fast
	push de
	ld hl, wDexGridGlyph
	ld b, 8
.loop
	ld a, [hli]
	and a
	jr z, .next
	call DexGrid_SetRowColor
	call DexGrid_PutRow
.next
	inc e
	dec b
	jr nz, .loop
	pop de
	ret

.fast
	push de
	ld a, [wDexGridCanvas]
	ld l, a
	ld a, [wDexGridCanvas + 1]
	ld h, a
	ld a, d
	and %11111000
	ld c, a
	ld b, 0
	sla c
	rl b
	add hl, bc
	ld a, e
	and a
	jr z, .got_row
	rrca
	rrca
	rrca
	ld e, a
	ld a, [wDexGridStride]
	ld c, a
	ld a, [wDexGridStride + 1]
	ld b, a
.row_loop
	add hl, bc
	dec e
	jr nz, .row_loop
.got_row
	ld a, d
	and %111
	ld b, a
	ld a, [wDexGridColor]
	ld c, a
	ld de, wDexGridGlyph
	ld a, 8
.fast_row
	push af
	ld a, [de]
	inc de
	and a
	jr z, .fast_next
	push de
	ld e, a
	ld a, b
	add HIGH(DexGridShrTable)
	ld d, a
	ld a, [de]
	call .apply
	ld a, b
	and a
	jr z, .no_spill
	add HIGH(DexGridShlTable)
	ld d, a
	ld a, [de]
	and a
	jr z, .no_spill
	push hl
	push bc
	ld bc, 1 tiles
	add hl, bc
	pop bc
	call .apply
	pop hl
.no_spill
	pop de
.fast_next
	inc hl
	inc hl
	pop af
	dec a
	jr nz, .fast_row
	pop de
	ret

.apply
	push de
	ld e, a
	cpl
	ld d, a
	ld a, [hl]
	and d
	bit 0, c
	jr z, .plane0
	or e
.plane0
	ld [hli], a
	ld a, [hl]
	and d
	bit 1, c
	jr z, .plane1
	or e
.plane1
	ld [hld], a
	pop de
	ret

DexGrid_BlitBall:
	push de
	ld hl, DexGridBallGFX
	ld b, 8
.loop
	ld a, [hli]
	ld [wDexGridRowLo], a
	ld c, a
	ld a, [hli]
	ld [wDexGridRowHi], a
	or c
	ld [wDexGridRowMask], a
	call DexGrid_PutRow
	inc e
	dec b
	jr nz, .loop
	pop de
	ret

DexGrid_LoadFontGlyph:
	sub $80
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, Font
	add hl, bc
	ld de, wDexGridGlyph
	ld bc, 8
	ld a, BANK(Font)
	jp FarCopyBytes

DexGrid_DrawFontString:
.loop
	ld a, [hli]
	cp '@'
	ret z
	push hl
	push bc
	push de
	cp ' '
	jr z, .skip
	call DexGrid_LoadFontGlyph
	pop de
	push de
	call DexGrid_BlitGlyph
.skip
	pop de
	pop bc
	pop hl
	ld a, d
	add 8
	ld d, a
	dec c
	jr nz, .loop
	ret

DexGrid_NumberString:
	ld a, h
	ld [wDexGridTmp], a
	ld a, l
	ld [wDexGridTmp + 1], a
	ld hl, wDexGridNumBuf
	ld de, wDexGridTmp
	lb bc, PRINTNUM_LEADINGZEROS | 2, 3
	call PrintNum
	ld a, '@'
	ld [wDexGridNumBuf + 3], a
	ret

DexGrid_DrawTop:
	ld hl, DexGridTopGFX + 2 * DEXGRID_TOP_W tiles
	ld de, wDexGridTopA
	ld bc, 2 * DEXGRID_TOP_W tiles
	call CopyBytes
	ld a, 3
	ld [wDexGridColor], a

	ld hl, wDexGridTopA
	ld a, DEXGRID_TOP_W
	call DexGrid_SetCanvas
	call DexGrid_IsCursorSeen
	jr z, .unseen
	ld a, [wDexGridSpecies]
	call DexGrid_GetName
	ld hl, wDexGridName
	jr .got_name
.unseen
	ld hl, DexGrid_UnseenName
.got_name
	lb de, DEXGRID_NAME_X - DEXGRID_TOP_X, 16 - 16
	ld c, MON_NAME_LENGTH - 1
	call DexGrid_DrawFontString

	call DexGrid_IsCursorSeen
	ret z
	call DexGrid_GetTypeIndexes
	push bc
	ld a, c
	ld hl, TypeLightIconGFX
	ld d, DEXGRID_TYPE1_X - DEXGRID_TOP_X
	call DexGrid_DrawTypeLabel
	pop bc
	ld a, b
	cp c
	ret z
	ld hl, TypeDarkIconGFX
	ld d, DEXGRID_TYPE2_X - DEXGRID_TOP_X
	jr DexGrid_DrawTypeLabel

DexGrid_DrawCounts:
	ld hl, DexGridTopGFX + 6 * DEXGRID_TOP_W tiles
	ld de, wDexGridTopB
	ld bc, 2 * DEXGRID_TOP_W tiles
	call CopyBytes
	ld a, 3
	ld [wDexGridColor], a
	ld hl, wDexGridTopB
	ld a, DEXGRID_TOP_W
	call DexGrid_SetCanvas
	ld hl, wPokedexSeen
	ld de, wExpandedDexSeen
	call DexGrid_CountBothFlags
	ld d, 84 - DEXGRID_TOP_X
	call .count
	ld hl, wPokedexCaught
	ld de, wExpandedDexCaught
	call DexGrid_CountBothFlags
	ld d, 134 - DEXGRID_TOP_X
	call .count
	ld de, wDexGridTopB
	ld hl, vTiles1 tile (DEXGRID_TOP_TILE - $80 + 3 * DEXGRID_TOP_W)
	ld c, 2 * DEXGRID_TOP_W
	jp DexGrid_Upload

.count
	push de
	call DexGrid_NumberString
	pop de
	ld hl, wDexGridNumBuf
	ld c, 2
.lead
	ld a, [hl]
	cp '0'
	jr nz, .lead_done
	ld [hl], ' '
	inc hl
	dec c
	jr nz, .lead
.lead_done
	ld hl, wDexGridNumBuf
	ld e, 52 - 48
	ld c, 3
	jp DexGrid_DrawFontString

DexGrid_UnseenName:
	db "?????@"

DexGrid_IsCursorSeen:
	ld a, [wDexGridSpeciesHigh]
	ld [wExpandedDex], a
	ld a, [wDexGridSpecies]
	and a
	ret z
	jp DexGrid_IsSeen

DexGrid_DrawTypeLabel:
	inc a
	push de
	ld bc, 4 tiles
	call AddNTimes
	push hl
	ld a, BANK(sDexGridLabel)
	call OpenSRAM
	pop hl
	ld de, sDexGridLabel
	ld bc, 4 tiles
	ld a, BANK(TypeLightIconGFX)
	call FarCopyBytes
	pop de
	ld hl, sDexGridLabel
	ld c, 4
.tile
	ld e, 8
	ld b, 8
.row
	ld a, [hli]
	ld [wDexGridRowLo], a
	ld a, [hli]
	ld [wDexGridRowHi], a
	push hl
	ld hl, wDexGridRowLo
	or [hl]
	pop hl
	ld [wDexGridRowMask], a
	call DexGrid_PutRow
	inc e
	dec b
	jr nz, .row
	ld a, d
	add 8
	ld d, a
	dec c
	jr nz, .tile
	jp CloseSRAM

DexGrid_RenderStrips:
	ld a, [wDexGridReloadIcons]
	cp DEXGRID_REDRAW_DOWN
	jr z, .down
	cp DEXGRID_REDRAW_UP
	jr z, .up
	xor a
.all_loop
	push af
	call .row
	pop af
	inc a
	cp DEXGRID_ROWS
	jr c, .all_loop
	ret

.down
	ld hl, wDexGridCleanStrips + DEXGRID_STRIP_W tiles
	ld de, wDexGridCleanStrips
	ld bc, 2 * DEXGRID_STRIP_W tiles
	call CopyBytes
	ld a, 2
	jr .row

.up
	ld hl, wDexGridCleanStrips + DEXGRID_STRIP_W tiles
	ld de, wDexGridCleanStrips + 2 * DEXGRID_STRIP_W tiles
	ld bc, DEXGRID_STRIP_W tiles
	call CopyBytes
	ld hl, wDexGridCleanStrips
	ld de, wDexGridCleanStrips + DEXGRID_STRIP_W tiles
	ld bc, DEXGRID_STRIP_W tiles
	call CopyBytes
	xor a

.row
	ld [wDexGridStripRow], a
	ld hl, wDexGridCleanStrips
	ld bc, DEXGRID_STRIP_W tiles
	call AddNTimes
	push hl
	ld d, h
	ld e, l
	ld hl, DexGridNumRowGFX
	ld bc, DEXGRID_STRIP_W tiles
	call CopyBytes
	pop hl
	ld a, DEXGRID_STRIP_W
	call DexGrid_SetCanvas

	xor a
.col_loop
	ld [wDexGridCellCol], a
	ld b, a
	ld a, [wDexGridStripRow]
	ld c, a
	add a
	add a
	add c
	add b
	call DexGrid_CellInfo
	bit DEXGRID_CAUGHT_F, c
	jr z, .next_col
	call DexGrid_CellLeft
	add 11
	ld d, a
	ld e, 1
	call DexGrid_BlitBall
.next_col
	ld a, [wDexGridCellCol]
	inc a
	cp DEXGRID_COLS
	jr c, .col_loop
	ret

DexGrid_CursorSides:
	ld a, %11000000
	call DexGrid_SetRowColor
	ld e, 0
.loop
	call DexGrid_PutRow
	push de
	ld a, d
	add DEXGRID_CELL_W - 1
	ld d, a
	call DexGrid_PutRow
	pop de
	inc e
	ld a, e
	cp 8
	jr nz, .loop
	ret

DexGrid_CellLeft:
	ld a, [wDexGridCellCol]
	ld b, a
	add a
	add a
	add a
	add a
	sub b
	add a
	inc a
	ret

DexGrid_CursorCell:
	ld a, [wDexGridTopRow]
	ld b, a
	add a
	add a
	add b
	ld b, a
	ld a, [wDexGridIndex]
	sub b
	ret

DexGrid_DrawScrollbar:
	ld hl, DexGridScrollGFX
	ld de, wDexGridScroll
	ld bc, 9 tiles
	call CopyBytes
	call DexGrid_MaxTopRow
	and a
	ld e, DEXGRID_THUMB_TOP
	jr z, .got_y
	ld c, a
	ld a, [wDexGridTopRow]
	ld b, a
	ld hl, 0
	ld de, DEXGRID_THUMB_RANGE
.mul
	ld a, b
	and a
	jr z, .mul_done
	add hl, de
	dec b
	jr .mul
.mul_done
	ld e, -1
	ld b, 0
.div
	inc e
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc b
	ld h, a
	jr nc, .div
	ld a, e
	add DEXGRID_THUMB_TOP
	ld e, a
.got_y
	ld a, e
	sub 8 * 8
	ld e, a
	ld c, 8
.thumb
	ld a, e
	srl a
	srl a
	srl a
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld a, e
	and 7
	add a
	add l
	ld l, a
	ld a, h
	adc HIGH(wDexGridScroll)
	ld h, a
	ld a, l
	add LOW(wDexGridScroll)
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, c
	cp 8
	jr z, .solid
	cp 1
	jr z, .solid
	ld a, %10000001
	jr .write
.solid
	ld a, $ff
.write
	ld [hli], a
	ld [hl], $ff
	inc e
	dec c
	jr nz, .thumb
	ret

DexGrid_BuildTilemap:
	and a
	jr z, .partial
	ld hl, DexGridStaticTilemap
	decoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	call CopyBytes
	ld hl, DexGridStaticAttrmap
	decoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	call CopyBytes
	call .no_push
	jp DexGrid_ApplyOverlay

.partial
	call DexGrid_RestoreOverlay
	call DexGrid_ApplyOverlay
	call .no_push
	ld a, [wDexGridOldCursorRow]
	ld hl, wDexGridCursorRow
	cp [hl]
	jr nz, .moved
	ld a, [wDexGridOldT0]
	ld hl, wDexGridT0
	cp [hl]
	ret z
.moved
	ld a, [wDexGridOldCursorRow]
	ld [wDexGridPushOld], a
	ld hl, wDexGridCursorRow
	cp [hl]
	ret z
	ld a, [hl]
	ld [wDexGridPushNew], a
	ret

.no_push
	ld a, -1
	ld [wDexGridPushOld], a
	ld [wDexGridPushNew], a
	ret

DexGrid_RestoreOverlay:
	ld a, [wDexGridOldCursorRow]
	cp DEXGRID_ROWS
	ret nc
	ld b, a
	add a
	add b
	add 9
	push af
	call .row
	pop af
	inc a
	call .row
	ld a, [wDexGridOldCursorRow]
	cp DEXGRID_ROWS - 1
	ret nz
	ld a, SCREEN_HEIGHT - 1
.row
	ld hl, 0
	ld bc, SCREEN_WIDTH
	call AddNTimes
	ld a, [wDexGridOldT0]
	ld c, a
	ld b, 0
	add hl, bc
	push hl
	ld bc, DexGridStaticTilemap
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	push hl
	ld bc, wTilemap
	add hl, bc
	call .copy
	pop hl
	push hl
	ld bc, DexGridStaticAttrmap
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld bc, wAttrmap
	add hl, bc
.copy
	ld a, [wDexGridOldTCount]
	ld c, a
.copy_loop
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .copy_loop
	ret

DexGrid_PushOverlayRows:
	ld b, a
	add a
	add b
	add 9
	push af
	call DexGrid_PushRow
	pop af
	inc a
	call DexGrid_PushRow
	ld a, [wDexGridCursorRow]
	cp DEXGRID_ROWS - 1
	jr z, .bottom
	ld a, [wDexGridOldCursorRow]
	cp DEXGRID_ROWS - 1
	ret nz
.bottom
	ld a, SCREEN_HEIGHT - 1

DexGrid_PushRow:
	push af
	ld hl, wTilemap
	ld bc, SCREEN_WIDTH
	call AddNTimes
	pop af
	push hl
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ldh a, [hBGMapAddress]
	ld e, a
	ldh a, [hBGMapAddress + 1]
	ld d, a
	add hl, de
	ld d, h
	ld e, l
	pop hl
	push de
	push hl
	xor a
	ldh [rVBK], a
	call .copy
	pop hl
	ld bc, wAttrmap - wTilemap
	add hl, bc
	pop de
	ld a, 1
	ldh [rVBK], a
	call .copy
	xor a
	ldh [rVBK], a
	ret

.copy
	ld c, SCREEN_WIDTH / 10
.chunk
.wait_mode3
	ldh a, [rSTAT]
	and %11
	cp 3
	jr nz, .wait_mode3
	di
.wait_hblank
	ldh a, [rSTAT]
	and %11
	jr nz, .wait_hblank
	REPT 10
	ld a, [hli]
	ld [de], a
	inc de
	ENDR
	ei
	dec c
	jr nz, .chunk
	ret

DexGrid_ApplyOverlay:
	call DexGrid_CursorCell
	call DexGrid_DivMod5
	ld [wDexGridCellCol], a

	ld a, 2
	ld [wDexGridColor], a
	xor a
.icon_row_loop
	ld [wDexGridOverlayRow], a
	ld a, [wDexGridCursorRow]
	ld b, a
	add a
	add b
	add 9
	ld hl, wDexGridOverlayRow
	add [hl]
	call DexGrid_CopyOverlayRow
	ld a, [wDexGridOverlayRow]
	ld hl, wDexGridOverlay
	ld bc, DEXGRID_OVERLAY_W tiles
	call AddNTimes
	ld a, DEXGRID_OVERLAY_W
	call DexGrid_SetCanvas
	call DexGrid_OverlayLeft
	ld d, a
	call DexGrid_CursorSides
	ld a, [wDexGridOverlayRow]
	inc a
	cp 2
	jr c, .icon_row_loop

	ld a, [wDexGridCursorRow]
	cp DEXGRID_ROWS - 1
	ret nz
	ld a, 2
	ld [wDexGridOverlayRow], a
	ld a, SCREEN_HEIGHT - 1
	call DexGrid_CopyOverlayRow
	ld hl, wDexGridOverlay + 2 * DEXGRID_OVERLAY_W tiles
	ld a, DEXGRID_OVERLAY_W
	call DexGrid_SetCanvas
	call DexGrid_OverlayLeft
	ld d, a
	ld b, DEXGRID_CELL_W + 1
.bottom_loop
	push bc
	ld a, d
	srl a
	srl a
	srl a
	ld c, a
	ld b, 0
	ld hl, wDexGridOverlayPal
	add hl, bc
	ld a, [hl]
	cp PAL_DEXGRID_CURSOR_TRACK
	ld a, 2
	jr nz, .got_red
	dec a
.got_red
	ld [wDexGridColor], a
	pop bc
	ld a, d
	and %111
	ld c, a
	ld a, 8
	sub c
	cp b
	jr c, .got_n
	ld a, b
.got_n
	ld c, a
	push bc
	ld b, c
	ld e, 0
	call DexGrid_HLine
	pop bc
	push bc
	ld b, c
	ld e, 1
	call DexGrid_HLine
	pop bc
	ld a, d
	add c
	ld d, a
	ld a, b
	sub c
	ld b, a
	jr nz, .bottom_loop

.upload
	ret

DexGrid_OverlayLeft:
	call DexGrid_CellLeft
	ld b, a
	ld a, [wDexGridT0]
	add a
	add a
	add a
	ld c, a
	ld a, b
	sub c
	ret

DexGrid_CopyOverlayRow:
	ld hl, 0
	ld bc, SCREEN_WIDTH
	call AddNTimes
	ld a, [wDexGridT0]
	ld c, a
	ld b, 0
	add hl, bc
	ld a, l
	ld [wDexGridMapOffset], a
	ld a, h
	ld [wDexGridMapOffset + 1], a
	xor a
	ld [wDexGridTmp], a
.loop
	ld a, [wDexGridOverlayRow]
	ld b, a
	add a
	add a
	add b
	ld b, a
	ld a, [wDexGridTmp]
	add b
	ld [wDexGridTmp + 1], a
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, wDexGridOverlay
	add hl, bc
	ld d, h
	ld e, l
	call .MapOffset
	ld bc, wTilemap
	add hl, bc
	ld a, [hl]
	sub DEXGRID_STATIC_TILE
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, DexGridStaticGFX
	add hl, bc
	ld bc, 1 tiles
	push de
	call CopyBytes
	pop de
	call .MapOffset
	ld bc, wAttrmap
	add hl, bc
	ld a, [hl]
	and PALETTE_MASK
	cp PAL_DEXGRID_TRACK
	jr nz, .got_pal
	push hl
	ld h, d
	ld l, e
	ld b, 8
.remap
	ld a, [hli]
	ld c, a
	ld a, [hl]
	cpl
	and c
	or [hl]
	ld [hli], a
	dec b
	jr nz, .remap
	pop hl
	ld a, [hl]
	and ~PALETTE_MASK
	or PAL_DEXGRID_CURSOR_TRACK
	ld [hl], a
.got_pal
	ld a, [hl]
	and PALETTE_MASK
	ld b, a
	ld a, [wDexGridTmp]
	ld e, a
	ld d, 0
	ld hl, wDexGridOverlayPal
	add hl, de
	ld [hl], b
	call .MapOffset
	ld bc, wTilemap
	add hl, bc
	ld a, [wDexGridTmp + 1]
	add DEXGRID_OVERLAY_TILE
	ld [hl], a
	ld a, [wDexGridTmp]
	inc a
	ld [wDexGridTmp], a
	ld hl, wDexGridTCount
	cp [hl]
	jp c, .loop
	ret

.MapOffset:
	ld a, [wDexGridMapOffset]
	ld l, a
	ld a, [wDexGridMapOffset + 1]
	ld h, a
	ld a, [wDexGridTmp]
	ld c, a
	ld b, 0
	add hl, bc
	ret

DexGrid_LoadIcons:
	xor a
.loop
	ld [wDexGridCell], a
	call DexGrid_CellInfo
	bit DEXGRID_SEEN_F, c
	jr z, .next
	ld [wDexGridCellSpecies], a
	ld a, [wDexGridCellSpecies]
	newfarcall GetDexIconPointer
	ld a, b
	ld [wDexGridTmp], a
	push de
	ld a, [wDexGridCell]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, wDexGridIcons
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld a, [wDexGridTmp]
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDexGridIcons)
	ldh [rSVBK], a
	ld c, 0
	call .tile
	ld c, 2
	call .tile
	ld c, 1
	call .tile
	ld c, 3
	call .tile
	pop af
	ldh [rSVBK], a
.next
	ld a, [wDexGridCell]
	inc a
	cp DEXGRID_CELLS
	jr c, .loop
	ret

.tile
	push hl
	push bc
	swap c
	ld a, c
	ld c, b
	add l
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, c
	ld bc, 1 tiles
	call FarCopyBytes
	pop bc
	pop hl
	ret

DexGrid_UpdateOAM:
	ld hl, wDexGridPalKeys
	ld a, -1
	ld bc, DEXGRID_OBJ_PALS
	call ByteFill
	ld hl, wShadowOAM
	xor a
.loop
	ld [wDexGridCell], a
	call DexGrid_CellInfo
	bit DEXGRID_SEEN_F, c
	jr z, .hide
	push hl
	ld c, a
	ld a, [wExpandedDex]
	and a
	ld a, c
	jr nz, .expanded_palette
	dec a
	ld c, a
	ld b, 0
	ld hl, MonMenuIconPals
	add hl, bc
	ld a, BANK(MonMenuIconPals)
	call GetFarByte
	jr .palette
.expanded_palette
	newfarcall GetExtendedIconPalettes
.palette
	swap a
	and $f
	ld b, a
	call DexGrid_GetPalSlot
	pop hl
	or VRAM_BANK_1
	ld [wDexGridTmp], a
	ld a, [wDexGridCell]
	call DexGrid_DivMod5
	ld [wDexGridCellCol], a
	ld a, c
	add a
	add c
	add a
	add a
	add a
	add 72 + 16
	ld d, a
	call DexGrid_CellLeft
	add 7 + 8
	ld e, a
	ld a, [wDexGridCell]
	add a
	add a
	ld c, a
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, [wDexGridTmp]
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, e
	add 8
	ld [hli], a
	ld a, c
	add 2
	ld [hli], a
	ld a, [wDexGridTmp]
	ld [hli], a
	jr .next

.hide
	xor a
	ld [hli], a
	inc hl
	inc hl
	inc hl
	ld [hli], a
	inc hl
	inc hl
	inc hl
.next
	ld a, [wDexGridCell]
	inc a
	cp DEXGRID_CELLS
	jp c, .loop
	ld b, 0
.pic_sprite
	ld a, b
	swap a
	add DEXGRID_PIC_OBJ_Y + 16
	ld [hli], a
	ld a, DEXGRID_PIC_OBJ_X + 8
	ld [hli], a
	ld a, b
	add a
	add DEXGRID_PIC_OBJ_TILE
	ld [hli], a
	ld a, DEXGRID_PIC_OBJ_PAL | VRAM_BANK_1
	ld [hli], a
	inc b
	ld a, b
	cp DEXGRID_PIC_SPRITES
	jr c, .pic_sprite
	ld b, OAM_COUNT - DEXGRID_CELLS * 2 - DEXGRID_PIC_SPRITES
	xor a
.clear
	ld [hli], a
	inc hl
	inc hl
	inc hl
	dec b
	jr nz, .clear

DexGrid_LoadIconPals:
	xor a
.loop
	ld [wDexGridTmp], a
	ld e, a
	ld d, 0
	ld hl, wDexGridPalKeys
	add hl, de
	ld a, [hl]
	cp -1
	jr z, .next
	ld b, a
	ld a, e
	add a
	add a
	add a
	add LOW(wOBPals1)
	ld e, a
	ld a, 0
	adc HIGH(wOBPals1)
	ld d, a
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld a, b
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, PartyMenuOBPals
	add hl, bc
	ld bc, 1 palettes
	ld a, BANK(PartyMenuOBPals)
	call FarCopyBytes
	ld a, BANK(wDexGridIndex)
	ldh [rSVBK], a
.next
	ld a, [wDexGridTmp]
	inc a
	cp DEXGRID_OBJ_PALS
	jr c, .loop
	ret

DexGrid_GetPalSlot:
	push hl
	ld hl, wDexGridPalKeys
	ld c, 0
.find
	ld a, [hl]
	cp b
	jr z, .found
	cp -1
	jr z, .new
	inc hl
	inc c
	ld a, c
	cp DEXGRID_OBJ_PALS
	jr c, .find
	xor a
	pop hl
	ret
.new
	ld [hl], b
.found
	ld a, c
	pop hl
	ret

DexGridPalCursorTrack:
	RGB 0, 0, 0
	RGB 13, 15, 27
	RGB 13, 15, 27
	RGB 17, 18, 19

DexGridPalTypesBase:
	RGB 0, 0, 0
	RGB 31, 31, 31
	RGB 31, 31, 31
	RGB 0, 0, 0

DexGridPalUnseen:
	RGB 31, 31, 31
	RGB 23, 23, 23
	RGB 14, 14, 14
	RGB 31, 31, 31

INCLUDE "gfx/pokedex/grid_layout.asm"

	ds align[4]
DexGridStaticGFX:
INCBIN "gfx/pokedex/grid_static.2bpp"
DexGridTopGFX:
INCBIN "gfx/pokedex/grid_top.2bpp"
DexGridNumRowGFX:
INCBIN "gfx/pokedex/grid_numrow.2bpp"
DexGridScrollGFX:
INCBIN "gfx/pokedex/grid_scroll.2bpp"
DexGridBallGFX:
INCBIN "gfx/pokedex/grid_ball.2bpp"
