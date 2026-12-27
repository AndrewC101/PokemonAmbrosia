; Pokedex_RunJumptable.Jumptable indexes
	const_def
	const DEXSTATE_MAIN_SCR
	const DEXSTATE_UPDATE_MAIN_SCR
	const DEXSTATE_DEX_ENTRY_SCR
	const DEXSTATE_UPDATE_DEX_ENTRY_SCR
	const DEXSTATE_REINIT_DEX_ENTRY_SCR
	const DEXSTATE_SEARCH_SCR
	const DEXSTATE_UPDATE_SEARCH_SCR
	const DEXSTATE_OPTION_SCR
	const DEXSTATE_UPDATE_OPTION_SCR
	const DEXSTATE_SEARCH_RESULTS_SCR
	const DEXSTATE_UPDATE_SEARCH_RESULTS_SCR
	const DEXSTATE_UNOWN_MODE
	const DEXSTATE_UPDATE_UNOWN_MODE
	const DEXSTATE_COLOR_OPTION
	const DEXSTATE_UPDATE_COLOR_OPTION	
	const DEXSTATE_EXIT

EXPORT DEF POKEDEX_SCX EQU 5

DEF DEXSEARCH_SOURCE_TYPE         EQU 0
DEF DEXSEARCH_SOURCE_CURRENT_AREA EQU $ff

Pokedex:
	ldh a, [hWX]
	ld l, a
	ldh a, [hWY]
	ld h, a
	push hl
	ldh a, [hSCX]
	push af
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]
	ld a, [wStateFlags]
	push af
	xor a
	ld [wStateFlags], a
	ldh a, [hInMenu]
	push af
	ld a, $1
	ldh [hInMenu], a
	ldh a, [rSPD]
	push af
	ldh a, [rIE]
	push af
	call DoubleSpeed
	pop af
	ldh [rIE], a

	xor a
	ldh [hMapAnims], a
	call InitPokedex
	call DelayFrame

.main
	call JoyTextDelay
	ld a, [wJumptableIndex]
	bit JUMPTABLE_EXIT_F, a
	jr nz, .exit
	call Pokedex_RunJumptable
	call DelayFrame
	jr .main

.exit
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	call WaitSFX
	call ClearSprites
	ld a, [wCurDexMode]
	ld [wLastDexMode], a
	xor a
	ld [wExpandedDex], a

	ld a, [wPokedexShinyToggle]
	xor a
	ld [wPokedexShinyToggle], a

	xor a
	ld [wPokedexShinyToggle], a
	
	pop af
	bit B_SPD_DOUBLE, a
	jr nz, .restore_menu
	ldh a, [rIE]
	push af
	call NormalSpeed
	pop af
	ldh [rIE], a
.restore_menu
	pop af
	ldh [hInMenu], a
	pop af
	ld [wStateFlags], a
	pop af
	ld [wOptions], a
	pop af
	ldh [hSCX], a
	pop hl
	ld a, l
	ldh [hWX], a
	ld a, h
	ldh [hWY], a
	ret

Pokedex_DirectEntry::
	ldh a, [hWX]
	ld l, a
	ldh a, [hWY]
	ld h, a
	push hl
	ldh a, [hSCX]
	push af
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]
	ld a, [wStateFlags]
	push af
	xor a
	ld [wStateFlags], a
	ldh a, [hInMenu]
	push af
	ld a, $1
	ldh [hInMenu], a

	xor a
	ldh [hMapAnims], a
	ld a, [wCurPartySpecies]
	ld [wPrevDexEntry], a
	ld a, [wLastDexMode]
	push af
	ld hl, wPartyMon1SpeciesHigh
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld a, [hl]
	ld [wPrevDexEntryHigh], a
	ld a, DEXMODE_OLD
	ld [wLastDexMode], a
	call InitPokedex

	ld a, POKEDEX_SCX
	ldh [hSCX], a

	ld a, DEXSTATE_DEX_ENTRY_SCR
	ld [wJumptableIndex], a
	ld a, DEXSTATE_EXIT
	ld [wPrevDexEntryJumptableIndex], a

	call DelayFrame

.main
	call JoyTextDelay
	ld a, [wJumptableIndex]
	bit JUMPTABLE_EXIT_F, a
	jr nz, .exit
	call Pokedex_RunJumptable
	call DelayFrame
	jr .main

.exit
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	call WaitSFX
	call ClearSprites
	pop af
	ld [wLastDexMode], a

	xor a
	ld [wExpandedDex], a
	ld [wPokedexShinyToggle], a

	pop af
	ldh [hInMenu], a
	pop af
	ld [wStateFlags], a
	pop af
	ld [wOptions], a
	pop af
	ldh [hSCX], a
	pop hl
	ld a, l
	ldh [hWX], a
	ld a, h
	ldh [hWY], a
	ret

InitPokedex:
	call ClearBGPalettes
	call ClearSprites
	call ClearTilemap
	call Pokedex_LoadAllGFX

	ld hl, wPokedexDataStart
	ld bc, wPokedexDataEnd - wPokedexDataStart
	xor a
	call ByteFill

	xor a
	ld [wJumptableIndex], a
	ld [wPrevDexEntryJumptableIndex], a
	ld [wPrevDexEntryBackup], a
	ld [wDexGridToEntry], a
	newfarcall Pokedex_ResetGrid

	call Pokedex_CheckUnlockedUnownMode

	ld a, [wLastDexMode]
	cp DEXMODE_ABC + 1
	jr c, .mode
	ld a, DEXMODE_NEW
.mode
	ld [wCurDexMode], a
	ld a, 7
	ld [wDexListingHeight], a

	call Pokedex_OrderMonsByMode
	call Pokedex_InitCursorPosition
	call Pokedex_GetLandmark
	farcall DrawDexEntryScreenRightEdge
	call Pokedex_ResetBGMapMode
	ret

Pokedex_CheckUnlockedUnownMode:
	ld a, [wStatusFlags]
	bit STATUSFLAGS_UNOWN_DEX_F, a
	jr nz, .unlocked

	xor a
	ld [wUnlockedUnownMode], a
	ret

.unlocked
	ld a, TRUE
	ld [wUnlockedUnownMode], a
	ret

Pokedex_InitCursorPosition:
	ld a, [wPrevDexEntry]
	and a
	ret z
	ld e, a
	ld a, [wPrevDexEntryHigh]
	ld d, a
	ld hl, 0
.loop
	newfarcall DexReadVisibleEntry
	and a
	ret z
	cp e
	jr nz, .next
	ld a, b
	cp d
	jr z, .found
.next
	inc hl
	jr .loop
.found
	newfarjp DexSetListingIndex

Pokedex_RememberEntry:
	ld [wPrevDexEntry], a
	push af
	ld a, [wExpandedDex]
	ld [wPrevDexEntryHigh], a
	pop af
	ret

Pokedex_GetLandmark:
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation

	cp LANDMARK_SPECIAL
	jr nz, .load

	ld a, [wBackupMapGroup]
	ld b, a
	ld a, [wBackupMapNumber]
	ld c, a
	call GetWorldMapLocation

.load
	ld [wDexCurLocation], a
	ret

Pokedex_RunJumptable:
	ld a, [wJumptableIndex]
	ld hl, .Jumptable
	call Pokedex_LoadPointer
	jp hl

.Jumptable:
; entries correspond to DEXSTATE_* constants
	dw Pokedex_InitMainScreen
	dw Pokedex_UpdateMainScreen
	dw Pokedex_InitDexEntryScreen
	dw Pokedex_UpdateDexEntryScreen
	dw Pokedex_ReinitDexEntryScreen
	dw Pokedex_InitSearchScreen
	dw Pokedex_UpdateSearchScreen
	dw Pokedex_InitOptionScreen
	dw Pokedex_UpdateOptionScreen
	dw Pokedex_InitSearchResultsScreen
	dw Pokedex_UpdateSearchResultsScreen
	dw Pokedex_InitUnownMode
	dw Pokedex_UpdateUnownMode
	dw Pokedex_InitColorOption
	dw Pokedex_UpdateColorOption	
	dw Pokedex_Exit

Pokedex_IncrementDexPointer:
	ld hl, wJumptableIndex
	inc [hl]
	ret

Pokedex_Exit:
	ld hl, wJumptableIndex
	set JUMPTABLE_EXIT_F, [hl]
	ret

Pokedex_InitMainScreen:
	newfarjp Pokedex_InitGridScreen

Pokedex_UpdateMainScreen:
	newfarjp Pokedex_UpdateGridScreen

Pokedex_InitDexEntryScreen:
	call LowVolume
	xor a ; page 1
	ld [wPokedexStatus], a ; moves machines index
	ld [wPokedexEntryPageNum], a
	ld [wPokedexEntryType], a
	ld [wPokedexEvoStage2], a
	ld [wPokedexEvoStage3], a
	ldh [hBGMapMode], a
	ld a, [wDexGridToEntry]
	and a
	jr nz, Pokedex_InitDexEntryScreenFromGrid
	call ClearSprites
	ld a, [wCurPartySpecies]
	call Pokedex_RememberEntry
	call Pokedex_LoadSelectedMonTiles
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_InitEntryCursor
	farcall DisplayDexEntry
	call WaitBGMap
	ld a, $a7
	ldh [hWX], a
	ld a, [wCurPartySpecies]
	newfarcall PlayDexMonCry
	call Pokedex_IncrementDexPointer
	ret

Pokedex_InitDexEntryScreenFromGrid:
	xor a
	ld [wDexGridToEntry], a
	ld a, TRUE
	ldh [hOAMUpdate], a
	call ClearSprites

	ld a, [wCurPartySpecies]
	call Pokedex_RememberEntry
	newfarcall DexGrid_PrepareEntryPic
	push de

	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_InitEntryCursor
	call Pokedex_GetSelectedMon
	call Pokedex_RememberEntry
	farcall DisplayDexEntry

	ldh a, [hBGMapAddress]
	ld e, a
	ldh a, [hBGMapAddress + 1]
	ld d, a
	push de
	xor a
	ldh [hBGMapAddress], a
	ld a, HIGH(vBGMap1)
	ldh [hBGMapAddress + 1], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	pop de
	ld a, e
	ldh [hBGMapAddress], a
	ld a, d
	ldh [hBGMapAddress + 1], a
	xor a
	ldh [hCGBPalUpdate], a

	pop de
	newfarcall DexGrid_CommitEntryPic
	ld a, POKEDEX_SCX
	ldh [hSCX], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ld b, 3 | 1 << 2
	farcall _SafeCopyTilemapAtOnce
	ldh a, [rLCDC]
	res rLCDC_SPRITE_SIZE, a
	ldh [rLCDC], a
	ld a, $a7
	ldh [hWX], a

	call Pokedex_LoadInversedFont
	ld a, 1
	ldh [hBGMapMode], a
	ld a, [wCurPartySpecies]
	newfarcall PlayDexMonCry
	jp Pokedex_IncrementDexPointer

Pokedex_InitEntryCursor:
	call Pokedex_InitArrowCursor
	ld de, DexEntryScreen_ArrowCursorData + 2
	call Pokedex_GetArrowCursorPos
	ld [hl], '▶'
	ret

Pokedex_UpdateDexEntryScreen:
	ld de, DexEntryScreen_ArrowCursorData
	call Pokedex_MoveArrowCursor
	ld hl, hJoyPressed
	ld a, [hl]
	and PAD_B
	jr nz, .return_to_prev_screen
	vc_hook print_forbid_5
	ld a, [hl]
	and PAD_A
	jr nz, .do_menu_action
	ld a, [hl] ;
	and START ;
	jp nz, Area_Page_map ; .toCry ;
	ld a, [hl]
	and PAD_SELECT ;
	call nz, Pokedex_toggle_shininess_Entry
	call Pokedex_NextOrPreviousDexEntry
	ret nc
	call Pokedex_IncrementDexPointer
	ret

.do_menu_action
	ld a, [wDexArrowCursorPosIndex]
	ld hl, DexEntryScreen_MenuActionJumptable
	call Pokedex_LoadPointer
	jp hl

.return_to_prev_screen
	ld a, [wLastVolume]
	and a
	jr z, .max_volume
	ld a, MAX_VOLUME
	ld [wLastVolume], a
.max_volume
	call MaxVolume
	ld a, [wPrevDexEntryJumptableIndex]
	ld [wJumptableIndex], a
	ret

.toggle_shininess
; toggle the current shininess setting
	ld a, [wPokedexShinyToggle]
	xor 1
	ld [wPokedexShinyToggle], a
	; refresh palettes
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	; play sound based on setting
	ld a, [wPokedexShinyToggle]
	bit 0, a
	ld de, SFX_BUMP
	jr z, .got_sound
	ld de, SFX_SHINE
.got_sound
	call PlaySFX
	jp WaitSFX

Pokedex_Page:
	call Pokedex_GetSelectedMon
	call Pokedex_RememberEntry
	farcall DisplayDexEntry
	ret

Pokedex_toggle_shininess_Entry:
	call Pokedex_toggle_shininess1
; refresh palettes
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout

	; add or remove shiny icon
	hlcoord 8, 1
	ld a, [hl]
	cp "<DEX_⁂>"
	jr z, .shinyicon_set
	ld [hl], "<DEX_⁂>"
	jr .done
