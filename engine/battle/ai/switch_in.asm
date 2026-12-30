PrepareAbilityFaintReplacement:
	ld b, a
	xor a
	ld [wEnemySwitchMonIndex], a
	ld [wEnemyFirstKOMove], a
	or b
	ret nz
	call PrepareFirstMoveKOReplacement
	ret c
	xor a
	jp SetAbilitySwitchIn

PrepareAbilityVoluntarySwitch:
	ld a, [wEnemySwitchMonIndex]
	and a
	jr z, .choose
	dec a
	ld hl, wOTPartyCount
	cp [hl]
	jr nc, .choose
	ld hl, wCurOTMon
	cp [hl]
	jr z, .choose
	ld hl, wOTPartyMon1HP
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	jr z, .choose
	scf
	ret
.choose
	xor a
	ld [wEnemyFirstKOMove], a
	call FindVoluntaryKOForecast
	jp c, StoreSwitchKOForecast
	call FindHazardSafeReserve
	ret nc
	inc a
	ld [wEnemySwitchMonIndex], a
	ret

FindHazardSafeReserve:
	ld hl, .find
	jr WithPreservedSwitchTypeScratch
.find
	ld b, 0
.loop
	ld a, [wOTPartyCount]
	cp b
	jr z, .none
	ld a, [wCurOTMon]
	cp b
	jr z, .next
	push bc
	ld a, b
	ld hl, wOTPartyMon1
	call GetPartyLocation
	call CheckSwitchReserveHP
	jr nc, .restore
	call GetSwitchReserveTypes
	call CanSurviveSwitchHazards
.restore
	pop bc
	ld a, b
	ret c
.next
	inc b
	jr .loop
.none
	and a
	ret

DEF SWITCH_TYPE_MATH_LENGTH EQU 2 * 5
DEF SWITCH_TYPE_SCRATCH_LENGTH EQU 1 + SWITCH_TYPE_MATH_LENGTH
assert hMathBuffer == hProduct + 5

WithPreservedSwitchTypeScratch:
	push hl
	push af
	add sp, -SWITCH_TYPE_SCRATCH_LENGTH
	ld hl, sp+0
	ld a, [wTypeMatchup]
	ld [hli], a
	ld d, h
	ld e, l
	ld hl, hProduct
	ld bc, SWITCH_TYPE_MATH_LENGTH
	call CopyBytes

	ld hl, sp+SWITCH_TYPE_SCRATCH_LENGTH+1
	ld a, [hli]
	ld e, [hl]
	inc hl
	ld h, [hl]
	ld l, e
	call _hl_

	push af
	ld hl, sp+2
	ld a, [hli]
	ld [wTypeMatchup], a
	ld de, hProduct
	ld bc, SWITCH_TYPE_MATH_LENGTH
	call CopyBytes
	pop bc
	add sp, SWITCH_TYPE_SCRATCH_LENGTH + 4
	push bc
	pop af
	ret

SetAbilitySwitchIn:
	call ChooseDefensiveSwitchIn
	ret nc
	inc a
	ld [wEnemySwitchMonIndex], a
	ret

ChooseDefensiveSwitchIn:
	ld hl, .choose
	jr WithPreservedSwitchTypeScratch
.choose
	ld e, a
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .none
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wBattleHasJustStarted]
	and a
	ret nz
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	ret z

	call GetSwitchInThreat
	call GetUsefulDefensiveEffects
	and a
	ret z
	or e
	ld e, a
	ld b, 0
	ld c, 0
	ld d, 0

.loop
	ld a, [wOTPartyCount]
	cp b
	jr z, .done
	ld a, [wCurOTMon]
	cp b
	jr z, .next

	push bc
	push de
	ld a, b
	call ScoreDefensiveSwitchIn
	pop de
	pop bc
	cp c
	jr c, .next
	jr z, .next
	ld c, a
	ld d, b
.next
	inc b
	jr .loop

.done
	ld a, c
	and a
	ret z
	ld a, d
	scf
	ret
.none
	and a
	ret

GetSwitchInThreat:
	push de
	ld hl, wPlayerUsedMoves
	ld b, NUM_MOVES
	ld c, 0
.loop
	ld a, [hli]
	call GetSwitchAttackType
	and PHYSICAL | SPECIAL
	or c
	ld c, a
	dec b
	jr nz, .loop
	ld a, c
	and a
	jr nz, .done

	ld hl, wBattleMonAttack
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld hl, wBattleMonSpclAtk
	ld a, [hli]
	ld d, a
	ld e, [hl]
	call HasSwitchOffenseLead
	ld a, PHYSICAL
	jr c, .done
	push bc
	ld b, d
	ld c, e
	pop de
	call HasSwitchOffenseLead
	ld a, SPECIAL
	jr c, .done
	xor a
.done
	pop de
	ret

