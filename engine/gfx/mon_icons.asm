SetMenuMonIconColor:
	push hl
	push de
	push bc
	push af

	ld a, [wTempIconSpecies]
	ld [wCurPartySpecies], a
	call GetMenuMonIconPalette
	ld hl, wShadowOAMSprite00Attributes
	jp _ApplyMenuMonIconColor

SetMenuMonIconColor_NoShiny:
	push hl
	push de
	push bc
	push af

	ld a, [wTempIconSpecies]
	ld [wCurPartySpecies], a
	and a
	call GetMenuMonIconPalette_PredeterminedShininess
	ld hl, wShadowOAMSprite00Attributes
	jp _ApplyMenuMonIconColor

SetDexMonIconColor_NoShiny:
	push hl
	push de
	push bc
	push af

	ld a, [wTempIconSpecies]
	ld [wCurPartySpecies], a
	and a
	call GetDexMenuMonIconPalette
	ld hl, wShadowOAMSprite00Attributes
	push af
	ldh a, [hObjectStructIndex]
	swap a
	ld d, 0
	ld e, a
	add hl, de
	pop af
	jp _ApplyMenuMonIconColor
SetDexMonIconColor_SpritePage:
	push hl
	push de
	push bc
	push af

	ld a, [wTempIconSpecies]
	ld [wCurPartySpecies], a
	and a
	ld hl, wPokedexShinyToggle
	bit 0, [hl]
	jr z, .not_shiny
	scf
.not_shiny
	call GetDexMenuMonIconPalette
	ld hl, wShadowOAMSprite00Attributes
	push af
	ldh a, [hObjectStructIndex]
	swap a
	ld d, 0
	ld e, a
	add hl, de
	pop af
	jp _ApplyMenuMonIconColor
LoadPartyMenuMonIconColors:
	push hl
	push de
	push bc
	push af

	ld a, [wPartyCount]
	sub c
	ld [wCurPartyMon], a
	ld e, a
	ld d, 0

	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	ld [wCurPartySpecies], a
	cp EGG
	ld a, 0
	ld [wIconSpeciesHigh], a
	jr z, .native_palette
	ld a, MON_SPECIES_HIGH
	call GetPartyParamLocation
	ld a, [hl]
	ld [wIconSpeciesHigh], a
.native_palette
	ld a, MON_DVS
	call GetPartyParamLocation
	call GetMenuMonIconPalette
	newfarcall OverridePartyMenuIconPaletteWithCustom
	push af
	xor a
	ld [wIconSpeciesHigh], a
	pop af
	ld hl, wShadowOAMSprite00Attributes
	push af
	ld a, [wCurPartyMon]
	swap a
	ld d, 0
	ld e, a
	add hl, de
	pop af
	jp _ApplyMenuMonIconColor

_ApplyMenuMonIconColor:
	ld c, 4
	ld de, 4
.loop
	ld [hl], a
	add hl, de
	dec c
	jr nz, .loop
	; fallthrough
_FinishMenuMonIconColor:
	pop af
	pop bc
	pop de
	pop hl
	ret

GetStorageMonPalInBCDE::
	ld a, c
	cp EGG
	jr z, GetMonPalInBCDE
	ld a, [wBufferMonSpeciesHigh]
	and a
	jr z, GetMonPalInBCDE
	ld a, c
	newfarcall GetExtendedIconPalettes
	dec b
	jr z, .shiny
	swap a
.shiny
	and $f
	jr GetIconPalInBCDE

GetMonPalInBCDE:
; Sets BCDE to mon icon palette.
; Input: c = species, b = shininess (1=true, 0=false)
	ld hl, MonMenuIconPals
	dec c

	; This sets z if mon is shiny.
	dec b
	ld b, 0
	add hl, bc
	ld a, [hl]
	jr z, .shiny
	swap a
.shiny
	and $f

GetIconPalInBCDE::
; Sets BCDE to the two middle colors for icon palette index a.
	; Now we have the target color. Get the palette (+ 2 to avoid white).
	ld hl, PartyMenuOBPals + 2
	ld bc, 1 palettes
	call AddNTimes

	push hl
	ld a, BANK(PartyMenuOBPals)
	call GetFarWord
	ld b, h
	ld c, l
	pop hl
	inc hl
	inc hl
	ld a, BANK(PartyMenuOBPals)
	call GetFarWord
	ld d, h
	ld e, l
	ret

GetMenuMonIconPalette:
	ld c, l
	ld b, h
	farcall CheckShininess
GetMenuMonIconPalette_PredeterminedShininess:
	push af
	ld a, [wIconSpeciesHigh]
	jr ReadMonIconPalettes

GetDexMenuMonIconPalette:
	push af
	ld a, [wExpandedDex]
