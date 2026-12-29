CompareBattleEffectiveSpeed:
	call LoadPlayerEffectiveSpeed
	call LoadEnemyEffectiveSpeed
	ld de, hMultiplicand + 1
	ld hl, hEnemyMonSpeed
	ld c, 2
	jp CompareBytes

LoadPlayerEffectiveSpeed:
	push bc
	ld a, [wBattleMonItem]
	ld b, a
	call GetNativePlayerSpecies
	ld hl, wBattleMonSpeed
	ld de, hMultiplicand + 1
	jr LoadEffectiveSpeed

LoadEnemyEffectiveSpeed:
	push bc
	ld a, [wEnemyMonItem]
	ld b, a
	call GetNativeEnemySpecies
	ld hl, wEnemyMonSpeed
	ld de, hEnemyMonSpeed

LoadEffectiveSpeed:
	newfarcall DoesMonHaveWeatherSpeedAbility
	ld a, [hli]
	ld l, [hl]
	ld h, a
	jr nc, .held_item
	add hl, hl
.held_item
	ld a, b
	cp CHOICE_SCARF
	jr nz, .cap_speed
	ld b, h
	ld c, l
	srl b
	rr c
	add hl, bc
.cap_speed
	ld a, h
	cp HIGH(MAX_STAT_VALUE)
	jr c, .store
	jr nz, .cap
	ld a, l
	cp LOW(MAX_STAT_VALUE)
	jr c, .store
.cap
	ld hl, MAX_STAT_VALUE
.store
	ld a, h
	ld [de], a
	inc de
	ld a, l
	ld [de], a
	pop bc
	ret

ApplyHitRecoil:
	call ApplyContactRecoil
	ret c

	newfarcall GetUserItem
	ld a, b
	cp HELD_LIFE_ORB
	jr nz, .done
	newfarcall BattleUserHasMagicGuard
	jr c, .done
	newfarcall DoublesCanUseLifeOrb
	jr nz, .done

	ld hl, LifeOrbRecoilText
	call StdBattleTextbox
	newfarcall GetTenthMaxHP
	newfarcall SubtractHPFromUser
.done
	and a
	ret

ApplyContactRecoil:
	xor a
	ld hl, wDirectHitPending
	or [hl]
	ld [hl], 0
	ret z

	call IsContactMove
	ret nc
	newfarcall BattleUserHasMagicGuard
	jr c, .no_recoil
	newfarcall HasUserFainted
	ret z

	newfarcall OpponentHasContactDamageAbility
	jr nc, .helmet
	ld hl, ContactDamageRecoilText
	call StdBattleTextbox
	newfarcall GetEighthMaxHP
	call .damage
	jr z, .fainted
.helmet
	newfarcall GetOpponentItem
	ld a, b
	cp HELD_ROCKY_HELMET
	jr nz, .no_recoil

	ld hl, RockyHelmetRecoilText
	call StdBattleTextbox
	newfarcall GetSixthMaxHP
	call .damage
	jr nz, .no_recoil
.fainted
	scf
	ret

.no_recoil
	and a
	ret

.damage
	newfarcall SubtractHPFromUser
	newfarcall HasUserFainted
	ret

IsContactMove:
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	cp DRAIN_KISS
	jr z, .contact
	push af
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	and PHYSICAL | SPECIAL
	cp PHYSICAL
	jr nz, .not_physical
	pop af
	ld hl, NonContactPhysicalMoves
	ld de, 1
	call IsInArray
	ccf
	ret

.not_physical
	pop af
	and a
	ret

.contact
	scf
	ret

NonContactPhysicalMoves:
	db EARTHQUAKE, EXPLOSION, SELFDESTRUCT, ROCK_SLIDE
	db AVALANCHE, SACRED_FIRE, OBLITERATE, JUDGEMENT
	db POISON_STING, HORN_DRILL, FISSURE, PSYCHO_SLASH
	db RAZOR_LEAF, ROCK_THROW, STONE_EDGE, MAGNITUDE
	db -1