.shinyicon_set
	ld [hl], " "
.done	
	call Pokedex_toggle_shininess2
	ret

Pokedex_toggle_shininess_Pics:
	call Pokedex_toggle_shininess1
	; add or remove shiny icon
	hlcoord 3, 11 ; 1, 9 ; 9, 7 ; 0, 9
	ld a, [hl]
	cp "<DEX_⁂>"
	jr z, .shinyicon_set
	ld [hl], "<DEX_⁂>"
	jr .done
.shinyicon_set
	ld [hl], " "
.done	
	call Pokedex_toggle_shininess2
	call Pokedex_RefreshPicsPagePalettes
	ret

Pokedex_RefreshPicsPagePalettes:
; Animated frontpics can leave stale attrs/pixels behind until the pics-page
; palette map and icon palette are both reapplied.
	xor a
	ldh [hBGMapMode], a
	ld a, SCGB_POKEDEX_PICS
	call Pokedex_GetSGBLayout
	xor a
	ldh [hObjectStructIndex], a
	farcall SetDexMonIconColor_SpritePage
	call WaitBGMap
	ret

Pokedex_toggle_shininess1:
; toggle the current shininess setting
	ld hl, wPokedexShinyToggle
	bit 0, [hl]
	jr z, .set
	; already set, so clear it
	res 0, [hl]
	ret
	; jr .update_palettes
.set ; bit is not set, so set it
	set 0, [hl]
	ret
Pokedex_toggle_shininess2:
; play sound based on setting
	ld de, SFX_BUMP
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, .got_sound
	ld de, SFX_SHINE
.got_sound
	call PlaySFX
	call WaitSFX
	ret

Pokedex_ReinitDexEntryScreen:
; Reinitialize the Pokédex entry screen after changing the selected mon.
	call Pokedex_BlackOutBG
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_InitArrowCursor
	call Pokedex_GetSelectedMon
	call Pokedex_RememberEntry

	ld a, [wPokedexEntryType]
	cp DEXENTRY_PICS
	jr c, .not_area
	; find first area entry or none?
	xor a
	ld [wPokedexEntryPageNum], a
	ld a, DEXENTRY_PICS
	ld [wPokedexEntryType], a
	call Area_Page
	jr .cont
.not_area
	ld a, [wPokedexEntryType]
	cp DEXENTRY_PICS
	jr nz, .evo
	xor a
	ld [wPokedexEntryPageNum], a
	call Pics_Page
	jr .cont	
.evo
	ld a, [wPokedexEntryType]
	cp DEXENTRY_EVO
	jr nz, .lore
.evo2
	xor a
	ld [wPokedexEntryPageNum], a
	call Evos_Page
	jr .cont

.lore
	cp DEXENTRY_LORE
	jr nz, .basestats_check
	xor a
	ld [wPokedexEntryPageNum], a
	farcall DisplayDexEntry
	jr .cont
.basestats_check
	; so we can preserve the place for easy swithing when comparing base stats
	; since each mon will have the same number and layout of base stats
	ld a, [wPokedexEntryType]
	cp DEXENTRY_BASESTATS
	jr nz, .moves
	
	; dec page, since it's auto inc'd after printing
	ld a, [wPokedexEntryPageNum]
	dec a
	cp $ff ; were we on the max page? would have page num turned to 0, -1 is $ff	
	jr nz, .basestats
	ld a, POKEDEX_STATSPAGE_MAX_PAGE_NUM - 1 ; 3 for vanilla, 4 for EVs.	
.basestats
	ld [wPokedexEntryPageNum], a
	farcall DisplayDexMonStats
	jr .cont

; if not lore or base stats, it's moves
.moves
	; for moves, we can have different numbers of pages.
	; but we can at least keep them on the first move page of the category they were in
	; roll back category if page is 0
	; since it auto inc's category and xors page num after printing last page of move category
	ld a, [wPokedexEntryPageNum]
	and a
	jr nz, .moves_done
; .rollbackcategory
	ld a, [wPokedexEntryType]
	dec a ; make sure the order of the consts is right!!!
	ld [wPokedexEntryType], a
	cp DEXENTRY_BASESTATS
	jr nz, .moves_done
	; if a is now DEXENTRY_BASESTATS, we know we were in LVLUP moves category
	; meaning, the last actuall printed category was for the last const, DEXENTRY_MTS 
	ld a, DEXENTRY_MTS
	ld [wPokedexEntryType], a
.moves_done
	xor a
	ld [wPokedexEntryPageNum], a
	ld [wPokedexStatus], a ; moves machines index
	farcall DisplayDexMonMoves
.cont
	call Pokedex_LoadSelectedMonTiles
	hlcoord 8, 1
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, .not_shiny
	ld [hl], "<DEX_⁂>"
	jr .shiny_done
.not_shiny
	ld [hl], " "
.shiny_done
	call WaitBGMap
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	ld a, [wCurPartySpecies]
	newfarcall PlayDexMonCry
	ld hl, wJumptableIndex
	dec [hl]
	ld a, [wLastDexMode]
	cp -2
	jp z, Pokedex_Handle_Reinit_Evo
	ret

Pokedex_Handle_Reinit_Evo:
	ld a, [wCurDexMode]
	ld [wLastDexMode], a
	jp Pokedex_IncrementDexPointer
	ret

DexEntryScreen_ArrowCursorData:
	db PAD_RIGHT | PAD_LEFT, 6
	dwcoord 1, 17  ; INFO
	dwcoord 4, 17  ; STAT
	dwcoord 7, 17  ; MOVES
	dwcoord 11, 17 ; AREA
	dwcoord 14, 17 ; EVO
	dwcoord 17, 17 ; PICS

DexEntryScreen_MenuActionJumptable:
	dw Pokedex_Page
	dw BaseStat_Page
	dw Moves_Page
	dw Area_Page
	dw Evos_Page
	dw Pics_Page ; .SpriteAnim

Handle_Button_Banner:
	hlcoord 2, 0
	ld a, [hl]
	cp $41 ; first tile of START > MAP button banner
	ret nz
; overwrite the button banner
	ld a, $48 ; PAD_SELECT 1
	ld [hli], a
	inc a ; $49, PAD_SELECT 2
	ld [hli], a
	inc a ; $4a, PAD_SELECT 3
	ld [hli], a
	ld a, $61 ; SHINY 1
	ld [hli], a
	inc a ; $62, SHINY 2
	ld [hli], a
	ld [hl], $63 ; SHINY 2
	ret

BaseStat_Page:
	call Handle_Button_Banner
	call Pokedex_GetSelectedMon
	farcall DisplayDexMonStats
	ret

Moves_Page:
	call Handle_Button_Banner
	call Pokedex_GetSelectedMon
	farcall DisplayDexMonMoves
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	ld [wTempSpecies], a
	ld [wTempMonSpecies], a
	ret

Area_Page:
	ld a, [wPrevDexEntryJumptableIndex] ; same ram as wStatsScreenFlags
	push af
	call Pokedex_GetSelectedMon
	xor a
	ldh [hBGMapMode], a
	; print button banner based on the current category being displayed
	; only print map banner when you've pressed AREA first
; print map button banner, START > MAP
	; START > $41, $42, $43
	; > MAP $5e, $5f, $60
	hlcoord 2, 0
	ld a, [hl]
	cp $48 ; first tile of PAD_SELECT > SHINY
	jr nz, .button_done
	ld a, $41 ; START #1
	ld [hli], a
	inc a ; $42, START #2
	ld [hli], a
	inc a ; $43, START #3
	ld [hli], a
	ld a, $5e ; MAP #1
	ld [hli], a
	inc a ; $5f, MAP #2
	ld [hli], a
	ld [hl], $60 ; MAP #3
.button_done	
	farcall Pokedex_DetailedArea
	call WaitBGMap
	pop af
	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
	ret

Area_Page_map:
	ld a, [wPrevDexEntryJumptableIndex] ; same ram as wStatsScreenFlags
	push af
	call LoadTilemapToTempTilemap
	call Pokedex_BlackOutBG
	xor a
	ldh [hSCX], a
	call DelayFrame
	ld a, $7
	ldh [hWX], a
	ld a, $90
	ldh [hWY], a
	call Pokedex_GetSelectedMon
	ld a, [wDexCurLocation]
	ld e, a
	predef Pokedex_GetArea
	call Pokedex_BlackOutBG
	call Pokedex_LoadGFX
	call DelayFrame
	xor a
	ldh [hBGMapMode], a
	ld a, $90
	ldh [hWY], a
	ld a, POKEDEX_SCX
	ldh [hSCX], a
	call DelayFrame
	call Pokedex_RedisplayDexEntry
	call Pokedex_LoadSelectedMonTiles
	call WaitBGMap
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	pop af
	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
	ret

Evos_Page:
	ld a, [wPrevDexEntryJumptableIndex] ; same ram as wStatsScreenFlags
	ld b, a
	ld a, [wPokedexEntryType]
	ld c, a
	ld a, [wPokedexEntryPageNum]
	ld d, a
	push bc
	push de

	xor a
	ld [wStatsScreenFlags], a
	ld a, [wLastDexMode]
	cp -1
	jr z, .handle_recursed
	cp -2
	jr z, .skip
	ld a, [wCurDexMode]
	ld [wLastDexMode], a
	jr .skip
.handle_recursed
	ld a, -2
	ld [wLastDexMode], a
.skip
	call LoadTilemapToTempTilemap
	call Pokedex_BlackOutBG
	xor a
	ldh [hBGMapMode], a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	hlcoord 0, 0
	lb bc, SCREEN_HEIGHT, SCREEN_WIDTH
	call ClearBox
	call WaitBGMap
	xor a
	ldh [hBGMapMode], a
	farcall HDMATransferTilemapToWRAMBank3
	
	ld a, $1
	ldh [rVBK], a
	ld de, Pokedex_ExtraTiles ; tile 19
	ld hl, vTiles2 tile $62
	lb bc, BANK(Pokedex_ExtraTiles), 31 ; 30 ; 10
	call Request2bpp

	call Pokedex_LoadInversedFont
	ld a, $0
	ldh [rVBK], a
	call DelayFrame
	
	ld a, SCGB_POKEDEX_EVO
	call Pokedex_GetSGBLayout
.nextpage_jump
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	push af
	farcall DisplayDexMonEvos
	call WaitBGMap
	pop af
	ld [wCurPartySpecies], a 
	ld [wTempSpecies], a
	ld [wCurSpecies], a
	ld [wTempMonSpecies], a
	ld a, DEXENTRY_EVO
	ld [wPokedexEntryType], a
.evopage_loop
	callfar PlaySpriteAnimations
	call JoyTextDelay
	ld hl, hJoyPressed
	ld a, [hl]
	bit B_BUTTON_F, a
	jr nz, .evo_exit
	ld a, [wStatsScreenFlags] ; page/continue evo line flag
	and a
	jr z, .no_second_page
	ld hl, hJoyPressed
	ld a, [hl]
	bit A_BUTTON_F, a
	jp nz, .right_dpad
	ld hl, hJoyLast
	ld a, [hl]
	and PAD_RIGHT
	jp nz, .right_dpad
	ld a, [hl]
.no_second_page
	ld hl, hJoyLast
	ld a, [hl]
	and PAD_UP
	jr nz, .up_or_down_pressed
	ld a, [hl]
	and PAD_DOWN
	jr nz, .up_or_down_pressed
	call DelayFrame
	jr .evopage_loop
.up_or_down_pressed
	call Pokedex_NextOrPreviousDexEntry
	jr nc, .evopage_loop
	ld a, -1
	ld [wLastDexMode], a
.evo_exit
	call Pokedex_BlackOutBG
	call DelayFrame
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call Pokedex_LoadPageNums
	ld a, $90
	ldh [hWY], a
	ld a, POKEDEX_SCX
	ldh [hSCX], a
	farcall DrawDexEntryScreenRightEdge
	call DelayFrame
	call Pokedex_RedisplayDexEntry
	call Pokedex_LoadSelectedMonTiles
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	pop de
	pop bc
	ld a, b
	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
	ld a, c
	ld [wPokedexEntryType], a
	ld a, d
	ld [wPokedexEntryPageNum], a
	ld a, [wLastDexMode]
	cp -1
	jp z, Evos_Page
	cp -2
	jp z, Pokedex_ReinitDexEntryScreen

	hlcoord 8, 1
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, .not_shiny
	ld [hl], "<DEX_⁂>"
	jr .shiny_done
.not_shiny
	ld [hl], " "
.shiny_done	
	call WaitBGMap
	ret

.right_dpad
	ld a, [wCurDamage + 1]
	cp -1
	jp nz, .inc_evopage; .nextpage_jump
	xor a
	ld [wCurDamage], a
	jp .nextpage_jump
.inc_evopage
	ld a, [wCurDamage]
	inc a
	ld [wCurDamage], a
	jp .nextpage_jump

; SpriteAnim:
Pics_Page:
	ld a, [wPrevDexEntryJumptableIndex] ; same ram as wStatsScreenFlags
	ld b, a
	ld a, [wPokedexEntryType]
	ld c, a
	ld a, [wPokedexEntryPageNum]
	ld d, a
	push bc
	push de
	ld a, [wLastDexMode]
	cp -1
	jr z, .handle_recursed
	cp -2
	jr z, .skip
	ld a, [wCurDexMode]
	ld [wLastDexMode], a
	jr .skip