ReadMonIconPalettes:
	and a
	ld a, [wCurPartySpecies]
	jr nz, .expanded
	dec a
	ld c, a
	ld b, 0
	ld hl, MonMenuIconPals
	add hl, bc
	ld e, [hl]
	jr .ready
.expanded
	newfarcall GetExtendedIconPalettes
	ld e, a
.ready
	pop af
	jr c, .shiny
	ld a, e
	swap a
	and $f
	ld e, a
	ret
.shiny
    ld a, e
	and $f
	ld e, a
	ret

LoadMenuMonIcon:
	push hl
	push de
	push bc
	call .LoadIcon
	pop bc
	pop de
	pop hl
	ret

.LoadIcon:
	ld d, 0
	ld hl, .Jumptable
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.Jumptable:
; entries correspond to MONICON_* constants
	dw PartyMenu_InitAnimatedMonIcon    ; MONICON_PARTYMENU
	dw NamingScreen_InitAnimatedMonIcon ; MONICON_NAMINGSCREEN
	dw MoveList_InitAnimatedMonIcon     ; MONICON_MOVES
	dw Trade_LoadMonIconGFX             ; MONICON_TRADE
	dw Mobile_InitAnimatedMonIcon       ; MONICON_MOBILE1
	dw Mobile_InitPartyMenuBGPal71      ; MONICON_MOBILE2
	dw DexEvolution_InitAnimatedMonIcon
	dw DexPics_InitAnimatedMonIcon

Unused_GetPartyMenuMonIcon:
	call InitPartyMenuIcon
	call .GetPartyMonItemGFX
	call SetPartyMonIconAnimSpeed
	ret

.GetPartyMonItemGFX:
	push bc
	ldh a, [hObjectStructIndex]
	ld hl, wPartyMon1Item
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	pop bc
	ld a, [hl]
	and a
	jr z, .no_item
	push hl
	push bc
	ld d, a
	callfar ItemIsMail
	pop bc
	pop hl
	jr c, .not_mail
	ld a, $06
	jr .got_tile
.not_mail
	ld a, $05
	; fallthrough

.no_item
	ld a, $04
.got_tile
	ld hl, SPRITEANIMSTRUCT_FRAMESET_ID
	add hl, bc
	ld [hl], a
	ret

Mobile_InitAnimatedMonIcon:
	call InitPartyMenuIcon
	call SetPartyMonHeldItemFrameset
	call SetPartyMonIconAnimSpeed
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld a, SPRITE_ANIM_FUNC_NULL
	ld [hl], a
	ld hl, SPRITEANIMSTRUCT_XCOORD
	add hl, bc
	ld a, 9 * TILE_WIDTH
	ld [hl], a
	ld hl, SPRITEANIMSTRUCT_YCOORD
	add hl, bc
	ld a, 9 * TILE_WIDTH
	ld [hl], a
	ret

Mobile_InitPartyMenuBGPal71:
	call InitPartyMenuIcon
	call SetPartyMonIconAnimSpeed
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld a, SPRITE_ANIM_FUNC_NULL
	ld [hl], a
	ld hl, SPRITEANIMSTRUCT_XCOORD
	add hl, bc
	ld a, 3 * TILE_WIDTH
	ld [hl], a
	ld hl, SPRITEANIMSTRUCT_YCOORD
	add hl, bc
	ld a, 12 * TILE_WIDTH
	ld [hl], a
	ld a, c
	ld [wc608], a
	ld a, b
	ld [wc608 + 1], a
	ret

PartyMenu_InitAnimatedMonIcon:
	call InitPartyMenuIcon
	ld a, [wCurIcon]
	cp ICON_EGG
	jr z, .speed
	ld hl, SPRITEANIMSTRUCT_FRAMESET_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FRAMESET_PARTY_MON_WALK
.speed
	call SetPartyMonIconAnimSpeed
	ret

SetPartyMonHeldItemFrameset:
	push bc
	ldh a, [hObjectStructIndex]
	ld hl, wPartyMon1Item
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	pop bc
	ld a, [hl]
	and a
	ret z
	push hl
	push bc
	ld d, a
	callfar ItemIsMail
	pop bc
	pop hl
	jr c, .mail
	ld a, SPRITE_ANIM_FRAMESET_PARTY_MON_WITH_ITEM
	jr .okay

.mail
	ld a, SPRITE_ANIM_FRAMESET_PARTY_MON_WITH_MAIL
.okay
	ld hl, SPRITEANIMSTRUCT_FRAMESET_ID
	add hl, bc
	ld [hl], a

	; The mobile layout still embeds the marker in the bottom-left
	; quadrant, so give that OAM object the marker palette explicitly.
	ldh a, [hObjectStructIndex]
	swap a ; four OAM objects per party icon
	ld e, a
	ld d, 0
	ld hl, wShadowOAMSprite00Attributes + 2 * OBJ_SIZE
	add hl, de
	ld [hl], PAL_OW_RED
	ret

