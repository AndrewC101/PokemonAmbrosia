ShowFieldMovePreview_Cut::
; Cut already closes text and refreshes the map around its own BG animation path.
; Reusing the generic preview redraws here is the one difference that correlates
; with the Cut-only corruption, so keep this variant to just the centered pic.
	jp FieldMovePreview_DoPreview

ShowFieldMovePreview::
; Match the script refresh path so the preview starts and ends on a clean map.
	xor a
	ldh [hBGMapMode], a
	call LoadOverworldTilemapAndAttrmapPals
	call GetMovementPermissions
	farcall HDMATransferTilemapAndAttrmap_Overworld
	call UpdateSprites

	call FieldMovePreview_DoPreview

	xor a
	ldh [hBGMapMode], a
	call LoadOverworldTilemapAndAttrmapPals
	call GetMovementPermissions
	farcall HDMATransferTilemapAndAttrmap_Overworld
	call UpdateSprites
	ret

FieldMovePreview_DoPreview:
; Resolve the acting party mon's species for the shared Pokepic routine.
	ld a, [wCurPartyMon]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	ld [wCurPartySpecies], a

	farcall PartyMonPokepic
	newfarcall GetSelectedPartySpecies
	newfarcall PlaySpeciesCry
	farcall ClosePokepic
	ret

GetFieldMovePreviewSpeciesHigh::
	ld a, MON_SPECIES_HIGH
	call GetPartyParamLocation
	ld a, [hl]
	ret

ApplyFieldMovePreviewPalette::
; Use the acting party mon's real palette, including its stored custom pair.
	ldh a, [hCGB]
	and a
	ret z

	call GetFieldMovePreviewSpeciesHigh
	push af
	ld hl, wPartyMon1DVs
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld b, h
	ld c, l
	push bc
	ld bc, MON_POKERUS - MON_DVS
	add hl, bc
	pop bc
	ld de, wBGPals1 palette PAL_BG_TEXT
	pop af
	and a
	ld a, [wCurPartySpecies]
	jr nz, .extended
	newfarcall LoadMonRecordPalette
	jr .apply
.extended
	newfarcall LoadExtendedRecordPalette
.apply
	farcall ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret
