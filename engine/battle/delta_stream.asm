BattleCheckTypeMatchup:
	push bc
	ld hl, wEnemyMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .target
	ld hl, wBattleMonType1
.target
	xor 1
	newfarcall GetBattleSpecies
	call BattleCheckTypeMatchupForSpecies
	pop bc
	ret

BattleCheckTypeMatchupForSpecies:
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	call CheckMatchupAgainstSpecies
	newfarjp ApplyBattleMoveTypeMatchupOverrides

CheckMatchupAgainstPlayer:
	push bc
	push af
	xor a
	jr CheckMatchupAgainstSide

CheckMatchupAgainstEnemy:
	push bc
	push af
	ld a, 1
CheckMatchupAgainstSide:
	newfarcall GetBattleSpecies
	pop af
	call CheckMatchupAgainstSpecies
	pop bc
	ret

CheckMatchupAgainstSpecies:
	push af
	push hl
	ld hl, DeltaStreamPokemon
	newfarcall IsInSpeciesArray
	pop hl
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
