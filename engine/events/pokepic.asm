Pokepic::
	call InitPokepic
	ld a, [wCurPartySpecies]
	newfarcall GetMonPalettePointer
	ld de, wBGPals1 palette PAL_BG_TEXT
	newfarcall LoadPalette_White_Col1_Col2_Black
	call ApplyPokepicPalette
	jr DisplayPokepic

ExtendedPokepic::
	call InitPokepic
	ld a, [wCurPartySpecies]
	lb bc, 0, 0
	ld de, wBGPals1 palette PAL_BG_TEXT
	newfarcall LoadExtendedDefaultPalette
	call ApplyPokepicPalette
	jr DisplayExtendedPokepic

ApplyPokepicPalette:
	farcall ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

PartyMonPokepic::
	call InitPokepic
	farcall ApplyFieldMovePreviewPalette
	newfarcall GetFieldMovePreviewSpeciesHigh
	and a
	jr nz, DisplayExtendedPokepic
	jr DisplayPokepic
DisplayExtendedPokepic:
	xor a
	ldh [hBGMapMode], a
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	ld de, vTiles1
	newfarcall GetExtendedFrontpic
	jr PlacePokepic

InitPokepic:
	ld hl, PokepicMenuHeader
	call CopyMenuHeader
	call MenuBox
	ld b, SCGB_POKEPIC
	call GetSGBLayout
	call UpdateSprites
	jp ApplyTilemap

DisplayPokepic:
	xor a
	ldh [hBGMapMode], a
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld de, vTiles1
	predef GetMonFrontpic
PlacePokepic:
	ld a, [wMenuBorderTopCoord]
	inc a
	ld b, a
	ld a, [wMenuBorderLeftCoord]
	inc a
	ld c, a
	call Coord2Tile
	ld a, $80
	ldh [hGraphicStartTile], a
	lb bc, 7, 7
	predef PlaceGraphic
	call WaitBGMap
	ret

ClosePokepic::
	ld hl, PokepicMenuHeader
	call CopyMenuHeader
	call ClearMenuBoxInterior
	call WaitBGMap
	call GetMemSGBLayout
	xor a
	ldh [hBGMapMode], a
	call LoadOverworldTilemapAndAttrmapPals
	call ApplyTilemap
	call UpdateSprites
	call LoadStandardFont
	ret

PokepicMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 6, 4, 14, 12
	dw NULL
	db 1 ; default option
