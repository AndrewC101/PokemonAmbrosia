; Replaces the functionality of sgb.asm to work with CGB hardware.

CheckCGB:
	ldh a, [hCGB]
	and a
	ret

LoadSGBLayoutCGB:
	ld a, b
	cp SCGB_DEFAULT
	jr nz, .not_default
	ld a, [wDefaultSGBLayout]
.not_default
	cp SCGB_PARTY_MENU_HP_BARS
	jp z, CGB_ApplyPartyMenuHPPals
	call ResetBGPals
	ld l, a
	ld h, 0
	add hl, hl
	ld de, CGBLayoutJumptable
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, .done
	push de
	jp hl
.done:
	ret

CGBLayoutJumptable:
; entries correspond to SCGB_* constants (see constants/scgb_constants.asm)
	table_width 2
	dw _CGB_BattleGrayscale
	dw _CGB_BattleColors
	dw _CGB_PokegearPals
	dw _CGB_StatsScreenHPPals
	dw _CGB_Pokedex
	dw _CGB_Pokedex_EvoPage
	dw _CGB_Pokedex_PicsPage	
	dw _CGB_SlotMachine
	dw _CGB_BetaTitleScreen
	dw _CGB_GSIntro
	dw _CGB_Diploma
	dw _CGB_MapPals
	dw _CGB_PartyMenu
	dw _CGB_Evolution
	dw _CGB_GSTitleScreen
	dw _CGB_Unused0D
	dw _CGB_MoveList
	dw _CGB_BetaPikachuMinigame
	dw _CGB_PokedexSearchOption
	dw _CGB_BetaPoker
	dw _CGB_Pokepic
	dw _CGB_MagnetTrain
	dw _CGB_PackPals
	dw _CGB_TrainerCard
	dw _CGB_TrainerCardKanto
	dw _CGB_PokedexUnownMode
	dw _CGB_BillsPC
	dw _CGB_UnownPuzzle
	dw _CGB_GamefreakLogo
	dw _CGB_PlayerOrMonFrontpicPals
	dw _CGB_TradeTube
	dw _CGB_TrainerOrMonFrontpicPals
	dw _CGB_MysteryGift
	dw _CGB_HallOfFameMonPals
	assert_table_length NUM_SCGB_LAYOUTS

_CGB_BattleGrayscale:
	ld hl, PalPacket_BattleGrayscale + 1
	ld de, wBGPals1
	ld c, 4
	call CopyPalettes
	ld hl, PalPacket_BattleGrayscale + 1
	ld de, wBGPals1 palette PAL_BATTLE_BG_EXP
	ld c, 4
	call CopyPalettes
	ld hl, PalPacket_BattleGrayscale + 1
	ld de, wOBPals1
	ld c, 2
	call CopyPalettes
	jr _CGB_FinishBattleScreenLayout

_CGB_BattleColors:
	ld de, wBGPals1
	newfarcall LoadBattleMonNormalShinyOrCustomPalette ; PAL_BATTLE_BG_PLAYER
	ld a, [wTempBattleMonSpecies]
	and a
	jr nz, .enemy_palette
	newfarcall GetSelectedPlayerSpriteChoice
	cp PLAYER_SPRITE_GIOVANNI
	jr nz, .enemy_palette
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	xor a
	ld [wBGPals1 palette PAL_BATTLE_BG_PLAYER color 2], a
	ld [wBGPals1 palette PAL_BATTLE_BG_PLAYER color 2 + 1], a
	pop af
	ldh [rWBK], a
.enemy_palette
	newfarcall LoadEnemyMonNormalShinyOrCustomPalette ; PAL_BATTLE_BG_ENEMY
	ld a, [wEnemyHPPal]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, HPBarPals
	add hl, bc
	call LoadPalette_White_Col1_Col2_Black ; PAL_BATTLE_BG_ENEMY_HP
	ld a, [wPlayerHPPal]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, HPBarPals
	add hl, bc
	call LoadPalette_White_Col1_Col2_Black ; PAL_BATTLE_BG_PLAYER_HP
	ld hl, ExpBarPalette
	call LoadPalette_White_Col1_Col2_Black ; PAL_BATTLE_BG_EXP

	call InitBattleStatusIconPalette
	call LoadPlayerStatusIconPalette ; PAL_BATTLE_BG_STATUS + 2
	call LoadEnemyStatusIconPalette ; PAL_BATTLE_BG_STATUS + 4
	ld hl, wBGPals1 palette PAL_BATTLE_BG_PLAYER
	ld de, wBGPals1 palette PAL_BATTLE_BG_6
	call LoadHLPaletteIntoDE

	; Copy the completed BG palettes. This supports stack-backed custom colors and
	; avoids retaining banked ROM pointers while the remaining BG pals are built.
	ld hl, wBGPals1 palette PAL_BATTLE_BG_ENEMY
	ld de, wOBPals1 palette PAL_BATTLE_OB_ENEMY
	call LoadHLPaletteIntoDE
	ld hl, wBGPals1 palette PAL_BATTLE_BG_PLAYER
	assert PAL_BATTLE_OB_PLAYER == PAL_BATTLE_OB_ENEMY + 1
	call LoadHLPaletteIntoDE ; PAL_BATTLE_OB_PLAYER follows PAL_BATTLE_OB_ENEMY
	ld a, SCGB_BATTLE_COLORS
	ld [wDefaultSGBLayout], a
	call ApplyPals
