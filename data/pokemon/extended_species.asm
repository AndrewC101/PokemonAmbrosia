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
	dw (\6) & $ffff
	db (\6) >> 16
	dw \7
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
	extended_species TORCHIC, Torchic, TORCHIC, 16, COMBUSKEN, 0, SWITCH_IN_SPEED_UP
	dw CRY_SPEAROW, 160, 160
	dn PAL_ICON_RED, PAL_ICON_GOLD
	extended_species COMBUSKEN, Combusken, TORCHIC, 36, BLAZIKEN, 0, SWITCH_IN_SPEED_UP
	dw CRY_SPEAROW, 80, 224
	dn PAL_ICON_GOLD, PAL_ICON_BROWN
	extended_species BLAZIKEN, Blaziken, TORCHIC, 0, 0, 1 << EXT_COMPOUND_EYES_F, SWITCH_IN_SPEED_UP
	dw CRY_FEAROW, 16, 320
	dn PAL_ICON_RED, PAL_ICON_GOLD
	extended_species TURTWIG, Turtwig, TURTWIG, 18, GROTLE, 1 << EXT_ADAPTABILITY_F, 0
	dw CRY_BULBASAUR, 160, 160
	dn PAL_ICON_GREEN, PAL_ICON_TEAL
	extended_species GROTLE, Grotle, TURTWIG, 32, TORTERRA, 1 << EXT_ADAPTABILITY_F, 0
	dw CRY_BULBASAUR, 16, 272
	dn PAL_ICON_GREEN, PAL_ICON_TEAL
	extended_species TORTERRA, Torterra, TURTWIG, 0, 0, 1 << EXT_ADAPTABILITY_F | 1 << EXT_THICK_FAT_F, 0
	dw CRY_GOLEM, -80, 384
	dn PAL_ICON_GREEN, PAL_ICON_TEAL
	extended_species LITTEN, Litten, LITTEN, 17, TORRACAT, 0, SWITCH_IN_ATTACK_DOWN | SWITCH_IN_SPECIAL_ATTACK_DOWN
	dw CRY_VULPIX, 160, 160
	dn PAL_ICON_RED, PAL_ICON_SILVER
	extended_species TORRACAT, Torracat, LITTEN, 34, INCINEROAR, 0, SWITCH_IN_ATTACK_DOWN | SWITCH_IN_SPECIAL_ATTACK_DOWN
	dw CRY_VULPIX, 100, 256
	dn PAL_ICON_RED, PAL_ICON_SILVER
	extended_species INCINEROAR, Incineroar, LITTEN, 0, 0, 0, SWITCH_IN_ATTACK_DOWN | SWITCH_IN_SPECIAL_ATTACK_DOWN
	dw CRY_VULPIX, 16, 368
	dn PAL_ICON_RED, PAL_ICON_SILVER
	extended_species BALTOY, Baltoy, BALTOY, 36, CLAYDOL, 1 << EXT_LEVITATE_F, 0
	dw CRY_PARAS, 220, 160
	dn PAL_ICON_BROWN, PAL_ICON_TEAL
	extended_species CLAYDOL, Claydol, BALTOY, 0, 0, 1 << EXT_LEVITATE_F, SWITCH_IN_STEALTH_ROCK
	dw CRY_PARAS, 160, 400
	dn PAL_ICON_SILVER, PAL_ICON_TEAL
	extended_species TRAPINCH, Trapinch, TRAPINCH, 35, VIBRAVA, 1 << EXT_SAND_RUSH_F | 1 << EXT_ADAPTABILITY_F, 0
	dw CRY_GLIGAR, 100, 200
	dn PAL_ICON_GOLD, PAL_ICON_TEAL
	extended_species VIBRAVA, Vibrava, TRAPINCH, 45, FLYGON, 1 << EXT_SAND_RUSH_F | 1 << EXT_ADAPTABILITY_F, 0
	dw CRY_GLIGAR, -100, 256
	dn PAL_ICON_GREEN, PAL_ICON_GOLD
	extended_species FLYGON, Flygon, TRAPINCH, 0, 0, 1 << EXT_SAND_RUSH_F | 1 << EXT_ADAPTABILITY_F | 1 << EXT_LEVITATE_F, 0
	dw CRY_GLIGAR, -350, 352
	dn PAL_ICON_GREEN, PAL_ICON_GOLD
	extended_species BRONZOR, Bronzor, BRONZOR, 33, BRONZONG, 1 << EXT_LEVITATE_F, 0
	dw CRY_VOLTORB, 160, 192
	dn PAL_ICON_BLUE, PAL_ICON_GREEN
	extended_species BRONZONG, Bronzong, BRONZOR, 0, 0, 1 << EXT_LEVITATE_F, SWITCH_IN_TRICK_ROOM
	dw CRY_VOLTORB, -80, 384
	dn PAL_ICON_BLUE, PAL_ICON_GREEN
	extended_species MANKEY, Mankey, MANKEY, 24, PRIMEAPE, 1 << EXT_IRON_FIST_F | 1 << EXT_SNIPER_F, 0
	dw CRY_NIDOQUEEN, 221, 224
	dn PAL_ICON_BROWN, PAL_ICON_GREEN
	extended_species PRIMEAPE, Primeape, MANKEY, 40, ANNIHILAPE, 1 << EXT_IRON_FIST_F | 1 << EXT_SNIPER_F, 0
	dw CRY_NIDOQUEEN, 175, 192
	dn PAL_ICON_BROWN, PAL_ICON_GREEN
	extended_species ANNIHILAPE, Annihilape, MANKEY, 0, 0, 1 << EXT_IRON_FIST_F | 1 << EXT_SNIPER_F, 0
	dw CRY_NIDOQUEEN, 96, 288
	dn PAL_ICON_SILVER, PAL_ICON_BLUE
	extended_species GOOMY, Goomy, GOOMY, 30, SLIGGOO, 1 << EXT_MAGIC_GUARD_F, 0
	dw CRY_METAPOD, 148, 256
	dn PAL_ICON_PURPLE, PAL_ICON_GOLD
	extended_species SLIGGOO, Sliggoo, GOOMY, 50, GOODRA, 1 << EXT_MAGIC_GUARD_F, 0
	dw CRY_VULPIX, -238, 144
	dn PAL_ICON_PURPLE, PAL_ICON_GOLD
	extended_species GOODRA, Goodra, GOOMY, 0, 0, 1 << EXT_MAGIC_GUARD_F | 1 << EXT_THICK_FAT_F, 0
	dw CRY_ODDISH, -699, 187
	dn PAL_ICON_PURPLE, PAL_ICON_GREEN
	extended_species FROSLASS, Froslass, FROSLASS, 0, 0, 0, SWITCH_IN_PERISH_SONG
	dw CRY_BLASTOISE, 299, 235
	dn PAL_ICON_TEAL, PAL_ICON_PURPLE
	extended_species GOLEM_A, GolemA, GEODUDE, 0, 0, 1 << EXT_STURDY_F | 1 << EXT_IRON_FIST_F, 0
	dw CRY_GOLEM, 224, 192
	dn PAL_ICON_SILVER, PAL_ICON_BROWN
	extended_species JIRACHI, Jirachi, JIRACHI, 0, 0, 1 << EXT_SERENE_GRACE_F | 1 << EXT_REGENERATOR_F, 0
	dw CRY_ENTEI, 420, 240
	dn PAL_ICON_GOLD, PAL_ICON_RED
	extended_species HEATRAN, Heatran, HEATRAN, 0, 0, 0, SWITCH_IN_SPECIAL_ATTACK_UP
	dw CRY_LAPRAS, 258, 224
	dn PAL_ICON_RED, PAL_ICON_SILVER
	extended_species SNIVY, Snivy, SNIVY, 17, SERVINE, 1 << EXT_GRIM_NEIGH_F, 0
	dw CRY_VENONAT, 190, 152
	dn PAL_ICON_GREEN, PAL_ICON_TEAL
	extended_species SERVINE, Servine, SNIVY, 36, SERPERIOR, 1 << EXT_GRIM_NEIGH_F, 0
	dw CRY_VENONAT, 120, 208
	dn PAL_ICON_GREEN, PAL_ICON_TEAL
	extended_species SERPERIOR, Serperior, SNIVY, 0, 0, 1 << EXT_GRIM_NEIGH_F | 1 << EXT_INSTANT_SOLARBEAM_F, 0
	dw CRY_VENONAT, -56, 304
	dn PAL_ICON_GREEN, PAL_ICON_TEAL
	extended_species PIPLUP, Piplup, PIPLUP, 16, PRINPLUP, 1 << EXT_TECHNICIAN_F, 0
	dw CRY_PSYDUCK, 220, 152
	dn PAL_ICON_BLUE, PAL_ICON_TEAL
	extended_species PRINPLUP, Prinplup, PIPLUP, 36, EMPOLEON, 1 << EXT_TECHNICIAN_F, 0
	dw CRY_PSYDUCK, 120, 224
	dn PAL_ICON_BLUE, PAL_ICON_TEAL
	extended_species EMPOLEON, Empoleon, PIPLUP, 0, 0, 1 << EXT_SOLID_ROCK_F, SWITCH_IN_SPECIAL_DEFENSE_UP
	dw CRY_PSYDUCK, -152, 336
	dn PAL_ICON_BLUE, PAL_ICON_TEAL
	extended_species LOTAD, Lotad, LOTAD, 14, LOMBRE, 1 << EXT_REGENERATOR_F, 0
	dw CRY_PSYDUCK, 144, 160
	dn PAL_ICON_GREEN, PAL_ICON_TEAL
	extended_species LOMBRE, Lombre, LOTAD, EXT_EVOLVE_ITEM | WATER_STONE, LUDICOLO, 1 << EXT_REGENERATOR_F, 0
	dw CRY_PSYDUCK, 96, 256
	dn PAL_ICON_GREEN, PAL_ICON_TEAL
	extended_species LUDICOLO, Ludicolo, LOTAD, 0, 0, 1 << EXT_REGENERATOR_F | 1 << EXT_SWIFT_SWIM_F, 0
	dw CRY_PSYDUCK, 48, 352
	dn PAL_ICON_GREEN, PAL_ICON_TEAL
	extended_species DREEPY, Dreepy, DREEPY, 30, DRAKLOAK, 1 << EXT_LEVITATE_F, 0
	dw CRY_NIDORAN_M, 3072, 768
	dn PAL_ICON_GREEN, PAL_ICON_BLUE
	extended_species DRAKLOAK, Drakloak, DREEPY, 50, DRAGAPULT, 1 << EXT_LEVITATE_F, 0
	dw CRY_KANGASKHAN, 2048, 464
	dn PAL_ICON_TEAL, PAL_ICON_BLUE
	extended_species DRAGAPULT, Dragapult, DREEPY, 0, 0, 1 << EXT_LEVITATE_F, SWITCH_IN_SUBSTITUTE
	dw CRY_FEAROW, -200, 420
	dn PAL_ICON_TEAL, PAL_ICON_GOLD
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

