; there are other abilities not mentioned in this file
; see battle/core SwitchInEffects for
; drizzle, drought, air lock, sandstream, intimidate, download, intrepid sword, speed boost, prankster, swift swim, chlorophyl, sand rush, more...
; see effect_commands for
; sand veil, compound eyes, inner focus

SturdyPokemon:
    db SKARMORY
    db GEODUDE
    db GRAVELER
    db GOLEM
    db MAGNEMITE
    db MAGNETON
    db MAGNEZONE
    db ONIX
    db STEELIX
    db SQUIRTLE
    db WARTORTLE
    db BLASTOISE
    db FERROSEED
    db FERROTHORN
    db WHIRLIPEDE
    db HONEDGE
    db DOUBLADE
    db PINSIR
    db SHELLDER
    db CLOYSTER
    db -1

SniperPokemon:
    db TREECKO
    db GROVYLE
    db SCEPTILE
    db SEADRA
    db CROBAT
    db -1

SuperLuckPokemon:
    db TREECKO
    db GROVYLE
    db SCEPTILE
    db MEWTWO
    db ALAKAZAM
    db JOLTEON
    db HONCHKROW
    db WEAVILE
    db BELLSPROUT
    db SNEASLER
    db -1

SereneGracePokemon:
    db CHANSEY
    db BLISSEY
    db FLAREON
    db TOGEPI
    db TOGETIC
    db TOGEKISS
    db SHAYMIN
    db JOLTIK
    db GALVANTULA
    db -1

RockHeadPokemon:
    db AERODACTYL
    db BAGON
    db SHELGON
    db SALAMENCE
    db CHIMCHAR
    db MONFERNO
    db INFERNAPE
    db HAWLUCHA
    db MOLTRES
    db REGIGIGAS
    db ELECTABUZZ
    db ELECTIVIRE
    db URSALUNA
    db ARCANINE
    db -1

GutsPokemon:
    db STARLY
    db STARAVIA
    db STARAPTOR
    db RATTATA
    db RATICATE
    db HERACROSS
    db MACHOP
    db MACHOKE
    db MACHAMP
    db TIMBURR
    db GURDURR
    db CONKELDURR
    db TEDDIURSA
    db URSARING
    db URSALUNA
    db BUNEARY
    db LOPUNNY
    db -1

RivalryPokemon:
    db NIDORAN_M
    db NIDORINO
    db NIDOKING
    db NIDORAN_F
    db NIDORINA
    db NIDOQUEEN
    db RALTS
    db KIRLIA
    db MILTANK
    db -1

MultiScalePokemon:
    db DRATINI
    db DRAGONAIR
    db DRAGONITE
    db LUGIA
    db MILOTIC
    db ARBOK
    db -1

ThickFatPokemon:
    db SNORLAX
    db SWINUB
    db PILOSWINE
    db MAMOSWINE
    db PALKIA
    db EXEGGCUTE
    db EXEGGUTOR
    db -1

TechnicianPokemon:
    db SCYTHER
    db SCIZOR
    db PAWNIARD
    db BISHARP
    db KINGAMBIT
    db SHROOMISH
    db BRELOOM
    db BULBASAUR
    db IVYSAUR
    db VENUSAUR
    db MARILL
    db AZUMARILL
    db -1

MagicGuardPokemon:
    db CLEFAIRY
    db CLEFABLE
    db ABRA
    db KADABRA
    db ALAKAZAM
    db ARCEUS
    db SOLOSIS
    db DUOSION
    db REUNICLUS
    db XERNEAS
    db YVELTAL
    db LOPUNNY
    db DEOXYS
    db MIMIKYU
    db MISMAGIUS
    db MILOTIC
    db RAPIDASH
    db -1

ContactDamagePokemon:
    db FERROSEED
    db FERROTHORN
    db GIBLE
    db GABITE
    db GARCHOMP
    db DRILBUR
    db EXCADRILL
    db AERODACTYL
    db CLOYSTER
    db GROUDON
    db -1

ClearBodyPokemon:
    db TENTACOOL
    db TENTACRUEL
    db VAPOREON
    db BELDUM
    db METANG
    db METAGROSS
    db DIALGA
    db ARCEUS
    db REGIGIGAS
    db MELTAN
    db MELMETAL
    db KYOGRE
    db -1

SolidRockPokemon:
    db RHYHORN
    db RHYDON
    db RHYPERIOR
    db BELDUM
    db METANG
    db METAGROSS
    db -1

HasClearBody:
	push bc
	push de
	push hl
	ld hl, ClearBodyPokemon
	ld de, 1
	call IsInArray
	pop hl
	pop de
	pop bc
	ret

PUSHS
SECTION FRAGMENT "Battle Switch AI", ROMX

HasSpikesImmunity:
	ld hl, SpikesImmunePokemon
	ld de, 1
	jp IsInArray

SpikesImmunePokemon:
    db CLEFAIRY
    db CLEFABLE
    db ABRA
    db KADABRA
    db ALAKAZAM
    db ARCEUS
    db SOLOSIS
    db DUOSION
    db REUNICLUS
    db XERNEAS
    db LOPUNNY
    db GASTLY
    db HAUNTER
    db GENGAR
    db MISDREAVUS
    db MISMAGIUS
    db WEEZING
    db LATIAS
    db LATIOS
    db ROTOM
    db MEW
    db DEOXYS
    db HYDREIGON
    db UNOWN
    db NOWN
    db -1

GetDefensiveSwitchInEffects:
	push bc
	push de
	push hl
	ld hl, DefensiveSwitchInEffects
	ld de, 2
	call IsInArray
	ld a, 0
	jr nc, .done
	inc hl
	ld a, [hl]