_CGB_FinishBattleScreenLayout:
	call InitPartyMenuBGPal7
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_AREA
	ld a, PAL_BATTLE_BG_ENEMY_HP
	call ByteFill
	hlcoord 0, 4, wAttrmap
	lb bc, 8, 10
	ld a, PAL_BATTLE_BG_PLAYER
	call FillBoxCGB
	hlcoord 10, 0, wAttrmap
	lb bc, 7, 10
	ld a, PAL_BATTLE_BG_ENEMY
	call FillBoxCGB
	hlcoord 0, 0, wAttrmap
	lb bc, 4, 10
	ld a, PAL_BATTLE_BG_ENEMY_HP
	call FillBoxCGB
	hlcoord 10, 7, wAttrmap
	lb bc, 5, 10
	ld a, PAL_BATTLE_BG_PLAYER_HP
	call FillBoxCGB
	hlcoord 10, 11, wAttrmap
	lb bc, 1, 9
	ld a, PAL_BATTLE_BG_EXP
	call FillBoxCGB

	hlcoord 12, 8, wAttrmap
	lb bc, 1, 2
	ld a, PAL_BATTLE_BG_STATUS
	call FillBoxCGB

	hlcoord 2, 1, wAttrmap
	lb bc, 1, 2
	ld a, PAL_BATTLE_BG_STATUS
	call FillBoxCGB

	hlcoord 0, 12, wAttrmap
	ld bc, 6 * SCREEN_WIDTH

	; DevNote - palette for battle text bg
	ld a, PAL_BATTLE_BG_PLAYER

	call ByteFill
	ld hl, BattleObjectPals
	ld de, wOBPals1 palette PAL_BATTLE_OB_GRAY
	ld bc, 6 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	call ApplyAttrmap
	ret

InitPartyMenuBGPal7:
	farcall Function100dc0
Mobile_InitPartyMenuBGPal7:
	ld hl, PartyMenuBGPalette
	jr nc, .not_mobile
	ld hl, PartyMenuBGMobilePalette
.not_mobile
	ld de, wBGPals1 palette 7
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ret

InitPartyMenuBGPal0:
	farcall Function100dc0
	ld hl, PartyMenuBGPalette
	jr nc, .not_mobile
	ld hl, PartyMenuBGMobilePalette
.not_mobile
	ld de, wBGPals1 palette 0
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ret

_CGB_PokegearPals:
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .male
	ld hl, FemalePokegearPals
	jr .got_pals

.male
	ld hl, MalePokegearPals
.got_pals
	ld de, wBGPals1
	ld bc, 6 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM

	ld a, [wBattleTimeOfDay]
	push af
	xor a
	ld [wBattleTimeOfDay], a
	ld de, wOBPals1 palette 0
	call GetPlayerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	pop af
	ld [wBattleTimeOfDay], a

	ld de, wBGPals1 palette 6
	ld a, PREDEFPAL_POKEGEAR_TOD_ICONS
	call GetPredefPal
	call LoadHLPaletteIntoDE

	hlcoord 18, 16, wAttrmap
	ld bc, 1 ; 1 tile
	ld a, 0 ; palette 0
	set 5, a ; flip on y axis
	call ByteFill

	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_StatsScreenHPPals:
	ld de, wBGPals1
	ld a, [wCurHPPal]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, HPBarPals
	add hl, bc
	call LoadPalette_White_Col1_Col2_Black ; hp palette
	ld hl, wTempMonPokerusStatus
	ld bc, wTempMonDVs
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .native_species
	ld a, [wTempMonSpeciesHigh]
	and a
	jr z, .native_species
	ld a, [wTempMonSpecies]
	newfarcall LoadExtendedRecordPalette
	jr .mon_palette_ready
.native_species
	ld a, [wCurPartySpecies]
	newfarcall LoadMonRecordPalette
.mon_palette_ready
	ld hl, ExpBarPalette
	call LoadPalette_White_Col1_Col2_Black ; exp palette
	ld hl, StatsScreenPagePals
	ld de, wBGPals1 palette 3
	ld bc, 4 palettes ; pink, green, blue, and orange page palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call WipeAttrmap

	hlcoord 0, 0, wAttrmap
	lb bc, 8, SCREEN_WIDTH
	ld a, $1 ; mon palette
	call FillBoxCGB

	hlcoord 10, 16, wAttrmap
	ld bc, 10
	ld a, $2 ; exp palette
	call ByteFill

	hlcoord 11, 5, wAttrmap
	lb bc, 2, 2
	ld a, $3 ; pink page palette
	call FillBoxCGB

	hlcoord 13, 5, wAttrmap
	lb bc, 2, 2
	ld a, $4 ; green page palette
	call FillBoxCGB

	hlcoord 15, 5, wAttrmap
	lb bc, 2, 2
	ld a, $5 ; blue page palette
	call FillBoxCGB

	hlcoord 17, 5, wAttrmap
	lb bc, 2, 2
	ld a, $6 ; orange page palette
	call FillBoxCGB

	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