TorchicBaseData:
	INCLUDE "data/pokemon/base_stats/torchic.asm"
	assert @ - TorchicBaseData == BASE_DATA_SIZE
TorchicName:
	db "Torchic@@@@"

CombuskenBaseData:
	INCLUDE "data/pokemon/base_stats/combusken.asm"
	assert @ - CombuskenBaseData == BASE_DATA_SIZE
CombuskenName:
	db "Combusken@@"

BlazikenBaseData:
	INCLUDE "data/pokemon/base_stats/blaziken.asm"
	assert @ - BlazikenBaseData == BASE_DATA_SIZE
BlazikenName:
	db "Blaziken@@@"

TurtwigBaseData:
	INCLUDE "data/pokemon/base_stats/turtwig.asm"
	assert @ - TurtwigBaseData == BASE_DATA_SIZE
TurtwigName:
	db "Turtwig@@@@"

GrotleBaseData:
	INCLUDE "data/pokemon/base_stats/grotle.asm"
	assert @ - GrotleBaseData == BASE_DATA_SIZE
GrotleName:
	db "Grotle@@@@@"

TorterraBaseData:
	INCLUDE "data/pokemon/base_stats/torterra.asm"
	assert @ - TorterraBaseData == BASE_DATA_SIZE
TorterraName:
	db "Torterra@@@"

