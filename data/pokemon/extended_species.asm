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
	extended_species CYNDAQUIL, Cyndaquil, CYNDAQUIL, 14, QUILAVA, 1 << EXT_ADAPTABILITY_F, 0
	dw CRY_CYNDAQUIL, 0, 400
	dn PAL_ICON_RED, PAL_ICON_BROWN
	extended_species QUILAVA, Quilava, CYNDAQUIL, 36, TYPHLOSION, 1 << EXT_ADAPTABILITY_F, 0
	dw CRY_CYNDAQUIL, -90, 320
	dn PAL_ICON_RED, PAL_ICON_BROWN
	extended_species TYPHLOSION, Typhlosion, CYNDAQUIL, 0, 0, 1 << EXT_ADAPTABILITY_F | 1 << EXT_FIRE_BLAST_ACCURACY_F, 0
	dw CRY_TYPHLOSION, 0, 352
	dn PAL_ICON_RED, PAL_ICON_BROWN
	extended_species TOTODILE, Totodile, TOTODILE, 18, CROCONAW, 1 << EXT_MULTISCALE_F, 0
	dw CRY_TOTODILE, -100, 232
	dn PAL_ICON_BLUE, PAL_ICON_TEAL
	extended_species CROCONAW, Croconaw, TOTODILE, 30, FERALIGATR, 1 << EXT_MULTISCALE_F, 0
	dw CRY_TOTODILE, -200, 272
	dn PAL_ICON_BLUE, PAL_ICON_TEAL
	extended_species FERALIGATR, Feraligatr, TOTODILE, 0, 0, 1 << EXT_MULTISCALE_F, SWITCH_IN_ATTACK_DOWN
	dw CRY_TOTODILE, -255, 384
	dn PAL_ICON_BLUE, PAL_ICON_TEAL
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

CyndaquilBaseData:
	INCLUDE "data/pokemon/base_stats/cyndaquil.asm"
	assert @ - CyndaquilBaseData == BASE_DATA_SIZE
CyndaquilName:
	db "Cyndaquil@@"

QuilavaBaseData:
	INCLUDE "data/pokemon/base_stats/quilava.asm"
	assert @ - QuilavaBaseData == BASE_DATA_SIZE
QuilavaName:
	db "Quilava@@@@"

TyphlosionBaseData:
	INCLUDE "data/pokemon/base_stats/typhlosion.asm"
	assert @ - TyphlosionBaseData == BASE_DATA_SIZE
TyphlosionName:
	db "Typhlosion@"

TotodileBaseData:
	INCLUDE "data/pokemon/base_stats/totodile.asm"
	assert @ - TotodileBaseData == BASE_DATA_SIZE
TotodileName:
	db "Totodile@@@"

CroconawBaseData:
	INCLUDE "data/pokemon/base_stats/croconaw.asm"
	assert @ - CroconawBaseData == BASE_DATA_SIZE
CroconawName:
	db "Croconaw@@@"

FeraligatrBaseData:
	INCLUDE "data/pokemon/base_stats/feraligatr.asm"
	assert @ - FeraligatrBaseData == BASE_DATA_SIZE
FeraligatrName:
	db "Feraligatr@"