.handle_recursed
	ld a, -2
	ld [wLastDexMode], a
.skip
	call LoadTilemapToTempTilemap
	hlcoord 0, 0
	lb bc, SCREEN_HEIGHT, SCREEN_WIDTH
	call ClearBox	
	call Pokedex_BlackOutBG
	farcall HDMATransferTilemapToWRAMBank3	
	call ClearSprites
	call DisableSpriteUpdates
	callfar ClearSpriteAnims2
	xor a
	ldh [hBGMapMode], a
	ldh [hSCX], a
	ld a, $7
	ldh [hWX], a
	ld a, $90
	ldh [hWY], a

IF USING_INCREASED_SPRITE_ANIMATION == FALSE
	ld a, $1
	ldh [rVBK], a ; Switch to VRAM 1

; Load skinny side color border
	ld de, Pokedex_ExtraTiles tile 37
	ld hl, vTiles2 tile $7e ; same as EVO page
	lb bc, BANK(Pokedex_ExtraTiles), 1
	call Request2bpp
	ld de, Pokedex_ExtraTiles tile 19
	ld hl, vTiles2 tile $6e
	lb bc, BANK(Pokedex_ExtraTiles), 2
	call Request2bpp	

; 1x1 inner corner and x1 white + x1 black vertical + horiz line
	ld de, Pokedex_ExtraTiles tile 21
	ld hl, vTiles2 tile $70
	lb bc, BANK(Pokedex_ExtraTiles), 8
	call Request2bpp
	
	ld a, $0
	ldh [rVBK], a
ENDC

	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	ld [wTempSpecies], a
	ld [wTempMonSpecies], a
	newfarcall GetDexBaseData
	call Pokedex_GetSelectedMon

	hlcoord 0, 0
	lb bc, SCREEN_HEIGHT, SCREEN_WIDTH
	call ClearBox	

	hlcoord 6, 11 ; 2, 11 ; 1, 9
	newfarcall GetDexPokemonName
	call PlaceString
	xor a
	ld [wStatsScreenFlags], a
	farcall Pokedex_PlaceAnimatedFrontpic
	farcall Pokedex_PlaceBackPic
	farcall Dex_Pics_DrawBorder	
	call WaitBGMap
	farcall Pokedex_place_Mon_Icon
	callfar PlaySpriteAnimations
	farcall Pokedex_PlaceAnimatedFrontpic
	; Apply the pics-page attrmap after the final frontpic/icon setup so the
	; 7x7 frontpic box keeps its VRAM bank 1 attrs from the first visible frame.
	ld a, SCGB_POKEDEX_PICS
	call Pokedex_GetSGBLayout
	call WaitBGMap

.spritepage_loop
	callfar PlaySpriteAnimations
	call JoyTextDelay
	ld hl, hJoyPressed
	ld a, [hl]
	and PAD_SELECT ; toggle shininess
	jp nz, .toggle_shininess
	ld a, [hl]
	and START
	jp nz, .play_cry
	ld a, [hl]
	bit B_BUTTON_F, a
	jr nz, .sprite_b
	ld hl, hJoyLast
	ld a, [hl]
	and PAD_UP
	jr nz, .up_or_down_pressed
	ld a, [hl]
	and PAD_DOWN
	jr nz, .up_or_down_pressed
	call DelayFrame
	jr .spritepage_loop
.up_or_down_pressed
 	call Pokedex_NextOrPreviousDexEntry
	jr nc, .spritepage_loop
	ld a, -1
	ld [wLastDexMode], a
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	pop de
	pop bc
	ld a, b
	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
	ld a, c
	ld [wPokedexEntryType], a
	ld a, d
	ld [wPokedexEntryPageNum], a
	jp Pics_Page
.sprite_b
	call Pokedex_BlackOutBG
	call DelayFrame
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call Pokedex_LoadPageNums
	ld a, $90
	ldh [hWY], a
	ld a, POKEDEX_SCX
	ldh [hSCX], a
	farcall DrawDexEntryScreenRightEdge
	call DelayFrame
	call Pokedex_RedisplayDexEntry
	call Pokedex_LoadSelectedMonTiles
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	pop de
	pop bc
	ld a, b
	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
	ld a, c
	ld [wPokedexEntryType], a
	ld a, d
	ld [wPokedexEntryPageNum], a
	ld a, [wLastDexMode]
	cp -2
	jp z, Pokedex_ReinitDexEntryScreen
	hlcoord 8, 1
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, .not_shiny
	ld [hl], "<DEX_⁂>"
	jr .shiny_done
.not_shiny
	ld [hl], " "
.shiny_done	
	call WaitBGMap
	ret
.play_cry
	call .toCry
	jp .spritepage_loop
.toggle_shininess:
	call Pokedex_toggle_shininess_Pics
	jp .spritepage_loop

.toCry:
	call Pokedex_GetSelectedMon
	ld a, [wTempSpecies]
	newfarjp PlayDexMonCry

Pokedex_RedisplayDexEntry:
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_GetSelectedMon
	call SafeLoadTempTilemapToTilemap
	ret

Pokedex_InitOptionScreen:
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call Pokedex_DrawOptionScreenBG
	call Pokedex_InitArrowCursor
	ld [wDexArrowCursorPosIndex], a
	call Pokedex_DisplayModeDescription
	call WaitBGMap
	ld a, SCGB_POKEDEX_SEARCH_OPTION
	call Pokedex_GetSGBLayout
	call Pokedex_IncrementDexPointer
	ret

Pokedex_UpdateOptionScreen:
	ld a, [wUnlockedUnownMode]
	and a
	jr nz, .okay
	ld de, .NoUnownModeArrowCursorData
	jr .okay2
.okay
	ld de, .ArrowCursorData
.okay2
	call Pokedex_MoveArrowCursor
	call c, Pokedex_DisplayModeDescription
	ld hl, hJoyPressed
	ld a, [hl]
	and PAD_SELECT | PAD_B
	jr nz, .return_to_main_screen
	ld a, [hl]
	and PAD_A
	jr nz, .do_menu_action
	ret

.do_menu_action
	ld a, [wDexArrowCursorPosIndex]
	ld hl, .MenuActionJumptable
	call Pokedex_LoadPointer
	jp hl

.return_to_main_screen
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

.NoUnownModeArrowCursorData:
	db PAD_UP | PAD_DOWN, 4
	dwcoord 2,  3 ; COLOR
	dwcoord 2,  4 ; ABC
	dwcoord 2,  5 ; NEW
	dwcoord 2,  6 ; OLD

.ArrowCursorData:
	db PAD_UP | PAD_DOWN, 5
	dwcoord 2,  3 ; COLOR
	dwcoord 2,  4 ; ABC
	dwcoord 2,  5 ; NEW
	dwcoord 2,  6 ; OLD
	dwcoord 2,  7 ; UNOWN

.MenuActionJumptable:
	dw .MenuAction_ColorOption
	dw .MenuAction_ABCMode
	dw .MenuAction_NewMode
	dw .MenuAction_OldMode
	dw .MenuAction_UnownMode

.MenuAction_NewMode:
	ld b, DEXMODE_NEW
	jr .ChangeMode

.MenuAction_OldMode:
	ld b, DEXMODE_OLD
	jr .ChangeMode

.MenuAction_ABCMode:
	ld b, DEXMODE_ABC

.ChangeMode:
	ld a, [wCurDexMode]
	cp b
	jr z, .skip_changing_mode ; Skip if new mode is same as current.

	ld a, b
	ld [wCurDexMode], a
	call Pokedex_OrderMonsByMode
	call Pokedex_DisplayChangingModesMessage
	xor a
	ld [wDexListingScrollOffset], a
	ld [wDexListingScrollOffset + 1], a
	ld [wDexListingCursor], a
	call Pokedex_InitCursorPosition

.skip_changing_mode
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

.MenuAction_ColorOption
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_COLOR_OPTION
	ld [wJumptableIndex], a
	ret

.MenuAction_UnownMode:
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_UNOWN_MODE
	ld [wJumptableIndex], a
	ret

Pokedex_InitSearchScreen:
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call Pokedex_DrawSearchScreenBG
	call Pokedex_InitArrowCursor
	ld a, NORMAL + 1
	ld [wDexSearchMonType1], a
	xor a
	ld [wDexSearchMonType2], a
	call Pokedex_PlaceSearchScreenTypeStrings
	ld [wDexConvertedMonType], a
	call WaitBGMap
	ld a, SCGB_POKEDEX_SEARCH_OPTION
	call Pokedex_GetSGBLayout
	call Pokedex_IncrementDexPointer
	ret

Pokedex_UpdateSearchScreen:
	ld de, .ArrowCursorData
	call Pokedex_MoveArrowCursor
	call Pokedex_UpdateSearchMonType
	call c, Pokedex_PlaceSearchScreenTypeStrings
	ld hl, hJoyPressed
	ld a, [hl]
	and PAD_START | PAD_B
	jr nz, .cancel
	ld a, [hl]
	and PAD_A
	jr nz, .do_menu_action
	ret

.do_menu_action
	ld a, [wDexArrowCursorPosIndex]
	ld hl, .MenuActionJumptable
	call Pokedex_LoadPointer
	jp hl

.cancel
	xor a
	ld [wDexConvertedMonType], a
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

.ArrowCursorData:
	db PAD_UP | PAD_DOWN, 5
	dwcoord 2, 4  ; AREA SEARCH
	dwcoord 2, 7  ; TYPE 1
	dwcoord 2, 9  ; TYPE 2
	dwcoord 2, 12 ; TYPE SEARCH
	dwcoord 2, 14 ; CANCEL

.MenuActionJumptable:
	dw .MenuAction_CurrentAreaSearch
	dw .MenuAction_MonSearchType
	dw .MenuAction_MonSearchType
	dw .MenuAction_BeginSearch
	dw .MenuAction_Cancel

.MenuAction_MonSearchType:
	call Pokedex_NextSearchMonType
	call Pokedex_PlaceSearchScreenTypeStrings
	ret

.MenuAction_BeginSearch:
	ld a, DEXSEARCH_SOURCE_TYPE
	ld [wDexConvertedMonType], a
	call Pokedex_SearchForMons
	ld a, [wDexSearchResultCount + 1]
	ld hl, wDexSearchResultCount
	or [hl]
	jr nz, .show_search_results

; No mon with matching types was found.
	call Pokedex_OrderMonsByMode
	call Pokedex_DisplayTypeNotFoundMessage
	xor a
	ldh [hBGMapMode], a
	call Pokedex_DrawSearchScreenBG
	call Pokedex_InitArrowCursor
	call Pokedex_PlaceSearchScreenTypeStrings
	call WaitBGMap
	ret

.MenuAction_CurrentAreaSearch:
	call Pokedex_SearchCurrentAreaMons
	ld a, DEXSEARCH_SOURCE_CURRENT_AREA
	ld [wDexConvertedMonType], a
	ld a, [wDexSearchResultCount + 1]
	ld hl, wDexSearchResultCount
	or [hl]
	jr nz, .show_search_results
	call Pokedex_OrderMonsByMode
	call Pokedex_DisplayCurrentAreaNotFoundMessage
	xor a
	ldh [hBGMapMode], a
	call Pokedex_DrawSearchScreenBG
	call Pokedex_InitArrowCursor
	call Pokedex_PlaceSearchScreenTypeStrings
	call WaitBGMap
	ret

.show_search_results
	call DexSearchResultCount
	call StoreDexListingEnd
	ld a, [wDexListingScrollOffset]
	ld [wDexListingScrollOffsetBackup], a
	ld a, [wDexListingScrollOffset + 1]
	ld [wDexListingScrollOffsetBackup + 1], a
	ld a, [wDexListingCursor]
	ld [wDexListingCursorBackup], a
	ld a, [wPrevDexEntry]
	ld [wPrevDexEntryBackup], a
	ld a, [wPrevDexEntryHigh]
	ld [wDexPrevEntryHighBackup], a
	xor a
	ld [wDexListingScrollOffset], a
	ld [wDexListingScrollOffset + 1], a
	ld [wDexListingCursor], a
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_SEARCH_RESULTS_SCR
	ld [wJumptableIndex], a
	ret

.MenuAction_Cancel:
	xor a
	ld [wDexConvertedMonType], a
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

Pokedex_InitSearchResultsScreen:
	xor a
	ldh [hBGMapMode], a
	xor a
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_AREA
	call ByteFill
	call Pokedex_SetBGMapMode4
	call Pokedex_ResetBGMapMode
	call Pokedex_PrepSearchResultsWindowText
	farcall DrawPokedexSearchResultsWindow
	call Pokedex_PlaceSearchResultsTypeStrings
	ld a, 4
	ld [wDexListingHeight], a
	call Pokedex_PrintListing
	call Pokedex_SetBGMapMode3
	call Pokedex_ResetBGMapMode
	call Pokedex_DrawSearchResultsScreenBG
	ld a, POKEDEX_SCX
	ldh [hSCX], a
	ld a, $4a
	ldh [hWX], a
	xor a
	ldh [hWY], a
	call WaitBGMap
	call Pokedex_ResetBGMapMode
	farcall DrawPokedexSearchResultsWindow
	call Pokedex_PlaceSearchResultsTypeStrings
	call Pokedex_UpdateSearchResultsCursorOAM
	call Pokedex_LoadMainScreenPreviewPalette
	call Pokedex_IncrementDexPointer
	ret

Pokedex_UpdateSearchResultsScreen:
	ld hl, hJoyPressed
	ld a, [hl]
	and PAD_B
	jr nz, .return_to_search_screen
	ld a, [hl]
	and PAD_A
	jr nz, .go_to_dex_entry
	call Pokedex_ListingHandleDPadInput
	ret nc
	call Pokedex_LoadMainScreenPreviewPalette
	call Pokedex_UpdateSearchResultsCursorOAM
	xor a
	ldh [hBGMapMode], a
	call Pokedex_PrintListing
	call Pokedex_SetBGMapMode3
	call Pokedex_ResetBGMapMode
	ret

.go_to_dex_entry
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	call Pokedex_CheckSeen
	ret z
	ld a, DEXSTATE_DEX_ENTRY_SCR
	ld [wJumptableIndex], a
	ld a, DEXSTATE_SEARCH_RESULTS_SCR
	ld [wPrevDexEntryJumptableIndex], a
	ret

.return_to_search_screen
	ld a, [wDexListingScrollOffsetBackup]
	ld [wDexListingScrollOffset], a
	ld a, [wDexListingScrollOffsetBackup + 1]
	ld [wDexListingScrollOffset + 1], a
	ld a, [wDexListingCursorBackup]
	ld [wDexListingCursor], a
	ld a, [wPrevDexEntryBackup]
	ld [wPrevDexEntry], a
	ld a, [wDexPrevEntryHighBackup]
	ld [wPrevDexEntryHigh], a
	call Pokedex_BlackOutBG
	call ClearSprites
	call Pokedex_OrderMonsByMode
	xor a
	ld [wDexConvertedMonType], a
	ld a, DEXSTATE_SEARCH_SCR
	ld [wJumptableIndex], a
	xor a
	ldh [hSCX], a
	ld a, $a7
	ldh [hWX], a
	ret

Pokedex_InitUnownMode:
	call Pokedex_LoadUnownFont
	call Pokedex_DrawUnownModeBG
	xor a
	ld [wDexCurUnownIndex], a
	call Pokedex_LoadUnownFrontpicTiles
	call Pokedex_UnownModePlaceCursor
	farcall PrintUnownWord
	call WaitBGMap
	ld a, SCGB_POKEDEX_UNOWN_MODE
	call Pokedex_GetSGBLayout
	call Pokedex_IncrementDexPointer
	ret

Pokedex_UpdateUnownMode:
	ld hl, hJoyPressed
	ld a, [hl]
	and PAD_A | PAD_B
	jr nz, .a_b
	call Pokedex_UnownModeHandleDPadInput
	ret

.a_b
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_OPTION_SCR
	ld [wJumptableIndex], a
	call DelayFrame
	call Pokedex_CheckSGB
IF USE_COMPRESSED_POKEDEX_GFX == TRUE
	jr nz, .decompress
ELSE
	jp nz, Pokedex_LoadGFX
ENDC	
	farcall LoadSGBPokedexGFX2
IF USE_COMPRESSED_POKEDEX_GFX == TRUE
	jr .done

.decompress
	ld hl, PokedexLZ
	ld de, vTiles2 tile $31
	lb bc, BANK(PokedexLZ), 58
	call DecompressRequest2bpp
.done
ENDC
	ret

Pokedex_UnownModeHandleDPadInput:
	ld hl, hJoyLast
	ld a, [hl]
	and PAD_RIGHT
	jr nz, .right
	ld a, [hl]
	and PAD_LEFT
	jr nz, .left
	ret

.right
	ld a, [wDexUnownCount]
	ld e, a
	ld hl, wDexCurUnownIndex
	ld a, [hl]
	inc a
	cp e
	ret nc
	ld a, [hl]
	inc [hl]
	jr .update

.left
	ld hl, wDexCurUnownIndex
	ld a, [hl]
	and a
	ret z
	ld a, [hl]
	dec [hl]

.update
	push af
	xor a
	ldh [hBGMapMode], a
	pop af
	call Pokedex_UnownModeEraseCursor
	call Pokedex_LoadUnownFrontpicTiles
	call Pokedex_UnownModePlaceCursor
	farcall PrintUnownWord
	ld a, $1
	ldh [hBGMapMode], a
	call DelayFrame
	call DelayFrame
	ret

Pokedex_UnownModeEraseCursor:
	ld c, ' '
	jr Pokedex_UnownModeUpdateCursorGfx

Pokedex_UnownModePlaceCursor:
	ld a, [wDexCurUnownIndex]
	ld c, FIRST_UNOWN_CHAR + NUM_UNOWN ; diamond cursor

Pokedex_UnownModeUpdateCursorGfx:
	ld e, a
	ld d, 0
	ld hl, UnownModeLetterAndCursorCoords + 2
rept 4
	add hl, de
endr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld [hl], c
	ret

Pokedex_NextOrPreviousDexEntry:
	ldh a, [hJoyLast]
	and PAD_UP | PAD_DOWN
	ret z
	ld d, a
	newfarcall DexListingIndex
.loop
	bit B_PAD_UP, d
	jr z, .down
	ld a, h
	or l
	jr z, .no_change
	dec hl
	jr .check
.down
	inc hl
.check
	newfarcall DexReadVisibleEntry
	and a
	jr z, .no_change
	call Pokedex_UseOrderEntry
	call Pokedex_CheckSeen
	jr z, .loop
	newfarcall DexSetListingIndex
	scf
	ret
.no_change
	call Pokedex_GetSelectedMon
	and a
	ret

Pokedex_ListingHandleDPadInput:
	newfarcall DexListingIndex
	push hl
	ldh a, [hJoyLast]
	and PAD_CTRL_PAD
	jr z, .unchanged
	ld b, a
	ld c, 1
	and PAD_LEFT | PAD_RIGHT
	jr z, .step
	ld a, [wDexListingHeight]
	ld c, a
.step
	bit B_PAD_UP, b
	jr nz, .up
	bit B_PAD_LEFT, b
	jr nz, .up
	ld b, 0
	add hl, bc
	newfarcall DexClampIndex
	jr .compare
.up
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc 0
	ld h, a
	jr nc, .compare
	ld hl, 0
.compare
	pop de
	ld a, h
	cp d
	jr nz, .changed
	ld a, l
	cp e
	ret z
.changed
	newfarcall DexSetListingIndex
	scf
	ret
.unchanged
	pop hl
	and a
	ret

Pokedex_FillColumn:
; Fills a column starting at hl, going downwards.
; b is the height of the column, and a is the tile it's filled with.
	push de
	ld de, SCREEN_WIDTH
.loop
	ld [hl], a
	add hl, de
	dec b
	jr nz, .loop
	pop de
	ret

Pokedex_DrawDexEntryScreenBG:
	hlcoord 0, 0
	lb bc, 15, 18
	call Pokedex_PlaceBorder
	hlcoord 19, 0
	ld [hl], $34
	hlcoord 19, 1
	ld a, ' '
	ld b, 15
	call Pokedex_FillColumn
	ld [hl], $39

; PAD_SELECT > SHINY, START > MAP
	; PAD_SELECT > $48, $49, $4a
	; > SHINY $61-63
	hlcoord	1, 0
	ld [hl], $57 ; new curved text border, left
	inc hl
	ld a, $48 ; PAD_SELECT 1
	ld [hli], a
	inc a ; $49, PAD_SELECT 2
	ld [hli], a
	inc a ; $4a, PAD_SELECT 3
	ld [hli], a
	ld a, $61 ; SHINY 1
	ld [hli], a
	inc a ; $62, SHINY 2
	ld [hli], a
	inc a ; $63, SHINY 2
	ld [hli], a
	ld [hl], $58 ; new curved text border, right
; clear the row for bottom menu
	hlcoord 1, 17
	ld bc, 18
	ld a, ' '
	call ByteFill
	ld c, 4
	call DelayFrames
; erase the bottom half of screen where info will go
	lb bc, 8, SCREEN_WIDTH - 1 ; 8 tiles high, 19 tiles wide
	hlcoord 1, 8 
	call ClearBox
; horizonal skinny line ending in the page num tab
	hlcoord 1, 8
	ld bc, 19
	ld a, $55
	call ByteFill
; plain horizontal line
	hlcoord 8, 5
	ld a, $4e ; VRAM 1
	ld bc, 12
	call ByteFill
; place species name
	ld a, [wTempSpecies]
	ld [wCurSpecies], a
	farcall DisplayDexMonType_CustomGFX
	newfarcall GetDexPokemonName
	hlcoord 9, 3
	call PlaceString ; mon species	
; .print_dex_num ; Print dex number
	hlcoord 10, 1
	ld a, $5c ; No
	ld [hli], a
	ld a, $e8 ; .
	ld [hli], a
	push hl
	ld a, [wTempSpecies]
	newfarcall DexNumberForDisplay
	ld a, b
	ld [wStringBuffer5], a
	ld a, c
	ld [wStringBuffer5 + 1], a
	pop hl
	ld de, wStringBuffer5
	lb bc, PRINTNUM_LEADINGZEROS | 2, 3
	call PrintNum
; up/down arrow indicators
	hlcoord 19, 0
	ld [hl], $3f
	hlcoord 19, 16
	ld [hl], $40
; place bottom row menu
	hlcoord 0, 17
	ld de, .MenuItems
	call Pokedex_PlaceString
	call Pokedex_PlaceFrontpicTopLeftCorner
; Check to see if we caught it.  Get out of here if we haven't.
	call Pokedex_CheckCaught
	ret z
; place Caught ball icon
	hlcoord 16, 1
	ld [hl], $4f ; pokeball icon
	ret
.MenuItems:
	db $3b, " ", $79, $7a, " ", \ ; INFO
		$71, $72, " ", \ ; STATS
		$74, $75, $76, " ", \ ; MOVES
		$77, $78, " ", \ ; AREA
		$7d, $7e, \ ; EVO
		$31, $7b, $7c, -1 ; PICS

Pokedex_LoadTextboxSpaceGFX:
	nop
	push hl
	push de
	push bc
	push af
	call DelayFrame
	ldh a, [rVBK]
	push af
	ld a, $1
	ldh [rVBK], a
	ld de, TextboxSpaceGFX
	lb bc, BANK(TextboxSpaceGFX), 1
	ld hl, vTiles2 tile " "
	call Get2bpp
	pop af
	ldh [rVBK], a
	pop af
	pop bc
	pop de
	pop hl
	ret

Pokedex_DrawOptionScreenBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 0, 2
	lb bc, 8, 18
	call Pokedex_PlaceBorder
	hlcoord 0, 12
	lb bc, 4, 18
	call Pokedex_PlaceBorder
	hlcoord 0, 1
	ld de, .Title
	call Pokedex_PlaceString
	hlcoord 3, 3
	ld de, .Color
	call PlaceString	
	hlcoord 3, 4	
	ld de, .AtoZMode
	call PlaceString
	hlcoord 3, 5
	ld de, .NewMode
	call PlaceString
	hlcoord 3, 6
	ld de, .OldMode
	call PlaceString
	ld a, [wUnlockedUnownMode]
	and a
	ret z
	hlcoord 3, 7
	ld de, .UnownMode
	call PlaceString
	ret

.Title:
	db $3b, " Option ", $3c, -1

.NewMode:
	db "New #dex Mode@"

.OldMode:
	db "Old #dex Mode@"

.AtoZMode:
	db "A to Z Mode@"


.Color:
	db "#dex Colour@"

.UnownMode:
	db "Unown Mode@"