InitPartyMenuIcon:
	call LoadPartyMenuMonIconColors
	ld a, [wCurIconTile]
	push af
	ldh a, [hObjectStructIndex]
	ld hl, wPartySpecies
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ld [wCurIcon], a
	ldh a, [hObjectStructIndex]
	ld hl, wPartyMon1SpeciesHigh
	call GetPartyLocation
	ld a, [hl]
	ld [wIconSpeciesHigh], a
	call GetMemIconGFX
	xor a
	ld [wIconSpeciesHigh], a
	ldh a, [hObjectStructIndex]
	and 1
	ld e, 19
	jr z, .x
	ld e, 99
.x
	ldh a, [hObjectStructIndex]
	srl a
	ld d, a
	add a
	add a
	add d
	add a
	add a
	add a
	add 32
	ld d, a
; type is partymon icon
	ld a, SPRITE_ANIM_OBJ_PARTY_MON
	call _InitSpriteAnimStruct
	pop af
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], a
	ret

SetPartyMonIconAnimSpeed:
	push bc
	ldh a, [hObjectStructIndex]
	ld b, a
	call .getspeed
	ld a, b
	pop bc
	ld hl, SPRITEANIMSTRUCT_DURATIONOFFSET
	add hl, bc
	ld [hl], a
	rlca
	rlca
	ld hl, SPRITEANIMSTRUCT_VAR2
	add hl, bc
	ld [hl], a
	ret

.getspeed
	farcall PlacePartymonHPBar
	call GetHPPal
	ld e, d
	ld d, 0
	ld hl, .speeds
	add hl, de
	ld b, [hl]
	ret

.speeds
	db $00 ; HP_GREEN
	db $40 ; HP_YELLOW
	db $80 ; HP_RED

NamingScreen_InitAnimatedMonIcon:
	ld hl, wTempMonDVs
	call SetMenuMonIconColor
	ld a, [wTempIconSpecies]
	ld [wCurIcon], a
	xor a
	call GetIconGFX
	depixel 4, 4, 4, 0
	ld a, SPRITE_ANIM_OBJ_PARTY_MON
	call _InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_NULL
	ret

MoveList_InitAnimatedMonIcon:
	ld a, MON_SPECIES_HIGH
	call GetPartyParamLocation
	ld a, [hl]
	ld [wIconSpeciesHigh], a
	ld a, MON_DVS
	call GetPartyParamLocation
	call SetMenuMonIconColor
	ld a, [wTempIconSpecies]
	ld [wCurIcon], a
	xor a
	call GetIconGFX
	xor a
	ld [wIconSpeciesHigh], a
	ld d, 3 * TILE_WIDTH + 2 ; depixel 3, 4, 2, 4
	ld e, 4 * TILE_WIDTH + 4
	ld a, SPRITE_ANIM_OBJ_PARTY_MON
	call _InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_NULL
	ret

DexEvolution_InitAnimatedMonIcon:
	ld a, [wStatsScreenFlags]
	inc a
	ld c, 32
	call SimpleMultiply
	add $28
	ld d, a
	ld e, $19
	jr InitPositionedDexMonIcon

DexPics_InitAnimatedMonIcon:
	ld de, $8820
InitPositionedDexMonIcon:
	ld a, [wCurPartySpecies]
	push af
	push de
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
	call SetDexMonIconColor_NoShiny
	
	ld a, [wTempIconSpecies]
	ld [wCurIcon], a
	ld a, [wExpandedDex]
	ld [wIconSpeciesHigh], a
	call GetMemIconGFX
	xor a
	ld [wIconSpeciesHigh], a
	pop de
	ld a, SPRITE_ANIM_OBJ_PARTY_MON
	call _InitSpriteAnimStruct

	ld a, [wCurIconTile]
	sub 10
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], a

	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_NULL
	
	pop af
	ld [wCurPartySpecies], a
	ret
Trade_LoadMonIconGFX:
	ld a, [wTempIconSpecies]
	ld [wCurIcon], a
	ld a, $62
	ld [wCurIconTile], a
	call GetMemIconGFX
	ret

GetSpeciesIcon:
; Load species icon into VRAM at tile a
	push de
	ld a, MON_DVS
	call GetPartyParamLocation
	call SetMenuMonIconColor
	ld a, [wTempIconSpecies]
	ld [wCurIcon], a
	pop de
	ld a, e
	call GetIconGFX
	ret

