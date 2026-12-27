SECTION "Species identity", ROMX

GetMonSpeciesWord::
	ld c, [hl]
	push hl
	ld de, MON_SPECIES_HIGH
	add hl, de
	ld b, [hl]
	pop hl
	ret

GetBattleMonBaseData::
	push bc
	call GetPlayerSpecies
	jr LoadBattleSpeciesBaseData

GetPlayerSpecies::
	ld a, [wBattleMonSpeciesHigh]
	ld b, a
	ld a, [wBattleMonSpecies]
	ld c, a
	ret

GetEnemyMonBaseData::
	push bc
	call GetEnemySpecies
LoadBattleSpeciesBaseData:
	call GetSpeciesBaseData
	pop bc
	ret

GetEnemySpecies::
	ldh a, [rWBK]
	push af
	ld a, BANK(wEnemyMonSpecies)
	ldh [rWBK], a
	ld a, [wEnemyMonSpeciesHigh]
	ld b, a
	ld a, [wEnemyMonSpecies]
	ld c, a
	pop af
	ldh [rWBK], a
	ret

GetRecordBaseData::
	push bc
	push de
	call GetMonSpeciesWord
	call GetSpeciesBaseData
	pop de
	pop bc
	ret

GetIncomingSpeciesHigh::
	ld a, [wScriptedWildSpeciesHigh]
	push hl
	ld hl, wGiftSpeciesHigh
	or [hl]
	pop hl
	ret

GetIncomingSpeciesBaseData::
	push bc
	call GetIncomingSpeciesHigh
	ld b, a
	ld a, [wCurPartySpecies]
	ld c, a
	call GetSpeciesBaseData
	pop bc
	ret

GetBreedMon1BaseData::
	push bc
	ld a, [wBreedMon1SpeciesHigh]
	ld b, a
	ld a, [wBreedMon1Species]
	jr LoadShortRecordSpecies

GetBreedMon2BaseData::
	push bc
	ld a, [wBreedMon2SpeciesHigh]
	ld b, a
	ld a, [wBreedMon2Species]
	jr LoadShortRecordSpecies

GetEggBaseData::
	push bc
	ld a, [wEggMonSpeciesHigh]
	ld b, a
	ld a, [wEggMonSpecies]
LoadShortRecordSpecies:
	ld c, a
	call GetSpeciesBaseData
	pop bc
	ret

GetSpeciesBaseData::
	ld a, c
	ld [wCurSpecies], a
	bit 0, b
	jp z, GetBaseData
	push hl
	push de
	push bc
	ld a, c
	ld e, EXT_BASE_DATA
	call GetExtendedPointer
	ld h, d
	ld l, e
	ld de, wCurBaseData
	ld bc, BASE_DATA_SIZE
	call FarCopyBytes
	pop bc
	pop de
	pop hl
	ret

GetSpeciesTableRow::
	ld a, b
	and a
	jr z, .native
	cp 1
	jr nz, .unassigned
	ld a, c
	dec a
	cp NUM_EXTENDED_SPECIES
	jr nc, .unassigned
	push hl
	ld c, a
	ld b, 0
	ld hl, NUM_POKEMON
	add hl, bc
	ld b, h
	ld c, l
	pop hl
	scf
	ret
.native
	ld a, c
	dec a
	cp NUM_POKEMON
	jr nc, .unassigned
	ld c, a
	scf
	ret
.unassigned
	and a
	ret

GetExtendedField::
	push bc
	ld hl, ExtendedSpecies
	dec a
	ld bc, EXT_SPECIES_LENGTH
	call AddNTimes
	ld c, e
	ld b, 0
	add hl, bc
	pop bc
	ret

GetExtendedPointer::
	push hl
	call GetExtendedField
	ld a, [hli]
	ld e, [hl]
	inc hl
	ld d, [hl]
	pop hl
	ret

GetExtendedLearnset::
	push de
	ld e, EXT_LEARNSET
	call GetExtendedPointer
	ld h, d
	ld l, e
	ld b, a
	ld [wLearnsetBank], a
	pop de
	ret

GetExtendedEvolution::
	push hl
	push de
	ld e, EXT_EVOLUTION
	call GetExtendedField
	ld a, [hli]
	ld c, [hl]
	inc hl
	ld b, [hl]
	pop de
	pop hl
	ret

GetExtendedHatchSpecies::
	push hl
	push de
	ld e, EXT_HATCH_SPECIES
	call GetExtendedField
	ld c, [hl]
	inc hl
	ld b, [hl]
	pop de
	pop hl
	ret

HasExtendedThickFat::
	push hl
	push de
	ld e, EXT_ABILITY_FLAGS
	call GetExtendedField
	ld a, [hl]
	rra
	pop de
	pop hl
	ret