Pokedex_DrawColorScreenBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 0, 2
	lb bc, 14, 18
	call Pokedex_PlaceBorder
	hlcoord 0, 1
	ld de, .Title
	call Pokedex_PlaceString
	hlcoord 3, 3
	ld de, .Green
	call Pokedex_PlaceString	
	hlcoord 3, 4
	ld de, .Blue
	call Pokedex_PlaceString
	hlcoord 3, 5
	ld de, .Red
	call Pokedex_PlaceString
	hlcoord 3, 6
	ld de, .Purple
	call Pokedex_PlaceString
	hlcoord 3, 7
	ld de, .Brown
	call Pokedex_PlaceString
	hlcoord 3, 8
	ld de, .Pink
	call Pokedex_PlaceString
	hlcoord 3, 9
	ld de, .Yellow
	call Pokedex_PlaceString
	hlcoord 3, 10
	ld de, .Cyan
	call Pokedex_PlaceString
	hlcoord 3, 11
	ld de, .Gray
	jp Pokedex_PlaceString
	hlcoord 3, 12
	ld de, .Mewtwo
	jp Pokedex_PlaceString

 .Title:
	db $3b, " Colours ", $3c, -1

 .Red
	db "Red    ", $4f, -1
	
 .Blue
	db "Blue   ", $4f, -1

 .Purple
	db "Purple ", $4f, -1

 .Brown
	db "Brown  ", $4f, -1

 .Green
	db "Green  ", $4f, -1
	
 .Pink
	db "Pink   ", $4f, -1
	
 .Yellow
	db "Yellow ", $4f, -1
	
 .Cyan
	db "Cyan   ", $4f, -1
	
 .Gray
	db "Gray   ", $4f, -1
	
 .Mewtwo
 	db "Mewtwo ", $4f, -1

 Pokedex_UpdateColorOption:
	ld de, .ArrowCursorData
	call Pokedex_MoveArrowCursor
	ld hl, hJoyPressed
	ld a, [hl]
	and PAD_SELECT | PAD_B
	jr nz, .return_to_main_screen
	ld a, [hl]
	and PAD_A
	jr nz, .do_menu_action
	ret
	
 .ArrowCursorData:
	db PAD_UP | PAD_DOWN, 9
	dwcoord 2,  3  ; Green
	dwcoord 2,  4  ; Blue
	dwcoord 2,  5  ; Red
	dwcoord 2,  6  ; Purple
	dwcoord 2,  7  ; Brown
	dwcoord 2,  8  ; Pink
	dwcoord 2,  9  ; Yellow	
	dwcoord 2,  10 ; Cyan
	dwcoord 2,  11 ; Gray
	dwcoord 2,  12 ; Mewtwo - this doesn't work so isn't displayed
	
 .do_menu_action
	ld a, [wDexArrowCursorPosIndex]
	ld hl, .MenuActionJumptable
	call Pokedex_LoadPointer
	jp hl
	
 .return_to_main_screen
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_OPTION_SCR ; go back to options menu after selecting the color
	; ld a, DEXSTATE_MAIN_SCR ; do not go back to options menu, go to main screen
	ld [wJumptableIndex], a
	ret

 .MenuActionJumptable:
	dw .MenuAction_Green
	dw .MenuAction_Blue
	dw .MenuAction_Red
	dw .MenuAction_Purple
	dw .MenuAction_Brown
	dw .MenuAction_Pink
	dw .MenuAction_Yellow
	dw .MenuAction_Cyan
	dw .MenuAction_Gray
	dw .MenuAction_Mewtwo
	
 .MenuAction_Red
	ld b, DEXCOLOR_RED
	jr .ChangeColor
	
 .MenuAction_Blue
	ld b, DEXCOLOR_BLUE
	jr .ChangeColor

 .MenuAction_Purple
	ld b, DEXCOLOR_PURPLE
	jr .ChangeColor
	
 .MenuAction_Brown
	ld b, DEXCOLOR_BROWN
	jr .ChangeColor

 .MenuAction_Green
	ld b, DEXCOLOR_GREEN
	jr .ChangeColor

 .MenuAction_Pink
	ld b, DEXCOLOR_PINK
	jr .ChangeColor
	
 .MenuAction_Yellow
	ld b, DEXCOLOR_YELLOW
	jr .ChangeColor
	
 .MenuAction_Cyan
	ld b, DEXCOLOR_CYAN
	jr .ChangeColor	
	
 .MenuAction_Gray
	ld b, DEXCOLOR_GRAY
	jr .ChangeColor	

  .MenuAction_Mewtwo
 	ld b, DEXCOLOR_MEWTWO
	
 .ChangeColor:
	ld a, [wCurPokedexColor]
	cp b
	jr z, .skip_changing_color

	ld a, b
	ld [wCurPokedexColor], a
	
 .skip_changing_color
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_COLOR_OPTION
	ld [wJumptableIndex], a
	ret
Pokedex_DrawSearchScreenBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 0, 2
	lb bc, 14, 18
	call Pokedex_PlaceBorder
	hlcoord 0, 1
	ld de, .Title
	call Pokedex_PlaceString
	hlcoord 8, 7
	ld de, .TypeLeftRightArrows
	call Pokedex_PlaceString
	hlcoord 8, 9
	ld de, .TypeLeftRightArrows
	call Pokedex_PlaceString
	hlcoord 3, 7
	ld de, .Types
	call PlaceString
	hlcoord 3, 4
	ld de, .AreaSearch
	call PlaceString
	hlcoord 3, 12
	ld de, .TypeSearch
	call PlaceString
	hlcoord 3, 14
	ld de, .Cancel
	call PlaceString
	ret

.Title:
	db $3b, " Search ", $3c, -1

.TypeLeftRightArrows:
	db $3d, "        ", $3e, -1

.Types:
	db   "Type1"
	next "Type2"
	db   "@"

.AreaSearch:
	db "Area Search@"

.TypeSearch:
	db "Type Search@"

.Cancel:
	db "Cancel@"

Pokedex_DrawSearchResultsScreenBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 0, 0
	lb bc, 7, 7
	call Pokedex_PlaceBorder
	hlcoord 0, 11
	lb bc, 5, 18
	call Pokedex_PlaceBorder
	hlcoord 1, 12
	ld de, .BottomWindowText
	call PlaceString
	ld a, [wDexConvertedMonType]
	cp DEXSEARCH_SOURCE_CURRENT_AREA
	jr nz, .print_count
	call Pokedex_GetLandmark
	ld a, [wDexCurLocation]
	ld e, a
	farcall GetLandmarkName
	hlcoord 1, 12
	ld bc, 18
	ld a, " "
	call ByteFill
	hlcoord 1, 12
	ld de, wStringBuffer1
	call PlaceString
	hlcoord 1, 13
	ld bc, 18
	ld a, " "
	call ByteFill
	hlcoord 1, 14
	ld de, .AreaTimeLabel
	call PlaceString
.print_count
	ld de, wDexSearchResultCount
	hlcoord 1, 16
	lb bc, 1, 3
	call PrintNum
	hlcoord 8, 0
	ld [hl], $59
	hlcoord 8, 1
	ld b, 7
	ld a, $5a
	call Pokedex_FillColumn
	hlcoord 8, 8
	ld [hl], $53
	hlcoord 8, 9
	ld [hl], $69
	hlcoord 8, 10
	ld [hl], $6a
	call Pokedex_PlaceFrontpicTopLeftCorner
	ret

.BottomWindowText:
	db   "Search Results"
	next "  Type"
	next "    Found"
	db   "@"

.AreaTimeLabel:
	db "  Time@"

Pokedex_SearchResultsTime_Morn:
	db "Morn@"

Pokedex_SearchResultsTime_Day:
	db "Day@"

Pokedex_SearchResultsTime_Night:
	db "Night@"

Pokedex_PlaceSearchResultsTypeStrings:
	hlcoord 0, 14
	lb bc, 2, 9
	call ClearBox
	ld a, [wDexConvertedMonType]
	cp DEXSEARCH_SOURCE_CURRENT_AREA
	jr nz, .type_search
	call Pokedex_SearchCurrentArea_GetGrassTimeOfDayIndex
	hlcoord 1, 14
	and a
	ld de, Pokedex_SearchResultsTime_Morn
	jr z, .place_area_time
	cp DAY_F
	ld de, Pokedex_SearchResultsTime_Day
	jr z, .place_area_time
	ld de, Pokedex_SearchResultsTime_Night
.place_area_time
	call PlaceString
	ret

.type_search
	ld a, [wDexSearchMonType1]
	hlcoord 0, 14
	call Pokedex_PlaceTypeString
	ld a, [wDexSearchMonType1]
	ld b, a
	ld a, [wDexSearchMonType2]
	and a
	jr z, .done
	cp b
	jr z, .done
	hlcoord 2, 15
	call Pokedex_PlaceTypeString
	hlcoord 1, 15
	ld [hl], '/'
.done
	ret

Pokedex_DrawUnownModeBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 2, 1
	lb bc, 10, 13
	call Pokedex_PlaceBorder
	hlcoord 2, 14
	lb bc, 1, 13
	call Pokedex_PlaceBorder
	hlcoord 2, 15
	ld [hl], $3d
	hlcoord 16, 15
	ld [hl], $3e
	hlcoord 6, 5
	call PlaceFrontpicAtHL
	ld de, 0
	ld b, 0
	ld c, NUM_UNOWN
.loop
	ld hl, wUnownDex
	add hl, de
	ld a, [hl]
	and a
	jr z, .done
	push af
	ld hl, UnownModeLetterAndCursorCoords
rept 4
	add hl, de
endr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	add FIRST_UNOWN_CHAR - 1 ; Unown A
	ld [hl], a
	inc de
	inc b
	dec c
	jr nz, .loop
.done
	ld a, b
	ld [wDexUnownCount], a
	ret

UnownModeLetterAndCursorCoords:
; entries correspond to Unown forms
;           letter, cursor
	dwcoord   4,11,   3,11 ; A
	dwcoord   4,10,   3,10 ; B
	dwcoord   4, 9,   3, 9 ; C
	dwcoord   4, 8,   3, 8 ; D
	dwcoord   4, 7,   3, 7 ; E
	dwcoord   4, 6,   3, 6 ; F
	dwcoord   4, 5,   3, 5 ; G
	dwcoord   4, 4,   3, 4 ; H
	dwcoord   4, 3,   3, 2 ; I
	dwcoord   5, 3,   5, 2 ; J
	dwcoord   6, 3,   6, 2 ; K
	dwcoord   7, 3,   7, 2 ; L
	dwcoord   8, 3,   8, 2 ; M
	dwcoord   9, 3,   9, 2 ; N
	dwcoord  10, 3,  10, 2 ; O
	dwcoord  11, 3,  11, 2 ; P
	dwcoord  12, 3,  12, 2 ; Q
	dwcoord  13, 3,  13, 2 ; R
	dwcoord  14, 3,  15, 2 ; S
	dwcoord  14, 4,  15, 4 ; T
	dwcoord  14, 5,  15, 5 ; U
	dwcoord  14, 6,  15, 6 ; V
	dwcoord  14, 7,  15, 7 ; W
	dwcoord  14, 8,  15, 8 ; X
	dwcoord  14, 9,  15, 9 ; Y
	dwcoord  14,10,  15,10 ; Z

Pokedex_FillBackgroundColor2:
	hlcoord 0, 0
	ld a, $32
	ld bc, SCREEN_AREA
	call ByteFill
	ret

Pokedex_PlaceFrontpicTopLeftCorner:
	hlcoord 1, 1
PlaceFrontpicAtHL:
	xor a
	ld b, $7
.row
	ld c, $7
	push af
	push hl
.col
	ld [hli], a
	add $7
	dec c
	jr nz, .col
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	pop af
	inc a
	dec b
	jr nz, .row
	ret

Pokedex_PlaceString:
.loop
	ld a, [de]
	cp -1
	ret z
	inc de
	ld [hli], a
	jr .loop

Pokedex_PlaceBorder:
	push hl
	ld a, $33
	ld [hli], a
	ld d, $34
	call .FillRow
	ld a, $35
	ld [hl], a
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
.loop
	push hl
	ld a, $36
	ld [hli], a
	ld d, $7f
	call .FillRow
	ld a, $37
	ld [hl], a
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .loop
	ld a, $38
	ld [hli], a
	ld d, $39
	call .FillRow
	ld a, $3a
	ld [hl], a
	ret

.FillRow:
	ld e, c
.row_loop
	ld a, e
	and a
	ret z
	ld a, d
	ld [hli], a
	dec e
	jr .row_loop

Pokedex_PrintListing:
; Prints the list of Pokémon on the main Pokédex screen.

; ; This check is completely useless.
; 	ld a, [wCurDexMode]
; 	cp DEXMODE_OLD
; 	jr z, .okay
; 	ld c, 11
; 	jr .resume
; .okay
; 	ld c, 11
; ; End useless check

; .resume
	ld c, 11
; Clear (2 * [wDexListingHeight] + 1) by 11 box starting at 0,1
	hlcoord 0, 1
	ld a, [wDexListingHeight]
	add a
	inc a
	ld b, a
	ld a, ' '
	call Pokedex_FillBox

	ld a, [wDexListingScrollOffset]
	ld l, a
	ld a, [wDexListingScrollOffset + 1]
	ld h, a
	ld d, h
	ld e, l
	hlcoord 0, 2
	ld a, [wDexListingHeight]
.loop
	push af
	push hl
	ld h, d
	ld l, e
	newfarcall DexReadVisibleEntry
	call Pokedex_UseOrderEntry
	pop hl
	push de
	push hl
	call Pokedex_PrintListing_PrintEntry
	pop hl
	ld de, 2 * SCREEN_WIDTH
	add hl, de
	pop de
	inc de
	pop af
	dec a
	jr nz, .loop
	call Pokedex_LoadSelectedMonTiles
	ret

Pokedex_LoadMainScreenPreviewPalette:
; Refresh the list preview box palette for the selected entry.
; Unseen entries keep the question-mark palette by using species -1.
	call Pokedex_GetSelectedMon
	call Pokedex_CheckSeen
	ld a, -1
	jr z, .got_species
	ld a, [wTempSpecies]
.got_species
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	ret

Pokedex_PrintListing_PrintEntry:
; Prints one entry in the list of Pokémon on the main Pokédex screen.
	and a
	ret z
	call Pokedex_PrintNumberIfOldMode
	call Pokedex_PlaceDefaultStringIfNotSeen
	ret c
	call Pokedex_PlaceCaughtSymbolIfCaught
	push hl
	newfarcall GetDexPokemonName
	pop hl
	call PlaceString
	ret

