INCLUDE "data/mon_menu.asm"

MonFieldSubmenu:
	xor a
	ldh [hBGMapMode], a
	call ResetMonSubmenu
	call AddEligibleFieldMoves
	ld a, MONMENUITEM_CANCEL
	call AddMonMenuItem
	call TerminateMonSubmenu
	jr ShowMonSubmenu

MonSubmenu:
	xor a
	ldh [hBGMapMode], a
	call GetMonSubmenuItems
ShowMonSubmenu:
	farcall FreezeMonIcons
	ld a, [wMonSubmenuCount]
	cp 6
	ld hl, .MenuHeader
	jr c, .header
	ld hl, .WideMenuHeader
.header
	call LoadMenuHeader
	call .GetTopCoord
	call PopulateMonMenu

	ld a, 1
	ldh [hBGMapMode], a
	call MonMenuLoop
	ld [wMenuSelection], a

	call ExitMenu
	ret

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 6, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw 0
	db 1 ; default option

.WideMenuHeader:
	db MENU_BACKUP_TILES
	menu_coords 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw 0
	db 1

.GetTopCoord:
; [wMenuBorderTopCoord] = 1 + [wMenuBorderBottomCoord] - 2 * ([wMonSubmenuCount] + 1)
	ld a, [wMonSubmenuCount]
	cp 6
	jr c, .rows
	inc a
	srl a
.rows
	inc a
	add a
	ld b, a
	ld a, [wMenuBorderBottomCoord]
	sub b
	inc a
	ld [wMenuBorderTopCoord], a
	call MenuBox
	ret

MonMenuLoop:
	ld a, [wMonSubmenuCount]
	cp 6
	jp nc, MonMenuGridLoop
.loop
	ld a, MENU_UNUSED | MENU_BACKUP_TILES_2 ; flags
	ld [wMenuDataFlags], a
	ld a, [wMonSubmenuCount]
	ld [wMenuDataItems], a
	call InitVerticalMenuCursor
	ld hl, w2DMenuFlags1
	set _2DMENU_ENABLE_SPRITE_ANIMS_F, [hl]
	call StaticMenuJoypad
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	ldh a, [hJoyPressed]
	bit B_PAD_A, a
	jr nz, .select
	bit B_PAD_B, a
	jr nz, .cancel
	jr .loop

.cancel
	ld a, MONMENUITEM_CANCEL
	ret

.select
	ld a, [wMenuCursorY]
	dec a
	ld c, a
	ld b, 0
	ld hl, wMonSubmenuItems
	add hl, bc
	ld a, [hl]
	ret

PopulateMonMenu:
	ld a, [wMonSubmenuCount]
	cp 6
	jp nc, PopulateMonMenuGrid
	call MenuBoxCoord2Tile
	ld bc, 2 * SCREEN_WIDTH + 2
	add hl, bc
	ld de, wMonSubmenuItems
.loop
	ld a, [de]
	inc de
	cp -1
	ret z
	push de
	push hl
	call GetMonMenuString
	pop hl
	call PlaceString
	ld bc, 2 * SCREEN_WIDTH
	add hl, bc
	pop de
	jr .loop

GetMonMenuString:
	ld b, a
	ld a, [wMonSubmenuCount]
	cp 6
	ld a, b
	jr c, .lookup
	cp MONMENUITEM_SOFTBOILED
	ld de, .Softboiled
	ret z
	cp MONMENUITEM_MILKDRINK
	ld de, .MilkDrink
	ret z
.lookup
	ld hl, MonMenuOptions + 1
	ld de, 3
	call IsInArray
	dec hl
	ld a, [hli]
	cp MONMENU_MENUOPTION
	jr z, .NotMove
	inc hl
	ld a, [hl]
	ld [wNamedObjectIndex], a
	call GetMoveName
	ret

.NotMove:
	inc hl
	ld a, [hl]
	dec a
	ld hl, MonMenuOptionStrings
	call GetNthString
	ld d, h
	ld e, l
	ret

.Softboiled: db "Softboil@"
.MilkDrink: db "Milk Dr.@"

GetMonSubmenuItems:
	call ResetMonSubmenu
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .egg
	ld a, [wLinkMode]
	and a
	jr nz, .skip_moves

	call AddEligibleFieldMoves
	ld a, [wMonSubmenuCount]
	and a
	jr z, .skip_moves
	call ResetMonSubmenu
	ld a, MONMENUITEM_FIELD
	call AddMonMenuItem

	.skip_moves
		ld a, MONMENUITEM_STATS
		call AddMonMenuItem
		ld a, MONMENUITEM_SWITCH
		call AddMonMenuItem
		ld hl, wStatusFlags
		bit STATUSFLAGS_POKEDEX_F, [hl]
		jr z, .no_pokedex
		ld a, MONMENUITEM_POKEDEX
		call AddMonMenuItem
	.no_pokedex
		ld a, MONMENUITEM_MOVE
		call AddMonMenuItem
	ld a, [wLinkMode]
	and a
	jr nz, .skip2
	push hl
	ld a, MON_ITEM
	call GetPartyParamLocation
	ld d, [hl]
	farcall ItemIsMail
	pop hl
	ld a, MONMENUITEM_MAIL
	jr c, .ok
	ld a, MONMENUITEM_ITEM