FlyFunction_GetMonIcon:
	push de
	ld a, [wTempIconSpecies]
	ld [wCurIcon], a
	pop de
	ld a, e
	call GetIcon_a

	; Edit the OBJ 0 palette so that the cursor Pokémon has the right colors.
	ld a, MON_DVS
	call GetPartyParamLocation
	call GetMenuMonIconPalette
	add a
	add a
	add a
	ld e, a
	farcall SetFirstOBJPalette
	ret

GetMonIconDE: ; unreferenced
	push de
	ld a, [wTempIconSpecies]
	ld [wCurIcon], a
	pop de
	call GetIcon_de
	ret

GetMemIconGFX:
	ld a, [wCurIconTile]
GetIconGFX:
	call GetIcon_a
	ld de, 8 tiles
	add hl, de
	ld de, HeldItemIcons
	lb bc, BANK(HeldItemIcons), 2
	call GetGFXUnlessMobile
	ld a, [wCurIconTile]
	add 10
	ld [wCurIconTile], a
	ret

HeldItemIcons:
INCBIN "gfx/stats/mail.2bpp"
INCBIN "gfx/stats/item.2bpp"

GetIcon_de:
; Load icon graphics into VRAM starting from tile de.
	ld l, e
	ld h, d
	jr GetIcon

GetIcon_a:
; Load icon graphics into VRAM starting from tile a.
	ld l, a
	ld h, 0

GetIcon:
; Load icon graphics into VRAM starting from tile hl.

; One tile is 16 bytes long.
rept 4
	add hl, hl
endr

	ld de, vTiles0
	add hl, de
	push hl

	ld a, [wCurIcon]
	push hl
	call GetMenuMonIconPointer
	pop hl

	call GetGFXUnlessMobile

	pop hl
	ret

GetMenuMonIconPointer:
	cp ICON_EGG
	jr z, .egg
	push af
	ld a, [wIconSpeciesHigh]
	and a
	jr z, .native_icon
	pop af
	newfarjp GetExtendedIconPointer
.native_icon
	pop af
	and a
	jr z, .fallback
	cp NUM_POKEMON + 1
	jr c, .species
.fallback
	ld a, BULBASAUR
.species
	newfarcall GetSharedMonSprite
	ld c, 8
	ret
.egg
	ld de, EggIcon
	lb bc, BANK(EggIcon), 8
	ret

GetGFXUnlessMobile:
	ld a, [wLinkMode]
	cp LINK_MOBILE
	jp nz, Request2bpp
	jp Get2bppViaHDMA


GetStorageIcon_a:
; Load frame 1 icon graphics into VRAM starting from tile a
	ld l, a ; no-optimize hl|bc|de = a * 16 (rept)
	ld h, 0
rept 4
	add hl, hl
endr
	ld de, vTiles0
	add hl, de
	; fallthrough
GetStorageIcon:
	push hl
	ld a, [wBufferMonSpeciesHigh]
	ld [wIconSpeciesHigh], a
	ld a, [wCurIcon]
	call GetMenuMonIconPointer
	xor a
	ld [wIconSpeciesHigh], a
	ld c, 4
	pop hl
	newfarjp BillsPC_SafeGet2bpp

FreezeMonIcons:
	ld hl, wSpriteAnimationStructs
	ld e, PARTY_LENGTH
	ld a, [wMenuCursorY]
	ld d, a
.loop
	ld a, [hl]
	and a
	jr z, .next
	cp d
	jr z, .loadwithtwo
	ld a, SPRITE_ANIM_FUNC_PARTY_MON_SELECTED
	jr .ok

.loadwithtwo
	ld a, SPRITE_ANIM_FUNC_PARTY_MON_SWITCH

.ok
	push hl
	ld c, l
	ld b, h
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], a
	pop hl

.next
	ld bc, $10
	add hl, bc
	dec e
	jr nz, .loop
	ret

UnfreezeMonIcons:
	ld hl, wSpriteAnimationStructs
	ld e, PARTY_LENGTH
.loop
	ld a, [hl]
	and a
	jr z, .next
	push hl
	ld c, l
	ld b, h
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_PARTY_MON
	pop hl
.next
	ld bc, $10
	add hl, bc
	dec e
	jr nz, .loop
	ret

HoldSwitchmonIcon:
	ld hl, wSpriteAnimationStructs
	ld e, PARTY_LENGTH
	ld a, [wSwitchMon]
	ld d, a
.loop
	ld a, [hl]
	and a
	jr z, .next
	cp d
	jr z, .is_switchmon
	ld a, SPRITE_ANIM_FUNC_PARTY_MON_SELECTED
	jr .join_back

.is_switchmon
	ld a, SPRITE_ANIM_FUNC_PARTY_MON_SWITCH
.join_back
	push hl
	ld c, l
	ld b, h
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], a
	pop hl
.next
	ld bc, $10
	add hl, bc
	dec e
	jr nz, .loop
	ret

INCLUDE "data/pokemon/menu_icon_pals.asm"