Pokedex_PrintNumberIfOldMode:
	ld a, [wCurDexMode]
	cp DEXMODE_OLD
	jr z, .printnum
	ret

.printnum
	push hl
	ld de, -SCREEN_WIDTH
	add hl, de
	ld a, [wTempSpecies]
	newfarcall DexNumberForDisplay
	ld a, b
	ld [wStringBuffer5], a
	ld a, c
	ld [wStringBuffer5 + 1], a
	ld de, wStringBuffer5
	lb bc, PRINTNUM_LEADINGZEROS | 2, 3
	call PrintNum
	pop hl
	ret

Pokedex_PlaceCaughtSymbolIfCaught:
	call Pokedex_CheckCaught
	jr nz, .place_caught_symbol
	inc hl
	ret

.place_caught_symbol
	ld a, $4f
	ld [hli], a
	ret

Pokedex_PlaceDefaultStringIfNotSeen:
	call Pokedex_CheckSeen
	ret nz
	ld a, [wDexConvertedMonType]
	cp DEXSEARCH_SOURCE_CURRENT_AREA
	jr nz, .not_seen
	ld a, [wJumptableIndex]
	cp DEXSTATE_SEARCH_RESULTS_SCR
	jr z, .allow_name
	cp DEXSTATE_UPDATE_SEARCH_RESULTS_SCR
	jr z, .allow_name
.not_seen
	inc hl
	ld de, .NameNotSeen
	call PlaceString
	scf
	ret

.allow_name
	and a
	ret

.NameNotSeen:
	db "-----@"

Pokedex_GetSelectedMon:
	newfarcall DexListingIndex
	newfarcall DexReadVisibleEntry
Pokedex_UseOrderEntry:
	push af
	ld a, b
	ld [wExpandedDex], a
	pop af
	ld [wTempSpecies], a
	ret

Pokedex_CheckCaught:
	ld a, [wTempSpecies]
	and a
	ret z
	push de
	push hl
	ld a, [wExpandedDex]
	and a
	ld a, [wTempSpecies]
	jr nz, .expanded
	dec a
	call CheckCaughtMon
	jr .done
.expanded
	newfarcall CheckExpandedCaughtMon
.done
	pop hl
	pop de
	ret

Pokedex_CheckSeen:
	ld a, [wTempSpecies]
	and a
	ret z
	push de
	push hl
	ld a, [wExpandedDex]
	and a
	ld a, [wTempSpecies]
	jr nz, .expanded
	dec a
	call CheckSeenMon
	jr .done
.expanded
	newfarcall CheckExpandedSeenMon
.done
; IF DEF(_DEBUG)
; 	ld a, 1 ; DEBUG, to unlock all unseen mon
; 	and a ; DEBUG, to unlock all unseen mon
; ENDC
	pop hl
	pop de
	ret

Pokedex_OrderMonsByMode:
	ld a, [wCurDexMode]
	cp DEXMODE_ABC
	jr z, Pokedex_ABCMode
	cp DEXMODE_OLD
	jr z, .old
	ld de, NewPokedexOrder
	ld hl, 0
.new_loop
	call ReadDexOrderSpecies
	newfarcall DexWriteOrderEntry
	inc hl
	ld a, HIGH(NewPokedexOrderEnd)
	cp d
	jr nz, .new_loop
	ld a, LOW(NewPokedexOrderEnd)
	cp e
	jr nz, .new_loop
	jr .last_seen

.old
	ld hl, 0
.old_loop
	ld a, h
	and a
	jr nz, .expanded
	ld a, l
	cp NUM_POKEMON
	jr nc, .expanded
	inc a
	ld bc, 0
	ld c, a
	jr .put_old
.expanded
	ld a, l
	sub NUM_POKEMON - 1
	ld c, a
	ld b, 1
.put_old
	newfarcall DexWriteOrderEntry
	inc hl
	ld a, HIGH(NUM_DEX_ENTRIES)
	cp h
	jr nz, .old_loop
	ld a, LOW(NUM_DEX_ENTRIES)
	cp l
	jr nz, .old_loop

.last_seen
	dec hl
	newfarcall DexReadOrderEntry
	call Pokedex_UseOrderEntry
	call Pokedex_CheckSeen
	jr nz, .seen
	ld a, h
	or l
	jr nz, .last_seen
	jr StoreDexListingEnd
.seen
	inc hl
	jr StoreDexListingEnd

Pokedex_ABCMode:
	ld de, AlphabeticalPokedexOrder
	ld hl, 0
.loop
	call ReadDexOrderSpecies
	ld a, c
	call Pokedex_UseOrderEntry
	call Pokedex_CheckSeen
	jr z, .skip
	ld a, [wExpandedDex]
	ld b, a
	ld a, [wTempSpecies]
	ld c, a
	newfarcall DexWriteOrderEntry
	inc hl
.skip
	ld a, HIGH(AlphabeticalPokedexOrderEnd)
	cp d
	jr nz, .loop
	ld a, LOW(AlphabeticalPokedexOrderEnd)
	cp e
	jr nz, .loop
StoreDexListingEnd:
	ld a, l
	ld [wDexListingEnd], a
	ld a, h
	ld [wDexListingEnd + 1], a
	ret

ReadDexOrderSpecies:
	ld a, [de]
	inc de
	ld bc, 0
	cp EGG
	jr nz, .native
	ld a, [de]
	inc de
	inc b
.native
	ld c, a
	ret

INCLUDE "data/pokemon/dex_order_alpha.asm"

INCLUDE "data/pokemon/dex_order_new.asm"
INCLUDE "engine/pokedex/pokedex_order.asm"

Pokedex_DisplayModeDescription:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 12
	lb bc, 4, 18
	call Pokedex_PlaceBorder
	ld a, [wDexArrowCursorPosIndex]
	ld hl, .Modes
	call Pokedex_LoadPointer
	ld e, l
	ld d, h
	hlcoord 1, 14
	call PlaceString
	ld a, $1
	ldh [hBGMapMode], a
	ret

.Modes:
	dw .Color
	dw .ABCMode
	dw .NewMode
	dw .OldMode
	dw .UnownMode

.NewMode:
	db   "<PK><MN> are listed by"
	next "evolution type.@"	

.OldMode:
	db   "<PK><MN> are listed by"
	next "official type.@"

.ABCMode:
	db   "<PK><MN> are listed"
	next "alphabetically.@"

.Color
	db   "Change the color"
	next "of the border.@"

.UnownMode:
	db   "Unown are listed"
	next "in catching order.@"

Pokedex_DisplayChangingModesMessage:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 12
	lb bc, 4, 18
	call Pokedex_PlaceBorder
	ld de, String_ChangingModesPleaseWait
	hlcoord 1, 14
	call PlaceString
	ld a, $1
	ldh [hBGMapMode], a
	ld c, 64
	call DelayFrames
	ld de, SFX_CHANGE_DEX_MODE
	call PlaySFX
	ld c, 64
	call DelayFrames
	ret

String_ChangingModesPleaseWait:
	db   "Changing modes."
	next "Please wait.@"

Pokedex_UpdateSearchMonType:
	ld a, [wDexArrowCursorPosIndex]
	cp 1
	jr c, .no_change
	cp 3
	jr nc, .no_change
	ld hl, hJoyLast
	ld a, [hl]
	and PAD_LEFT
	jr nz, Pokedex_PrevSearchMonType
	ld a, [hl]
	and PAD_RIGHT
	jr nz, Pokedex_NextSearchMonType
.no_change
	and a
	ret

Pokedex_PrevSearchMonType:
	ld a, [wDexArrowCursorPosIndex]
	cp 1
	jr nz, .type2

	ld hl, wDexSearchMonType1
	ld a, [hl]
	cp 1
	jr z, .wrap_around
	dec [hl]
	jr .done

.type2
	ld hl, wDexSearchMonType2
	ld a, [hl]
	and a
	jr z, .wrap_around
	dec [hl]
	jr .done

.wrap_around
	ld [hl], NUM_TYPES

.done
	scf
	ret

Pokedex_NextSearchMonType:
	ld a, [wDexArrowCursorPosIndex]
	cp 1
	jr nz, .type2

	ld hl, wDexSearchMonType1
	ld a, [hl]
	cp NUM_TYPES
	jr nc, .type1_wrap_around
	inc [hl]
	jr .done
.type1_wrap_around
	ld [hl], 1
	jr .done

.type2
	ld hl, wDexSearchMonType2
	ld a, [hl]
	cp NUM_TYPES
	jr nc, .type2_wrap_around
	inc [hl]
	jr .done
.type2_wrap_around
	ld [hl], 0

.done
	scf
	ret

Pokedex_PlaceSearchScreenTypeStrings:
	xor a
	ldh [hBGMapMode], a
	hlcoord 9, 6
	lb bc, 4, 8
	ld a, ' '
	call Pokedex_FillBox
	ld a, [wDexSearchMonType1]
	hlcoord 9, 7
	call Pokedex_PlaceTypeString
	ld a, [wDexSearchMonType2]
	hlcoord 9, 9
	call Pokedex_PlaceTypeString
	ld a, $1
	ldh [hBGMapMode], a
	ret

Pokedex_PlaceTypeString:
	push hl
	ld e, a
	ld d, 0
	ld hl, PokedexTypeSearchStrings
rept POKEDEX_TYPE_STRING_LENGTH
	add hl, de
endr
	ld e, l
	ld d, h
	pop hl
	call PlaceString
	ret

INCLUDE "data/types/search_strings.asm"

Pokedex_PrepSearchResultsWindowText:
	ld a, [wDexConvertedMonType]
	cp DEXSEARCH_SOURCE_CURRENT_AREA
	jr z, .area_search
	ld hl, .ResultsSuffix
	ld de, wStringBuffer3
	jr .copy_suffix

.area_search
	call Pokedex_GetLandmark
	ld a, [wDexCurLocation]
	ld e, a
	farcall GetLandmarkName
	ld hl, wStringBuffer1
	ld b, 8
.skip_visible_prefix
	ld a, [hli]
	cp "@"
	jr z, .empty_suffix
	dec b
	jr nz, .skip_visible_prefix
	ld de, wStringBuffer3
.copy_suffix
	ld a, [hli]
	ld [de], a
	inc de
	cp "@"
	ret z
	jr .copy_suffix

.empty_suffix
	ld a, "@"
	ld [wStringBuffer3], a
	ret

.ResultsSuffix
	db "esults@"

Pokedex_SearchCurrentAreaMons:
	call DexClearSearchCount
	call Pokedex_SearchCurrentArea_GetSectionFlags
	bit 0, a
	call nz, .AddGrassMons
	call Pokedex_SearchCurrentArea_GetSectionFlags
	bit 1, a
	call nz, .AddSurfMons
	ret

.AddGrassMons
	call Pokedex_SearchCurrentArea_GetGrassPointer
	ret nc
	ld bc, 5
	add hl, bc
	call Pokedex_SearchCurrentArea_GetGrassTimeOfDayIndex
	and a
	jr z, .grass_loop
	ld bc, NUM_GRASSMON * AREA_ENTRY_SIZE_BYTES
	cp 1
	jr z, .apply_grass_offset
	add hl, bc
.apply_grass_offset
	add hl, bc
.grass_loop
	ld b, NUM_GRASSMON
.next_grass_mon
	push bc
	ld a, BANK(JohtoGrassWildMons)
	call ReadDexEncounterSlot
	push hl
	call Pokedex_AddSearchResult
	pop hl
	pop bc
	inc hl
	dec b
	jr nz, .next_grass_mon
	ret

.AddSurfMons
	call Pokedex_SearchCurrentArea_GetSurfPointer
	ret nc
	ld bc, 3
	add hl, bc
	ld b, NUM_WATERMON
.next_surf_mon
	push bc
	ld a, BANK(JohtoWaterWildMons)
	call ReadDexEncounterSlot
	push hl
	call Pokedex_AddSearchResult
	pop hl
	pop bc
	inc hl
	dec b
	jr nz, .next_surf_mon
	ret


ReadDexEncounterSlot:
	push af
	call GetFarByte
	rlca
	and 1
	ld b, a
	inc hl
	pop af
	jp GetFarByte

Pokedex_AddSearchResult:
	ld d, b
	ld e, a
	call DexSearchResultCount
.loop
	ld a, h
	or l
	jr z, .append
	dec hl
	newfarcall DexReadOrderEntry
	cp e
	jr nz, .loop
	ld a, b
	cp d
	jr nz, .loop
	ret
.append
	ld b, d
	ld c, e
AppendDexSearchResult:
	push hl
	call DexSearchResultCount
	newfarcall DexWriteOrderEntry
	inc hl
	ld a, l
	ld [wDexSearchResultCount], a
	ld a, h
	ld [wDexSearchResultCount + 1], a
	pop hl
	ret

DexSearchResultCount:
	ld a, [wDexSearchResultCount]
	ld l, a
	ld a, [wDexSearchResultCount + 1]
	ld h, a
	ret

DexClearSearchCount:
	xor a
	ld [wDexSearchResultCount], a
	ld [wDexSearchResultCount + 1], a
	ret

Pokedex_SearchCurrentArea_GetSectionFlags:
; bit 0 = grass, bit 1 = surf
	xor a
	push af
	call Pokedex_SearchCurrentArea_GetGrassPointer
	pop bc
	ld a, b
	jr nc, .no_grass
	or 1
