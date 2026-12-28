BattleCheckTypeMatchup:
	push bc
	ld hl, wEnemyMonType1
	ldh a, [hBattleTurn]
	and a
	call GetNativeEnemySpecies
	jr z, .check_species
	ld hl, wBattleMonType1
	call GetNativePlayerSpecies
.check_species
	ld c, a
	call BattleCheckTypeMatchupForSpecies
	pop bc
	ret

BattleCheckTypeMatchupForSpecies:
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	call CheckMatchupAgainstSpeciesInC
	newfarjp ApplyBattleMoveTypeMatchupOverrides

CheckMatchupAgainstSpeciesInC:
	push af
	ld a, c
	jr CheckMatchupAgainstSpecies

CheckMatchupAgainstPlayer:
	push af
	call GetNativePlayerSpecies
	jr CheckMatchupAgainstSpecies

CheckMatchupAgainstEnemy:
	push af
	call GetNativeEnemySpecies
	jr CheckMatchupAgainstSpecies

CheckMatchupAgainstPartyMon:
	push af
	ld a, [wCurSpecies]

CheckMatchupAgainstSpecies:
	call HasDeltaStream
	jr c, .delta_stream
	pop af
	newfarjp CheckTypeMatchup
.delta_stream
	pop af
	push bc
	push de
	push hl
	and TYPE_MASK
	ld b, a
	ld d, [hl]
	inc hl
	ld e, [hl]
	call ApplyDeltaStreamTypes
	ld a, b
	newfarcall CheckTypeMatchupWithDefenderTypes
	pop hl
	pop de
	pop bc
	ret

HasDeltaStream:
	push hl
	push de
	push bc
	ld hl, DeltaStreamPokemon
	ld de, 1
	call IsInArray
	pop bc
	pop de
	pop hl
	ret

ApplyDeltaStreamTypes:
	ld a, b
	cp ICE
	jr z, .filter
	cp ROCK
	jr z, .filter
	cp ELECTRIC
	ret nz
.filter
	ld a, d
	cp FLYING
	jr nz, .second
	ld d, $ff
.second
	ld a, e
	cp FLYING
	ret nz
	ld e, $ff
	ret
