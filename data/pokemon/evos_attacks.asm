SECTION "Evolutions and Attacks", ROMX

; Evos+attacks data structure:
; - Evolution methods:
;    * db EVOLVE_LEVEL, level, species
;    * db EVOLVE_ITEM, used item, species
;    * db EVOLVE_TRADE, held item (or -1 for none), species
;    * db EVOLVE_HAPPINESS, TR_* constant (ANYTIME, MORNDAY, NITE), species
;    * db EVOLVE_STAT, level, ATK_*_DEF constant (LT, GT, EQ), species
; - db 0 ; no more evolutions
; - Learnset (in increasing level order):
;    * db level, move
; - db 0 ; no more level-up moves

INCLUDE "data/pokemon/evos_attacks_pointers.asm"

EvosAttacks::

BulbasaurEvosAttacks:
	db EVOLVE_LEVEL, 16, IVYSAUR
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, GROWTH
	db 7, LEECH_SEED
	db 12, SLUDGE
	db 17, RAZOR_LEAF
	db 18, SLEEP_POWDER
	db 20, STUN_SPORE
	db 25, LEAF_BLADE
	db 30, CROSS_POISON
	db 32, SLUDGE_BOMB
	db 36, GIGA_DRAIN
	db 40, SYNTHESIS
	db 45, TOXIC_SPIKES
	db 50, SOLARBEAM
	db 0 ; no more level-up moves

IvysaurEvosAttacks:
	db EVOLVE_LEVEL, 32, VENUSAUR
VenusaurEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, GROWTH
	db 7, LEECH_SEED
	db 12, SLUDGE
	db 16, RAZOR_LEAF
	db 18, SLEEP_POWDER
	db 20, STUN_SPORE
	db 25, LEAF_BLADE
	db 30, CROSS_POISON
	db 32, SLUDGE_BOMB
	db 36, GIGA_DRAIN
	db 40, SYNTHESIS
	db 42, AMNESIA
	db 45, TOXIC_SPIKES
	db 50, SOLARBEAM
	db 0 ; no more level-up moves

CharmanderEvosAttacks:
	db EVOLVE_LEVEL, 16, CHARMELEON
	db 0 ; no more evolutions
	db 1, SCRATCH
	db 1, GROWL
	db 7, EMBER
	db 13, SMOKESCREEN
	db 17, FLAME_WHEEL
	db 20, SLASH
	db 25, WILL_O_WISP
	db 30, LAVA_PLUME
	db 36, WING_ATTACK
	db 40, AIR_SLASH
	db 42, ANCIENTPOWER
	db 45, FLAMETHROWER
	db 50, SOLARBEAM
	db 55, FIRE_BLAST
	db 60, FLARE_BLITZ
	db 65, DRAGON_DANCE
	db 0 ; no more level-up moves

CharmeleonEvosAttacks:
	db EVOLVE_LEVEL, 36, CHARIZARD
CharizardEvosAttacks:
	db 0 ; no more evolutions
	db 1, SCRATCH
	db 1, GROWL
	db 7, EMBER
	db 13, SMOKESCREEN
	db 16, FLAME_WHEEL
	db 20, SLASH
	db 25, WILL_O_WISP
	db 30, LAVA_PLUME
	db 36, WING_ATTACK
	db 40, AIR_SLASH
	db 42, ANCIENTPOWER
	db 45, FLAMETHROWER
	db 50, SOLARBEAM
	db 55, FIRE_BLAST
	db 60, FLARE_BLITZ
	db 65, DRAGON_DANCE
	db 0 ; no more level-up moves

SquirtleEvosAttacks:
	db EVOLVE_LEVEL, 16, WARTORTLE
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, TAIL_WHIP
	db 7, WATER_GUN
	db 10, DEFENSE_CURL
	db 12, AQUA_JET
	db 17, BITE
	db 20, RAPID_SPIN
	db 25, BUBBLEBEAM
	db 31, BODY_SLAM
	db 36, SURF
	db 50, HYDRO_PUMP
	db 60, SHELL_SMASH
	db 0 ; no more level-up moves

WartortleEvosAttacks:
	db EVOLVE_LEVEL, 36, BLASTOISE
BlastoiseEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, TAIL_WHIP
	db 7, WATER_GUN
	db 10, DEFENSE_CURL
	db 12, AQUA_JET
	db 16, BITE
	db 20, RAPID_SPIN
	db 25, BUBBLEBEAM
	db 31, BODY_SLAM
	db 36, SURF
	db 50, HYDRO_PUMP
	db 60, SHELL_SMASH
	db 0 ; no more level-up moves

VenipedeEvosAttacks:
	db EVOLVE_LEVEL, 20, WHIRLIPEDE
	db 0 ; no more evolutions
	db 1, POISON_STING
	db 10, LEECH_LIFE
	db 15, BITE
	db 21, SLUDGE
	db 23, CRUNCH
	db 30, TOXIC_SPIKES
	db 32, BUG_BUZZ
	db 35, CROSS_POISON
	db 40, SLUDGE_BOMB
	db 45, MEGAHORN
	db 50, BATON_PASS
	db 0 ; no more level-up moves

WhirlipedeEvosAttacks:
	db EVOLVE_LEVEL, 30, SCOLIPEDE
ScolipedeEvosAttacks:
	db 0 ; no more evolutions
	db 1, POISON_STING
	db 10, LEECH_LIFE
	db 15, BITE
	db 21, SLUDGE
	db 23, CRUNCH
	db 26, U_TURN
	db 30, TOXIC_SPIKES
	db 32, BUG_BUZZ
	db 35, CROSS_POISON
	db 40, SLUDGE_BOMB
	db 45, MEGAHORN
	db 50, BATON_PASS
	db 0 ; no more level-up moves

HonedgeEvosAttacks:
	db EVOLVE_LEVEL, 30, DOUBLADE
	db 0 ; no more evolutions
	db 1, FALSE_SWIPE
	db 1, NIGHT_SHADE
	db 12, METAL_CLAW
	db 20, SLASH
	db 24, NIGHT_SLASH
	db 28, SHADOW_BALL
	db 31, IRON_HEAD
	db 36, SHADOW_PUNCH
	db 39, FLASH_CANNON
	db 45, CLOSE_COMBAT
	db 50, SWORDS_DANCE
	db 0 ; no more level-up moves

DoubladeEvosAttacks:
	db EVOLVE_LEVEL, 40, AEGISLASH
	db 0 ; no more evolutions
	db 1, FALSE_SWIPE
	db 1, NIGHT_SHADE
	db 12, METAL_CLAW
	db 20, SLASH
	db 24, NIGHT_SLASH
	db 28, SHADOW_BALL
	db 30, IRON_HEAD
	db 36, SHADOW_PUNCH
	db 39, FLASH_CANNON
	db 45, CLOSE_COMBAT
	db 50, SWORDS_DANCE
	db 0 ; no more level-up moves

AegislashEvosAttacks:
	db 0 ; no more evolutions
	db 1, FALSE_SWIPE
	db 1, NIGHT_SHADE
	db 12, METAL_CLAW
	db 20, SLASH
	db 24, NIGHT_SLASH
	db 28, SHADOW_BALL
	db 32, IRON_HEAD
	db 36, SHADOW_PUNCH
	db 39, FLASH_CANNON
	db 40, KINGS_SHIELD
	db 42, BULLET_PUNCH
	db 46, CLOSE_COMBAT
	db 50, SWORDS_DANCE
	db 0 ; no more level-up moves

StarlyEvosAttacks:
	db EVOLVE_LEVEL, 14, STARAVIA
	db 0 ; no more evolutions
	db 1, PECK
	db 1, SAND_ATTACK
	db 5, QUICK_ATTACK
	db 9, FALSE_SWIPE
	db 15, WING_ATTACK
	db 17, U_TURN
	db 20, DEFOG
	db 24, SLASH
	db 34, FLY
	db 36, ROOST
	db 40, EXTREMESPEED
	db 45, DOUBLE_EDGE
	db 50, CLOSE_COMBAT
	db 55, BRAVE_BIRD
	db 0 ; no more level-up moves

StaraviaEvosAttacks:
	db EVOLVE_LEVEL, 34, STARAPTOR
StaraptorEvosAttacks:
	db 0 ; no more evolutions
	db 1, PECK
	db 1, SAND_ATTACK
	db 5, QUICK_ATTACK
	db 9, FALSE_SWIPE
	db 14, WING_ATTACK
	db 17, U_TURN
	db 20, DEFOG
	db 24, SLASH
	db 30, WHIRLWIND
	db 34, FLY
	db 36, ROOST
	db 40, EXTREMESPEED
	db 45, DOUBLE_EDGE
	db 50, CLOSE_COMBAT
	db 55, BRAVE_BIRD
	db 0 ; no more level-up moves

RattataEvosAttacks:
	db EVOLVE_LEVEL, 20, RATICATE
RaticateEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, TAIL_WHIP
	db 7, QUICK_ATTACK
	db 13, HYPER_FANG
	db 20, FALSE_SWIPE
	db 25, CRUNCH
	db 30, EXTREMESPEED
	db 50, FINAL_FANG
	db 0 ; no more level-up moves

BunearyEvosAttacks:
	db EVOLVE_HAPPINESS, TR_ANYTIME, LOPUNNY
LopunnyEvosAttacks:
	db 0 ; no more evolutions
	db 1, POUND
	db 1, SPLASH
	db 9, DRAIN_KISS
	db 12, QUICK_ATTACK
	db 16, CHARM
	db 20, DOUBLE_KICK
	db 24, HEADBUTT
	db 28, ATTRACT
	db 33, DRAIN_PUNCH
	db 36, SUCKER_PUNCH
	db 40, PLAY_ROUGH
	db 50, HI_JUMP_KICK
	db 0 ; no more level-up moves

DeinoEvosAttacks:
	db EVOLVE_LEVEL, 30, ZWEILOUS
	db 0 ; no more evolutions
	db 1, EMBER
	db 6, FEINT_ATTACK
	db 12, OMINOUS_WIND
	db 18, CRUNCH
	db 23, TAUNT
	db 31, DARK_PULSE
	db 35, DRAGON_CLAW
	db 40, DRAGON_PULSE
	db 45, FIRE_BLAST
	db 50, THUNDER
	db 55, BLIZZARD
	db 60, NASTY_PLOT
	db 70, DRACO_METEOR
	db 0 ; no more level-up moves

ZweilousEvosAttacks:
	db EVOLVE_LEVEL, 50, HYDREIGON
HydreigonEvosAttacks:
	db 0 ; no more evolutions
	db 1, EMBER
	db 6, FEINT_ATTACK
	db 12, OMINOUS_WIND
	db 18, CRUNCH
	db 23, TAUNT
	db 30, DARK_PULSE
	db 35, DRAGON_CLAW
	db 40, DRAGON_PULSE
	db 45, FIRE_BLAST
	db 50, THUNDER
	db 55, BLIZZARD
	db 60, NASTY_PLOT
	db 70, DRACO_METEOR
	db 0 ; no more level-up moves

ArbokEvosAttacks:
	db 0 ; no more evolutions
	db 1, WRAP
	db 1, LEER
	db 9, POISON_STING
	db 15, BITE
	db 23, GLARE
	db 28, CRUNCH
	db 33, CROSS_POISON
	db 40, HAZE
	db 45, DRAGON_DANCE
	db 0 ; no more level-up moves

PikachuEvosAttacks:
	db EVOLVE_ITEM, THUNDERSTONE, RAICHU
	db 0 ; no more evolutions
	db 1, THUNDERSHOCK
	db 1, GROWL
	db 5, THUNDER_WAVE
	db 8, QUICK_ATTACK
	db 15, VOLT_SWITCH
	db 21, DISCHARGE
	db 24, AGILITY
	db 27, CRUNCH
	db 30, THUNDERBOLT
	db 33, EXTREMESPEED
	db 36, THUNDER
	db 40, VOLT_TACKLE
	db 70, PIKA_THUNDER
	db 0 ; no more level-up moves

RaichuEvosAttacks:
	db 0 ; no more evolutions
	db 1, THUNDERSHOCK
	db 5, THUNDER_WAVE
	db 8, QUICK_ATTACK
	db 15, VOLT_SWITCH
	db 21, DISCHARGE
	db 27, CRUNCH
	db 30, THUNDERBOLT
	db 33, EXTREMESPEED
	db 36, THUNDER
	db 40, VOLT_TACKLE
	db 0 ; no more level-up moves

RotomEvosAttacks:
	db 0 ; no more evolutions
	db 1, THUNDERSHOCK
	db 1, WATER_GUN
	db 15, THUNDER_WAVE
	db 20, PAIN_SPLIT
	db 23, WILL_O_WISP
	db 25, VOLT_SWITCH
	db 30, SHADOW_BALL
	db 35, DISCHARGE
	db 40, THUNDERBOLT
	db 45, HYDRO_PUMP
	db 0 ; no more level-up moves

