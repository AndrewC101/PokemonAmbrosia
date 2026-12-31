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

GetIncomingSpeciesBaseData::
	push bc
	ld a, [wCurPartySpeciesHigh]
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

GetSpeciesBaseDataPointer:
	ld a, c
	bit 0, b
	jr nz, .expanded
	dec a
	ld hl, BaseData
	ld bc, BASE_DATA_SIZE
	call AddNTimes
	ld a, BANK(BaseData)
	ret
.expanded
	ld e, EXT_BASE_DATA
	call GetExtendedPointer
	ld h, d
	ld l, e
	ret

GetSpeciesGenderRatio::
	call GetSpeciesBaseDataPointer
	ld de, BASE_GENDER
	add hl, de
	jp GetFarByte

GetSpeciesTypes::
	push bc
	call GetSpeciesBaseDataPointer
	ld de, BASE_TYPES
	add hl, de
	call GetFarWord
	ld d, h
	ld e, l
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
	call GetSpeciesBaseDataPointer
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

GetSpeciesEvosAttacks::
	ld a, c
	bit 0, b
	jr nz, .expanded
	dec bc
	ld hl, EvosAttacksPointers
	add hl, bc
	add hl, bc
	ld a, BANK(EvosAttacksPointers)
	call GetFarWord
	ld b, BANK("Evolutions and Attacks")
	ret
.expanded
	push de
	ld e, EXT_LEARNSET
	call GetExtendedPointer
	ld h, d
	ld l, e
	ld b, a
	pop de
	ret

SpeciesEvolvesWithItem::
	push af
	call GetSpeciesEvosAttacks
.loop
	ld a, b
	call GetFarByte
	and a
	jr z, .none
	inc hl
	and $7f
	cp EVOLVE_ITEM
	jr z, .item
	cp EVOLVE_STAT
	jr nz, .skip
	inc hl
.skip
	inc hl
	inc hl
	jr .loop
.item
	ld a, b
	call GetFarByte
	ld c, a
	pop af
	cp c
	jr z, .found
	push af
	jr .skip
.none
	pop af
	xor a
	ret
.found
	ld a, 1
	ret

GetSpeciesLearnset::
	call GetSpeciesEvosAttacks
	ld a, b
	ld [wLearnsetBank], a
.loop
	ld a, b
	call GetFarByte
	inc hl
	and a
	ret z
	and $7f
	cp EVOLVE_STAT
	jr nz, .skip
	inc hl
.skip
	inc hl
	inc hl
	jr .loop

GetFirstSpeciesEvolution::
	push de
	push hl
	call GetSpeciesEvosAttacks
	ld a, b
	call GetFarByte
	ld de, 0
	ld c, a
	and a
	jr z, .done
	inc hl
	ld a, b
	call GetFarByte
	ld e, a
	ld a, c
	rlca
	and 1
	ld d, a
	ld a, c
	and $7f
	cp EVOLVE_ITEM
	jr nz, .target
	set 7, e
.target
	inc hl
	ld a, b
	call GetFarByte
	ld c, a
.done
	ld b, d
	ld a, e
	pop hl
	pop de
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

GetIncomingSpeciesName::
	ld a, [wCurPartySpeciesHigh]
	and a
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
	call GetBattleSpecies
	ld a, b
	and a
	ld a, 0
	jr nz, .done
	ld a, c
.done
	pop bc
	ret

GetBattleSpecies::
	and a
	jp z, GetPlayerSpecies
	jp GetEnemySpecies

CheckEnemyCaught::
	call GetEnemySpecies
	bit 0, b
	ld a, c
	jp nz, CheckExpandedCaughtMon
	dec a
	jp CheckCaughtMon

MarkEnemySeen::
	call GetEnemySpecies
	bit 0, b
	ld a, c
	jp nz, SetExpandedSeenMon
	dec a
	jp SetSeenMon

MarkEnemyCaught::
	call GetEnemySpecies
MarkSpeciesCaught::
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
GetSpeciesFrontpic::
	and a
	jr nz, .expanded
	predef GetMonFrontpic
	ret
.expanded
	ld a, [wCurPartySpecies]
	newfarjp GetExtendedFrontpic

GetDexMonBackpic::
	ld a, [wExpandedDex]
GetSpeciesBackpic::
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
	call GetPlayerSpecies
PlaySpeciesStereoCry::
	bit 0, b
	ld a, c
	jr nz, PlayExtendedSpeciesCry
	jp PlayStereoCry

LoadExtendedBackpic::
	ld de, vTiles2 tile $31
	newfarjp GetExtendedBackpic

LoadExtendedFrontpic::
	ld de, vTiles2
	newfarjp GetExtendedFrontpic

GetNativeRecordSpecies::
	push bc
	push de
	call GetMonSpeciesWord
	ld a, b
	and a
	ld a, 0
	jr nz, .done
	ld a, c
.done
	pop de
	pop bc
	ret

GetSelectedPartySpecies::
	ld a, [wCurPartyMon]
GetPartySpeciesWord::
	push hl
	push de
	ld hl, wPartyMon1Species
	call GetPartyLocation
	call GetMonSpeciesWord
	pop de
	pop hl
	ret

GetNativeSelectedPartySpecies::
	push bc
	call GetSelectedPartySpecies
	ld a, b
	and a
	ld a, 0
	jr nz, .done
	ld a, c
.done
	pop bc
	ret

GetSelectedPartyBaseData::
	push bc
	call GetSelectedPartySpecies
	call GetSpeciesBaseData
	pop bc
	ret