GetExtendedSwitchEffects::
	push hl
	push de
	ld e, EXT_SWITCH_EFFECTS
	call GetExtendedField
	ld a, [hl]
	pop de
	pop hl
	ret

GetIncomingSpeciesName::
	call GetIncomingSpeciesHigh
	jp z, GetPokemonName
	ld a, [wCurPartySpecies]
GetExtendedSpeciesName::
	push hl
	ld e, EXT_NAME
	call GetExtendedPointer
	ld h, d
	ld l, e
	ld de, wStringBuffer1
	ld bc, MON_NAME_LENGTH
	call FarCopyBytes
	ld de, wStringBuffer1
	pop hl
	ret

RecordIncomingExtendedCaught::
	push bc
	push de
	push hl
	call InitExpandedDexFlags
	ld a, [wCurPartySpecies]
	call SetExpandedSeenAndCaughtMon
	pop hl
	pop de
	pop bc
	ret

GetBattleSpeciesNumber::
	push bc
	and a
	jr z, .player
	call GetEnemySpecies
	jr .check
.player
	call GetPlayerSpecies
.check
	ld a, b
	and a
	ld a, 0
	jr nz, .done
	ld a, c
.done
	pop bc
	ret

CheckEnemyCaught::
	call GetEnemySpecies
	bit 0, b
	ld a, c
	jp nz, CheckExpandedCaughtMon
	dec a
	jp CheckCaughtMon

MarkEnemyCaught::
	call GetEnemySpecies
	bit 0, b
	ld a, c
	jp nz, SetExpandedSeenAndCaughtMon
	dec a
	jp SetSeenAndCaughtMon

GetDexPokemonName::
	ld a, [wExpandedDex]
	and a
	jp z, GetPokemonName
	ld a, [wNamedObjectIndex]
	jr GetExtendedSpeciesName

GetDexBaseData::
	ld a, [wExpandedDex]
	and a
	jp z, GetBaseData
	push bc
	ld b, a
	ld a, [wCurSpecies]
	ld c, a
	call GetSpeciesBaseData
	pop bc
	ret

PlayDexMonCry::
	push af
	ld a, [wExpandedDex]
	and a
	jr nz, .expanded
	pop af
	jp PlayMonCry2
.expanded
	pop af
	jp PlayExtendedSpeciesCry

GetDexMonFrontpic::
	ld a, [wExpandedDex]
	and a
	jr nz, .expanded
	predef GetMonFrontpic
	ret
.expanded
	ld a, [wCurPartySpecies]
	newfarjp GetExtendedFrontpic

GetDexMonBackpic::
	ld a, [wExpandedDex]
	and a
	jr nz, .expanded
	predef GetMonBackpic
	ret
.expanded
	ld a, [wCurPartySpecies]
	newfarjp GetExtendedBackpic

PrepDexMonFrontpic::
	ld a, [wExpandedDex]
	and a
	jp z, _PrepMonFrontpic
	push hl
	ld a, [wCurPartySpecies]
	call LoadExtendedFrontpic
	pop hl
	xor a
	ldh [hGraphicStartTile], a
	lb bc, 7, 7
	predef PlaceGraphic
	xor a
	ld [wBoxAlignment], a
	ret

GetDexIconPointer::
	ld c, a
	ld a, [wExpandedDex]
	and a
	ld a, c
	jr nz, GetExtendedIconPointer
	newfarjp GetSharedMonSprite

GetExtendedFollowerPointer::
	ld e, EXT_FOLLOWER
	call GetExtendedPointer
	ld b, a
	ld c, 8
	scf
	ret

GetExtendedIconPointer::
	ld e, EXT_ICON
	call GetExtendedPointer
	ld b, a
	ld c, 8
	ret

GetExtendedIconPalettes::
	push hl
	ld e, EXT_ICON_PALETTES
	call GetExtendedField
	ld a, [hl]
	pop hl
	ret

GetExtendedPalettePointer::
	ld e, EXT_PALETTES
	jp GetExtendedPointer

GetExtendedDexPalette::
	push de
	call GetExtendedPalettePointer
	ld h, d
	ld l, e
	push af
	ld a, [wPokedexShinyToggle]
	rrca
	jr nc, .normal
	ld bc, 2 * COLOR_SIZE
	add hl, bc
.normal
	pop af
	ld de, wMonResolvedPalette
	ld bc, 2 * COLOR_SIZE
	call FarCopyBytes
	ld hl, wMonResolvedPalette
	pop de
	ret

InitExpandedDexFlags::
	ld hl, wExpandedDexFlagsSignature
	ld a, [hli]
	cp $ba
	jr nz, .initialize
	ld a, [hl]
	cp $51
	ret z