.no_grass
	push af
	call Pokedex_SearchCurrentArea_GetSurfPointer
	pop bc
	ld a, b
	jr nc, .no_surf
	or 2
.no_surf
	ret

Pokedex_SearchCurrentArea_GetGrassTimeOfDayIndex:
	ld a, [wTimeOfDay]
	cp EVE_F
	ret nz
	ld a, DAY_F
	ret

Pokedex_SearchCurrentArea_GetGrassPointer:
	call Pokedex_SearchCurrentArea_CheckGrassSwarm
	ret c

	call IsInJohto
	and a
	ld hl, KantoGrassWildMons
	jr nz, .table_ready
	ld hl, JohtoGrassWildMons

.table_ready
	call Pokedex_SearchCurrentArea_CopyCurrMapDE
	jp Pokedex_SearchCurrentArea_LookUpGrassWildmonsForMapDE

Pokedex_SearchCurrentArea_GetSurfPointer:
	call Pokedex_SearchCurrentArea_CheckWaterSwarm
	ret c

	call IsInJohto
	and a
	ld hl, KantoWaterWildMons
	jr nz, .table_ready
	ld hl, JohtoWaterWildMons

.table_ready
	call Pokedex_SearchCurrentArea_CopyCurrMapDE
	jp Pokedex_SearchCurrentArea_LookUpWaterWildmonsForMapDE

Pokedex_SearchCurrentArea_CheckGrassSwarm:
	ld hl, SwarmGrassWildMons
	call Pokedex_SearchCurrentArea_CopyCurrMapDE
	push hl
	ld hl, wSwarmFlags
	bit SWARMFLAGS_DUNSPARCE_SWARM_F, [hl]
	pop hl
	jr z, .check_yanma
	ld a, [wDunsparceMapGroup]
	cp d
	jr nz, .check_yanma
	ld a, [wDunsparceMapNumber]
	cp e
	jr nz, .check_yanma
	jp Pokedex_SearchCurrentArea_LookUpGrassWildmonsForMapDE

.check_yanma
	push hl
	ld hl, wSwarmFlags
	bit SWARMFLAGS_YANMA_SWARM_F, [hl]
	pop hl
	jr z, .not_found
	ld a, [wYanmaMapGroup]
	cp d
	jr nz, .not_found
	ld a, [wYanmaMapNumber]
	cp e
	jr nz, .not_found
	jp Pokedex_SearchCurrentArea_LookUpGrassWildmonsForMapDE

.not_found
	and a
	ret

Pokedex_SearchCurrentArea_CheckWaterSwarm:
	ld hl, SwarmWaterWildMons
	call Pokedex_SearchCurrentArea_CopyCurrMapDE
	push hl
	ld hl, wSwarmFlags
	bit SWARMFLAGS_DUNSPARCE_SWARM_F, [hl]
	pop hl
	jr z, .check_yanma
	ld a, [wDunsparceMapGroup]
	cp d
	jr nz, .check_yanma
	ld a, [wDunsparceMapNumber]
	cp e
	jr nz, .check_yanma
	jp Pokedex_SearchCurrentArea_LookUpWaterWildmonsForMapDE

.check_yanma
	push hl
	ld hl, wSwarmFlags
	bit SWARMFLAGS_YANMA_SWARM_F, [hl]
	pop hl
	jr z, .not_found
	ld a, [wYanmaMapGroup]
	cp d
	jr nz, .not_found
	ld a, [wYanmaMapNumber]
	cp e
	jr nz, .not_found
	jp Pokedex_SearchCurrentArea_LookUpWaterWildmonsForMapDE

.not_found
	and a
	ret

Pokedex_SearchCurrentArea_CopyCurrMapDE:
	ld a, [wMapGroup]
	ld d, a
	ld a, [wMapNumber]
	ld e, a
	ret

Pokedex_SearchCurrentArea_LookUpGrassWildmonsForMapDE:
	ld bc, GRASS_WILDDATA_LENGTH

.loop
	push hl
	ld a, BANK(JohtoGrassWildMons)
	call GetFarByte
	inc a
	jr z, .no_match
	dec a
	cp d
	jr nz, .next
	inc hl
	ld a, BANK(JohtoGrassWildMons)
	call GetFarByte
	cp e
	jr z, .found
	jr .next

.next
	pop hl
	add hl, bc
	jr .loop

.no_match
	pop hl
	and a
	ret

.found
	pop hl
	scf
	ret

Pokedex_SearchCurrentArea_LookUpWaterWildmonsForMapDE:
	ld bc, WATER_WILDDATA_LENGTH

.loop
	push hl
	ld a, BANK(JohtoWaterWildMons)
	call GetFarByte
	inc a
	jr z, .no_match
	dec a
	cp d
	jr nz, .next
	inc hl
	ld a, BANK(JohtoWaterWildMons)
	call GetFarByte
	cp e
	jr z, .found

.next
	pop hl
	add hl, bc
	jr .loop

.no_match
	pop hl
	and a
	ret

.found
	pop hl
	scf
	ret

Pokedex_SearchForMons:
	ld a, [wDexSearchMonType2]
	and a
	call nz, .Search
	ld a, [wDexSearchMonType1]
	and a
	call nz, .Search
	ret

.Search:
	dec a
	ld e, a
	ld d, 0
	ld hl, PokedexTypeSearchConversionTable
	add hl, de
	ld a, [hl]
	ld [wDexConvertedMonType], a
	call DexClearSearchCount
	ld hl, 0
.loop
	newfarcall DexReadVisibleEntry
	and a
	jr z, .finished
	call Pokedex_UseOrderEntry
	ld [wCurSpecies], a
	call Pokedex_CheckSeen
	jr z, .next
	newfarcall GetDexBaseData
	ld a, [wDexConvertedMonType]
	ld b, a
	ld a, [wBaseType1]
	cp b
	jr z, .match
	ld a, [wBaseType2]
	cp b
	jr nz, .next
.match
	ld a, [wTempSpecies]
	ld c, a
	ld a, [wExpandedDex]
	ld b, a
	call AppendDexSearchResult
.next
	inc hl
	jr .loop
.finished
	call DexSearchResultCount
	jp StoreDexListingEnd

INCLUDE "data/types/search_types.asm"

Pokedex_DisplayTypeNotFoundMessage:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 12
	lb bc, 4, 18
	call Pokedex_PlaceBorder
	ld de, .TypeNotFound
	hlcoord 1, 14
	call PlaceString
	ld a, $1
	ldh [hBGMapMode], a
	ld c, $80
	call DelayFrames
	ret

.TypeNotFound:
	db   "The specified type"
	next "was not found.@"

Pokedex_DisplayCurrentAreaNotFoundMessage:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 12
	lb bc, 4, 18
	call Pokedex_PlaceBorder
	ld de, .CurrentAreaNotFound
	hlcoord 1, 14
	call PlaceString
	ld a, $1
	ldh [hBGMapMode], a
	ld c, $80
	call DelayFrames
	ret

.CurrentAreaNotFound:
	db   "No wild encounters"
	next "are here now.@"

Pokedex_PutOldModeCursorOAM:
	ld hl, .CursorOAM
	ld a, [wDexListingCursor]
	or a
	jr nz, .okay
	ld hl, .CursorAtTopOAM
.okay
	call Pokedex_LoadCursorOAM
	ret

.CursorOAM:
	dbsprite  9,  3, -1,  0, $30, 7
	dbsprite  9,  2, -1,  0, $31, 7
	dbsprite 10,  2, -1,  0, $32, 7
	dbsprite 11,  2, -1,  0, $32, 7
	dbsprite 12,  2, -1,  0, $32, 7
	dbsprite 13,  2, -1,  0, $33, 7
	dbsprite 16,  2, -2,  0, $33, 7 | OAM_XFLIP
	dbsprite 17,  2, -2,  0, $32, 7 | OAM_XFLIP
	dbsprite 18,  2, -2,  0, $32, 7 | OAM_XFLIP
	dbsprite 19,  2, -2,  0, $32, 7 | OAM_XFLIP
	dbsprite 20,  2, -2,  0, $31, 7 | OAM_XFLIP
	dbsprite 20,  3, -2,  0, $30, 7 | OAM_XFLIP
	dbsprite  9,  4, -1,  0, $30, 7 | OAM_YFLIP
	dbsprite  9,  5, -1,  0, $31, 7 | OAM_YFLIP
	dbsprite 10,  5, -1,  0, $32, 7 | OAM_YFLIP
	dbsprite 11,  5, -1,  0, $32, 7 | OAM_YFLIP
	dbsprite 12,  5, -1,  0, $32, 7 | OAM_YFLIP
	dbsprite 13,  5, -1,  0, $33, 7 | OAM_YFLIP
	dbsprite 16,  5, -2,  0, $33, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 17,  5, -2,  0, $32, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 18,  5, -2,  0, $32, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 19,  5, -2,  0, $32, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 20,  5, -2,  0, $31, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 20,  4, -2,  0, $30, 7 | OAM_XFLIP | OAM_YFLIP
	db -1

.CursorAtTopOAM:
; OAM data for when the cursor is at the top of the list. The tiles at the top
; are cut off so they don't show up outside the list area.
	dbsprite  9,  3, -1,  0, $30, 7
	dbsprite  9,  2, -1,  0, $34, 7
	dbsprite 10,  2, -1,  0, $35, 7
	dbsprite 11,  2, -1,  0, $35, 7
	dbsprite 12,  2, -1,  0, $35, 7
	dbsprite 13,  2, -1,  0, $36, 7
	dbsprite 16,  2, -2,  0, $36, 7 | OAM_XFLIP
	dbsprite 17,  2, -2,  0, $35, 7 | OAM_XFLIP
	dbsprite 18,  2, -2,  0, $35, 7 | OAM_XFLIP
	dbsprite 19,  2, -2,  0, $35, 7 | OAM_XFLIP
	dbsprite 20,  2, -2,  0, $34, 7 | OAM_XFLIP
	dbsprite 20,  3, -2,  0, $30, 7 | OAM_XFLIP
	dbsprite  9,  4, -1,  0, $30, 7 | OAM_YFLIP
	dbsprite  9,  5, -1,  0, $31, 7 | OAM_YFLIP
	dbsprite 10,  5, -1,  0, $32, 7 | OAM_YFLIP
	dbsprite 11,  5, -1,  0, $32, 7 | OAM_YFLIP
	dbsprite 12,  5, -1,  0, $32, 7 | OAM_YFLIP
	dbsprite 13,  5, -1,  0, $33, 7 | OAM_YFLIP
	dbsprite 16,  5, -2,  0, $33, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 17,  5, -2,  0, $32, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 18,  5, -2,  0, $32, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 19,  5, -2,  0, $32, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 20,  5, -2,  0, $31, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 20,  4, -2,  0, $30, 7 | OAM_XFLIP | OAM_YFLIP
	db -1

Pokedex_UpdateSearchResultsCursorOAM:
	ld a, [wCurDexMode]
	cp DEXMODE_OLD
	jp z, Pokedex_PutOldModeCursorOAM
	ld hl, .CursorOAM
	call Pokedex_LoadCursorOAM
	ret

.CursorOAM:
	dbsprite  9,  3, -1,  3, $30, 7
	dbsprite  9,  2, -1,  3, $31, 7
	dbsprite 10,  2, -1,  3, $32, 7
	dbsprite 11,  2, -1,  3, $32, 7
	dbsprite 12,  2, -1,  3, $32, 7
	dbsprite 13,  2, -1,  3, $33, 7
	dbsprite 16,  2, -2,  3, $33, 7 | OAM_XFLIP
	dbsprite 17,  2, -2,  3, $32, 7 | OAM_XFLIP
	dbsprite 18,  2, -2,  3, $32, 7 | OAM_XFLIP
	dbsprite 19,  2, -2,  3, $32, 7 | OAM_XFLIP
	dbsprite 20,  2, -2,  3, $31, 7 | OAM_XFLIP
	dbsprite 20,  3, -2,  3, $30, 7 | OAM_XFLIP
	dbsprite  9,  4, -1,  3, $30, 7 | OAM_YFLIP
	dbsprite  9,  5, -1,  3, $31, 7 | OAM_YFLIP
	dbsprite 10,  5, -1,  3, $32, 7 | OAM_YFLIP
	dbsprite 11,  5, -1,  3, $32, 7 | OAM_YFLIP
	dbsprite 12,  5, -1,  3, $32, 7 | OAM_YFLIP
	dbsprite 13,  5, -1,  3, $33, 7 | OAM_YFLIP
	dbsprite 16,  5, -2,  3, $33, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 17,  5, -2,  3, $32, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 18,  5, -2,  3, $32, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 19,  5, -2,  3, $32, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 20,  5, -2,  3, $31, 7 | OAM_XFLIP | OAM_YFLIP
	dbsprite 20,  4, -2,  3, $30, 7 | OAM_XFLIP | OAM_YFLIP
	db -1

Pokedex_LoadCursorOAM:
	ld de, wShadowOAMSprite00