PoltegeistEvosAttacks:
	db 0 ; no more evolutions
	db 1, MEGA_DRAIN
	db 20, OMINOUS_WIND
	db 30, SHADOW_BALL
	db 35, GIGA_DRAIN
	db 45, NASTY_PLOT
	db 60, SHELL_SMASH
	db 75, BATON_PASS
	db 0 ; no more level-up moves

NidoranFEvosAttacks:
	db EVOLVE_LEVEL, 16, NIDORINA
	db 0 ; no more evolutions
	db 1, GROWL
	db 1, HORN_ATTACK
	db 8, ACID
	db 10, DOUBLE_KICK
	db 12, POISON_STING
	db 17, SLUDGE
	db 20, TOXIC_SPIKES
	db 25, BODY_SLAM
	db 30, STEALTH_ROCK
	db 33, LOVELY_KISS
	db 35, SLUDGE_BOMB
	db 40, EARTH_POWER
	db 0 ; no more level-up moves

NidorinaEvosAttacks:
	db EVOLVE_ITEM, MOON_STONE, NIDOQUEEN
NidoqueenEvosAttacks:
	db 0 ; no more evolutions
	db 1, GROWL
	db 1, HORN_ATTACK
	db 8, ACID
	db 10, DOUBLE_KICK
	db 12, POISON_STING
	db 16, SLUDGE
	db 20, TOXIC_SPIKES
	db 25, BODY_SLAM
	db 30, STEALTH_ROCK
	db 33, LOVELY_KISS
	db 35, SLUDGE_BOMB
	db 40, EARTH_POWER
	db 0 ; no more level-up moves

NidoranMEvosAttacks:
	db EVOLVE_LEVEL, 16, NIDORINO
	db 0 ; no more evolutions
	db 1, LEER
	db 1, HORN_ATTACK
	db 10, DOUBLE_KICK
	db 12, POISON_STING
	db 17, SLUDGE
	db 20, STEALTH_ROCK
	db 25, THRASH
	db 30, TOXIC_SPIKES
	db 33, LOVELY_KISS
	db 35, CROSS_POISON
	db 40, EARTHQUAKE
	db 45, MEGAHORN
	db 0 ; no more level-up moves

NidorinoEvosAttacks:
	db EVOLVE_ITEM, MOON_STONE, NIDOKING
NidokingEvosAttacks:
	db 0 ; no more evolutions
	db 1, LEER
	db 1, HORN_ATTACK
	db 10, DOUBLE_KICK
	db 12, POISON_STING
	db 16, SLUDGE
	db 20, STEALTH_ROCK
	db 25, THRASH
	db 30, TOXIC_SPIKES
	db 33, LOVELY_KISS
	db 35, CROSS_POISON
	db 40, EARTHQUAKE
	db 45, MEGAHORN
	db 0 ; no more level-up moves

ClefairyEvosAttacks:
	db EVOLVE_ITEM, MOON_STONE, CLEFABLE
ClefableEvosAttacks:
	db 0 ; no more evolutions
	db 1, POUND
	db 1, GROWL
	db 8, SING
	db 16, DRAIN_KISS
	db 25, MOONLIGHT
	db 30, ATTRACT
	db 33, CHARM
	db 36, PLAY_ROUGH
	db 40, MOON_BLAST
	db 45, CALM_MIND
	db 0 ; no more level-up moves

VulpixEvosAttacks:
	db EVOLVE_ITEM, FIRE_STONE, NINETALES
	db EVOLVE_ITEM, MOON_STONE, NINETALES_A
	db 0 ; no more evolutions
	db 1, QUICK_ATTACK
	db 1, EMBER
	db 10, CONFUSE_RAY
	db 14, DRAIN_KISS
	db 20, PSYBEAM
	db 25, HYPNOSIS
	db 25, WILL_O_WISP
	db 30, LAVA_PLUME
	db 36, FLAMETHROWER
	db 40, MOON_BLAST
	db 45, FIRE_BLAST
	db 0 ; no more level-up moves

NinetalesEvosAttacks:
	db 0 ; no more evolutions
	db 1, QUICK_ATTACK
	db 1, EMBER
	db 10, CONFUSE_RAY
	db 14, DRAIN_KISS
	db 20, PSYBEAM
	db 25, HYPNOSIS
	db 25, WILL_O_WISP
	db 30, LAVA_PLUME
	db 36, FLAMETHROWER
	db 40, MOON_BLAST
	db 45, FIRE_BLAST
	db 50, NASTY_PLOT
	db 0 ; no more level-up moves

MawileEvosAttacks:
	db 0 ; no more evolutions
	db 1, POUND
	db 5, TAUNT
	db 10, BITE
	db 15, METAL_CLAW
	db 20, BULLET_PUNCH
	db 25, CRUNCH
	db 30, SUCKER_PUNCH
	db 35, IRON_HEAD
	db 40, PLAY_ROUGH
	db 45, TRICK_ROOM
	db 0 ; no more level-up moves

PawniardEvosAttacks:
	db EVOLVE_LEVEL, 30, BISHARP
	db 0 ; no more evolutions
	db 1, SCRATCH
	db 10, METAL_CLAW
	db 15, FEINT_ATTACK
	db 18, FALSE_SWIPE
	db 20, MACH_PUNCH
	db 25, BULLET_PUNCH
	db 31, NIGHT_SLASH
	db 35, IRON_HEAD
	db 41, SUCKER_PUNCH
	db 50, SWORDS_DANCE
	db 60, GUILLOTINE
	db 0 ; no more level-up moves

BisharpEvosAttacks:
    db EVOLVE_LEVEL, 50, KINGAMBIT
KingambitEvosAttacks:
	db 0 ; no more evolutions
	db 1, SCRATCH
	db 10, METAL_CLAW
	db 15, FEINT_ATTACK
	db 18, FALSE_SWIPE
	db 20, MACH_PUNCH
	db 25, BULLET_PUNCH
	db 30, NIGHT_SLASH
	db 35, IRON_HEAD
	db 41, SUCKER_PUNCH
	db 50, SWORDS_DANCE
	db 60, GUILLOTINE
	db 0 ; no more level-up moves

ZubatEvosAttacks:
	db EVOLVE_LEVEL, 20, GOLBAT
	db 0 ; no more evolutions
	db 1, LEECH_LIFE
	db 10, BITE
	db 13, HYPNOSIS
	db 17, CONFUSE_RAY
	db 21, SLUDGE
	db 22, WING_ATTACK
	db 28, AIR_SLASH
	db 30, U_TURN
	db 33, CRUNCH
	db 37, SLUDGE_BOMB
	db 40, DEFOG
	db 45, CROSS_POISON
	db 50, BRAVE_BIRD
	db 55, HAZE
	db 86, AFTER_IMAGE
	db 0 ; no more level-up moves

GolbatEvosAttacks:
	db EVOLVE_HAPPINESS, TR_ANYTIME, CROBAT
CrobatEvosAttacks:
	db 0 ; no more evolutions
	db 1, LEECH_LIFE
	db 10, BITE
	db 13, HYPNOSIS
	db 17, CONFUSE_RAY
	db 20, SLUDGE
	db 22, WING_ATTACK
	db 28, AIR_SLASH
	db 30, U_TURN
	db 33, CRUNCH
	db 37, SLUDGE_BOMB
	db 40, DEFOG
	db 45, CROSS_POISON
	db 50, BRAVE_BIRD
	db 55, HAZE
	db 86, AFTER_IMAGE
	db 0 ; no more level-up moves

RegigigasEvosAttacks:
	db 0 ; no more evolutions
	db 1, POUND
	db 1, CONFUSE_RAY
	db 10, STOMP
	db 20, PROTECT
	db 30, BODY_SLAM
	db 40, ZEN_HEADBUTT
	db 50, SHADOW_PUNCH
	db 60, FLARE_BLITZ
	db 70, VOLT_TACKLE
	db 80, DOUBLE_EDGE
	db 0 ; no more level-up moves

ZygardeEvosAttacks:
	db 0 ; no more evolutions
	db 1, DIG
    db 1, ANCIENTPOWER
	db 1, SPIKES
	db 1, STEALTH_ROCK
	db 10, HAZE
	db 20, CRUNCH
	db 30, GLARE
	db 35, DRAGON_CLAW
	db 40, EARTHQUAKE
	db 50, DRAGON_DANCE
	db 60, DRACO_IMPACT
	db 70, OBLITERATE
	db 0 ; no more level-up moves

HawluchaEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, WING_ATTACK
	db 8, FALSE_SWIPE
	db 12, LOW_KICK
	db 16, ENCORE
	db 16, TAUNT
	db 20, U_TURN
	db 23, COUNTER
	db 25, SUBMISSION
	db 30, ROOST
	db 35, DRAIN_PUNCH
	db 40, BULK_UP
	db 45, HI_JUMP_KICK
	db 50, BRAVE_BIRD
	db 0 ; no more level-up moves

LarvestaEvosAttacks:
	db EVOLVE_LEVEL, 50, VOLCARONA
VolcaronaEvosAttacks:
	db 0 ; no more evolutions
	db 1, EMBER
	db 1, LEECH_LIFE
	db 15, ANCIENTPOWER
	db 25, FLAME_WHEEL
	db 30, LAVA_PLUME
	db 35, WILL_O_WISP
	db 40, BUG_BUZZ
	db 50, QUIVER_DANCE
	db 55, FIRE_BLAST
	db 60, MORNING_SUN
	db 0 ; no more level-up moves

ArctozoltEvosAttacks:
	db 0 ; no more evolutions
	db 1, POWDER_SNOW
	db 1, THUNDERSHOCK
	db 21, ANCIENTPOWER
	db 25, THUNDERPUNCH
	db 25, ICE_PUNCH
	db 30, VOLT_SWITCH
	db 35, HAIL
	db 40, THUNDERBOLT
	db 42, FREEZE_DRY
	db 45, AVALANCHE
	db 50, BOLT_BEAK
	db 0 ; no more level-up moves

DracovishEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, WATER_GUN
	db 12, BITE
	db 21, ANCIENTPOWER
	db 24, AQUA_JET
	db 30, FLIP_TURN
	db 35, CRUNCH
	db 37, DRAGON_CLAW
	db 40, WATERFALL
	db 45, OUTRAGE
	db 50, DRACO_IMPACT
	db 55, SAVAGE_REND
	db 0 ; no more level-up moves

MeowthEvosAttacks:
	db EVOLVE_LEVEL, 28, PERSIAN
PersianEvosAttacks:
	db 0 ; no more evolutions
	db 1, SCRATCH
	db 1, SCREECH
	db 10, BITE
	db 14, CUT
	db 18, FALSE_SWIPE
	db 22, TAUNT
	db 28, NIGHT_SLASH
	db 32, PSYCHO_SLASH
	db 35, SLASH
	db 0 ; no more level-up moves

SnoverEvosAttacks:
	db EVOLVE_LEVEL, 35, ABOMASNOW
AbomasnowEvosAttacks:
	db 0 ; no more evolutions
	db 1, POWDER_SNOW
	db 1, ABSORB
	db 15, LEECH_SEED
	db 20, RAZOR_LEAF
	db 25, ICY_WIND
	db 30, ICE_PUNCH
	db 35, LEAF_BLADE
	db 40, HAIL
	db 40, GIGA_DRAIN
	db 45, FREEZE_DRY
	db 50, AVALANCHE
	db 55, BLIZZARD
	db 0 ; no more level-up moves

ShroomishEvosAttacks:
	db EVOLVE_LEVEL, 23, BRELOOM
BreloomEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 5, STUN_SPORE
	db 8, LEECH_SEED
	db 12, MEGA_DRAIN
	db 15, RAZOR_LEAF
	db 19, FOCUS_ENERGY
	db 23, KARATE_CHOP
	db 26, GIGA_DRAIN
	db 33, MACH_PUNCH
	db 37, DRAIN_PUNCH
	db 40, LEAF_BLADE
	db 45, SPORE
	db 0 ; no more level-up moves

GrowlitheEvosAttacks:
	db EVOLVE_ITEM, FIRE_STONE, ARCANINE
ArcanineEvosAttacks:
	db 0 ; no more evolutions
	db 1, BITE
	db 9, EMBER
	db 20, WILL_O_WISP
	db 24, FLAME_WHEEL
	db 28, ROAR
	db 30, CRUNCH
	db 33, PLAY_ROUGH
	db 36, FLAMETHROWER
	db 40, MORNING_SUN
	db 42, EXTREMESPEED
	db 45, FIRE_BLAST
	db 50, FLARE_BLITZ
	db 0 ; no more level-up moves