LittenBaseData:
	INCLUDE "data/pokemon/base_stats/litten.asm"
	assert @ - LittenBaseData == BASE_DATA_SIZE
LittenName:
	db "Litten@@@@@"

TorracatBaseData:
	INCLUDE "data/pokemon/base_stats/torracat.asm"
	assert @ - TorracatBaseData == BASE_DATA_SIZE
TorracatName:
	db "Torracat@@@"

IncineroarBaseData:
	INCLUDE "data/pokemon/base_stats/incineroar.asm"
	assert @ - IncineroarBaseData == BASE_DATA_SIZE
IncineroarName:
	db "Incineroar@"

BaltoyBaseData:
	INCLUDE "data/pokemon/base_stats/baltoy.asm"
	assert @ - BaltoyBaseData == BASE_DATA_SIZE
BaltoyName:
	db "Baltoy@@@@@"

ClaydolBaseData:
	INCLUDE "data/pokemon/base_stats/claydol.asm"
	assert @ - ClaydolBaseData == BASE_DATA_SIZE
ClaydolName:
	db "Claydol@@@@"

TrapinchBaseData:
	INCLUDE "data/pokemon/base_stats/trapinch.asm"
	assert @ - TrapinchBaseData == BASE_DATA_SIZE
TrapinchName:
	db "Trapinch@@@"