.done
	pop hl
	pop de
	pop bc
	ret

DefensiveSwitchInEffects:
	db SALAMENCE, SWITCH_IN_ATTACK_DOWN
	db ARCANINE, SWITCH_IN_ATTACK_DOWN
	db ARBOK, SWITCH_IN_ATTACK_DOWN
	db TAUROS, SWITCH_IN_ATTACK_DOWN
	db STARAPTOR, SWITCH_IN_ATTACK_DOWN
	db MAWILE, SWITCH_IN_ATTACK_DOWN
	db FLAREON, SWITCH_IN_SPECIAL_ATTACK_DOWN
	db JYNX, SWITCH_IN_SPECIAL_ATTACK_DOWN
	db MILTANK, SWITCH_IN_SPECIAL_ATTACK_DOWN
	db LAPRAS, SWITCH_IN_SPECIAL_ATTACK_DOWN
	db BAXCALIBUR, SWITCH_IN_SPECIAL_ATTACK_DOWN
	db GALLADE, SWITCH_IN_REFLECT
	db NINETALES_A, SWITCH_IN_REFLECT
	db LATIOS, SWITCH_IN_REFLECT
	db YVELTAL, SWITCH_IN_REFLECT
	db AMPHAROS, SWITCH_IN_LIGHT_SCREEN
	db ZAPDOS, SWITCH_IN_LIGHT_SCREEN
	db GARDEVOIR, SWITCH_IN_LIGHT_SCREEN
	db LATIAS, SWITCH_IN_LIGHT_SCREEN
	db NINETALES, SWITCH_IN_LIGHT_SCREEN
	db XERNEAS, SWITCH_IN_LIGHT_SCREEN
	db MR__MIME, SWITCH_IN_REFLECT | SWITCH_IN_LIGHT_SCREEN
	db -1

POPS

PUSHS
SECTION FRAGMENT "Delta Stream", ROMX

DeltaStreamPokemon:
    db RAYQUAZA
    db -1

POPS

PUSHS
SECTION FRAGMENT "Strong Weather", ROMX

StrongWeatherProtectors:
    db WEATHER_RAIN, KYOGRE
    db WEATHER_SUN, GROUDON
    db WEATHER_NONE, RAYQUAZA
    db -1

StrongWeatherBypassPokemon:
    db KYOGRE
    db GROUDON
    db RAYQUAZA
    db ARCEUS
    db -1

POPS

IronFistPokemon:
    db MELTAN
    db MELMETAL
    db METANG
    db METAGROSS
    db MACHOP
    db MACHOKE
    db MACHAMP
    db TIMBURR
    db GURDURR
    db CONKELDURR
    db BRELOOM
    db CHIMCHAR
    db MONFERNO
    db INFERNAPE
    db -1

CompoundEyesPokemon:
    db FROAKIE
    db FROGADIER
    db GRENINJA
    db YANMEGA
    db STARYU
    db STARMIE
    db HOOTHOOT
    db NOCTOWL
    db DEINO
    db ZWEILOUS
    db HYDREIGON
    db -1

AdaptabilityPokemon:
    db RATICATE
    db MEOWTH
    db PERSIAN
    db POLIWAG
    db POLIWHIRL
    db POLIWRATH
    db PINSIR
    db PORYGON
    db PORYGON2
    db PORYGONZ
    db EEVEE
    db VAPOREON
    db FLAREON
    db JOLTEON
    db ESPEON
    db UMBREON
    db SYLVEON
    db SLOWPOKE
    db SLOWBRO
    db -1

; ======== NOT USED HERE ===========

; the following abilities are here for reference
; but the are actually defined in scoring.asm with prefix AI_
; make changes there if you want to change these, but keep this in sync

;LevitatePokemon:
;    db GASTLY
;    db HAUNTER
;    db GENGAR
;    db WEEZING
;    db MISDREAVUS
;    db MISMAGIUS
;    db LATIAS
;    db LATIOS
;    db ROTOM
;    db -1

;WaterAbsorbPokemon:
;    db MUDKIP
;    db MARSHTOMP
;    db SWAMPERT
;    db VAPOREON
;    db POLIWAG
;    db POLIWHIRL
;    db POLIWRATH
;    db LAPRAS
;    db -1

;VoltAbsorbPokemon:
;    db ELECTABUZZ
;    db ELECTIVIRE
;    db ZAPDOS
;    db JOLTEON
;    db ARCTOZOLT
;    db PIKACHU
;    db RAICHU
;    db MAREEP
;    db FLAAFFY
;    db AMPHAROS
;    db RAIKOU
;    db -1

;FireAbsorbPokemon:
;    db MAGMAR
;    db MAGMORTAR
;    db FLAREON
;    db MOLTRES
;    db VULPIX
;    db NINETALES
;    db PONYTA
;    db RAPIDASH
;    db HOUNDOUR
;    db HOUNDOOM
;    db LITWICK
;    db LAMPENT
;    db CHANDELURE
;    db GROWLITHE
;    db ARCANINE
;    db VOLCARONA
;    db -1

;MoxiePokemon:
;    db GYARADOS
;    db DRACOVISH
;    db HERACROSS
;    db TAUROS
;    db LARVITAR
;    db PUPITAR
;    db TYRANITAR
;    db -1

;GrimPokemon:
;    db RAIKOU
;    db GIRATINA
;    db CHANDELURE
;    db KINGDRA
;    db CHARMANDER
;    db CHARMELEON
;    db CHARIZARD
;    db -1