StatsScreenPagePals:
INCLUDE "gfx/stats/pages.pal"

StatsScreenPals:
INCLUDE "gfx/stats/stats.pal"

_CGB_Pokedex:
	ld de, wBGPals1
	; ld a, PREDEFPAL_POKEDEX
	call CheckPokedexColor
	call GetPredefPal
	call LoadHLPaletteIntoDE ; dex interface palette
	ld a, [wCurPartySpecies]
	cp $ff
	jr nz, .is_pokemon
	ld hl, PokedexQuestionMarkPalette
	call LoadHLPaletteIntoDE ; green question mark palette
	jr .got_palette

.is_pokemon
	call GetDexMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black ; mon palette

; black background for Pal 7
	ld de, wBGPals1 palette 7 ; First color slot of Pal 7	
	call LoadSingleBlackPal ; loads black into slot 1 of pal 7, since it is normally white
							; but pokedex has black background
; mon type 1	
	ld a, [wTempSpecies]
	ld [wCurSpecies], a	
	call GetBaseData
	ld a, [wBaseType1]

IF SWAP_DARK_GHOST_TYPES == TRUE
	cp GHOST
	jr nz, .check_dark
	ld a, DARK
	jr .done1
.check_dark
	cp DARK
	jr nz, .done1
	ld a, GHOST
.done1
ENDC

	ld c, a ; farcall will clobber a for the bank
	predef GetMonTypeIndex

IF USE_GEN3_STYLE_TYPE_GFX == TRUE
; load the 1st type pal 
	; type index is already in c
	ld de, wBGPals1 palette 7 + 2 ; slot 2 of pal 7
	farcall LoadMonBaseTypePal	; loads type color into slot 2 of pal 7
ENDC

; mon type 2
	ld a, [wBaseType2]
	ld c, a ; farcall will clobber a for the bank
	ld a, [wBaseType1]
	cp c
	jr z, .same_type

IF SWAP_DARK_GHOST_TYPES == TRUE
	ld a, c
	cp GHOST
	jr nz, .check_dark2
	ld a, DARK
	jr .done2
.check_dark2
	cp DARK
	jr nz, .done2
	ld a, GHOST
.done2
	ld c, a	
ENDC

	predef GetMonTypeIndex

IF USE_GEN3_STYLE_TYPE_GFX == TRUE
; load the 2nd type pal 
	; type index is already in c
	ld de, wBGPals1 palette 7 + 4 ; slot 3 of pal 7
	farcall LoadMonBaseTypePal ; loads type color into slot 3 of pal 7
	jr .got_palette
ENDC

.same_type
IF USE_GEN3_STYLE_TYPE_GFX == TRUE
	ld de, wBGPals1 palette 7 + 4 ; slot 3 of pal 7
	call LoadSingleBlackPal	
ENDC

.got_palette
	call WipeAttrmap
	hlcoord 1, 1, wAttrmap
	lb bc, 7, 7
	ld a, $1 ; preview mon / question-mark palette
	call FillBoxCGB

IF USE_GEN3_STYLE_TYPE_GFX == TRUE
; mon base types
	hlcoord 9, 4, wAttrmap
	lb bc, 1, 8
	ld a, 7 | VRAM_BANK_1 ; mon base type pals ; VRAM 1
	call FillBoxCGB
ENDC

	call InitPartyMenuOBPals
	ld hl, PokedexCursorPalette
	ld de, wOBPals1 palette 7 ; green cursor palette
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM

; category enclosure + page nums + A >
	hlcoord 18, 5, wAttrmap
	ld bc, 2
	ld a, 0 | VRAM_BANK_1 ; dex pal PREDEFPAL_POKEDEX
	call ByteFill
	hlcoord 18, 7, wAttrmap
	ld bc, 2
	ld a, 0 | VRAM_BANK_1 ; dex pal PREDEFPAL_POKEDEX
	call ByteFill

	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_Pokedex_EvoPage:
	call WipeAttrmap

	ld de, wBGPals1
	; ld a, PREDEFPAL_POKEDEX
	call CheckPokedexColor
	call GetPredefPal
	call LoadHLPaletteIntoDE ; dex interface palette

	ld de, wBGPals1 palette 6
	ld a, PREDEFPAL_POKEDEX
	call GetPredefPal
	call LoadHLPaletteIntoDE ; dex interface palette	

; main screen within border, vram 1
	hlcoord 1, 1, wAttrmap
	lb bc, 16, 19
	ld a, 0 | VRAM_BANK_1 ; VRAM 1
	call FillBoxCGB

IF USE_GEN3_STYLE_TYPE_GFX == TRUE
; mon slot 1 types
	hlcoord 16, 2, wAttrmap
	lb bc, 2, 4
	ld a, 1 | VRAM_BANK_1 ; VRAM 1
	call FillBoxCGB
; mon slot 2 types
	hlcoord 16, 5, wAttrmap
	lb bc, 2, 4
	ld a, 2 | VRAM_BANK_1 ; VRAM 1
	call FillBoxCGB
; mon slot 3 types
	hlcoord 16, 8, wAttrmap
	lb bc, 3, 4
	ld a, 3 | VRAM_BANK_1 ; VRAM 1
	call FillBoxCGB