PoliwagEvosAttacks:
	db EVOLVE_LEVEL, 25, POLIWHIRL
	db 0 ; no more evolutions
	db 1, WATER_GUN
	db 7, HYPNOSIS
	db 10, AQUA_JET
	db 13, BUBBLEBEAM
	db 20, BODY_SLAM
	db 26, FLIP_TURN
	db 30, RAIN_DANCE
	db 35, WATERFALL
	db 42, BULK_UP
	db 45, HYDRO_PUMP
	db 50, BELLY_DRUM
	db 0 ; no more level-up moves

PoliwhirlEvosAttacks:
	db EVOLVE_ITEM, WATER_STONE, POLIWRATH
	db EVOLVE_LEVEL, 40, POLITOED
	db 0 ; no more evolutions
	db 1, WATER_GUN
	db 7, HYPNOSIS
	db 10, AQUA_JET
	db 13, BUBBLEBEAM
	db 20, BODY_SLAM
	db 25, FLIP_TURN
	db 30, RAIN_DANCE
	db 35, WATERFALL
	db 38, AMNESIA
	db 42, BULK_UP
	db 45, HYDRO_PUMP
	db 50, BELLY_DRUM
	db 0 ; no more level-up moves

PoliwrathEvosAttacks:
	db 0 ; no more evolutions
	db 1, WATER_GUN
	db 7, HYPNOSIS
	db 10, AQUA_JET
	db 13, BUBBLEBEAM
	db 20, BODY_SLAM
	db 25, FLIP_TURN
	db 25, RAIN_DANCE
	db 30, DRAIN_PUNCH
	db 35, WATERFALL
	db 38, AMNESIA
	db 42, BULK_UP
	db 45, CLOSE_COMBAT
	db 50, HYDRO_PUMP
	db 55, BELLY_DRUM
	db 0 ; no more level-up moves

AbraEvosAttacks:
	db EVOLVE_LEVEL, 16, KADABRA
	db 0 ; no more evolutions
	db 1, TELEPORT
	db 17, CONFUSION
	db 18, DISABLE
	db 21, PSYBEAM
	db 26, RECOVER
    db 33, ZEN_HEADBUTT
	db 38, PSYCHIC_M
	db 40, CALM_MIND
	db 45, BARRIER
	db 0 ; no more level-up moves

KadabraEvosAttacks:
	db EVOLVE_LEVEL, 40, ALAKAZAM
AlakazamEvosAttacks:
	db 0 ; no more evolutions
	db 1, TELEPORT
	db 16, CONFUSION
	db 18, DISABLE
	db 21, PSYBEAM
	db 26, RECOVER
	db 30, MIRROR_COAT
    db 33, ZEN_HEADBUTT
	db 38, PSYCHIC_M
	db 40, CALM_MIND
	db 45, BARRIER
	db 0 ; no more level-up moves

MachopEvosAttacks:
	db EVOLVE_LEVEL, 28, MACHOKE
	db 0 ; no more evolutions
	db 1, LOW_KICK
	db 1, LEER
	db 12, MEGA_PUNCH
	db 15, KARATE_CHOP
	db 19, SEISMIC_TOSS
	db 23, MACH_PUNCH
	db 29, STRENGTH
	db 32, DRAIN_PUNCH
	db 35, SHADOW_PUNCH
	db 40, DYNAMICPUNCH
	db 45, BULK_UP
	db 0 ; no more level-up moves

MachokeEvosAttacks:
	db EVOLVE_LEVEL, 40, MACHAMP
MachampEvosAttacks:
	db 0 ; no more evolutions
	db 1, LOW_KICK
	db 1, LEER
	db 12, MEGA_PUNCH
	db 15, KARATE_CHOP
	db 19, SEISMIC_TOSS
	db 23, MACH_PUNCH
	db 28, STRENGTH
	db 32, DRAIN_PUNCH
	db 35, SHADOW_PUNCH
	db 40, DYNAMICPUNCH
	db 45, BULK_UP
	db 0 ; no more level-up moves

BellsproutEvosAttacks:
	db EVOLVE_ITEM, LEAF_STONE, VICTREEBEL
VictreebelEvosAttacks:
	db 0 ; no more evolutions
	db 1, VINE_WHIP
	db 1, ACID
	db 6, GROWTH
	db 11, POISON_STING
	db 15, RAZOR_LEAF
	db 18, SLEEP_POWDER
	db 22, SLUDGE
	db 26, STUN_SPORE
	db 30, CROSS_POISON
	db 30, TOXIC_SPIKES
	db 33, GIGA_DRAIN
	db 36, SLUDGE_BOMB
	db 40, LEAF_BLADE
	db 45, SOLARBEAM
	db 50, SWORDS_DANCE
	db 60, QUIVER_DANCE
	db 0 ; no more level-up moves

MimikyuEvosAttacks:
	db 0 ; no more evolutions
	db 1, PAIN_SPLIT
	db 10, OMINOUS_WIND
	db 15, DRAIN_KISS
	db 20, CHARM
	db 25, NIGHT_SLASH
	db 30, SUCKER_PUNCH
	db 35, SHADOW_PUNCH
	db 40, PLAY_ROUGH
	db 50, SWORDS_DANCE
	db 0 ; no more level-up moves

TentacoolEvosAttacks:
	db EVOLVE_LEVEL, 30, TENTACRUEL
TentacruelEvosAttacks:
	db 0 ; no more evolutions
	db 1, POISON_STING
	db 15, WRAP
	db 20, BUBBLEBEAM
	db 23, RAPID_SPIN
	db 25, SLUDGE
	db 30, TOXIC_SPIKES
	db 33, CROSS_POISON
	db 36, SLUDGE_BOMB
	db 40, SCALD
	db 43, ACID_ARMOR
	db 45, RECOVER
	db 50, HYDRO_PUMP
	db 55, HAZE
	db 0 ; no more level-up moves

GeodudeEvosAttacks:
	db EVOLVE_LEVEL, 25, GRAVELER
	db 0 ; no more evolutions
	db 1, TACKLE
	db 6, DEFENSE_CURL
	db 11, ROCK_THROW
	db 13, RAPID_SPIN
	db 16, MAGNITUDE
	db 21, SELFDESTRUCT
	db 26, ROCK_SLIDE
	db 30, ROLLOUT
	db 35, STEALTH_ROCK
	db 40, STONE_EDGE
	db 45, EARTHQUAKE
	db 50, SANDSTORM
	db 55, EXPLOSION
	db 0 ; no more level-up moves

GravelerEvosAttacks:
	db EVOLVE_LEVEL, 40, GOLEM
	species_evolution EVOLVE_ITEM, THUNDERSTONE, GOLEM_A
GolemEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 6, DEFENSE_CURL
	db 11, ROCK_THROW
	db 13, RAPID_SPIN
	db 16, MAGNITUDE
	db 21, SELFDESTRUCT
	db 25, ROCK_SLIDE
	db 30, ROLLOUT
	db 35, STEALTH_ROCK
	db 40, STONE_EDGE
	db 45, EARTHQUAKE
	db 50, SANDSTORM
	db 55, EXPLOSION
	db 0 ; no more level-up moves

PonytaEvosAttacks:
	db EVOLVE_LEVEL, 30, RAPIDASH
RapidashEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 4, GROWL
	db 8, TAIL_WHIP
	db 13, EMBER
	db 19, STOMP
	db 23, FLAME_WHEEL
	db 26, WILL_O_WISP
	db 30, MEGAHORN
	db 33, CROSS_POISON
	db 36, FLAMETHROWER
	db 45, FIRE_BLAST
	db 50, FLARE_BLITZ
	db 0 ; no more level-up moves

SlowpokeEvosAttacks:
	db EVOLVE_LEVEL, 32, SLOWBRO
SlowbroEvosAttacks:
	db 0 ; no more evolutions
	db 1, CURSE
	db 6, DISABLE
	db 12, WATER_GUN
	db 18, CONFUSION
	db 22, BUBBLEBEAM
	db 25, PSYBEAM
	db 28, ZEN_HEADBUTT
	db 30, AMNESIA
	db 32, RECOVER
	db 35, PSYCHIC_M
	db 40, TRICK_ROOM
	db 45, CALM_MIND
	db 50, SCALD
	db 0 ; no more level-up moves

MagnemiteEvosAttacks:
	db EVOLVE_LEVEL, 30, MAGNETON
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, THUNDERSHOCK
	db 10, SONICBOOM
	db 15, THUNDER_WAVE
	db 20, VOLT_SWITCH
	db 25, FLASH_CANNON
	db 31, DISCHARGE
    db 36, THUNDERBOLT
	db 40, ZAP_CANNON
	db 50, EXPLOSION
	db 0 ; no more level-up moves

SwinubEvosAttacks:
	db EVOLVE_LEVEL, 30, PILOSWINE
	db 0 ; no more evolutions
	db 1, HORN_ATTACK
	db 1, POWDER_SNOW
	db 16, MAGNITUDE
	db 20, ICY_WIND
	db 25, BODY_SLAM
	db 31, HAIL
	db 34, STEALTH_ROCK
	db 37, AMNESIA
	db 40, FREEZE_DRY
	db 42, EARTHQUAKE
	db 46, BLIZZARD
	db 50, AVALANCHE
	db 0 ; no more level-up moves

PiloswineEvosAttacks:
    db EVOLVE_LEVEL, 42, MAMOSWINE
MamoswineEvosAttacks:
	db 0 ; no more evolutions
	db 1, HORN_ATTACK
	db 1, POWDER_SNOW
	db 16, MAGNITUDE
	db 20, ICY_WIND
	db 25, BODY_SLAM
	db 30, HAIL
	db 34, STEALTH_ROCK
	db 37, AMNESIA
	db 40, FREEZE_DRY
	db 42, EARTHQUAKE
	db 46, BLIZZARD
	db 50, AVALANCHE
	db 0 ; no more level-up moves

ElectabuzzEvosAttacks:
	db EVOLVE_LEVEL, 40, ELECTIVIRE
ElectivireEvosAttacks:
	db 0 ; no more evolutions
	db 1, QUICK_ATTACK
	db 1, THUNDERSHOCK
	db 16, LIGHT_SCREEN
	db 20, VOLT_SWITCH
	db 24, THUNDERPUNCH
	db 28, SUBMISSION
	db 32, DISCHARGE
	db 36, THUNDERBOLT
	db 40, THUNDER
	db 50, VOLT_TACKLE
	db 0 ; no more level-up moves

MagnetonEvosAttacks:
    db EVOLVE_ITEM, THUNDERSTONE, MAGNEZONE
MagnezoneEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, THUNDERSHOCK
	db 16, SONICBOOM
	db 20, THUNDER_WAVE
	db 23, VOLT_SWITCH
	db 26, FLASH_CANNON
	db 30, DISCHARGE
	db 33, TRI_ATTACK
    db 36, THUNDERBOLT
	db 40, ZAP_CANNON
	db 50, EXPLOSION
	db 0 ; no more level-up moves

YanmaEvosAttacks:
	db EVOLVE_LEVEL, 30, YANMEGA
YanmegaEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, SONICBOOM
	db 10, BITE
	db 14, LEECH_LIFE
	db 18, WING_ATTACK
	db 22, HYPNOSIS
	db 26, U_TURN
	db 30, ANCIENTPOWER
	db 33, STICKY_WEB
	db 35, AIR_SLASH
	db 40, BUG_BUZZ
	db 45, HURRICANE
	db 0 ; no more level-up moves

GligarEvosAttacks:
	db EVOLVE_LEVEL, 32, GLISCOR
GliscorEvosAttacks:
	db 0 ; no more evolutions
	db 1, POISON_STING
	db 6, SAND_ATTACK
	db 10, CUT
	db 18, MAGNITUDE
	db 24, NIGHT_SLASH
	db 28, SLASH
	db 32, STEALTH_ROCK
	db 37, X_SCISSOR
	db 40, EARTHQUAKE
	db 45, TOXIC_SPIKES
	db 50, SWORDS_DANCE
	db 55, GUILLOTINE
	db 0 ; no more level-up moves

FerroseedEvosAttacks:
	db EVOLVE_LEVEL, 30, FERROTHORN
FerrothornEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, HARDEN
	db 5, METAL_CLAW
	db 10, LEECH_LIFE
	db 15, LEECH_SEED
	db 18, RAPID_SPIN
	db 20, RAZOR_LEAF
	db 25, IRON_HEAD
	db 30, LEAF_BLADE
	db 33, SPIKES
	db 33, STEALTH_ROCK
	db 35, FLASH_CANNON
	db 38, STICKY_WEB
	db 40, ACID_ARMOR
	db 45, EXPLOSION
	db 0 ; no more level-up moves

ShellderEvosAttacks:
	db EVOLVE_ITEM, WATER_STONE, CLOYSTER
CloysterEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, PROTECT
	db 9, POWDER_SNOW
	db 17, ICY_WIND
	db 20, HAIL
	db 22, BUBBLEBEAM
	db 28, AURORA_BEAM
	db 30, FLIP_TURN
	db 35, WATERFALL
	db 40, FREEZE_DRY
	db 50, HYDRO_PUMP
	db 55, AVALANCHE
	db 60, SHELL_SMASH
	db 0 ; no more level-up moves

GastlyEvosAttacks:
	db EVOLVE_LEVEL, 25, HAUNTER
	db 0 ; no more evolutions
	db 1, HYPNOSIS
	db 1, ACID
	db 1, CONFUSE_RAY
	db 10, DISABLE
	db 13, MEAN_LOOK
	db 16, NIGHT_SHADE
	db 22, WILL_O_WISP
	db 26, SLUDGE
	db 30, SHADOW_BALL
	db 40, SLUDGE_BOMB
	db 45, DREAM_EATER
	db 48, DESTINY_BOND
	db 50, HAZE
	db 0 ; no more level-up moves

HaunterEvosAttacks:
	db EVOLVE_LEVEL, 40, GENGAR
GengarEvosAttacks:
	db 0 ; no more evolutions
	db 1, HYPNOSIS
	db 1, ACID
	db 1, CONFUSE_RAY
	db 10, DISABLE
	db 13, MEAN_LOOK
	db 16, NIGHT_SHADE
	db 22, WILL_O_WISP
	db 25, SLUDGE
	db 30, SHADOW_BALL
	db 35, DEFOG
	db 40, SLUDGE_BOMB
	db 45, DREAM_EATER
	db 48, DESTINY_BOND
	db 50, HAZE
	db 0 ; no more level-up moves

UrsalunaEvosAttacks:
	db 0 ; no more evolutions
	db 15, HEADBUTT
	db 22, REST
	db 26, CRUNCH
	db 30, SLASH
	db 33, PLAY_ROUGH
	db 35, BODY_SLAM
	db 40, CLOSE_COMBAT
	db 45, EARTHQUAKE
	db 50, DOUBLE_EDGE
	db 60, MOONLIGHT
	db 0 ; no more level-up moves

UrsalunaBEvosAttacks:
	db 0 ; no more evolutions
	db 15, HEADBUTT
	db 22, REST
	db 26, CRUNCH
	db 30, SLASH
	db 33, PLAY_ROUGH
	db 35, TRI_ATTACK
	db 40, MOONLIGHT
	db 43, MOON_BLAST
	db 46, EARTH_POWER
	db 50, TRICK_ROOM
	db 60, HYPER_BEAM
	db 0 ; no more level-up moves

FeebasEvosAttacks:
	db EVOLVE_HAPPINESS, TR_ANYTIME, MILOTIC
	db 0 ; no more evolutions
	db 1, SPLASH
	db 15, TACKLE
	db 25, BUBBLEBEAM
	db 30, AURORA_BEAM
	db 33, HYPNOSIS
	db 36, RECOVER
	db 40, SCALD
	db 45, HYDRO_PUMP
	db 50, CALM_MIND
	db 0 ; no more level-up moves

MiloticEvosAttacks:
	db 0 ; no more evolutions
	db 1, BUBBLEBEAM
	db 30, AURORA_BEAM
	db 33, HYPNOSIS
	db 36, RECOVER
	db 40, SCALD
	db 45, HYDRO_PUMP
	db 50, CALM_MIND
	db 55, HAZE
	db 0 ; no more level-up moves

ExeggcuteEvosAttacks:
	db EVOLVE_ITEM, LEAF_STONE, EXEGGUTOR
	db EVOLVE_ITEM, FIRE_STONE, EXEGGUTOR
ExeggutorEvosAttacks:
	db 0 ; no more evolutions
	db 1, ABSORB
	db 1, ANCIENTPOWER
	db 1, HYPNOSIS
	db 1, TRICK_ROOM
	db 7, REFLECT
	db 10, DISABLE
	db 13, LEECH_SEED
	db 19, POISONPOWDER
	db 25, STUN_SPORE
	db 30, GIGA_DRAIN
	db 30, LAVA_PLUME
	db 37, SLEEP_POWDER
	db 40, FLAMETHROWER
	db 45, SOLARBEAM
	db 45, FIRE_BLAST
	db 50, SUNNY_DAY
	db 55, SYNTHESIS
	db 0 ; no more level-up moves

MarillEvosAttacks:
	db EVOLVE_LEVEL, 18, AZUMARILL
AzumarillEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, WATER_GUN
	db 6, DEFENSE_CURL
	db 16, AQUA_JET
	db 18, HEADBUTT
	db 25, FLIP_TURN
	db 30, BODY_SLAM
	db 35, WATERFALL
	db 40, PLAY_ROUGH
	db 50, BELLY_DRUM
	db 0 ; no more level-up moves

SolosisEvosAttacks:
    db EVOLVE_LEVEL, 30, DUOSION
   	db 0 ; no more evolutions
   	db 1, CONFUSION
   	db 1, PROTECT
   	db 12, DISABLE
   	db 16, PSYBEAM
   	db 20, LIGHT_SCREEN
   	db 20, REFLECT
   	db 31, RECOVER
   	db 38, BARRIER
   	db 40, PSYCHIC_M
   	db 40, TRICK_ROOM
   	db 50, CALM_MIND
   	db 0 ; no more level-up moves

DuosionEvosAttacks:
    db EVOLVE_LEVEL, 40, REUNICLUS
ReuniclusEvosAttacks:
	db 0 ; no more evolutions
	db 1, CONFUSION
	db 1, PROTECT
	db 12, DISABLE
	db 16, PSYBEAM
	db 20, LIGHT_SCREEN
	db 20, REFLECT
	db 30, RECOVER
	db 34, MIRROR_COAT
	db 38, BARRIER
	db 40, PSYCHIC_M
	db 40, TRICK_ROOM
	db 50, CALM_MIND
	db 0 ; no more level-up moves

WeezingEvosAttacks:
	db 0 ; no more evolutions
	db 1, DISABLE
	db 1, SMOKESCREEN
	db 1, HAZE
	db 1, ACID
	db 17, SLUDGE
	db 20, SELFDESTRUCT
	db 24, WILL_O_WISP
	db 30, SLUDGE_BOMB
	db 35, DESTINY_BOND
	db 40, TOXIC_SPIKES
	db 45, NASTY_PLOT
	db 50, EXPLOSION
	db 0 ; no more level-up moves

WeavileEvosAttacks:
	db 0 ; no more evolutions
	db 1, QUICK_ATTACK
	db 1, FOCUS_ENERGY
	db 14, POWDER_SNOW
	db 18, FEINT_ATTACK
	db 22, SLASH
	db 25, TAUNT
	db 30, ICE_PUNCH
	db 33, SUCKER_PUNCH
	db 36, DARK_PULSE
	db 40, FREEZE_DRY
	db 41, NASTY_PLOT
	db 45, NIGHT_SLASH
	db 50, AVALANCHE
	db 0 ; no more level-up moves

RhyhornEvosAttacks:
	db EVOLVE_LEVEL, 35, RHYDON
	db 0 ; no more evolutions
	db 1, HORN_ATTACK
	db 1, SCARY_FACE
	db 12, ROCK_THROW
	db 16, MAGNITUDE
	db 22, TAKE_DOWN
	db 25, STEALTH_ROCK
	db 30, ROCK_SLIDE
	db 36, HORN_DRILL
	db 40, MEGAHORN
	db 45, EARTHQUAKE
	db 50, STONE_EDGE
	db 55, DRAGON_DANCE
	db 0 ; no more level-up moves

RhydonEvosAttacks:
	db EVOLVE_LEVEL, 50, RHYPERIOR
RhyperiorEvosAttacks:
	db 0 ; no more evolutions
	db 1, HORN_ATTACK
	db 1, SCARY_FACE
	db 12, ROCK_THROW
	db 16, MAGNITUDE
	db 22, TAKE_DOWN
	db 25, STEALTH_ROCK
	db 30, ROCK_SLIDE
	db 35, HORN_DRILL
	db 40, MEGAHORN
	db 45, EARTHQUAKE
	db 50, STONE_EDGE
	db 55, DRAGON_DANCE
	db 0 ; no more level-up moves

SneaslerEvosAttacks:
	db 0 ; no more evolutions
	db 1, POISON_STING
	db 1, FOCUS_ENERGY
	db 15, KARATE_CHOP
	db 20, U_TURN
	db 22, SLASH
	db 25, TAUNT
	db 30, NIGHT_SLASH
	db 33, DRAIN_PUNCH
	db 35, CROSS_POISON
	db 40, CLOSE_COMBAT
	db 45, HI_JUMP_KICK
	db 50, SWORDS_DANCE
	db 0 ; no more level-up moves

MagmarEvosAttacks:
	db EVOLVE_LEVEL, 40, MAGMORTAR
MagmortarEvosAttacks:
	db 0 ; no more evolutions
	db 1, EMBER
	db 1, WILL_O_WISP
	db 14, FLAME_WHEEL
	db 19, CONFUSE_RAY
	db 24, FIRE_PUNCH
	db 30, LAVA_PLUME
	db 36, SUNNY_DAY
	db 40, FLAMETHROWER
	db 50, FIRE_BLAST
	db 101, THUNDERBOLT
	db 102, EARTHQUAKE
	db 103, DRAIN_PUNCH
	db 0 ; no more level-up moves

MurkrowEvosAttacks:
	db EVOLVE_ITEM, MOON_STONE, HONCHKROW
HonchkrowEvosAttacks:
	db 0 ; no more evolutions
	db 1, PECK
	db 1, NIGHT_SHADE
	db 1, TAUNT
	db 1, FEINT_ATTACK
	db 16, HAZE
	db 21, WING_ATTACK
	db 25, DEFOG
	db 30, AIR_SLASH
	db 33, NIGHT_SLASH
	db 36, DARK_PULSE
	db 41, NASTY_PLOT
	db 45, CLOSE_COMBAT
	db 50, SUCKER_PUNCH
	db 55, BRAVE_BIRD
	db 0 ; no more level-up moves

StaryuEvosAttacks:
	db EVOLVE_ITEM, WATER_STONE, STARMIE
StarmieEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, HARDEN
	db 7, WATER_GUN
	db 10, CONFUSION
	db 13, RAPID_SPIN
	db 16, SWIFT
	db 19, RECOVER
	db 22, PSYBEAM
	db 25, BUBBLEBEAM
	db 30, FLIP_TURN
	db 33, AURORA_BEAM
	db 35, BARRIER
	db 38, PSYCHIC_M
	db 40, RECOVER
	db 45, BLIZZARD
	db 50, HYDRO_PUMP
	db 0 ; no more level-up moves

MrMimeEvosAttacks:
	db 0 ; no more evolutions
	db 1, CONFUSION
	db 11, SUBSTITUTE
	db 18, DRAIN_KISS
	db 20, LIGHT_SCREEN
	db 20, REFLECT
	db 23, ENCORE
	db 25, PSYBEAM
	db 30, ZEN_HEADBUTT
	db 32, BARRIER
	db 35, BATON_PASS
	db 40, PSYCHIC_M
	db 45, MOON_BLAST
	db 50, CALM_MIND
	db 0 ; no more level-up moves

ScytherEvosAttacks:
	db EVOLVE_ITEM, SUN_STONE, SCIZOR
	db EVOLVE_ITEM, MOON_STONE, KLEAVOR
	db 0 ; no more evolutions
	db 1, QUICK_ATTACK
	db 1, LEER
	db 6, AGILITY
	db 12, FEINT_ATTACK
	db 15, FALSE_SWIPE
	db 18, SLASH
	db 20, U_TURN
	db 24, WING_ATTACK
    db 31, X_SCISSOR
    db 40, LEECH_LIFE
	db 50, SWORDS_DANCE
	db 0 ; no more level-up moves

JynxEvosAttacks:
	db 0 ; no more evolutions
	db 1, POUND
	db 1, CHARM
	db 1, LOVELY_KISS
	db 13, POWDER_SNOW
	db 18, BODY_SLAM
	db 20, HAIL
	db 24, MEAN_LOOK
	db 28, BATON_PASS
	db 32, AURORA_BEAM
	db 36, PSYCHIC_M
	db 40, FREEZE_DRY
	db 45, PERISH_SONG
	db 50, BLIZZARD
	db 60, QUIVER_DANCE
	db 0 ; no more level-up moves

PinsirEvosAttacks:
	db 0 ; no more evolutions
	db 1, ROCK_THROW
	db 10, MAGNITUDE
	db 15, LEECH_LIFE
	db 20, SEISMIC_TOSS
	db 20, COUNTER
	db 25, DIG
	db 30, X_SCISSOR
	db 35, ROCK_SLIDE
	db 40, EARTHQUAKE
    db 45, MEGAHORN
	db 50, SWORDS_DANCE
	db 55, GUILLOTINE
	db 60, SHELL_SMASH
	db 0 ; no more level-up moves

TaurosEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 4, TAIL_WHIP
	db 10, HORN_ATTACK
	db 16, FEINT_ATTACK
	db 22, HEADBUTT
	db 30, THRASH
	db 35, BODY_SLAM
	db 40, DOUBLE_EDGE
	db 0 ; no more level-up moves

MagikarpEvosAttacks:
	db EVOLVE_LEVEL, 20, GYARADOS
	db 0 ; no more evolutions
	db 1, SPLASH
	db 15, TACKLE
	db 20, BITE
	db 25, DRAGON_RAGE
	db 35, CRUNCH
	db 40, WATERFALL
	db 45, HURRICANE
	db 50, OUTRAGE
	db 55, DRAGON_DANCE
	db 60, HYPER_BEAM
	db 0 ; no more level-up moves

GyaradosEvosAttacks:
	db 0 ; no more evolutions
	db 1, THRASH
	db 20, BITE
	db 25, DRAGON_RAGE
	db 30, FLIP_TURN
	db 35, CRUNCH
	db 40, WATERFALL
	db 45, HURRICANE
	db 50, OUTRAGE
	db 55, DRAGON_DANCE
	db 60, HYPER_BEAM
	db 0 ; no more level-up moves

LaprasEvosAttacks:
	db 0 ; no more evolutions
	db 1, SING
	db 1, PERISH_SONG
    db 1, SURF
    db 1, DEFOG
	db 15, BODY_SLAM
	db 20, ICY_WIND
	db 25, HAIL
	db 30, AURORA_BEAM
	db 35, WATERFALL
	db 40, FREEZE_DRY
	db 45, HYDRO_PUMP
	db 50, AVALANCHE
	db 55, CALM_MIND
	db 60, DRAGON_DANCE
	db 0 ; no more level-up moves

DittoEvosAttacks:
	db 0 ; no more evolutions
	db 1, TRANSFORM
	db 0 ; no more level-up moves

EeveeEvosAttacks:
	db EVOLVE_ITEM, WATER_STONE, VAPOREON
	db EVOLVE_ITEM, THUNDERSTONE, JOLTEON
	db EVOLVE_ITEM, FIRE_STONE, FLAREON
	db EVOLVE_ITEM, SUN_STONE, ESPEON
	db EVOLVE_ITEM, MOON_STONE, UMBREON
	db EVOLVE_HAPPINESS, TR_ANYTIME, SYLVEON
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, TAIL_WHIP
	db 8, FOCUS_ENERGY
	db 16, CHARM
	db 20, GROWTH
	db 23, QUICK_ATTACK
	db 30, BITE
	db 36, BATON_PASS
	db 42, TAKE_DOWN
	db 0 ; no more level-up moves

VaporeonEvosAttacks:
	db 0 ; no more evolutions
	db 1, GROWTH
	db 1, BATON_PASS
	db 8, CHARM
	db 12, QUICK_ATTACK
	db 16, WATER_GUN
	db 20, BITE
	db 23, BUBBLEBEAM
	db 25, MIRROR_COAT
	db 28, ACID_ARMOR
	db 32, AURORA_BEAM
	db 36, SCALD
	db 40, DEFOG
	db 45, HYDRO_PUMP
	db 50, CALM_MIND
	db 55, HAZE
	db 0 ; no more level-up moves

JolteonEvosAttacks:
	db 0 ; no more evolutions
	db 1, GROWTH
	db 1, BATON_PASS
	db 8, FOCUS_ENERGY
	db 12, QUICK_ATTACK
	db 16, THUNDERSHOCK
	db 25, VOLT_SWITCH
	db 28, FLASH_CANNON
	db 30, DISCHARGE
	db 32, AGILITY
	db 36, THUNDERBOLT
	db 45, THUNDER
	db 0 ; no more level-up moves

FlareonEvosAttacks:
	db 0 ; no more evolutions
	db 1, GROWTH
	db 1, BATON_PASS
	db 12, QUICK_ATTACK
	db 16, EMBER
	db 20, BITE
	db 25, FLAME_WHEEL
	db 28, MORNING_SUN
	db 32, LAVA_PLUME
	db 36, FLAMETHROWER
	db 45, FIRE_BLAST
	db 50, FLARE_BLITZ
	db 0 ; no more level-up moves

RaltsEvosAttacks:
	db EVOLVE_LEVEL, 18, KIRLIA
	db 0 ; no more evolutions
	db 1, DISABLE
	db 1, CONFUSION
	db 9, HYPNOSIS
	db 12, TELEPORT
	db 19, DRAIN_KISS
	db 21, PSYBEAM
	db 24, ATTRACT
	db 30, DREAM_EATER
	db 36, PSYCHIC_M
	db 38, MOON_BLAST
	db 44, CALM_MIND
	db 0 ; no more level-up moves

KirliaEvosAttacks:
    db EVOLVE_ITEM, MOON_STONE, GARDEVOIR
    db EVOLVE_ITEM, SUN_STONE, GALLADE
	db 0 ; no more evolutions
	db 1, DISABLE
	db 1, CONFUSION
	db 9, HYPNOSIS
	db 12, TELEPORT
	db 18, DRAIN_KISS
	db 21, PSYBEAM
	db 24, ATTRACT
	db 30, DREAM_EATER
	db 36, PSYCHIC_M
	db 38, MOON_BLAST
	db 44, CALM_MIND
	db 0 ; no more level-up moves

GardevoirEvosAttacks:
	db 0 ; no more evolutions
	db 1, DISABLE
	db 1, CONFUSION
	db 9, HYPNOSIS
	db 12, TELEPORT
	db 16, DRAIN_KISS
	db 20, PSYBEAM
	db 24, ATTRACT
	db 27, MIRROR_COAT
	db 30, DREAM_EATER
	db 32, WILL_O_WISP
	db 36, PSYCHIC_M
	db 38, MOON_BLAST
	db 44, CALM_MIND
	db 0 ; no more level-up moves

GaladeEvosAttacks:
	db 0 ; no more evolutions
	db 1, CONFUSION
	db 9, HYPNOSIS
	db 12, TELEPORT
	db 16, DRAIN_KISS
	db 20, PSYBEAM
	db 25, KARATE_CHOP
	db 27, COUNTER
	db 30, NIGHT_SLASH
	db 35, DRAIN_PUNCH
	db 40, PSYCHO_SLASH
	db 45, EXTREMESPEED
	db 50, CLOSE_COMBAT
	db 55, SWORDS_DANCE
	db 0 ; no more level-up moves

AerodactylEvosAttacks:
	db 0 ; no more evolutions
	db 1, DRAGON_RAGE
	db 11, ANCIENTPOWER
	db 15, BITE
    db 20, WING_ATTACK
	db 25, CRUNCH
	db 30, ROCK_SLIDE
	db 35, STEALTH_ROCK
	db 40, DEFOG
	db 40, DOUBLE_EDGE
	db 45, DRACO_IMPACT
	db 50, STONE_EDGE
	db 55, BRAVE_BIRD
	db 0 ; no more level-up moves

SnorlaxEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 15, DEFENSE_CURL
	db 20, ROLLOUT
	db 25, HEADBUTT
    db 30, COUNTER
	db 33, BODY_SLAM
	db 35, REST
	db 38, AMNESIA
	db 40, CRUNCH
	db 45, DOUBLE_EDGE
	db 50, BELLY_DRUM
	db 0 ; no more level-up moves

ArticunoEvosAttacks:
	db 0 ; no more evolutions
	db 1, GUST
	db 1, POWDER_SNOW
	db 1, HAZE
	db 1, WHIRLWIND
	db 25, AGILITY
	db 35, AURORA_BEAM
	db 37, HAIL
	db 40, AIR_SLASH
	db 45, ROOST
	db 50, FREEZE_DRY
	db 55, HURRICANE
	db 60, BLIZZARD
	db 65, BRAVE_BIRD
	db 0 ; no more level-up moves

ZapdosEvosAttacks:
	db 0 ; no more evolutions
	db 1, THUNDER_WAVE
	db 1, DRILL_PECK
	db 1, WHIRLWIND
	db 25, VOLT_SWITCH
	db 30, AIR_SLASH
	db 35, DISCHARGE
	db 40, AURORA_BEAM
	db 45, ROOST
	db 50, THUNDERBOLT
	db 55, HURRICANE
	db 60, THUNDER
	db 65, BRAVE_BIRD
	db 0 ; no more level-up moves

MoltresEvosAttacks:
	db 0 ; no more evolutions
	db 1, WING_ATTACK
	db 1, EMBER
	db 1, WHIRLWIND
	db 13, FIRE_SPIN
	db 25, AGILITY
	db 37, WILL_O_WISP
	db 40, AIR_SLASH
	db 45, LAVA_PLUME
	db 48, ROOST
	db 50, FIRE_BLAST
	db 55, HURRICANE
	db 60, BRAVE_BIRD
	db 65, FLARE_BLITZ
	db 0 ; no more level-up moves

DratiniEvosAttacks:
	db EVOLVE_LEVEL, 30, DRAGONAIR
	db 0 ; no more evolutions
	db 1, WRAP
	db 1, LEER
	db 1, THUNDER_WAVE
	db 20, BODY_SLAM
	db 25, DRAGON_RAGE
	db 31, DRAGON_CLAW
	db 35, WATERFALL
	db 40, DRAGON_PULSE
	db 50, AIR_SLASH
	db 50, ROOST
	db 53, DEFOG
	db 55, DRAGON_DANCE
	db 60, HURRICANE
	db 65, OUTRAGE
	db 70, DRACO_IMPACT
	db 75, DRACO_METEOR
	db 0 ; no more level-up moves

DragonairEvosAttacks:
	db EVOLVE_LEVEL, 50, DRAGONITE
DragoniteEvosAttacks:
	db 0 ; no more evolutions
	db 1, WHIRLWIND
	db 1, WRAP
	db 1, LEER
	db 1, THUNDER_WAVE
	db 20, BODY_SLAM
	db 25, DRAGON_RAGE
	db 30, DRAGON_CLAW
	db 35, WATERFALL
	db 40, DRAGON_PULSE
	db 50, AIR_SLASH
	db 50, ROOST
	db 53, DEFOG
	db 55, DRAGON_DANCE
	db 58, HAZE
	db 60, HURRICANE
	db 65, OUTRAGE
	db 70, DRACO_IMPACT
	db 75, DRACO_METEOR
	db 0 ; no more level-up moves

DarkraiEvosAttacks:
	db 0 ; no more evolutions
	db 1, DISABLE
	db 1, TAUNT
	db 1, HYPNOSIS
	db 1, NIGHT_SHADE
	db 1, HAZE
	db 10, DREAM_EATER
	db 20, DARK_PULSE
	db 60, DARK_VOID
	db 65, NASTY_PLOT
	db 0 ; no more level-up moves

MewEvosAttacks:
	db 0 ; no more evolutions
	db 1, ANCIENTPOWER
	db 10, TRANSFORM
	db 20, WILL_O_WISP
	db 30, RECOVER
	db 40, PSYCHO_SLASH
	db 40, PSYCHIC_M
	db 50, CALM_MIND
	db 50, BULK_UP
	db 55, NASTY_PLOT
	db 55, SWORDS_DANCE
	db 60, BATON_PASS
	db 70, AGILITY
	db 80, PSYBLAST
	db 0 ; no more level-up moves

TreeckoEvosAttacks:
	db EVOLVE_LEVEL, 16, GROVYLE
	db 0 ; no more evolutions
	db 1, POUND
	db 1, FOCUS_ENERGY
	db 8, ABSORB
	db 14, FEINT_ATTACK
	db 12, QUICK_ATTACK
	db 17, RAZOR_LEAF
	db 20, U_TURN
	db 25, SLASH
	db 32, X_SCISSOR
	db 36, GIGA_DRAIN
	db 40, LEAF_BLADE
	db 43, NIGHT_SLASH
	db 46, DRAGON_CLAW
	db 50, SOLARBEAM
	db 0 ; no more level-up moves

GrovyleEvosAttacks:
	db EVOLVE_LEVEL, 36, SCEPTILE
SceptileEvosAttacks:
	db 0 ; no more evolutions
	db 1, POUND
	db 1, FOCUS_ENERGY
	db 8, ABSORB
	db 14, FEINT_ATTACK
	db 12, QUICK_ATTACK
	db 16, RAZOR_LEAF
	db 20, U_TURN
	db 25, SLASH
	db 32, X_SCISSOR
	db 36, GIGA_DRAIN
	db 40, LEAF_BLADE
	db 43, NIGHT_SLASH
	db 46, DRAGON_CLAW
	db 50, SOLARBEAM
	db 0 ; no more level-up moves