.ok
	call AddMonMenuItem
	ld a, MONMENUITEM_NICKNAME
	call AddMonMenuItem

.skip2
	ld a, [wMonSubmenuCount]
	cp NUM_MONMENU_ITEMS
	jr z, .ok2
	ld a, MONMENUITEM_CANCEL
	call AddMonMenuItem

.ok2
	call TerminateMonSubmenu
	ret

.egg
	ld a, MONMENUITEM_STATS
	call AddMonMenuItem
	ld a, MONMENUITEM_SWITCH
	call AddMonMenuItem
	ld a, MONMENUITEM_CANCEL
	call AddMonMenuItem
	call TerminateMonSubmenu
	ret

IsFieldMove:
	ld b, a
	ld hl, MonMenuOptions
.next
	ld a, [hli]
	cp -1
	jr z, .nope
	cp MONMENU_MENUOPTION
	jr z, .nope
	ld d, [hl]
	inc hl
	ld a, [hli]
	cp b
	jr nz, .next
	ld a, d
	scf

.nope
	ret

ResetMonSubmenu:
	xor a
	ld [wMonSubmenuCount], a
	ld hl, wMonSubmenuItems
	ld bc, NUM_MONMENU_ITEMS + 1
	call ByteFill
	ret

TerminateMonSubmenu:
	ld a, [wMonSubmenuCount]
	ld e, a
	ld d, 0
	ld hl, wMonSubmenuItems
	add hl, de
	ld [hl], -1
	ret

AddMonMenuItem:
	push hl
	push de
	push af
	ld a, [wMonSubmenuCount]
	cp NUM_MONMENU_ITEMS
	jr nc, .done ; the submenu box only has room for eight entries
	ld e, a
	inc a
	ld [wMonSubmenuCount], a
	ld d, 0
	ld hl, wMonSubmenuItems
	add hl, de
	pop af
	ld [hl], a
	jr .pop_regs

.done
	pop af

.pop_regs
	pop de
	pop hl
	ret

BattleMonMenu:
	ld hl, .MenuHeader
	call CopyMenuHeader
	xor a
	ldh [hBGMapMode], a
	call MenuBox
	call UpdateSprites
	call PlaceVerticalMenuItems
	call WaitBGMap
	call CopyMenuData
	ld a, [wMenuDataFlags]
	bit STATICMENU_CURSOR_F, a
	jr z, .set_carry
	call InitVerticalMenuCursor
	ld hl, w2DMenuFlags1
	set _2DMENU_ENABLE_SPRITE_ANIMS_F, [hl]
	call StaticMenuJoypad
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	ldh a, [hJoyPressed]
	bit B_PAD_B, a
	jr z, .clear_carry
	ret z

.set_carry
	scf
	ret

.clear_carry
	and a
	ret

.MenuHeader:
	db 0 ; flags
	menu_coords 11, 9, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_NO_TOP_SPACING ; flags
	db 4 ; items
	db "Switch@"
	db "Stats@"
	db "Moves@"
	db "Cancel@"

CheckMonCanLearn_TM_HM:
; Check if wCurPartySpecies can learn move in 'a'
	ld [wPutativeTMHMMove], a
	ld a, [wCurPartySpecies]
	newfarcall CanSelectedPartyLearnTMHM
.check
	ld a, c
	and a
	ret z
; yes
	scf
	ret

CheckMonKnowsMove:
	ld b, a
	ld a, MON_MOVES
	call GetPartyParamLocation
	ld d, h
	ld e, l
	ld c, NUM_MOVES
.loop
	ld a, [de]
	and a
	jr z, .next
	cp b
	jr z, .found ; knows move
.next
	inc de
	dec c
	jr nz, .loop
	ld a, -1
	scf ; mon doesnt know move
	ret
.found
	xor a
	ret z

CheckLvlUpMoves:
; move looking for in a
	ld d, a
	ld a, [wCurPartySpecies]
	dec a
	ld b, 0
	ld c, a
	ld hl, EvosAttacksPointers
	add hl, bc
	add hl, bc
	ld a, BANK(EvosAttacksPointers)
	ld b, a
	call GetFarWord
	ld a, b
	call GetFarByte
	inc hl
	and a
	jr z, .find_move
	dec hl
	call MonSubMenu_SkipEvolutions