; mon slot 4 types
	hlcoord 16, 12, wAttrmap
	lb bc, 3, 4
	ld a, 4 | VRAM_BANK_1 ; VRAM 1
	call FillBoxCGB
ENDC

; flip bottom row of sprite icon borders
	hlcoord 1, 4, wAttrmap
	ld bc, 4
	ld a, 0 | Y_FLIP | VRAM_BANK_1 ; VRAM 1
	call ByteFill
	hlcoord 1, 8, wAttrmap
	ld bc, 4
	call ByteFill	
	hlcoord 1, 12, wAttrmap
	ld bc, 4
	call ByteFill	
	hlcoord 1, 16, wAttrmap
	ld bc, 4
	call ByteFill				

	call InitPartyMenuOBPals
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_Pokedex_PicsPage:
	call WipeAttrmap
	ld de, wBGPals1
	; ld a, PREDEFPAL_POKEDEX
	call CheckPokedexColor
	call GetPredefPal
	call LoadHLPaletteIntoDE ; dex interface palette
; pokemon pals
	ld a, [wCurPartySpecies]
	call GetDexMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black ; mon palette
; secondary pokedex pal
	ld de, wBGPals1 palette 6
	ld a, PREDEFPAL_POKEDEX
	call GetPredefPal
	call LoadHLPaletteIntoDE ; dex interface palette	
	
	ld de, wBGPals1 palette 6
	call LoadSingleBlackPal
; black background
	ld de, wBGPals1 palette 7	
	call LoadSingleBlackPal

; animated front pic
	hlcoord 1, 1, wAttrmap
	lb bc, 7, 7
	ld a, 1 | VRAM_BANK_1 ; VRAM 1
	call FillBoxCGB

; ; back pic
	hlcoord 11, 2, wAttrmap
	lb bc, 6, 6
	ld a, 1 | VRAM_BANK_1 ; VRAM 1
	call FillBoxCGB

; sprite box border
	hlcoord 1, 13, wAttrmap
	lb bc, 4, 4
	ld a, 0 | VRAM_BANK_1 ; VRAM 1
	call FillBoxCGB

; page/up down arrows
	hlcoord 9, 0, wAttrmap
	ld [hl], 0 ; remove VRAM 1 bit
	hlcoord 19, 0, wAttrmap
	ld [hl], 0 ; remove VRAM 1 bit

; animated icon, upper right corner fix
	hlcoord 4, 13, wAttrmap
	ld [hl], 0 | X_FLIP | VRAM_BANK_1
; animated icon, lower right corner fix
	hlcoord 4, 16, wAttrmap
	ld [hl], 0 | X_FLIP | Y_FLIP | VRAM_BANK_1
; animated icon, lower left corner fix
	hlcoord 1, 16, wAttrmap
	ld [hl], 0 | Y_FLIP | VRAM_BANK_1		
; sprite border right side
	hlcoord 4, 14, wAttrmap
	ld [hl], 0 | X_FLIP | VRAM_BANK_1
	hlcoord 4, 15, wAttrmap
	ld [hl], 0 | X_FLIP | VRAM_BANK_1
; page bottom border row, bottom of sprite border	
	hlcoord 2, 16, wAttrmap
	ld bc, 2
	ld a, 0 | Y_FLIP | VRAM_BANK_1
	call ByteFill


IF USING_INCREASED_SPRITE_ANIMATION == FALSE
; > CRY, set VRAM	
	hlcoord 14, 0, wAttrmap
	lb bc, 1, 2
	ld a, 0 | VRAM_BANK_1 ; VRAM 1
	call FillBoxCGB
ENDC

	call InitPartyMenuOBPals
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

CheckPokedexColor:
	ld a, [wCurPokedexColor]
	cp DEXCOLOR_BLUE
	jr nz, .Purple
	ld a, PREDEFPAL_TRADE_TUBE
	ret

.Purple
	cp DEXCOLOR_PURPLE
	jr nz, .Brown
	ld a, PREDEFPAL_RB_PURPLEMON
	ret

.Brown
	cp DEXCOLOR_BROWN
	jr nz, .Green
	ld a, PREDEFPAL_RB_BROWNMON
	ret

.Green
	cp DEXCOLOR_GREEN
	jr nz, .Pink
	ld a, PREDEFPAL_RB_GREENMON
	ret

.Pink
	cp DEXCOLOR_PINK
	jr nz, .Yellow
	ld a, PREDEFPAL_RB_PINKMON
	ret

.Yellow
	cp DEXCOLOR_YELLOW
	jr nz, .Cyan
	ld a, PREDEFPAL_RB_YELLOWMON
	ret

.Cyan
	cp DEXCOLOR_CYAN
	jr nz, .Gray
	ld a, PREDEFPAL_RB_CYANMON
	ret

.Gray
	cp DEXCOLOR_GRAY
	jr nz, .Red
	ld a, PREDEFPAL_CGB_BADGE
	ret

.Red
	ld a, PREDEFPAL_POKEDEX
	ret

PokedexQuestionMarkPalette:
INCLUDE "gfx/pokedex/question_mark.pal"

PokedexCursorPalette:
INCLUDE "gfx/pokedex/cursor.pal"

_CGB_BillsPC:
	newfarcall GetBoxTheme