ChimcharEvosAttacks:
	db EVOLVE_LEVEL, 16, MONFERNO
	db 0 ; no more evolutions
	db 1, SCRATCH
	db 1, LEER
	db 8, EMBER
	db 12, U_TURN
	db 16, KARATE_CHOP
	db 20, MACH_PUNCH
	db 22, WILL_O_WISP
	db 26, FLAME_WHEEL
	db 30, SUBMISSION
	db 33, FIRE_PUNCH
	db 36, AURA_SPHERE
	db 40, FLAMETHROWER
	db 45, CLOSE_COMBAT
	db 50, FLARE_BLITZ
	db 55, DRACO_IMPACT
	db 0 ; no more level-up moves

MonfernoEvosAttacks:
	db EVOLVE_LEVEL, 36, INFERNAPE
InfernapeEvosAttacks:
	db 0 ; no more evolutions
	db 1, SCRATCH
	db 1, LEER
	db 8, EMBER
	db 12, U_TURN
	db 16, KARATE_CHOP
	db 20, MACH_PUNCH
	db 22, WILL_O_WISP
	db 26, FLAME_WHEEL
	db 30, SUBMISSION
	db 33, FIRE_PUNCH
	db 36, AURA_SPHERE
	db 40, FLAMETHROWER
	db 45, CLOSE_COMBAT
	db 50, FLARE_BLITZ
	db 55, DRACO_IMPACT
	db 0 ; no more level-up moves

FroakieEvosAttacks:
	db EVOLVE_LEVEL, 16, FROGADIER
	db 0 ; no more evolutions
	db 1, POUND
	db 1, SMOKESCREEN
	db 6, WATER_GUN
	db 8, QUICK_ATTACK
	db 10, AQUA_JET
	db 12, DISABLE
	db 17, SWIFT
	db 20, NIGHT_SHADE
	db 25, BUBBLEBEAM
	db 30, PSYCHIC_M
	db 36, NIGHT_SLASH
	db 40, DARK_PULSE
	db 45, HYDRO_PUMP
	db 50, SUBSTITUTE
	db 0 ; no more level-up moves

FrogadierEvosAttacks:
	db EVOLVE_LEVEL, 36, GRENINJA
GreninjaEvosAttacks:
	db 0 ; no more evolutions
	db 1, POUND
	db 1, SMOKESCREEN
	db 6, WATER_GUN
	db 8, QUICK_ATTACK
	db 10, AQUA_JET
	db 13, DISABLE
	db 15, SWIFT
	db 18, NIGHT_SHADE
	db 20, U_TURN
	db 20, FLIP_TURN
	db 25, BUBBLEBEAM
	db 30, PSYCHIC_M
	db 36, NIGHT_SLASH
	db 40, DARK_PULSE
	db 45, HYDRO_PUMP
	db 50, SUBSTITUTE
	db 55, HAZE
	db 0 ; no more level-up moves

RioluEvosAttacks:
	db EVOLVE_HAPPINESS, TR_ANYTIME, LUCARIO
LucarioEvosAttacks:
	db 0 ; no more evolutions
	db 1, QUICK_ATTACK
	db 5, COUNTER
	db 8, BITE
	db 11, KARATE_CHOP
	db 15, TAUNT
	db 20, CRUNCH
    db 25, BULLET_PUNCH
	db 30, AURA_SPHERE
	db 33, DRAIN_PUNCH
	db 36, IRON_HEAD
	db 40, EXTREMESPEED
	db 45, BULK_UP
	db 50, CLOSE_COMBAT
	db 55, SWORDS_DANCE
	db 85, METEOR_MASH
	db 0 ; no more level-up moves

HoothootEvosAttacks:
	db EVOLVE_LEVEL, 18, NOCTOWL
NoctowlEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, GROWL
	db 9, PECK
	db 13, CONFUSION
	db 15, HYPNOSIS
	db 18, REFLECT
	db 22, ZEN_HEADBUTT
	db 27, PSYCHIC_M
	db 30, DEFOG
	db 33, DREAM_EATER
	db 36, WHIRLWIND
	db 40, HURRICANE
	db 0 ; no more level-up moves

DrilburEvosAttacks:
	db EVOLVE_LEVEL, 31, EXCADRILL
ExcadrillEvosAttacks:
	db 0 ; no more evolutions
	db 1, SCRATCH
	db 8, MAGNITUDE
	db 10, RAPID_SPIN
	db 12, FALSE_SWIPE
	db 15, METAL_CLAW
	db 19, DIG
	db 26, SLASH
	db 31, IRON_HEAD
	db 33, STEALTH_ROCK
	db 35, SANDSTORM
	db 38, SPIKES
	db 40, EARTHQUAKE
	db 50, SWORDS_DANCE
	db 0 ; no more level-up moves

JoltikEvosAttacks:
	db EVOLVE_LEVEL, 30, GALVANTULA
GalvantulaEvosAttacks:
	db 0 ; no more evolutions
	db 1, LEECH_LIFE
	db 1, THUNDERSHOCK
	db 8, ABSORB
	db 12, MEGA_DRAIN
	db 16, THUNDER_WAVE
	db 22, U_TURN
	db 22, VOLT_SWITCH
	db 28, DISCHARGE
	db 30, BUG_BUZZ
	db 36, THUNDERBOLT
	db 40, STICKY_WEB
	db 45, THUNDER
	db 60, QUIVER_DANCE
	db 0 ; no more level-up moves

FrigibaxEvosAttacks:
	db EVOLVE_LEVEL, 30, ARCTIBAX
	db 0 ; no more evolutions
	db 1, POWDER_SNOW
	db 1, SCRATCH
	db 8, ICY_WIND
	db 12, SLASH
	db 15, BITE
	db 20, HAIL
	db 25, DRAGON_PULSE
	db 31, ICE_PUNCH
	db 35, DRAGON_CLAW
	db 40, CRUNCH
	db 45, FREEZE_DRY
	db 50, AVALANCHE
    db 55, DRAGON_DANCE
	db 60, DRACO_IMPACT
	db 0 ; no more level-up moves

ArctibaxEvosAttacks:
    db EVOLVE_LEVEL, 50, BAXCALIBUR
BaxcaliburEvosAttacks:
	db 0 ; no more evolutions
	db 1, POWDER_SNOW
	db 1, SCRATCH
	db 8, ICY_WIND
	db 12, SLASH
	db 15, BITE
	db 20, HAIL
	db 25, DRAGON_PULSE
	db 30, ICE_PUNCH
	db 35, DRAGON_CLAW
	db 40, CRUNCH
	db 45, FREEZE_DRY
	db 50, AVALANCHE
    db 55, DRAGON_DANCE
	db 60, DRACO_IMPACT
	db 0 ; no more level-up moves

LitwickEvosAttacks:
    db EVOLVE_LEVEL, 30, LAMPENT
	db 0 ; no more evolutions
	db 1, EMBER
	db 12, CONFUSE_RAY
	db 18, WILL_O_WISP
	db 24, NIGHT_SHADE
	db 28, PAIN_SPLIT
	db 31, SHADOW_BALL
	db 36, FLAMETHROWER
	db 50, FIRE_BLAST
	db 0 ; no more level-up moves

LampentEvosAttacks:
    db EVOLVE_LEVEL, 40, CHANDELURE
ChandelureEvosAttacks:
	db 0 ; no more evolutions
	db 1, EMBER
	db 12, CONFUSE_RAY
	db 18, WILL_O_WISP
	db 24, NIGHT_SHADE
	db 28, PAIN_SPLIT
	db 30, SHADOW_BALL
	db 36, FLAMETHROWER
	db 40, ACID_ARMOR
	db 50, FIRE_BLAST
	db 0 ; no more level-up moves

TogepiEvosAttacks:
	db EVOLVE_LEVEL, 18, TOGETIC
	db 0 ; no more evolutions
	db 1, CHARM
	db 12, ANCIENTPOWER
	db 19, DRAIN_KISS
	db 21, ENCORE
	db 25, SAFEGUARD
	db 28, EXTREMESPEED
	db 30, BODY_SLAM
	db 32, AURA_SPHERE
	db 35, SOFTBOILED
	db 38, DEFOG
	db 40, AIR_SLASH
	db 42, PLAY_ROUGH
	db 45, MOON_BLAST
	db 55, CALM_MIND
	db 0 ; no more level-up moves

TogeticEvosAttacks:
    db EVOLVE_HAPPINESS, TR_ANYTIME, TOGEKISS
TogekissEvosAttacks:
	db 0 ; no more evolutions
	db 1, CHARM
	db 12, ANCIENTPOWER
	db 18, DRAIN_KISS
	db 21, ENCORE
	db 25, SAFEGUARD
	db 28, EXTREMESPEED
	db 30, BODY_SLAM
	db 32, AURA_SPHERE
	db 35, SOFTBOILED
	db 38, DEFOG
	db 40, AIR_SLASH
	db 42, PLAY_ROUGH
	db 45, MOON_BLAST
	db 55, CALM_MIND
	db 0 ; no more level-up moves

NinetalesAEvosAttacks:
	db 0 ; no more evolutions
	db 1, QUICK_ATTACK
	db 1, POWDER_SNOW
	db 10, CONFUSE_RAY
	db 14, DRAIN_KISS
	db 20, ICY_WIND
	db 25, HYPNOSIS
	db 25, HAIL
	db 30, AURORA_BEAM
	db 33, MIRROR_COAT
	db 36, MOON_BLAST
	db 40, FREEZE_DRY
	db 45, BLIZZARD
	db 50, NASTY_PLOT
	db 0 ; no more level-up moves

MareepEvosAttacks:
	db EVOLVE_LEVEL, 15, FLAAFFY
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, THUNDERSHOCK
	db 18, THUNDER_WAVE
	db 25, VOLT_SWITCH
	db 31, DISCHARGE
	db 33, LIGHT_SCREEN
	db 36, THUNDERBOLT
	db 40, FLASH_CANNON
	db 45, THUNDER
	db 0 ; no more level-up moves

FlaaffyEvosAttacks:
	db EVOLVE_LEVEL, 30, AMPHAROS
AmpharosEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, THUNDERSHOCK
	db 18, THUNDER_WAVE
	db 25, VOLT_SWITCH
	db 30, DISCHARGE
	db 33, LIGHT_SCREEN
	db 36, THUNDERBOLT
	db 40, FLASH_CANNON
	db 45, THUNDER
	db 0 ; no more level-up moves

SylveonEvosAttacks:
	db 0 ; no more evolutions
	db 1, GROWTH
	db 1, BATON_PASS
	db 1, DRAIN_KISS
    db 25, ATTRACT
	db 30, DRAIN_KISS
	db 40, MOONLIGHT
	db 45, MOON_BLAST
	db 50, CALM_MIND
	db 0 ; no more level-up moves

MisdreavusEvosAttacks:
    db EVOLVE_ITEM, MOON_STONE, MISMAGIUS
MismagiusEvosAttacks:
	db 0 ; no more evolutions
	db 1, DISABLE
	db 6, CONFUSION
	db 12, CONFUSE_RAY
	db 14, MEAN_LOOK
	db 16, HYPNOSIS
	db 20, OMINOUS_WIND
    db 22, WILL_O_WISP
	db 25, PAIN_SPLIT
	db 30, SHADOW_BALL
	db 35, HYPNOSIS
	db 40, PERISH_SONG
	db 0 ; no more level-up moves

PorygonEvosAttacks:
	db EVOLVE_LEVEL, 30, PORYGON2
	db 0 ; no more evolutions
	db 1, TACKLE
	db 12, PSYBEAM
	db 20, RECOVER
	db 24, DEFENSE_CURL
	db 31, SWIFT
	db 33, FEINT_ATTACK
	db 36, ZAP_CANNON
	db 38, TRICK_ROOM
	db 40, TRI_ATTACK
	db 45, BARRIER
	db 50, AGILITY
	db 60, HYPER_BEAM
	db 0 ; no more level-up moves

Porygon2EvosAttacks:
    db EVOLVE_LEVEL, 40, PORYGONZ
PorygonzEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 12, PSYBEAM
	db 20, RECOVER
	db 24, DEFENSE_CURL
	db 30, SWIFT
	db 33, FEINT_ATTACK
	db 36, ZAP_CANNON
	db 38, TRICK_ROOM
	db 40, TRI_ATTACK
	db 45, BARRIER
	db 50, AGILITY
	db 60, HYPER_BEAM
	db 0 ; no more level-up moves

GenesectEvosAttacks:
	db 0 ; no more evolutions
	db 1, LEECH_LIFE
	db 14, METAL_CLAW
	db 20, ANCIENTPOWER
	db 25, U_TURN
	db 30, X_SCISSOR
	db 35, IRON_HEAD
	db 38, ZAP_CANNON
	db 42, FLASH_CANNON
	db 45, BUG_BUZZ
	db 50, AGILITY
	db 55, HYPER_BEAM
	db 0 ; no more level-up moves