VibravaBaseData:
	INCLUDE "data/pokemon/base_stats/vibrava.asm"
	assert @ - VibravaBaseData == BASE_DATA_SIZE
VibravaName:
	db "Vibrava@@@@"

FlygonBaseData:
	INCLUDE "data/pokemon/base_stats/flygon.asm"
	assert @ - FlygonBaseData == BASE_DATA_SIZE
FlygonName:
	db "Flygon@@@@@"

BronzorBaseData:
	INCLUDE "data/pokemon/base_stats/bronzor.asm"
	assert @ - BronzorBaseData == BASE_DATA_SIZE
BronzorName:
	db "Bronzor@@@@"

BronzongBaseData:
	INCLUDE "data/pokemon/base_stats/bronzong.asm"
	assert @ - BronzongBaseData == BASE_DATA_SIZE
BronzongName:
	db "Bronzong@@@"

MankeyBaseData:
	INCLUDE "data/pokemon/base_stats/mankey.asm"
	assert @ - MankeyBaseData == BASE_DATA_SIZE
MankeyName:
	db "Mankey@@@@@"

PrimeapeBaseData:
	INCLUDE "data/pokemon/base_stats/primeape.asm"
	assert @ - PrimeapeBaseData == BASE_DATA_SIZE
PrimeapeName:
	db "Primeape@@@"

AnnihilapeBaseData:
	INCLUDE "data/pokemon/base_stats/annihilape.asm"
	assert @ - AnnihilapeBaseData == BASE_DATA_SIZE
AnnihilapeName:
	db "Annihilape@"

GoomyBaseData:
	INCLUDE "data/pokemon/base_stats/goomy.asm"
	assert @ - GoomyBaseData == BASE_DATA_SIZE
GoomyName:
	db "Goomy@@@@@@"