BillsPC_PreviewTheme:
	; hl = BillsPC_ThemePals + a * 4 * 2
	ld h, 0
	ld l, a
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, BillsPC_ThemePals
	add hl, de
	; Load palettes
	ld de, wBGPals1
	push hl
	ld c, 2 * 2
	call LoadHLBytesIntoDE
	pop hl
	ld c, 2 * 2
	call LoadHLBytesIntoDE
	push hl
	ld hl, wBGPals1 palette 0
	ld c, 1 * 2
	call LoadHLBytesIntoDE
	pop hl
	ld c, 2 * 2
	call LoadHLBytesIntoDE
	ld hl, BillsPC_WhitePalette
	call LoadHLPaletteIntoDE
	ld hl, wBGPals1 palette 0
	ld de, wBGPals1 palette 3
	ld c, 1 * 2
	call LoadHLBytesIntoDE
	ld a, [wBillsPC_ApplyThemePals]
	and a
	jr nz, .apply_pals
	ld de, wOBPals1 palette 1
	ld hl, BillsPC_CursorPalette
	push hl
	call LoadHLPaletteIntoDE
	pop hl
	call LoadHLPaletteIntoDE
	ld hl, BillsPC_PackPalette
	ld de, wOBPals1 palette 4
	call LoadHLPaletteIntoDE
	ld hl, BillsPC_WhitePalette
	ld de, wOBPals1 palette 6
	jp LoadHLPaletteIntoDE
.apply_pals
	newfarjp BillsPC_SetPals

.GetMonPalette:
	ld bc, wTempMonDVs
	call GetPlayerOrMonPalettePointer
    xor a
    ld [wBattleWeather], a
	ld [wBattleTimeOfDay], a
	call LoadPalette_White_Col1_Col2_Black
.GotPalette:
	call WipeAttrmap
	hlcoord 1, 4, wAttrmap
	lb bc, 7, 7
	ld a, $1 ; mon palette
	call FillBoxCGB
	call InitPartyMenuOBPals
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

BillsPCOrangePalette:
INCLUDE "gfx/pc/orange.pal"

_CGB_PokedexUnownMode:
	ld de, wBGPals1
	call CheckPokedexColor
	call GetPredefPal	
	call LoadHLPaletteIntoDE
	ld a, [wCurPartySpecies]
	call GetMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	call WipeAttrmap
	hlcoord 7, 5, wAttrmap
	lb bc, 7, 7
	ld a, $1 ; mon palette
	call FillBoxCGB
	call InitPartyMenuOBPals
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_SlotMachine:
	ld hl, SlotMachinePals
	ld de, wBGPals1
	ld bc, 16 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call WipeAttrmap
	hlcoord 0, 2, wAttrmap
	lb bc, 10, 3
	ld a, $2 ; "3" palette
	call FillBoxCGB
	hlcoord 17, 2, wAttrmap
	lb bc, 10, 3
	ld a, $2 ; "3" palette
	call FillBoxCGB
	hlcoord 0, 4, wAttrmap
	lb bc, 6, 3
	ld a, $3 ; "2" palette
	call FillBoxCGB
	hlcoord 17, 4, wAttrmap
	lb bc, 6, 3
	ld a, $3 ; "2" palette
	call FillBoxCGB
	hlcoord 0, 6, wAttrmap
	lb bc, 2, 3
	ld a, $4 ; "1" palette
	call FillBoxCGB
	hlcoord 17, 6, wAttrmap
	lb bc, 2, 3
	ld a, $4 ; "1" palette
	call FillBoxCGB
	hlcoord 4, 2, wAttrmap
	lb bc, 2, 12
	ld a, $1 ; Vileplume palette
	call FillBoxCGB
	hlcoord 3, 2, wAttrmap
	lb bc, 10, 1
	ld a, $1 ; lights palette
	call FillBoxCGB
	hlcoord 16, 2, wAttrmap
	lb bc, 10, 1
	ld a, $1 ; lights palette
	call FillBoxCGB
	hlcoord 0, 12, wAttrmap
	ld bc, 6 * SCREEN_WIDTH
	ld a, $7 ; text palette
	call ByteFill
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_BetaTitleScreen:
	ld hl, PalPacket_BetaTitleScreen + 1
	call CopyFourPalettes
	call WipeAttrmap
	ld de, wOBPals1
	ld a, PREDEFPAL_PACK
	call GetPredefPal
	call LoadHLPaletteIntoDE
	hlcoord 0, 6, wAttrmap
	lb bc, 12, SCREEN_WIDTH
	ld a, $1
	call FillBoxCGB
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_GSIntro:
	ld b, 0
	ld hl, .Jumptable
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.Jumptable:
	dw .ShellderLaprasScene
	dw .JigglypuffPikachuScene
	dw .StartersCharizardScene

.ShellderLaprasScene:
	ld hl, .ShellderLaprasBGPalette
	ld de, wBGPals1
	call LoadHLPaletteIntoDE
	ld hl, .ShellderLaprasOBPals
	ld de, wOBPals1
	ld bc, 2 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	call WipeAttrmap
	ret

.ShellderLaprasBGPalette:
INCLUDE "gfx/intro/gs_shellder_lapras_bg.pal"

.ShellderLaprasOBPals:
INCLUDE "gfx/intro/gs_shellder_lapras_ob.pal"