PolitoedEvosAttacks:
	db 0 ; no more evolutions
	db 1, RAIN_DANCE
	db 1, WATER_GUN
	db 7, HYPNOSIS
	db 10, AQUA_JET
	db 10, WATER_GUN
	db 13, DOUBLESLAP
	db 20, BUBBLEBEAM
	db 30, BODY_SLAM
	db 35, PERISH_SONG
	db 38, AMNESIA
	db 40, SCALD
	db 45, THUNDER
	db 50, HYDRO_PUMP
	db 0 ; no more level-up moves

TimburrEvosAttacks:
	db EVOLVE_LEVEL, 25, GURDURR
	db 0 ; no more evolutions
	db 1, POUND
	db 1, FOCUS_ENERGY
	db 4, LOW_KICK
	db 8, ROCK_THROW
	db 12, MEGA_PUNCH
	db 18, KARATE_CHOP
	db 23, ROCK_SLIDE
	db 25, MACH_PUNCH
	db 28, SHADOW_PUNCH
	db 32, DRAIN_PUNCH
	db 40, BULK_UP
	db 0 ; no more level-up moves

GurdurrEvosAttacks:
	db EVOLVE_LEVEL, 40, CONKELDURR
ConkeldurrEvosAttacks:
	db 0 ; no more evolutions
	db 1, POUND
	db 1, FOCUS_ENERGY
	db 4, LOW_KICK
	db 8, ROCK_THROW
	db 12, MEGA_PUNCH
	db 18, KARATE_CHOP
	db 23, ROCK_SLIDE
	db 25, MACH_PUNCH
	db 28, SHADOW_PUNCH
	db 32, DRAIN_PUNCH
	db 40, BULK_UP
	db 0 ; no more level-up moves

BeldumEvosAttacks:
	db EVOLVE_LEVEL, 20, METANG
	db 0 ; no more evolutions
	db 1, CONFUSION
	db 1, METAL_CLAW
	db 1, TAKE_DOWN
	db 21, PSYBEAM
	db 25, FEINT_ATTACK
	db 32, BULLET_PUNCH
	db 36, PSYCHIC_M
	db 40, ZEN_HEADBUTT
	db 43, IRON_HEAD
	db 45, AGILITY
	db 48, METEOR_MASH
	db 55, TRICK_ROOM
	db 60, HYPER_BEAM
	db 60, EXPLOSION
	db 0 ; no more level-up moves

MetangEvosAttacks:
	db EVOLVE_LEVEL, 48, METAGROSS
MetagrossEvosAttacks:
	db 0 ; no more evolutions
	db 1, CONFUSION
	db 1, METAL_CLAW
	db 1, TAKE_DOWN
	db 20, PSYBEAM
	db 25, FEINT_ATTACK
	db 32, BULLET_PUNCH
	db 36, PSYCHIC_M
	db 40, ZEN_HEADBUTT
	db 42, IRON_HEAD
	db 44, AGILITY
	db 46, COUNTER
	db 46, MIRROR_COAT
	db 48, METEOR_MASH
	db 55, TRICK_ROOM
	db 60, HYPER_BEAM
	db 0 ; no more level-up moves

MudkipEvosAttacks:
	db EVOLVE_LEVEL, 16, MARSHTOMP
	db 0 ; no more evolutions
	db 1, TACKLE
	db 8, AQUA_JET
	db 12, ROCK_THROW
    db 17, MAGNITUDE
	db 20, BUBBLEBEAM
	db 25, ROCK_SLIDE
	db 30, FLIP_TURN
	db 33, STEALTH_ROCK
	db 36, WATERFALL
	db 40, AMNESIA
	db 45, SCALD
	db 50, EARTHQUAKE
	db 0 ; no more level-up moves

MarshtompEvosAttacks:
	db EVOLVE_LEVEL, 36, SWAMPERT
SwampertEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 8, AQUA_JET
	db 12, ROCK_THROW
    db 16, MAGNITUDE
	db 20, BUBBLEBEAM
	db 25, ROCK_SLIDE
	db 30, FLIP_TURN
	db 33, STEALTH_ROCK
	db 36, WATERFALL
	db 40, AMNESIA
	db 45, SCALD
	db 50, EARTHQUAKE
	db 0 ; no more level-up moves

EspeonEvosAttacks:
	db 0 ; no more evolutions
	db 1, GROWTH
	db 1, BATON_PASS
	db 8, CHARM
	db 12, QUICK_ATTACK
	db 16, CONFUSION
	db 20, SWIFT
	db 25, PSYBEAM
	db 32, MORNING_SUN
	db 36, PSYCHIC_M
	db 41, CALM_MIND
	db 0 ; no more level-up moves

UmbreonEvosAttacks:
	db 0 ; no more evolutions
	db 1, GROWTH
	db 1, BATON_PASS
	db 8, CHARM
	db 12, QUICK_ATTACK
	db 16, FEINT_ATTACK
	db 20, CONFUSE_RAY
	db 25, CRUNCH
	db 28, MEAN_LOOK
	db 32, MOONLIGHT
	db 36, DARK_PULSE
	db 41, CALM_MIND
	db 45, HAZE
	db 0 ; no more level-up moves

MeltanEvosAttacks:
   db EVOLVE_LEVEL, 50, MELMETAL
MelmetalEvosAttacks:
	db 0 ; no more evolutions
    db 1, HARDEN
	db 1, HEADBUTT
	db 8, THUNDERSHOCK
	db 12, BULLET_PUNCH
	db 20, THUNDER_WAVE
	db 25, THUNDERPUNCH
	db 30, IRON_HEAD
	db 30, FLASH_CANNON
	db 40, ACID_ARMOR
	db 50, IRON_DUKES
	db 0 ; no more level-up moves

BagonEvosAttacks:
	db EVOLVE_LEVEL, 30, SHELGON
	db 0 ; no more evolutions
	db 1, BITE
	db 1, LEER
	db 16, HEADBUTT
	db 25, EMBER
	db 31, CRUNCH
	db 35, DRAGON_PULSE
	db 40, DOUBLE_EDGE
	db 45, DRAGON_CLAW
	db 50, FLY
	db 50, DEFOG
	db 53, DRAGON_DANCE
	db 55, OUTRAGE
	db 60, DRACO_METEOR
	db 65, FLARE_BLITZ
	db 70, DRACO_IMPACT
	db 0 ; no more level-up moves

ShelgonEvosAttacks:
	db EVOLVE_LEVEL, 50, SALAMENCE
SalamenceEvosAttacks:
	db 0 ; no more evolutions
	db 1, BITE
	db 1, LEER
	db 16, HEADBUTT
	db 25, EMBER
	db 30, CRUNCH
	db 35, DRAGON_PULSE
	db 40, DOUBLE_EDGE
	db 45, DRAGON_CLAW
	db 50, FLY
	db 50, DEFOG
	db 53, DRAGON_DANCE
	db 55, OUTRAGE
	db 60, DRACO_METEOR
	db 65, FLARE_BLITZ
	db 70, DRACO_IMPACT
	db 0 ; no more level-up moves

OnixEvosAttacks:
	db EVOLVE_LEVEL, 32, STEELIX
SteelixEvosAttacks:
	db 0 ; no more evolutions
	db 1, SPIKES
	db 10, WRAP
	db 15, ROCK_THROW
	db 20, MAGNITUDE
	db 25, ROCK_SLIDE
	db 28, BODY_SLAM
	db 30, STEALTH_ROCK
	db 32, IRON_HEAD
	db 36, CRUNCH
	db 40, MIRROR_COAT
	db 45, EARTHQUAKE
	db 50, DRAGON_DANCE
	db 0 ; no more level-up moves

GibleEvosAttacks:
	db EVOLVE_LEVEL, 24, GABITE
	db 0 ; no more evolutions
	db 1, BITE
	db 1, SAND_ATTACK
	db 10, MAGNITUDE
	db 14, CRUNCH
	db 18, SLASH
	db 25, DRAGON_RAGE
	db 30, DIG
	db 35, DRAGON_CLAW
	db 38, STEALTH_ROCK
	db 42, EARTHQUAKE
	db 48, OUTRAGE
	db 55, SWORDS_DANCE
	db 60, DRACO_IMPACT
	db 0 ; no more level-up moves

GabiteEvosAttacks:
	db EVOLVE_LEVEL, 48, GARCHOMP
GarchompEvosAttacks:
	db 0 ; no more evolutions
	db 1, BITE
	db 1, SAND_ATTACK
	db 10, MAGNITUDE
	db 14, CRUNCH
	db 18, SLASH
	db 24, DRAGON_RAGE
	db 30, DIG
	db 35, DRAGON_CLAW
	db 38, STEALTH_ROCK
	db 42, EARTHQUAKE
	db 48, OUTRAGE
	db 55, SWORDS_DANCE
	db 60, DRACO_IMPACT
	db 0 ; no more level-up moves

ScizorEvosAttacks:
	db 0 ; no more evolutions
	db 1, QUICK_ATTACK
	db 1, METAL_CLAW
	db 6, FOCUS_ENERGY
	db 12, FEINT_ATTACK
	db 18, FALSE_SWIPE
	db 20, U_TURN
	db 24, AGILITY
	db 30, BULLET_PUNCH
	db 36, X_SCISSOR
	db 40, LEECH_LIFE
	db 50, SWORDS_DANCE
	db 0 ; no more level-up moves

ShayminEvosAttacks:
	db 0 ; no more evolutions
	db 1, GROWTH
	db 25, SYNTHESIS
	db 35, LEECH_SEED
	db 40, AIR_SLASH
	db 50, SEED_FLARE
	db 0 ; no more level-up moves

HeracrossEvosAttacks:
	db 0 ; no more evolutions
	db 1, TACKLE
	db 1, FOCUS_ENERGY
	db 6, HORN_ATTACK
	db 14, LEECH_LIFE
	db 18, KARATE_CHOP
	db 22, COUNTER
	db 30, X_SCISSOR
	db 33, DRAIN_PUNCH
	db 40, NIGHT_SLASH
	db 45, CLOSE_COMBAT
	db 50, MEGAHORN
	db 55, SWORDS_DANCE
	db 0 ; no more level-up moves

SneaselEvosAttacks:
	db EVOLVE_ITEM, MOON_STONE, WEAVILE
	db EVOLVE_ITEM, SUN_STONE, SNEASLER
	db 0 ; no more evolutions
	db 1, QUICK_ATTACK
	db 1, SCRATCH
	db 1, FOCUS_ENERGY
	db 12, POWDER_SNOW
	db 15, FEINT_ATTACK
	db 22, SLASH
	db 25, TAUNT
	db 30, ICE_PUNCH
	db 33, SUCKER_PUNCH
	db 36, DARK_PULSE
	db 40, FREEZE_DRY
	db 41, NASTY_PLOT
	db 45, NIGHT_SLASH
	db 50, AVALANCHE
	db 0 ; no more level-up moves

TeddiursaEvosAttacks:
	db EVOLVE_LEVEL, 30, URSARING
UrsaringEvosAttacks:
    db EVOLVE_ITEM, SUN_STONE, URSALUNA
    db EVOLVE_ITEM, MOON_STONE, URSALUNA_B
	db 0 ; no more evolutions
	db 1, SCRATCH
	db 10, BITE
	db 15, HEADBUTT
	db 22, REST
	db 26, CRUNCH
	db 30, SLASH
	db 32, PLAY_ROUGH
	db 35, BODY_SLAM
	db 50, DOUBLE_EDGE
	db 0 ; no more level-up moves

LatiasEvosAttacks:
	db 0 ; no more evolutions
	db 1, CONFUSION
	db 1, CHARM
	db 1, REFLECT
	db 30, PSYCHIC_M
	db 40, RECOVER
	db 50, DRAGON_PULSE
    db 60, CALM_MIND
	db 70, DRACO_METEOR
	db 0 ; no more level-up moves

DeoxysEvosAttacks:
	db 0 ; no more evolutions
	db 1, TAUNT
	db 1, SPIKES
	db 1, STEALTH_ROCK
	db 1, TOXIC_SPIKES
	db 1, EXTREMESPEED
	db 1, RECOVER
	db 1, PSYCHIC_M
	db 1, ZEN_HEADBUTT
	db 60, CLOSE_COMBAT
	db 70, PSYCHO_BOOST
	db 80, NASTY_PLOT
	db 0 ; no more level-up moves

UnownEvosAttacks:
    db EVOLVE_LEVEL, 30, NOWN
NownEvosAttacks:
	db 0 ; no more evolutions
	db 1, OMINOUS_WIND
	db 6, GLARE
	db 12, ANCIENTPOWER
	db 18, WILL_O_WISP
	db 24, DESTINY_BOND
	db 31, SHADOW_BALL
	db 36, AURA_SPHERE
	db 42, RECOVER
	db 48, ANCIENTPOWER
	db 54, CALM_MIND
	db 60, SHADOW_FORCE
	db 0 ; no more level-up moves