.find_move
	call MonSubMenu_GetNextEvoAttackByte
	and a
	jr z, .notfound ; end of mon's lvl up learnset
	call MonSubMenu_GetNextEvoAttackByte
	cp d ;MAKE SURE NOT CLOBBERED
	jr z, .found
	jr .find_move
.found
	xor a
	ret z ; move is in lvl up learnset
.notfound
	scf ; move isnt in lvl up learnset
	ret

MonSubMenu_SkipEvolutions:
; Receives a pointer to the evos and attacks for a mon in b:hl, and skips to the attacks.
	ld a, b
	call GetFarByte
	inc hl
	and a
	ret z
	cp EVOLVE_STAT
	jr nz, .no_extra_skip
	inc hl
.no_extra_skip
	inc hl
	inc hl
	jr MonSubMenu_SkipEvolutions

MonSubMenu_GetNextEvoAttackByte:
	ld a, BANK(EvosAttacksPointers)
	call GetFarByte
	inc hl
	ret

CanUseFlash:
; Step 1: Badge Check
	ld de, ENGINE_ZEPHYRBADGE
	ld b, CHECK_FLAG
	farcall EngineFlagAction
	ld a, c
	and a
	ret z ; .fail, dont have needed badge

; Step 2: Location Check
	farcall SpecialAerodactylChamber
	jr c, .valid_location ; can use flash
	ld a, [wTimeOfDayPalset]
	cp DARKNESS_PALSET
	ret nz ; .fail ; not a darkcave

.valid_location
; Step 3: Check if Mon knows Move
	ld a, FLASH
	call CheckMonKnowsMove
	and a
	jr z, .yes

; Step 4: Check for TM/HM in bag
	ld a, HM_FLASH
	ld [wCurItem], a
	ld hl, wNumItems
	call CheckItem
	ret nc ; hm isnt in bag
	ld a, [wCurPartySpecies]
	cp DITTO
	jr z, .yes

; Step 5: Check if Mon can learn move from TM/HM/Move Tutor
	ld a, FLASH
	call CheckMonCanLearn_TM_HM
	jr c, .yes

; Step 6: Check if Mon can learn move from LVL-UP
	ld a, FLASH
	call CheckLvlUpMoves
	ret c ; fail

.yes
	ld a, MONMENUITEM_FLASH
	call AddMonMenuItem
	ret

CanUseFly:
; Step 1: Badge Check
	ld de, ENGINE_STORMBADGE
	ld b, CHECK_FLAG
	farcall EngineFlagAction
	ld a, c
	and a
	ret z ; .fail, dont have needed badge

; Step 2: Location Check
	call GetMapEnvironment
	call CheckOutdoorMap
	ret nz ; not outdoors, cant fly

; Step 3: Check if Mon knows Move
	ld a, FLY
	call CheckMonKnowsMove
	and a
	jr z, .yes

; Step 4: Check if HM is in bag
	ld a, HM_FLY
	ld [wCurItem], a
	ld hl, wNumItems
	call CheckItem
	ret nc ; .fail, hm isnt in bag
	ld a, [wCurPartySpecies]
	cp DITTO
	jr z, .yes

; Step 5: Check if mon can learn move via HM/TM/Move Tutor
	ld a, FLY
	call CheckMonCanLearn_TM_HM
	jr c, .yes

; Step 6: Check if Mon can learn move via LVL-UP
	ld a, FLY
	call CheckLvlUpMoves
	ret c ; fail
.yes
	ld a, MONMENUITEM_FLY
	call AddMonMenuItem
	ret

CanUseDig:
; Step 1: Location Check
	call GetMapEnvironment
	cp CAVE
	jr z, .valid_location
	cp DUNGEON
	ret nz ; fail, not inside cave or dungeon

.valid_location
; Step 2: Check if Mon knows Move
	ld a, DIG
	call CheckMonKnowsMove
	and a
	jr z, .yes

; Step 3: Check if TM/HM is in bag
	ld a, TM_DIG
	ld [wCurItem], a
	ld hl, wNumItems
	call CheckItem
	ret nc ; .fail ; TM not in bag

; Step 4: Check if Mon can learn Dig via TM/HM/Move Tutor
	ld a, DIG
	call CheckMonCanLearn_TM_HM
	jr c, .yes

; Step 5: Check if Mon can learn move via LVL-UP
	ld a, DIG
	call CheckLvlUpMoves
	ret c ; fail
.yes
	ld a, MONMENUITEM_DIG
	call AddMonMenuItem
	ret

CanUseTeleport:
; Step 1: Location Check
;	call GetMapEnvironment
;	call CheckOutdoorMap
;	ret nz ; .fail

