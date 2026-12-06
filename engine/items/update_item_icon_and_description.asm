DEF MENU_ITEM_ICON_TILE EQU $60
DEF MART_ITEM_ICON_TILE EQU $1e
DEF OVERWORLD_ITEM_ICON_TILE EQU $60

UpdatePackItemIconAndDescription:
	farcall DrawPackSortHint
	ld a, [wMenuSelection]
	ld [wCurItem], a
	ld [wCurSpecies], a
	hlcoord 0, 12
	ld b, 4
	ld c, SCREEN_WIDTH - 2
	call Textbox
	ld a, [wMenuSelection]
	cp -1
	jr z, .load_icon
	push af
	decoord 1, 14
	farcall PrintItemDescription
	pop af

.load_icon
	push af
	farcall RefreshPackItemIconPalette
	pop af
	call LoadMenuItemIcon
	call PlacePackItemIcon
	ret

UpdateMartItemIconAndDescription:
	ld a, [wMenuSelection]
	ld [wCurItem], a
	ld [wCurSpecies], a
	hlcoord 0, 12
	ld b, 4
	ld c, SCREEN_WIDTH - 2
	call Textbox
	ld a, [wMenuSelection]
	cp -1
	jr z, .load_icon
	push af
	decoord 1, 14
	farcall PrintItemDescription
	pop af

.load_icon
	push af
	farcall RefreshMartItemIconPaletteByItem
	pop af
	call LoadMartItemIcon
	call PlaceMartItemIcon
	ret

ShowTextboxTMHMIcon::
	call LoadTMHMIcon
	call PlaceTextboxItemIcon
	farcall RefreshTextboxTMHMIconPalette
	ret

ClearTextboxTMHMIcon::
	call ClearTMHMIcon
	call PlaceTextboxItemIcon
	farcall RefreshTextboxTMHMIconPalette
	ret

ShowPackTMHMIcon::
	call LoadTMHMIcon
	call PlacePackItemIcon
	farcall RefreshPackTMHMIconPalette
	ret

ClearPackTMHMIcon::
	call ClearTMHMIcon
	call PlacePackItemIcon
	farcall RefreshPackTMHMIconPalette
	ret

LoadMenuItemIcon:
; a = selected item id; TM/HM ids use the shared TM/HM icon.
	inc a
	jr z, .no_item
	dec a
	cp TM01
	jr nc, .check_tmhm
	ld c, a
	ld b, 0
	ld hl, ItemIconPointers
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld c, 9
	ld de, vTiles2 tile MENU_ITEM_ICON_TILE
	jp DecompressRequest2bpp

.check_tmhm
	cp ITEM_FA
	jr c, .tmhm
	jr .no_item

.no_item
	xor a
	jr LoadMenuItemIcon

.tmhm
LoadTMHMIcon::
	ld hl, TMHMIcon
	lb bc, BANK(TMHMIcon), 9
	ld de, vTiles2 tile MENU_ITEM_ICON_TILE
	jp DecompressRequest2bpp

LoadMartItemIcon:
; a = selected item id; TM/HM ids use the shared TM/HM icon.
	inc a
	jr z, .no_item
	dec a
	cp TM01
	jr nc, .check_tmhm
	ld c, a
	ld b, 0
	ld hl, ItemIconPointers
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld c, 9
	ld de, vTiles2 tile MART_ITEM_ICON_TILE
	jp DecompressRequest2bpp

.check_tmhm
	cp ITEM_FA
	jr c, .tmhm
	jr .no_item

.no_item
	xor a
	jr LoadMartItemIcon

.tmhm
	ld hl, TMHMIcon
	lb bc, BANK(TMHMIcon), 9
	ld de, vTiles2 tile MART_ITEM_ICON_TILE
	jp DecompressRequest2bpp

ClearTMHMIcon::
	ld hl, NoItemIcon
	lb bc, BANK(NoItemIcon), 9
	ld de, vTiles2 tile MENU_ITEM_ICON_TILE
	jp DecompressRequest2bpp

PlacePackItemIcon:
; Replace the 5x3 pocket label block with the selected item's icon.
	hlcoord 0, 7
	lb bc, 3, 5
	call ClearBox
	hlcoord 1, 7
	ld a, MENU_ITEM_ICON_TILE
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	ld bc, SCREEN_WIDTH - 2
	add hl, bc
	inc a
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	add hl, bc
	inc a
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	ret

PlaceMartItemIcon:
; The mart's left icon frame lives at x=0..4, y=6..10, so only fill the 3x3 interior.
	hlcoord 1, 7
	ld a, MART_ITEM_ICON_TILE
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	ld bc, SCREEN_WIDTH - 2
	add hl, bc
	inc a
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	add hl, bc
	inc a
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	ret

PlaceTextboxItemIcon:
; The icon sits inside the existing item description box.
	hlcoord 1, 13
	ld a, MENU_ITEM_ICON_TILE
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	ld bc, SCREEN_WIDTH - 2
	add hl, bc
	inc a
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	add hl, bc
	inc a
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	ret

LoadItemIconForOverworld::
; Draw the current item into a textbox-safe tile block.
	ld a, [wCurItem]
	ld de, vTiles2 tile OVERWORLD_ITEM_ICON_TILE
LoadItemIconAt::
	inc a
	jr z, .no_item
	dec a
	cp TM01
	jr nc, .check_tmhm
	ld c, a
	ld b, 0
	ld hl, ItemIconPointers
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld c, 9
	jp DecompressRequest2bpp

.check_tmhm
	cp ITEM_FA
	jr c, .tmhm

.no_item
	ld hl, NoItemIcon
	lb bc, BANK(NoItemIcon), 9
	jp DecompressRequest2bpp

.tmhm
	ld hl, TMHMIcon
	lb bc, BANK(TMHMIcon), 9
	jp DecompressRequest2bpp

PlaceOverworldItemIcon::
	hlcoord 16, 13
	ld a, OVERWORLD_ITEM_ICON_TILE
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hli], a
	ld a, OVERWORLD_ITEM_ICON_TILE + 3
	hlcoord 16, 14
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hli], a
	ld a, OVERWORLD_ITEM_ICON_TILE + 6
	hlcoord 16, 15
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	ret

ShowCurrentItemIconScriptHelper::
	call LoadItemIconForOverworld
	call PlaceOverworldItemIcon
	farcall RefreshOverworldItemIconPaletteByItem
	call ApplyTilemap
	ld hl, wScriptFlags
	set UNUSED_SCRIPT_FLAG_0, [hl]
	ret

HideCurrentItemIconAndRestoreFontScriptHelper::
	ld hl, wScriptFlags
	bit UNUSED_SCRIPT_FLAG_0, [hl]
	ret z
	res UNUSED_SCRIPT_FLAG_0, [hl]
	hlcoord 16, 13
	lb bc, 3, 3
	call ClearBox
	call ApplyTilemap
	; LoadItemIconForOverworld overwrites part of the extra font in vTiles2.
	; Restore those glyphs only after the icon tiles are no longer on-screen.
	call LoadFontsExtra
	ret

LoadRegisteredItemIconColors::
	ld hl, wStringBuffer2 + 1
	ld de, wRegisteredItemNextIconColors
.loop
	ld a, [hli]
	cp -1
	ret z
	push hl
	cp NUM_ITEMS + 1
	jr c, .valid
	xor a
.valid
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, ItemIconPalettes
	add hl, bc
	ld bc, 2 * PAL_COLOR_SIZE
	ld a, BANK(wRegisteredItemNextIconColors)
	call FarCopyWRAM
	pop hl
	jr .loop

INCLUDE "data/items/icon_pointers.asm"