HasSwitchOffenseLead:
	ld a, c
	sub e
	ld l, a
	ld a, b
	sbc d
	ld h, a
	jr c, .no
	or l
	jr z, .no
	add hl, hl
	add hl, hl
	ld a, l
	sub e
	ld a, h
	sbc d
	ccf
	ret
.no
	and a
	ret

GetUsefulDefensiveEffects:
	cp PHYSICAL
	jr z, .physical
	cp SPECIAL
	jr z, .special
	xor a
	ret

.physical
	ld b, SWITCH_IN_REFLECT
	ld c, SWITCH_IN_ATTACK_DOWN
	ld a, [wEnemyScreens]
	bit SCREENS_REFLECT, a
	jr z, .attack_stage
	ld b, 0
.attack_stage
	ld a, [wPlayerAtkLevel]
	jr .can_lower

.special
	ld b, SWITCH_IN_LIGHT_SCREEN
	ld c, SWITCH_IN_SPECIAL_ATTACK_DOWN
	ld a, [wEnemyScreens]
	bit SCREENS_LIGHT_SCREEN, a
	jr z, .special_attack_stage
	ld b, 0
.special_attack_stage
	ld a, [wPlayerSAtkLevel]

.can_lower
	cp 2
	jr c, .screens_only
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .screens_only
	call GetNativePlayerSpecies
	newfarcall HasClearBody
	jr c, .screens_only
	ld a, b
	or c
	ret
.screens_only
	ld a, b
	ret

ScoreDefensiveSwitchIn:
	ld hl, wOTPartyMon1
	call GetPartyLocation
	push de
	newfarcall GetMonSpeciesWord
	pop de
	bit 0, b
	ld a, c
	jr nz, .expanded
	call GetDefensiveSwitchInEffects
	jr .effect
.expanded
	newfarcall GetExtendedSwitchEffects
.effect
	and e
	ret z
	call CheckSwitchReserveHP
	jr nc, .reject

	call GetSwitchReserveTypes

	push hl
	push de
	newfarcall GetMonSpeciesWord
	push bc
	ld hl, sp+0
	call CheckIncomingSwitchMatchup
	pop bc
	pop de
	pop hl
	jr nc, .reject
	push af
	push hl
	call CanSurviveSwitchHazards
	pop hl
	jr nc, .reject_hazards
	call HasOffensiveSwitchCoverage
	pop bc
	ld a, b
	adc 0
	ret
.reject_hazards
	pop af
.reject
	xor a
	ret

GetSwitchReserveTypes:
	push hl
	newfarcall GetMonSpeciesWord
	ld a, c
	bit 0, b
	jr nz, .expanded
	ld hl, BaseData + BASE_TYPES
	ld bc, BASE_DATA_SIZE
	dec a
	call AddNTimes
	ld a, BANK(BaseData)
	jr .read
.expanded
	ld e, EXT_BASE_DATA
	newfarcall GetExtendedPointer
	ld hl, BASE_TYPES
	add hl, de
.read
	call GetFarWord
	ld d, h
	ld e, l
	pop hl
	ret

CheckSwitchReserveHP:
	push hl
	ld bc, MON_STATUS
	add hl, bc
	ld a, [hli]
	and SLP | (1 << FRZ)
	jr nz, .reject
	inc hl
	ld a, [hli]
	or [hl]
	jr z, .reject
	pop hl
	scf
	ret
.reject
	pop hl
	and a
	ret

CheckIncomingSwitchMatchup:
	ld de, wPlayerUsedMoves
	ld b, NUM_MOVES
.loop
	ld a, [de]
	inc de
	call GetSwitchAttackType
	jr z, .next
	set 7, b
	call GetIncomingTypeMatchup
	cp EFFECTIVE + 1
	jr nc, .reject
.next
	dec b
	ld a, b
	and $7f
	jr nz, .loop
	bit 7, b
	jr nz, .immunity

	ld a, [wBattleMonType1]
	and a
	call GetIncomingTypeMatchup
	cp EFFECTIVE + 1
	jr nc, .reject
	ld a, [wBattleMonType2]
	and a
	call GetIncomingTypeMatchup
	cp EFFECTIVE + 1
	jr nc, .reject

.immunity
	ld a, [wLastPlayerCounterMove]
	call GetSwitchAttackType
	jr z, .neutral
	call GetIncomingTypeMatchup
	and a
	jr nz, .neutral
	ld a, 3
	scf
	ret
.neutral
	ld a, 1
	scf
	ret
.reject
	and a
	ret

GetIncomingTypeMatchup:
; hl points to the reserve's species word followed by its two types.
	push hl
	push bc
	push af
	ld c, [hl]
	inc hl
	ld b, [hl]
	inc hl
	push af
	push bc
	newfarcall DoesSpeciesWordHaveTypeAbilityImmunity
	pop bc
	jr c, .immune
	bit 0, b
	jr z, .check_chart
	ld c, 0
.check_chart
	pop af
	newfarcall CheckMatchupAgainstSpeciesInC
	pop af
	call GetSwitchMoveTypeMatchup
	jr .done