.JigglypuffPikachuScene:
	ld de, wBGPals1
	ld a, PREDEFPAL_GS_INTRO_JIGGLYPUFF_PIKACHU_BG
	call GetPredefPal
	call LoadHLPaletteIntoDE

	ld de, wOBPals1
	ld a, PREDEFPAL_GS_INTRO_JIGGLYPUFF_PIKACHU_OB
	call GetPredefPal
	call LoadHLPaletteIntoDE
	call WipeAttrmap
	ret

.StartersCharizardScene:
	ld hl, PalPacket_Pack + 1
	call CopyFourPalettes
	ld de, wOBPals1
	ld a, PREDEFPAL_GS_INTRO_STARTERS_TRANSITION
	call GetPredefPal
	call LoadHLPaletteIntoDE
	call WipeAttrmap
	ret

_CGB_BetaPoker:
	ld hl, BetaPokerPals
	ld de, wBGPals1
	ld bc, 5 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call ApplyPals
	call WipeAttrmap
	call ApplyAttrmap
	ret

_CGB_Diploma:
	ld hl, DiplomaPalettes
	ld de, wBGPals1
	assert DiplomaPalettes + 8 palettes == PartyMenuOBPals
	ld bc, 16 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM

	ld hl, PalPacket_Diploma + 1
	call CopyFourPalettes
	call WipeAttrmap
	call ApplyAttrmap
	ret

_CGB_MapPals:
	call LoadMapPals
	ld a, SCGB_MAPPALS
	ld [wDefaultSGBLayout], a
	ret

_CGB_PartyMenu:
	newfarcall PartyCardsUpdatePals
	call InitPartyMenuBGPal7
	call InitPartyMenuOBPals
	newfarjp PartyCardsDrawFollowerBadge

_CGB_Evolution:
	ld de, wBGPals1
	ld a, c
	and a
	jr z, .pokemon
	ld a, PREDEFPAL_BLACKOUT
	call GetPredefPal
	call LoadHLPaletteIntoDE
	jr .got_palette

.pokemon
	ld hl, wPartyMon1DVs
	ld bc, PARTYMON_STRUCT_LENGTH
	ld a, [wCurPartyMon]
	call AddNTimes
	ld c, l
	ld b, h
	push bc
	ld bc, MON_POKERUS - MON_DVS
	add hl, bc
	pop bc
	ld a, [wExpandedDex]
	and a
	ld a, [wPlayerHPPal]
	jr nz, .expanded
	newfarcall LoadMonRecordPalette
	jr .object_palette
.expanded
	newfarcall LoadExtendedRecordPalette
.object_palette
	ld hl, BattleObjectPals
	ld de, wOBPals1 palette PAL_BATTLE_OB_GRAY
	ld bc, 6 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM

.got_palette
	call WipeAttrmap
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_GSTitleScreen:
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	ld hl, UnusedGSTitleBGPals
	ld de, wBGPals1
	ld bc, 5 palettes
	ld a, BANK(UnusedGSTitleBGPals)
	call FarCopyBytes
	ld hl, UnusedGSTitleOBPals
	ld de, wOBPals1
	ld bc, 2 palettes
	ld a, BANK(UnusedGSTitleOBPals)
	call FarCopyBytes
	pop af
	ldh [rWBK], a
	ld a, SCGB_DIPLOMA
	ld [wDefaultSGBLayout], a
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_Unused0D:
	ld hl, PalPacket_Diploma + 1
	call CopyFourPalettes
	call WipeAttrmap
	call ApplyAttrmap
	ret

_CGB_UnownPuzzle:
	ld hl, PalPacket_UnownPuzzle + 1
	call CopyFourPalettes
	ld de, wOBPals1
	ld a, PREDEFPAL_UNOWN_PUZZLE
	call GetPredefPal
	call LoadHLPaletteIntoDE
	ldh a, [rWBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rWBK], a
	ld hl, wOBPals1
	ld a, LOW(palred 31 + palgreen 0 + palblue 0)
	ld [hli], a
	ld a, HIGH(palred 31 + palgreen 0 + palblue 0)
	ld [hl], a
	pop af
	ldh [rWBK], a
	call WipeAttrmap
	call ApplyAttrmap
	ret