.initialize
	ld hl, wExpandedDexFlagsStart
	ld bc, wExpandedDexFlagsEnd - wExpandedDexFlagsStart
	xor a
	call ByteFill
	ld a, $ba
	ld [wExpandedDexFlagsSignature], a
	ld a, $51
	ld [wExpandedDexFlagsSignature + 1], a
	ld hl, wPokedexCaught + 31
	bit 5, [hl]
	jr z, .seen
	res 5, [hl]
	ld hl, wExpandedDexCaught
	set 0, [hl]
.seen
	ld hl, wPokedexSeen + 31
	bit 5, [hl]
	ret z
	res 5, [hl]
	ld hl, wExpandedDexSeen
	set 0, [hl]
	ret

SetExpandedSeenAndCaughtMon::
	push af
	ld c, a
	dec c
	ld hl, wExpandedDexCaught
	ld b, SET_FLAG
	call PokedexFlagAction
	pop af
SetExpandedSeenMon::
	ld c, a
	dec c
	ld hl, wExpandedDexSeen
	ld b, SET_FLAG
	jp PokedexFlagAction

CheckExpandedCaughtMon::
	ld hl, wExpandedDexCaught
	jr CheckExpandedDexFlag

CheckExpandedSeenMon::
	ld hl, wExpandedDexSeen
CheckExpandedDexFlag:
	ld c, a
	dec c
	ld b, CHECK_FLAG
	jp PokedexFlagAction

DexNumberForDisplay::
	ld c, a
	ld b, 0
	ld a, [wExpandedDex]
	and a
	ret z
	jr ExtendedNumberForDisplay

ExtendedNumberForDisplay::
	push hl
	ld hl, NUM_POKEMON
	add hl, bc
	ld b, h
	ld c, l
	pop hl
	ret

DecodeBoxSpecies::
	ld b, a
	and %01111110
	jr nz, .invalid
	push bc
	res 7, b
	call GetSpeciesTableRow
	pop bc
	jr nc, .invalid
	ld a, c
	bit 7, b
	jr z, .not_egg
	ld a, EGG
.not_egg
	res 7, b
	and a
	ret
.invalid
	scf
	ret

CheckPartyForExpandedSpecies::
	xor a
	ld [wScriptVar], a
	ld a, [wPartyCount]
	and a
	ret z
	ld b, a
	ld hl, wPartyMon1SpeciesHigh
	ld de, PARTYMON_STRUCT_LENGTH
.loop
	ld a, [hl]
	and a
	jr nz, .found
	add hl, de
	dec b
	jr nz, .loop
	ret
.found
	ld a, TRUE
	ld [wScriptVar], a
	ret

ImportLegacyLinkStatus::
	push de
	ld b, PARTY_LENGTH
	ld de, PARTYMON_STRUCT_LENGTH - 1
.loop
	ld a, [hli]
	res MON_TOXIC_F, a
	bit PSN, a
	jr z, .store
	bit 0, [hl]
	jr z, .store
	set MON_TOXIC_F, a
.store
	ld [hld], a
	inc hl
	ld [hl], 0
	add hl, de
	dec b
	jr nz, .loop
	pop de
	ret

ExportLegacyLinkStatus::
	push de
	ld b, PARTY_LENGTH
	ld de, PARTYMON_STRUCT_LENGTH - 1
.loop
	ld a, [hl]
	res MON_TOXIC_F, [hl]
	inc hl
	rlca
	and 1
	ld [hl], a
	add hl, de
	dec b
	jr nz, .loop
	pop de
	ret

PlayExtendedSpeciesCry::
	push de
	push hl
	push bc
	ld e, EXT_CRY
	call GetExtendedField
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc hl
	ld a, [hli]
	ld [wCryPitch], a
	ld a, [hli]
	ld [wCryPitch + 1], a
	ld a, [hli]
	ld [wCryLength], a
	ld a, [hl]
	ld [wCryLength + 1], a
	newfarcall _PlayCry
	pop bc
	pop hl
	pop de
	ret

PlayEnemyBattleCry::
	ld a, [wEnemyMonSpeciesHigh]
	and a
	ld a, [wEnemyMonSpecies]
	jr nz, PlayExtendedSpeciesCry
	ld a, [wTempEnemyMonSpecies]
	jp PlayStereoCry

PlayPlayerBattleCry::
	ld a, [wBattleMonSpeciesHigh]
	and a
	ld a, [wBattleMonSpecies]
	jr nz, PlayExtendedSpeciesCry
	jp PlayStereoCry

LoadExtendedBackpic::
	ld de, vTiles2 tile $31
	newfarjp GetExtendedBackpic

LoadExtendedFrontpic::
	ld de, vTiles2
	newfarjp GetExtendedFrontpic

INCLUDE "data/pokemon/extended_species.asm"
INCLUDE "data/pokemon/extended_learnsets.asm"
INCLUDE "data/pokemon/extended_graphics.asm"