GetSelectedPartySpeciesName::
	call GetSelectedPartySpecies
GetSpeciesName::
	ld a, c
	ld [wNamedObjectIndex], a
	bit 0, b
	jp z, GetPokemonName
	jp GetExtendedSpeciesName

GetBreedMon1SpeciesWord::
	ld a, [wBreedMon1SpeciesHigh]
	ld b, a
	ld a, [wBreedMon1Species]
	ld c, a
	ret

GetBreedMon2SpeciesWord::
	ld a, [wBreedMon2SpeciesHigh]
	ld b, a
	ld a, [wBreedMon2Species]
	ld c, a
	ret

GetNativeBreedMon1Species::
	ld a, [wBreedMon1SpeciesHigh]
	and a
	ld a, 0
	ret nz
	ld a, [wBreedMon1Species]
	ret

GetNativeBreedMon2Species::
	ld a, [wBreedMon2SpeciesHigh]
	and a
	ld a, 0
	ret nz
	ld a, [wBreedMon2Species]
	ret

GetHatchSpeciesWord::
	ld a, c
	bit 0, b
	jp nz, GetExtendedHatchSpecies
	ld a, [wCurPartySpecies]
	push af
	ld a, c
	ld [wCurPartySpecies], a
.ancestor
	newfarcall GetPreEvolution
	jr c, .ancestor
	ld a, [wCurPartySpecies]
	ld c, a
	ld b, 0
	pop af
	ld [wCurPartySpecies], a
	ret

GetOriginalWildSpecies::
	ld a, [wScriptedWildSpeciesHigh]
	ld b, a
	ld a, [wTempEnemyMonSpecies]
	ld c, a
	ret

GetOriginalBattlePlayerSpecies::
	ld a, [wTempBattleMonSpeciesHigh]
	ld b, a
	ld a, [wTempBattleMonSpecies]
	ld c, a
	ret

GetOriginalBattleEnemySpecies::
	ld a, [wBattleMode]
	cp WILD_BATTLE
	jr z, GetOriginalWildSpecies
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jp z, GetEnemySpecies
	push hl
	push de
	ld hl, wOTPartyMon1Species
	ld a, [wCurOTMon]
	call GetPartyLocation
	call GetMonSpeciesWord
	pop de
	pop hl
	ret

GetOriginalBattleUserSpecies::
	ldh a, [hBattleTurn]
	and a
	jr z, GetOriginalBattlePlayerSpecies
	jr GetOriginalBattleEnemySpecies

CanBattlePlayerEvolve::
	push bc
	call GetOriginalBattlePlayerSpecies
	jr CanBattleSpeciesEvolve

CanBattleEnemyEvolve::
	push bc
	call GetOriginalBattleEnemySpecies
CanBattleSpeciesEvolve:
	call SpeciesHasEvolution
	pop bc
	ret

SpeciesHasEvolution::
	ld a, c
	and a
	ret z
	push hl
	call GetSpeciesEvosAttacks
	ld a, b
	call GetFarByte
	pop hl
	and a
	ret z
	scf
	ret

CheckOriginalWildCaught::
	call GetOriginalWildSpecies
	bit 0, b
	ld a, c
	jp nz, CheckExpandedCaughtMon
	dec a
	jp CheckCaughtMon

FindPartySpecies::
	ld d, b
	ld e, c
	ld hl, wPartySpecies
.loop
	ld a, [hli]
	cp -1
	jr z, .missing
	cp EGG
	jr z, .next
	cp e
	jr nz, .next
	ld a, l
	sub LOW(wPartySpecies + 1)
	push af
	call GetPartySpeciesWord
	ld a, b
	cp d
	jr z, .found
	pop af
.next
	jr .loop
.missing
	ld c, -1
	and a
	ret
.found
	pop af
	ld c, a
	scf
	ret

PlaySpeciesCry::
	call PlaySpeciesCryNoWait
	jp WaitSFX

PlaySpeciesCryNoWait::
	ld a, c
	bit 0, b
	jp z, PlayMonCry2
	xor a
	ld [wStereoPanningMask], a
	ld [wCryTracks], a
	ld a, c
	jp PlayExtendedSpeciesCry

GetSeenSpeciesCount::
	ld hl, wPokedexSeen
	ld de, wExpandedDexSeen
	newfarjp CountSpeciesFlags

GetCaughtSpeciesCount::
	ld hl, wPokedexCaught
	ld de, wExpandedDexCaught
	newfarjp CountSpeciesFlags

CheckPokedexComplete::
	call GetCaughtSpeciesCount
	ld a, h
	cp HIGH(NUM_DEX_ENTRIES)
	jr nz, .write_result
	ld a, l
	cp LOW(NUM_DEX_ENTRIES)
.write_result
	ld a, FALSE
	jr nz, .done
	inc a
.done
	ld [wScriptVar], a
	ret

INCLUDE "data/pokemon/extended_species.asm"
INCLUDE "data/pokemon/extended_learnsets.asm"
INCLUDE "data/pokemon/extended_graphics.asm"

SECTION "Native battle species", ROM0

GetNativePlayerSpecies::
	push hl
	push af
	xor a
	jr GetNativeBattleSpecies

GetNativeEnemySpecies::
	push hl
	push af
	ld a, 1
GetNativeBattleSpecies:
	newfarcall GetBattleSpeciesNumber
	ld l, a
	pop af
	ld a, l
	pop hl
	ret