_CGB_TrainerCard:
    xor a
	ld [wBattleWeather], a
	ld [wBattleTimeOfDay], a
	ld de, wBGPals1
	call GetPlayerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, FALKNER ; KRIS
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, BUGSY
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, WHITNEY
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, MORTY
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, CHUCK
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, JASMINE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, PRYCE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
    ld hl, .BadgePalettes
	ld bc, 8 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM

	; Palette 0 is the selected player color.
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_AREA
	xor a
	call ByteFill
	hlcoord 14, 1, wAttrmap
	lb bc, 7, 5
	xor a
	call FillBoxCGB
	; top-right corner still uses the player palette
	hlcoord 18, 1, wAttrmap
	ld [hl], $0
	hlcoord 3, 10, wAttrmap
    lb bc, 3, 3
	ld a, $1 ; falkner
	call FillBoxCGB
	hlcoord 7, 10, wAttrmap
    lb bc, 3, 3
	ld a, $2 ; bugsy
	call FillBoxCGB
	hlcoord 11, 10, wAttrmap
    lb bc, 3, 3
	ld a, $3 ; whitney
	call FillBoxCGB
	hlcoord 15, 10, wAttrmap
    lb bc, 3, 3
	ld a, $4 ; morty
	call FillBoxCGB
	hlcoord 3, 13, wAttrmap
    lb bc, 3, 3
	ld a, $5 ; chuck
	call FillBoxCGB
	hlcoord 7, 13, wAttrmap
    lb bc, 3, 3
	ld a, $6 ; jasmine
	call FillBoxCGB
	hlcoord 11, 13, wAttrmap
    lb bc, 3, 3
	ld a, $7 ; pryce
	call FillBoxCGB
	hlcoord 15, 13, wAttrmap
    lb bc, 3, 3
	ld a, $1 ; clair uses falkner/kris's palette
	call FillBoxCGB
	hlcoord 18, 1, wAttrmap
	ld [hl], $0
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.BadgePalettes:
INCLUDE "gfx/trainer_card/badges.pal"

_CGB_TrainerCardKanto:
	ld de, wBGPals1
	call GetPlayerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, MISTY
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, BROCK
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, LT_SURGE ; ERIKA
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, JANINE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, SABRINA
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, BLAINE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, BLUE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
    ld hl, .KantoBadgePalettes
	ld bc, 8 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM

	; Palette 0 is the selected player color.
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	xor a
	call ByteFill
	hlcoord 14, 1, wAttrmap
	lb bc, 7, 5
	xor a
	call FillBoxCGB
	hlcoord 3, 10, wAttrmap
    lb bc, 3, 3
	ld a, $2 ; brock
	call FillBoxCGB
	hlcoord 7, 10, wAttrmap
    lb bc, 3, 3
	ld a, $1 ; misty
	call FillBoxCGB
	hlcoord 11, 10, wAttrmap
    lb bc, 3, 3
	ld a, $3 ; lt.surge / erika
	call FillBoxCGB
	hlcoord 15, 10, wAttrmap
    lb bc, 3, 3
	ld a, $3 ; erika / lt.surge
	call FillBoxCGB
	hlcoord 3, 13, wAttrmap
    lb bc, 3, 3
	ld a, $4 ; janine
	call FillBoxCGB
	hlcoord 7, 13, wAttrmap
    lb bc, 3, 3
	ld a, $5 ; sabrina
	call FillBoxCGB
	hlcoord 11, 13, wAttrmap
    lb bc, 3, 3
	ld a, $6 ; blaine
	call FillBoxCGB
	hlcoord 15, 13, wAttrmap
    lb bc, 3, 3
	ld a, $7 ; blue
	call FillBoxCGB
; top-right corner uses the player palette.
	hlcoord 18, 1, wAttrmap
	ld [hl], $0
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.KantoBadgePalettes:
INCLUDE "gfx/trainer_card/kanto_badges.pal"

_CGB_MoveList:
	ld de, wBGPals1
	ld a, PREDEFPAL_GOLDENROD
	call GetPredefPal
	call LoadHLPaletteIntoDE
	ld a, [wPlayerHPPal]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, HPBarPals
	add hl, bc
	call LoadPalette_White_Col1_Col2_Black
	call WipeAttrmap
	hlcoord 11, 1, wAttrmap
	lb bc, 2, 9
	ld a, $1
	call FillBoxCGB
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_BetaPikachuMinigame:
	ld hl, PalPacket_BetaPikachuMinigame + 1
	call CopyFourPalettes
	call WipeAttrmap
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_PokedexSearchOption:
	ld de, wBGPals1
	call CheckPokedexColor
	call GetPredefPal
	call LoadHLPaletteIntoDE
	call WipeAttrmap
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_PackPals:
; pack pals
	ld hl, .ChrisPackPals
	ld de, wBGPals1
	ld bc, 6 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call .ApplyPlayerColor
	call WipeAttrmap
	hlcoord 0, 0, wAttrmap
	lb bc, 1, 12
	ld a, $1
	call FillBoxCGB
	hlcoord 12, 0, wAttrmap
	lb bc, 1, 8
	ld a, $2
	call FillBoxCGB
	hlcoord 7, 2, wAttrmap
	lb bc, 9, 1
	ld a, $3
	call FillBoxCGB
	hlcoord 0, 7, wAttrmap
	lb bc, 3, 5
	ld a, $4
	call FillBoxCGB
	hlcoord 0, 3, wAttrmap
	lb bc, 3, 5
	ld a, $5
	call FillBoxCGB
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.ApplyPlayerColor:
	ldh a, [rWBK]
	push af
	call GetPlayerPalettePointer
	inc hl
	inc hl
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	; Palette 0's pattern uses the selected player accent for both colored slots.
	ld a, [hli]
	ld [wBGPals1 palette 0 color 1], a
	ld [wBGPals1 palette 0 color 2], a
	ld a, [hl]
	ld [wBGPals1 palette 0 color 1 + 1], a
	ld [wBGPals1 palette 0 color 2 + 1], a
	pop af
	ldh [rWBK], a
	ret

.ChrisPackPals:
INCLUDE "gfx/pack/pack.pal"