; Step 2: Check if mon knows move
	ld a, TELEPORT
	call CheckMonKnowsMove
	and a
	jr z, .yes

; Step 3: Check if mon learns move via LVL-UP
	ld a, TELEPORT
	call CheckLvlUpMoves
	ret c ; fail
.yes
	ld a, MONMENUITEM_TELEPORT
	call AddMonMenuItem
	ret

CanUseSoftboiled:
	ld a, SOFTBOILED
	call CheckMonKnowsMove
	and a
	ret nz
	ld a, MONMENUITEM_SOFTBOILED
	call AddMonMenuItem
	ret
CanUseMilkdrink:
	ld a, MILK_DRINK
	call CheckMonKnowsMove
	and a
	ret nz

	ld a, MONMENUITEM_MILKDRINK
	call AddMonMenuItem
	ret

CanUseHeal:
	ld a, JUDGEMENT
	call CheckMonKnowsMove
	and a
	ret nz

	ld a, MONMENUITEM_HEAL
	call AddMonMenuItem
	ret

AddEligibleFieldMoves:
	call CanUseFlash
	call CanUseFly
	call CanUseDig
	call CanUseTeleport
	call CanUseSoftboiled
	call CanUseMilkdrink
	jp CanUseHeal

PopulateMonMenuGrid:
	ld de, wMonSubmenuItems
	ld b, 0
.loop
	ld a, [de]
	inc de
	cp -1
	ret z
	ld c, a
	push de
	push bc
	call MenuBoxCoord2Tile
	ld de, 2 * SCREEN_WIDTH + 2
	add hl, de
	pop bc
	push bc
	bit 0, b
	jr z, .column
	ld de, 9
	add hl, de
.column
	ld a, b
	srl a
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes
	pop bc
	ld a, c
	push bc
	push hl
	call GetMonMenuString
	pop hl
	call PlaceString
	pop bc
	pop de
	inc b
	jr .loop

MonMenuGridLoop:
	ld a, MENU_UNUSED | MENU_BACKUP_TILES_2
	ld [wMenuDataFlags], a
	ld a, [wMonSubmenuCount]
	ld [wMenuDataItems], a
	call InitVerticalMenuCursor
	ld a, [wMonSubmenuCount]
	inc a
	srl a
	ld [w2DMenuNumRows], a
	ld a, 2
	ld [w2DMenuNumCols], a
	ld a, $29
	ld [w2DMenuCursorOffsets], a
	ld a, 1
	ld [wMenuCursorY], a
	ld [wMenuCursorX], a
	ld [wMenuCursorPosition], a
	newfarcall Move2DMenuCursor
	call ApplyTilemap
.loop
	newfarcall PlaySpriteAnimationsAndDelayFrame
	call JoyTextDelay
	ldh a, [hJoyPressed]
	bit B_PAD_B, a
	jr nz, .cancel
	bit B_PAD_A, a
	jr nz, .select
	ldh a, [hJoyLast]
	ld b, a
	call MonMenuGridMove
	jr .loop
.cancel
	ld a, MONMENUITEM_CANCEL
	ret
.select
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	ld a, [wMenuCursorPosition]
	dec a
	ld e, a
	ld d, 0
	ld hl, wMonSubmenuItems
	add hl, de
	ld a, [hl]
	ret

MonMenuGridMove:
	ld a, [wMenuCursorPosition]
	ld c, a
	ld a, b
	bit B_PAD_UP, a
	jr nz, .up
	bit B_PAD_DOWN, a
	jr nz, .down
	bit B_PAD_LEFT, a
	jr nz, .left
	bit B_PAD_RIGHT, a
	ret z
	bit 0, c
	ret z
	inc c
	ld a, [wMonSubmenuCount]
	cp c
	ret c
	jr .moved
.left
	bit 0, c
	ret nz
	dec c
	jr .moved
.down
	inc c
	inc c
	ld a, [wMonSubmenuCount]
	cp c
	jr nc, .moved
	ld a, c
	dec a
	and 1
	inc a
	ld c, a
	jr .moved
.up
	ld a, c
	dec a
	and 1
	ld e, a
	dec c
	dec c
	jr z, .last
	bit 7, c
	jr z, .moved
.last
	ld a, [wMonSubmenuCount]
	ld c, a
	dec a
	xor e
	and 1
	jr z, .moved
	dec c
.moved
	ld a, c
	ld [wMenuCursorPosition], a
	dec a
	ld b, a
	and 1
	inc a
	ld [wMenuCursorX], a
	ld a, b
	srl a
	inc a
	ld [wMenuCursorY], a
	newfarcall Move2DMenuCursor
	jp ApplyTilemap