LatiosEvosAttacks:
	db 0 ; no more evolutions
	db 1, PSYBEAM
	db 1, DRAGON_CLAW
	db 1, LIGHT_SCREEN
	db 30, PSYCHIC_M
	db 40, RECOVER
	db 50, DRAGON_PULSE
    db 60, CALM_MIND
	db 70, DRACO_METEOR
	db 0 ; no more level-up moves

PalkiaEvosAttacks:
	db 0 ; no more evolutions
	db 1, SCARY_FACE
	db 1, BUBBLEBEAM
	db 10, ANCIENTPOWER
	db 20, AURA_SPHERE
	db 30, DRAGON_CLAW
	db 40, SURF
	db 45, DRAGON_PULSE
	db 50, HYDRO_PUMP
	db 70, DRACO_METEOR
	db 0 ; no more level-up moves

KyogreEvosAttacks:
	db 0 ; no more evolutions
	db 1, SCARY_FACE
	db 1, SURF
	db 1, ANCIENTPOWER
	db 20, WATERFALL
	db 30, BODY_SLAM
	db 40, REST
	db 50, FREEZE_DRY
	db 60, CALM_MIND
	db 70, THUNDER
	db 80, HYDRO_PUMP
	db 0 ; no more level-up moves

GroudonEvosAttacks:
	db 0 ; no more evolutions
	db 1, SCARY_FACE
	db 1, LAVA_PLUME
	db 1, ANCIENTPOWER
	db 20, FIRE_PUNCH
	db 30, SOLARBEAM
	db 40, REST
	db 50, STONE_EDGE
	db 60, BULK_UP
	db 70, EARTHQUAKE
	db 80, FLARE_BLITZ
	db 0 ; no more level-up moves

SkarmoryEvosAttacks:
	db 0 ; no more evolutions
	db 1, SPIKES
	db 1, PECK
	db 1, SAND_ATTACK
	db 10, METAL_CLAW
	db 15, SLASH
	db 20, STEALTH_ROCK
	db 25, ROOST
	db 30, IRON_HEAD
	db 33, DRILL_PECK
	db 35, DEFOG
	db 38, COUNTER
	db 38, MIRROR_COAT
	db 40, WHIRLWIND
	db 45, BRAVE_BIRD
	db 0 ; no more level-up moves

HoundourEvosAttacks:
	db EVOLVE_LEVEL, 24, HOUNDOOM
HoundoomEvosAttacks:
	db 0 ; no more evolutions
	db 1, EMBER
	db 13, WILL_O_WISP
	db 20, BITE
	db 24, CRUNCH
	db 30, DARK_PULSE
	db 30, LAVA_PLUME
	db 32, ROAR
	db 36, FLAMETHROWER
	db 45, NASTY_PLOT
	db 0 ; no more level-up moves

SeadraEvosAttacks:
	db EVOLVE_LEVEL, 40, KINGDRA
KingdraEvosAttacks:
	db 0 ; no more evolutions
	db 1, WATER_GUN
	db 8, SMOKESCREEN
	db 10, AQUA_JET
	db 20, BUBBLEBEAM
	db 25, RAIN_DANCE
	db 33, WATERFALL
	db 40, DRAGON_PULSE
	db 45, DRAGON_CLAW
	db 50, HYDRO_PUMP
	db 55, DRAGON_DANCE
	db 60, OUTRAGE
	db 65, DRACO_IMPACT
	db 75, DRACO_METEOR
	db 0 ; no more level-up moves

CottoneeEvosAttacks:
	db EVOLVE_ITEM, SUN_STONE, WHIMSICOTT
WhimsicottEvosAttacks:
	db 0 ; no more evolutions
	db 1, ABSORB
	db 1, TAUNT
	db 12, MEGA_DRAIN
	db 15, LEECH_SEED
	db 18, DRAIN_KISS
	db 21, STUN_SPORE
	db 24, GIGA_DRAIN
	db 27, CONFUSE_RAY
	db 30, SUNNY_DAY
	db 36, MOON_BLAST
	db 40, SOLARBEAM
	db 45, STICKY_WEB
	db 0 ; no more level-up moves

RayquazaEvosAttacks:
	db 0 ; no more evolutions
	db 1, DEFOG
	db 1, WHIRLWIND
	db 1, SCARY_FACE
	db 1, FLY
	db 1, ANCIENTPOWER
	db 10, CRUNCH
	db 20, DRAGON_PULSE
	db 30, REST
	db 35, EXTREMESPEED
	db 40, DRAGON_CLAW
	db 50, OUTRAGE
	db 55, DRAGON_DANCE
	db 60, DRACO_ASCENT
	db 65, DRACO_IMPACT
	db 70, DRACO_METEOR
	db 0 ; no more level-up moves

SmeargleEvosAttacks:
	db 0 ; no more evolutions
	db 1, SKETCH
	db 11, SKETCH
	db 21, SKETCH
	db 31, SKETCH
	db 41, SKETCH
	db 0 ; no more level-up moves

DialgaEvosAttacks:
	db 0 ; no more evolutions
	db 1, STEALTH_ROCK
	db 1, SPIKES
	db 1, SCARY_FACE
	db 1, METAL_CLAW
	db 10, ANCIENTPOWER
	db 20, AURA_SPHERE
	db 30, FLASH_CANNON
	db 35, DRAGON_PULSE
	db 40, IRON_HEAD
	db 45, DRAGON_CLAW
	db 50, OUTRAGE
	db 70, METEOR_MASH
	db 0 ; no more level-up moves

KleavorEvosAttacks:
	db 0 ; no more evolutions
	db 1, CUT
	db 1, STEALTH_ROCK
	db 10, AGILITY
	db 12, FEINT_ATTACK
	db 15, FALSE_SWIPE
	db 18, LEECH_LIFE
	db 20, U_TURN
	db 26, ROCK_SLIDE
    db 30, X_SCISSOR
    db 35, NIGHT_SLASH
    db 40, STONE_EDGE
    db 45, MEGAHORN
	db 50, SWORDS_DANCE
	db 0 ; no more level-up moves

XerneasEvosAttacks:
	db 0 ; no more evolutions
	db 1, DRAIN_KISS
	db 20, PERISH_SONG
	db 30, CLOSE_COMBAT
	db 35, MEGAHORN
	db 40, PLAY_ROUGH
	db 50, MOON_BLAST
	db 70, GEOMANCY
	db 0 ; no more level-up moves

YveltalEvosAttacks:
	db 0 ; no more evolutions
	db 1, WHIRLWIND
	db 1, AIR_SLASH
	db 1, SUCKER_PUNCH
	db 1, NIGHT_SHADE
	db 1, TAUNT
	db 30, RECOVER
	db 35, NIGHT_SLASH
	db 40, DARK_PULSE
	db 50, OBLIVION
	db 70, NASTY_PLOT
	db 0 ; no more level-up moves

GiratinaEvosAttacks:
	db 0 ; no more evolutions
	db 1, SCARY_FACE
	db 1, OMINOUS_WIND
	db 1, ANCIENTPOWER
	db 1, HAZE
	db 30, DRAGON_CLAW
	db 35, WILL_O_WISP
	db 40, SHADOW_BALL
	db 50, RECOVER
	db 55, DRAGON_PULSE
	db 60, DESTINY_BOND
	db 70, DRACO_METEOR
	db 70, SHADOW_FORCE
	db 0 ; no more level-up moves

MiltankEvosAttacks:
	db 0 ; no more evolutions
	db 1, STOMP
	db 8, DEFENSE_CURL
	db 19, MILK_DRINK
	db 23, HEADBUTT
	db 26, ROLLOUT
	db 30, ZEN_HEADBUTT
	db 35, PLAY_ROUGH
	db 40, BODY_SLAM
	db 50, HEAL_BELL
	db 0 ; no more level-up moves

ChanseyEvosAttacks:
	db EVOLVE_HAPPINESS, TR_ANYTIME, BLISSEY
BlisseyEvosAttacks:
	db 0 ; no more evolutions
	db 1, DOUBLESLAP
	db 13, SOFTBOILED
	db 22, SING
	db 27, BODY_SLAM
	db 30, COUNTER
	db 30, MIRROR_COAT
    db 33, TRI_ATTACK
	db 36, LIGHT_SCREEN
	db 40, SOFTBOILED
	db 43, SEISMIC_TOSS
	db 46, DOUBLE_EDGE
	db 50, HEAL_BELL
	db 0 ; no more level-up moves

RaikouEvosAttacks:
	db 0 ; no more evolutions
	db 1, THUNDERSHOCK
	db 1, ROAR
	db 25, EXTREMESPEED
	db 31, VOLT_SWITCH
	db 36, DISCHARGE
	db 41, THUNDERBOLT
	db 45, CRUNCH
	db 50, REFLECT
	db 55, THUNDER
	db 60, VOLT_TACKLE
	db 0 ; no more level-up moves

EnteiEvosAttacks:
	db 0 ; no more evolutions
	db 1, BITE
	db 1, WILL_O_WISP
	db 11, EMBER
	db 21, ROAR
	db 31, LAVA_PLUME
	db 41, FIRE_BLAST
	db 45, EXTREMESPEED
	db 50, CLOSE_COMBAT
	db 55, FLARE_BLITZ
	db 60, SACRED_FIRE
	db 0 ; no more level-up moves

SuicuneEvosAttacks:
	db 0 ; no more evolutions
	db 1, BITE
	db 1, LEER
	db 11, BUBBLEBEAM
	db 21, RAIN_DANCE
	db 31, GUST
	db 41, MIRROR_COAT
	db 45, FREEZE_DRY
	db 50, SCALD
	db 55, HYDRO_PUMP
	db 60, CALM_MIND
	db 0 ; no more level-up moves

LarvitarEvosAttacks:
	db EVOLVE_LEVEL, 30, PUPITAR
	db 0 ; no more evolutions
	db 1, BITE
	db 1, SANDSTORM
	db 10, STEALTH_ROCK
	db 16, MAGNITUDE
	db 20, TAUNT
	db 25, ROCK_SLIDE
	db 30, CRUNCH
	db 40, EARTHQUAKE
	db 50, STONE_EDGE
	db 55, DRAGON_DANCE
	db 0 ; no more level-up moves

PupitarEvosAttacks:
	db EVOLVE_LEVEL, 50, TYRANITAR
TyranitarEvosAttacks:
	db 0 ; no more evolutions
	db 1, BITE
	db 1, SANDSTORM
	db 10, STEALTH_ROCK
	db 16, MAGNITUDE
	db 20, TAUNT
	db 25, ROCK_SLIDE
	db 30, CRUNCH
	db 40, EARTHQUAKE
	db 50, STONE_EDGE
	db 55, DRAGON_DANCE
	db 0 ; no more level-up moves

LugiaEvosAttacks:
	db 0 ; no more evolutions
    db 1, ANCIENTPOWER
    db 1, AIR_SLASH
    db 1, WHIRLWIND
    db 30, PSYCHIC_M
    db 40, RECOVER
    db 50, AEROBLAST
    db 65, HURRICANE
    db 70, CALM_MIND
	db 0 ; no more level-up moves

HoOhEvosAttacks:
	db 0 ; no more evolutions
	db 1, ANCIENTPOWER
	db 1, FLY
	db 1, WHIRLWIND
	db 30, FLAMETHROWER
	db 40, RECOVER
	db 50, SACRED_FIRE
	db 65, BRAVE_BIRD
	db 70, SWORDS_DANCE
	db 0 ; no more level-up moves

CelebiEvosAttacks:
	db 0 ; no more evolutions
	db 1, LEECH_SEED
	db 1, HEAL_BELL
	db 1, ANCIENTPOWER
	db 10, STUN_SPORE
	db 20, RECOVER
	db 30, BATON_PASS
	db 35, PSYCHIC_M
	db 55, PSYCHO_SLASH
	db 60, LEAF_BLADE
	db 0 ; no more level-up moves

MewtwoEvosAttacks:
	db 0 ; no more evolutions
	db 1, TELEPORT
	db 1, WILL_O_WISP
	db 1, BARRIER
	db 1, PSYCHIC_M
	db 40, PSYBLAST
	db 50, BIG_RECOVER
	db 60, SERENITY
	db 0 ; no more level-up moves

ArceusEvosAttacks:
	db 0 ; no more evolutions
	db 1, TELEPORT
	db 1, EXTREMESPEED
	db 1, PERISH_SONG
	db 1, HAZE
	db 1, JUDGEMENT
	db 1, HOLY_ARMOUR
	db 1, SWORDS_DANCE
	db 1, BIG_RECOVER
	db 0 ; no more level-up moves