.immune
	pop af
	pop af
	xor a
.done
	pop bc
	pop hl
	ret

GetSwitchMoveTypeMatchup:
	jr nc, .done
	push hl
	newfarcall ApplyFreezeDryTypeMatchup
	pop hl
.done
	ld a, [wTypeMatchup]
	ret

HasOffensiveSwitchCoverage:
	ld bc, MON_MOVES
	add hl, bc
	ld d, h
	ld e, l
	ld bc, MON_PP - MON_MOVES
	add hl, bc
	ld b, NUM_MOVES
.loop
	ld a, [hli]
	and PP_MASK
	jr z, .next
	ld a, [de]
	call GetSwitchAttackType
	jr z, .next
	push bc
	push hl
	push af
	ld b, a
	xor a
	newfarcall BattleSideHasTypeAbilityImmunity
	jr c, .immune
	ld a, b
	ld hl, wBattleMonType1
	newfarcall CheckMatchupAgainstPlayer
	pop af
	call GetSwitchMoveTypeMatchup
	cp EFFECTIVE + 1
	jr c, .no_coverage
	pop hl
	pop bc
	scf
	ret
.immune
	pop af
.no_coverage
	pop hl
	pop bc
.next
	inc de
	dec b
	jr nz, .loop
	and a
	ret

GetSwitchAttackType:
	and a
	ret z
	push bc
	push de
	push hl
	dec a
	ld hl, Moves + MOVE_EFFECT
	newfarcall GetMoveAttr
	ld c, a
	cp EFFECT_STATIC_DAMAGE
	jr z, .ignore
	cp EFFECT_LEVEL_DAMAGE
	jr z, .ignore
	cp EFFECT_OHKO
	jr z, .ignore
	cp EFFECT_COUNTER
	jr z, .ignore
	cp EFFECT_MIRROR_COAT
	jr z, .ignore
	inc hl
	newfarcall GetMoveByte
	and a
	jr z, .done
	inc hl
	newfarcall GetMoveByte
	cp STATUS
	jr nc, .ignore
	ld b, a
	ld a, c
	cp EFFECT_FREEZE_DRY
	ld a, b
	jr nz, .ordinary
	or a
	scf
	jr .done
.ordinary
	and a
	jr .done
.ignore
	xor a
.done
	pop hl
	pop de
	pop bc
	ret

CanSurviveSwitchHazards:
	push hl
	push de
	ld de, MON_MAXHP
	add hl, de
	ld a, [hli]
	ld b, a
	ld c, [hl]
	pop de
	pop hl
	push hl
	call GetSwitchHazardDamage
	pop hl
	ld de, MON_HP + 1
	add hl, de
	ld a, c
	sub [hl]
	dec hl
	ld a, b
	sbc [hl]
	ret

GetSwitchHazardDamage:
	ld a, [wEnemyScreens]
	and (1 << SCREENS_SPIKES) | (1 << SCREENS_STEALTH_ROCK)
	jr z, .no_damage
	push bc
	inc hl
	ld b, [hl]
	newfarcall GetItemHeldEffect
	dec hl
	ld a, b
	pop bc
	cp HELD_HEAVY_BOOTS
	jr z, .no_damage

	push bc
	push hl
	push de
	call .spikes
	pop de
	pop hl
	push bc
	push hl
	ld hl, sp+4
	ld a, [hli]
	ld c, a
	ld b, [hl]
	pop hl
	call .stealth_rock
	pop de
	pop hl
	ld a, c
	add e
	ld c, a
	ld a, b
	adc d
	ld b, a
	ret

.spikes
	ld a, [wEnemyScreens]
	bit SCREENS_SPIKES, a
	jr z, .no_damage
	ld a, d
	cp FLYING
	jr z, .no_damage
	ld a, e
	cp FLYING
	jr z, .no_damage
	push bc
	newfarcall GetMonSpeciesWord
	call HasSpikesImmunity
	pop bc
	jr c, .no_damage
	jr DivideHPByEight

.stealth_rock
	ld a, [wEnemyScreens]
	bit SCREENS_STEALTH_ROCK, a
	jr z, .no_damage
	push bc
	push de
	newfarcall GetMonSpeciesWord
	newfarcall HasCoreMagicGuard
	jr c, .immune_to_rocks
	ld hl, sp+0
	ld a, ROCK
	newfarcall CheckTypeMatchup
	pop de
	pop bc
	jr GetStealthRockHazardHP
.immune_to_rocks
	pop de
	pop bc
.no_damage
	ld bc, 0
	ret

GetStealthRockHazardHP:
	ld a, [wTypeMatchup]
	cp EFFECTIVE + 1
	jr nc, DivideHazardHPByFour
	cp EFFECTIVE - 1
	jr nc, DivideHPByEight
	srl b
	rr c

DivideHPByEight:
	srl b
	rr c

DivideHazardHPByFour:
	srl b
	rr c
	srl b
	rr c
	ld a, c
	or b
	ret nz
	inc c
	ret
