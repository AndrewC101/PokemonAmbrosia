MACRO extended_pointer
	db BANK(\1)
	dw \1
ENDM

MACRO extended_species
	assert (\1) - $101 == (@ - ExtendedSpecies) / EXT_SPECIES_LENGTH
	extended_pointer \2BaseData
	extended_pointer \2Name
	extended_pointer \2Frontpic
	extended_pointer \2Backpic
	extended_pointer \2Icon
	extended_pointer \2FollowerFrames
	extended_pointer \2Palettes
	extended_pointer \2PokedexEntry
	extended_pointer \2LevelMoves
	dw \3
	db \4
	dw \5
	db \6, \7
ENDM

ExtendedSpecies:
	extended_species CHIKORITA, Chikorita, CHIKORITA, 16, BAYLEEF, 1 << EXT_THICK_FAT_F, 0
	dw CRY_CHIKORITA, -16, 176
	dn PAL_ICON_GREEN, PAL_ICON_GOLD
	extended_species BAYLEEF, Bayleef, CHIKORITA, 32, MEGANIUM, 1 << EXT_THICK_FAT_F, 0
	dw CRY_CHIKORITA, -34, 288
	dn PAL_ICON_GREEN, PAL_ICON_GOLD
	extended_species MEGANIUM, Meganium, CHIKORITA, 0, 0, 1 << EXT_THICK_FAT_F, SWITCH_IN_REFLECT
	dw CRY_CHIKORITA, -183, 512
	dn PAL_ICON_GREEN, PAL_ICON_GOLD
	assert @ - ExtendedSpecies == NUM_EXTENDED_SPECIES * EXT_SPECIES_LENGTH

PURGE extended_species, extended_pointer

SECTION "Extended species base data", ROMX

ChikoritaBaseData:
	INCLUDE "data/pokemon/base_stats/chikorita.asm"
	assert @ - ChikoritaBaseData == BASE_DATA_SIZE
ChikoritaName:
	db "Chikorita@@"

BayleefBaseData:
	INCLUDE "data/pokemon/base_stats/bayleef.asm"
	assert @ - BayleefBaseData == BASE_DATA_SIZE
BayleefName:
	db "Bayleef@@@@"

MeganiumBaseData:
	INCLUDE "data/pokemon/base_stats/meganium.asm"
	assert @ - MeganiumBaseData == BASE_DATA_SIZE
MeganiumName:
	db "Meganium@@@"