SliggooBaseData:
	INCLUDE "data/pokemon/base_stats/sliggoo.asm"
	assert @ - SliggooBaseData == BASE_DATA_SIZE
SliggooName:
	db "Sliggoo@@@@"

GoodraBaseData:
	INCLUDE "data/pokemon/base_stats/goodra.asm"
	assert @ - GoodraBaseData == BASE_DATA_SIZE
GoodraName:
	db "Goodra@@@@@"

FroslassBaseData:
	INCLUDE "data/pokemon/base_stats/froslass.asm"
	assert @ - FroslassBaseData == BASE_DATA_SIZE
FroslassName:
	db "Froslass@@@"

GolemABaseData:
	INCLUDE "data/pokemon/base_stats/golemA.asm"
	assert @ - GolemABaseData == BASE_DATA_SIZE
GolemAName:
	db "Golem@@@@@@"

JirachiBaseData:
	INCLUDE "data/pokemon/base_stats/jirachi.asm"
	assert @ - JirachiBaseData == BASE_DATA_SIZE
JirachiName:
	db "Jirachi@@@@"

HeatranBaseData:
	INCLUDE "data/pokemon/base_stats/heatran.asm"
	assert @ - HeatranBaseData == BASE_DATA_SIZE
HeatranName:
	db "Heatran@@@@"

SnivyBaseData:
	INCLUDE "data/pokemon/base_stats/snivy.asm"
	assert @ - SnivyBaseData == BASE_DATA_SIZE
SnivyName:
	db "Snivy@@@@@@"

ServineBaseData:
	INCLUDE "data/pokemon/base_stats/servine.asm"
	assert @ - ServineBaseData == BASE_DATA_SIZE
ServineName:
	db "Servine@@@@"

SerperiorBaseData:
	INCLUDE "data/pokemon/base_stats/serperior.asm"
	assert @ - SerperiorBaseData == BASE_DATA_SIZE
SerperiorName:
	db "Serperior@@"

PiplupBaseData:
	INCLUDE "data/pokemon/base_stats/piplup.asm"
	assert @ - PiplupBaseData == BASE_DATA_SIZE
PiplupName:
	db "Piplup@@@@@"

PrinplupBaseData:
	INCLUDE "data/pokemon/base_stats/prinplup.asm"
	assert @ - PrinplupBaseData == BASE_DATA_SIZE
PrinplupName:
	db "Prinplup@@@"

EmpoleonBaseData:
	INCLUDE "data/pokemon/base_stats/empoleon.asm"
	assert @ - EmpoleonBaseData == BASE_DATA_SIZE
EmpoleonName:
	db "Empoleon@@@"

LotadBaseData:
	INCLUDE "data/pokemon/base_stats/lotad.asm"
	assert @ - LotadBaseData == BASE_DATA_SIZE
LotadName:
	db "Lotad@@@@@@"

LombreBaseData:
	INCLUDE "data/pokemon/base_stats/lombre.asm"
	assert @ - LombreBaseData == BASE_DATA_SIZE
LombreName:
	db "Lombre@@@@@"

LudicoloBaseData:
	INCLUDE "data/pokemon/base_stats/ludicolo.asm"
	assert @ - LudicoloBaseData == BASE_DATA_SIZE
LudicoloName:
	db "Ludicolo@@@"

DreepyBaseData:
	INCLUDE "data/pokemon/base_stats/dreepy.asm"
	assert @ - DreepyBaseData == BASE_DATA_SIZE
DreepyName:
	db "Dreepy@@@@@"

DrakloakBaseData:
	INCLUDE "data/pokemon/base_stats/drakloak.asm"
	assert @ - DrakloakBaseData == BASE_DATA_SIZE
DrakloakName:
	db "Drakloak@@@"

DragapultBaseData:
	INCLUDE "data/pokemon/base_stats/dragapult.asm"
	assert @ - DragapultBaseData == BASE_DATA_SIZE
DragapultName:
	db "Dragapult@@"