.loop
	ld a, [hl]
	cp -1
	ret z
	ld a, [wDexListingCursor]
	and $7
	swap a
	add [hl] ; y
	inc hl
	ld [de], a
	inc de
	ld a, [hli] ; x
	ld [de], a
	inc de
	ld a, [hli] ; tile id
	ld [de], a
	inc de
	ld a, [hli] ; attributes
	ld [de], a
	inc de
	jr .loop

Pokedex_InitArrowCursor:
	xor a
	ld [wDexArrowCursorPosIndex], a
	ld [wDexArrowCursorDelayCounter], a
	ld [wDexArrowCursorBlinkCounter], a
	ret

Pokedex_MoveArrowCursor:
; bc = [de] - 1
	ld a, [de]
	ld b, a
	inc de
	ld a, [de]
	dec a
	ld c, a
	inc de
	call Pokedex_BlinkArrowCursor

	ld hl, hJoyPressed
	ld a, [hl]
	and PAD_LEFT | PAD_UP
	and b
	jr nz, .move_left_or_up
	ld a, [hl]
	and PAD_RIGHT | PAD_DOWN
	and b
	jr nz, .move_right_or_down
	ld a, [hl]
	and PAD_SELECT
	and b
	jr nz, .select
	call Pokedex_ArrowCursorDelay
	jr c, .no_action
	ld hl, hJoyLast
	ld a, [hl]
	and PAD_LEFT | PAD_UP
	and b
	jr nz, .move_left_or_up
	ld a, [hl]
	and PAD_RIGHT | PAD_DOWN
	and b
	jr nz, .move_right_or_down
	jr .no_action

.move_left_or_up
	ld a, [wDexArrowCursorPosIndex]
	and a
	jr z, .no_action
	call Pokedex_GetArrowCursorPos
	ld [hl], ' '
	ld hl, wDexArrowCursorPosIndex
	dec [hl]
	jr .update_cursor_pos

.move_right_or_down
	ld a, [wDexArrowCursorPosIndex]
	cp c
	jr nc, .no_action
	call Pokedex_GetArrowCursorPos
	ld [hl], ' '
	ld hl, wDexArrowCursorPosIndex
	inc [hl]

.update_cursor_pos
	call Pokedex_GetArrowCursorPos
	ld [hl], '▶'
	ld a, 12
	ld [wDexArrowCursorDelayCounter], a
	xor a
	ld [wDexArrowCursorBlinkCounter], a
	scf
	ret

.no_action
	and a
	ret

.select
	call Pokedex_GetArrowCursorPos
	ld [hl], ' '
	ld a, [wDexArrowCursorPosIndex]
	cp c
	jr c, .update
	ld a, -1
.update
	inc a
	ld [wDexArrowCursorPosIndex], a
	jr .update_cursor_pos

Pokedex_GetArrowCursorPos:
	ld a, [wDexArrowCursorPosIndex]
	add a
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

Pokedex_BlinkArrowCursor:
	ld hl, wDexArrowCursorBlinkCounter
	ld a, [hl]
	inc [hl]
	and $8
	jr z, .blink_on
	call Pokedex_GetArrowCursorPos
	ld [hl], ' '
	ret

.blink_on
	call Pokedex_GetArrowCursorPos
	ld [hl], '▶'
	ret

Pokedex_ArrowCursorDelay:
; Updates the delay counter set when moving the arrow cursor.
; Returns whether the delay is active in carry.
	ld hl, wDexArrowCursorDelayCounter
	ld a, [hl]
	and a
	ret z

	dec [hl]
	scf
	ret

Pokedex_FillBox:
	jp FillBoxWithByte

Pokedex_BlackOutBG:
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	ld hl, wBGPals1
	ld bc, 8 palettes
	xor a
	call ByteFill
	pop af
	ldh [rWBK], a

Pokedex_ApplyPrintPals:
	ld a, $ff
	call DmgToCgbBGPals
	call DelayFrame
	ret

Pokedex_GetSGBLayout:
	ld b, a
	call GetSGBLayout

Pokedex_ApplyUsualPals:
; This applies the palettes used for most Pokédex screens.
	ld a, $e4
	call DmgToCgbBGPals
	ret

Pokedex_LoadPointer:
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

Pokedex_LoadSelectedMonTiles:
; Loads the tiles of the currently selected Pokémon.
	call Pokedex_GetSelectedMon
	call Pokedex_CheckSeen
	jr z, .QuestionMark
	ld a, [wFirstUnownSeen]
	ld [wUnownLetter], a
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
	newfarcall GetDexBaseData
	ld de, vTiles2
	newfarcall GetDexMonFrontpic
	ret

.QuestionMark:
	ld a, BANK(sScratch)
	call OpenSRAM
	farcall LoadQuestionMarkPic
	ld hl, vTiles2
	ld de, sScratch
	ld c, 7 * 7
	ldh a, [hROMBank]
	ld b, a
	call Get2bpp
	call CloseSRAM
	ret

Pokedex_LoadAllGFX:
	call DisableLCD
	ld hl, vTiles2
	ld bc, $31 tiles
	; xor a
	ld a, $7f
	call ByteFill

	call Pokedex_LoadPageNums
	call Pokedex_LoadInvertedFont
	call LoadFontsExtra
	ld hl, vTiles2 tile $60
	ld bc, $20 tiles
	call Pokedex_InvertTiles

	call Pokedex_CheckSGB
	jr nz, .LoadCGBPokedex
	farcall LoadSGBPokedexGFX
	call Pokedex_Enable_LCD
	jr .LoadSlowpokePokedex
.LoadCGBPokedex
	call Pokedex_LoadGFX
.LoadSlowpokePokedex
	call Pokedex_LoadSlowpokeGFX

; copy cursor from Slowpoke GFX
	call DisableLCD
	ld hl, vTiles0 tile $3f
	ld de, vTiles0 tile 15
	lb bc, BANK(vTiles0), 1 ; tile
	call Get2bpp
	call Pokedex_Enable_LCD
	ret

Pokedex_Enable_LCD:
	ld a, 6
	call SkipMusic
	call EnableLCD
	ret

Pokedex_LoadGFX:
IF USE_COMPRESSED_POKEDEX_GFX == FALSE
	call Pokedex_Enable_LCD
	ld de, PokedexGFX
	ld hl, vTiles2 tile $31
	lb bc, BANK(PokedexGFX), $4f
	call Request2bpp
ELSE
; IF USE_COMPRESSED_POKEDEX_GFX == TRUE
	call DisableLCD
	ld a, BANK(PokedexLZ)
	ld hl, PokedexLZ
	ld de, vTiles2 tile $31
	call FarDecompress
	call Pokedex_Enable_LCD
ENDC
	ret

Pokedex_LoadSlowpokeGFX:
IF USE_COMPRESSED_POKEDEX_GFX == FALSE
	ld de, PokedexSlowpokeGFX
	ld hl, vTiles0
	lb bc, BANK(PokedexSlowpokeGFX), $38
	call Request2bpp
ELSE
; IF USE_COMPRESSED_POKEDEX_GFX == TRUE
	call DisableLCD
	ld a, BANK(PokedexSlowpokeLZ)
	ld hl, PokedexSlowpokeLZ
	ld de, vTiles0
	call FarDecompress
	call Pokedex_Enable_LCD
ENDC
	ret

Pokedex_LoadPageNums:
; load pagenum tiles to vram1
; lcd needs to be enabled or it will crash !!!
	ldh a, [rLCDC]
	push af ; preserve the state of lcd for after we're done
	bit rLCDC_ENABLE, a
	jr nz, .lcdalreadyon
	call EnableLCD

.lcdalreadyon
	ld a, $1
	ldh [rVBK], a
	ld de, Pokedex_PageNumTiles tile 0
	ld hl, vTiles2 tile $60
	lb bc, BANK(Pokedex_PageNumTiles), 14
	call Request2bpp
; plain line		
	ld de, Pokedex_PageNumTiles tile 13
	ld hl, vTiles2 tile $4e
	lb bc, BANK(Pokedex_PageNumTiles), 1
	call Request2bpp
; single black tile at vram1 $7f
	ld de, Pokedex_ExtraTiles tile 31
	ld hl, vTiles2 tile $7f
	lb bc, BANK(Pokedex_ExtraTiles), 1
	call Request2bpp
	ld de, Pokedex_ExtraTiles tile 38
	ld hl, vTiles2 tile $70
	lb bc, BANK(Pokedex_ExtraTiles), 7
	call Request2bpp

	ld a, $0
	ldh [rVBK], a
	pop af
	ldh [rLCDC], a
	ret

Pokedex_LoadInversedFont:
	ld a, 1
	ldh [rVBK], a

	ld hl, vTiles1
	lb bc, BANK(FontInversed), 128 ; $80 tiles
	ld de, FontInversed
	ld a, BANK(FontInversed)
	call Get1bpp

	ld hl, vTiles0 tile $bb
	lb bc, BANK(Pokedex_MathTiles), 5 ; 5 tiles
	ld de, Pokedex_MathTiles
	ld a, BANK(Pokedex_MathTiles)
	call Get1bpp
	
	ld hl, vTiles0 tile $ce
	lb bc, BANK(Pokedex_Imperial_Tiles), 2 ; 4 tiles
	ld de, Pokedex_Imperial_Tiles
	ld a, BANK(Pokedex_Imperial_Tiles)
	call Get1bpp
	
	ld hl, vTiles0 tile $eb
	lb bc, BANK(Pokedex_RightArrow_Tile), 1 ; 1 tiles
	ld de, Pokedex_RightArrow_Tile
	ld a, BANK(Pokedex_RightArrow_Tile)
	call Get1bpp

	ld a, $0
	ldh [rVBK], a
	ret

Pokedex_LoadInvertedFont:
	call LoadStandardFont
	ld hl, vTiles1
	ld bc, $80 tiles

Pokedex_InvertTiles:
.loop
	ld a, [hl]
	xor $ff
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .loop

	ld hl, vTiles0 tile $bb
	lb bc, BANK(Pokedex_MathTiles), 5 ; 5 tiles
	ld de, Pokedex_MathTiles
	ld a, BANK(Pokedex_MathTiles)
	call Get1bpp

	ld hl, vTiles0 tile $ce
	lb bc, BANK(Pokedex_Imperial_Tiles), 2 ; 2 tiles
	ld de, Pokedex_Imperial_Tiles
	ld a, BANK(Pokedex_Imperial_Tiles)
	call Get1bpp
	ret

Pokedex_CheckSGB:
	ldh a, [hCGB]
	or a
	ret nz
	ldh a, [hSGB]
	dec a
	ret

Pokedex_LoadUnownFont:
	ld a, BANK(sScratch)
	call OpenSRAM
	ld hl, UnownFont
	; sScratch + $188 was the address of sDecompressBuffer in pokegold
	ld de, sScratch + $188
	ld bc, 39 tiles
	ld a, BANK(UnownFont)
	call FarCopyBytes
	ld hl, sScratch + $188
	ld bc, (NUM_UNOWN + 1) tiles
	call Pokedex_InvertTiles
	ld de, sScratch + $188
	ld hl, vTiles2 tile FIRST_UNOWN_CHAR
	lb bc, BANK(Pokedex_LoadUnownFont), NUM_UNOWN + 1
	call Request2bpp
	call CloseSRAM
	ret

Pokedex_LoadUnownFrontpicTiles:
	ld a, [wUnownLetter]
	push af
	ld a, [wDexCurUnownIndex]
	ld e, a
	ld d, 0
	ld hl, wUnownDex
	add hl, de
	ld a, [hl]
	ld [wUnownLetter], a
	ld a, UNOWN
	ld [wCurPartySpecies], a
	newfarcall GetDexBaseData
	ld de, vTiles2 tile $00
	newfarcall GetDexMonFrontpic
	pop af
	ld [wUnownLetter], a
	ret

_NewPokedexEntry:
	xor a
	ldh [hBGMapMode], a
	farcall DrawDexEntryScreenRightEdge
	call Pokedex_ResetBGMapMode
	call DisableLCD
	call LoadStandardFont
	call LoadFontsExtra
	call Pokedex_LoadAllGFX
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
	call Pokedex_DrawDexEntryScreenBG
	hlcoord 0, 17
	ld [hl], $3b
	inc hl
	ld bc, 19
	ld a, ' '
	call ByteFill
	farcall DisplayDexEntry
	call EnableLCD
	call WaitBGMap
	newfarcall GetDexBaseData
	ld de, vTiles2
	newfarcall GetDexMonFrontpic
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	ld a, [wCurPartySpecies]
	newfarcall PlayDexMonCry
	jp WaitSFX

Pokedex_SetBGMapMode3:
	ld a, $3
	ldh [hBGMapMode], a
	ld c, 4
	call DelayFrames
	ret

Pokedex_SetBGMapMode4:
	ld a, $4
	ldh [hBGMapMode], a
	ld c, 4
	call DelayFrames
	ret

Pokedex_ResetBGMapMode:
	xor a
	ldh [hBGMapMode], a
	ret

Pokedex_InitColorOption:
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call Pokedex_DrawColorScreenBG
	call Pokedex_InitArrowCursor
	ld a, [wCurPokedexColor]
	ld [wDexArrowCursorPosIndex], a
	call WaitBGMap
	ld a, SCGB_POKEDEX_SEARCH_OPTION
	call Pokedex_GetSGBLayout
	jp Pokedex_IncrementDexPointer