_CGB_Pokepic:
	call _CGB_MapPals
	ld de, SCREEN_WIDTH
	hlcoord 0, 0, wAttrmap
	ld a, [wMenuBorderTopCoord]
.loop
	and a
	jr z, .found_top
	dec a
	add hl, de
	jr .loop

.found_top
	ld a, [wMenuBorderLeftCoord]
	ld e, a
	ld d, 0
	add hl, de
	ld a, [wMenuBorderTopCoord]
	ld b, a
	ld a, [wMenuBorderBottomCoord]
	inc a
	sub b
	ld b, a
	ld a, [wMenuBorderLeftCoord]
	ld c, a
	ld a, [wMenuBorderRightCoord]
	sub c
	inc a
	ld c, a
	ld a, PAL_BG_GRAY
	call FillBoxCGB

; The surrounding box stays gray, but the 7x7 picture interior uses PAL_BG_TEXT,
; matching Pokepic's palette load destination.
	call MenuBoxCoord2Attr
	ld de, SCREEN_WIDTH + 1
	add hl, de
	lb bc, 7, 7
	ld a, PAL_BG_TEXT
	call FillBoxCGB
	call ApplyAttrmap
	ret

_CGB_MagnetTrain: ; unused
	ld hl, PalPacket_MagnetTrain + 1
	call CopyFourPalettes
	call WipeAttrmap
	hlcoord 0, 4, wAttrmap
	lb bc, 10, SCREEN_WIDTH
	ld a, PAL_BG_GREEN
	call FillBoxCGB
	hlcoord 0, 6, wAttrmap
	lb bc, 6, SCREEN_WIDTH
	ld a, PAL_BG_RED
	call FillBoxCGB
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_GamefreakLogo:
	ld de, wBGPals1
	ld a, PREDEFPAL_GAMEFREAK_LOGO_BG
	call GetPredefPal
	call LoadHLPaletteIntoDE
	ld hl, .GamefreakDittoPalette
	ld de, wOBPals1
	call LoadHLPaletteIntoDE
	ld hl, .GamefreakDittoPalette
	ld de, wOBPals1 palette 1
	call LoadHLPaletteIntoDE
	call WipeAttrmap
	call ApplyAttrmap
	call ApplyPals
	ret

.GamefreakDittoPalette:
INCLUDE "gfx/splash/ditto.pal"

_CGB_PlayerOrMonFrontpicPals:
	; Shared frontpic callers supply species and DVs but no owning mon record.
	; Keep their species/shiny or zero-sentinel player fallback explicit.
	ld de, wBGPals1
	ld a, [wCurPartySpecies]
	ld bc, wTempMonDVs
	ld a, [wExpandedDex]
	and a
	ld a, [wCurPartySpecies]
	jr nz, .expanded
	call GetPlayerOrMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	jr .apply
.expanded
	newfarcall LoadExtendedDefaultPalette
.apply
	call WipeAttrmap
	call ApplyAttrmap
	call ApplyPals
	ret

_CGB_HallOfFameMonPals:
	; The ceremony keeps its egg-filtered PalettePairs in a transient list.
	newfarcall LoadHallOfFameMonPalette
	call WipeAttrmap
	call ApplyAttrmap
	call ApplyPals
	ret

_CGB_TradeTube:
	ld hl, PalPacket_TradeTube + 1
	call CopyFourPalettes
	ld hl, PartyMenuOBPals
	ld de, wOBPals1
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	ld de, wOBPals1 palette 7
	ld a, PREDEFPAL_TRADE_TUBE
	call GetPredefPal
	call LoadHLPaletteIntoDE
	call WipeAttrmap
	ret

_CGB_TrainerOrMonFrontpicPals:
	; Generic trainer/Pokemon frontpics have no stored PalettePair owner.
	ld de, wBGPals1
	ld a, [wCurPartySpecies]
	ld bc, wTempMonDVs
	ld a, [wExpandedDex]
	and a
	ld a, [wCurPartySpecies]
	jr nz, .expanded
	call GetFrontpicPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	jr .apply
.expanded
	newfarcall LoadExtendedDefaultPalette
.apply
	call WipeAttrmap
	call ApplyAttrmap
	call ApplyPals
	ret

_CGB_MysteryGift:
	ld hl, .MysteryGiftPalettes
	ld de, wBGPals1
	ld bc, 2 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call ApplyPals
	call WipeAttrmap
	hlcoord 3, 7, wAttrmap
	lb bc, 8, 14
	ld a, $1
	call FillBoxCGB
	hlcoord 1, 5, wAttrmap
	lb bc, 1, 18
	ld a, $1
	call FillBoxCGB
	hlcoord 1, 16, wAttrmap
	lb bc, 1, 18
	ld a, $1
	call FillBoxCGB
	hlcoord 0, 0, wAttrmap
	lb bc, 17, 2
	ld a, $1
	call FillBoxCGB
	hlcoord 18, 5, wAttrmap
	lb bc, 12, 1
	ld a, $1
	call FillBoxCGB
	call ApplyAttrmap
	ret

.MysteryGiftPalettes:
INCLUDE "gfx/mystery_gift/mystery_gift.pal"

.MysteryGiftPalette:
INCLUDE "gfx/mystery_gift/gs_mystery_gift.pal"
