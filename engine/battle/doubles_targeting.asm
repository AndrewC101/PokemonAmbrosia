SECTION "Doubles ally targeting", ROMX

DoublesPickPlayerTarget:
	ld a, DOUBLES_ENEMY_LEFT
	newfarcall DoublesFirstLivingSlot
	ret nc
	push af
	ld a, [wCurPlayerMove]
	call DoublesMoveCanTargetAlly
	jr nc, .single
	pop af
	push af
	xor 1
	newfarcall DoublesSlotAlive
	jr c, .choose
	call DoublesAimableAlly
	jr nc, .single
.choose
	pop af
	jp DoublesChooseTarget
.single
	pop af
	ret

DoublesAimableAlly:
	ld a, [wCurPlayerMove]
	call DoublesMoveCanTargetAlly
	ret nc
	newfarcall DoublesGetActor
	xor 1
	newfarjp DoublesSlotAlive

DoublesMoveCanTargetAlly:
	and a
	ret z
	cp CANNOT_MOVE
	jr z, .invalid
	push af
	newfarcall DoublesCheckSpreadMove
	jr c, .spread
	pop af
	ld b, a
	newfarcall GetMoveEffect
	cp EFFECT_CURSE
	jr z, .curse
	ld de, 1
	ld hl, .excluded
	call IsInArray
	ccf
	ret
.curse
	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .curse_types
	ld hl, wEnemyMonType1
.curse_types
	ld a, [hli]
	cp GHOST
	jr z, .valid
	ld a, [hl]
	cp GHOST
	jr z, .valid
.invalid
	and a
	ret
.spread
	pop af
	and a
	ret
.valid
	scf
	ret

.excluded
	db EFFECT_ATTACK_UP, EFFECT_ATTACK_UP_2, EFFECT_BATON_PASS
	db EFFECT_BELLY_DRUM, EFFECT_BULK_UP, EFFECT_CALM_MIND
	db EFFECT_COUNTER, EFFECT_DEFENSE_CURL
	db EFFECT_DEFENSE_UP, EFFECT_DEFENSE_UP_2, EFFECT_DEFOG
	db EFFECT_DESTINY_BOND, EFFECT_DRAGON_DANCE, EFFECT_EVASION_UP_2
	db EFFECT_FOCUS_ENERGY, EFFECT_GEOMANCY, EFFECT_HAIL
	db EFFECT_HEAL, EFFECT_HEAL_BELL, EFFECT_HOLY_ARMOUR
	db EFFECT_KINGS_SHIELD, EFFECT_LIGHT_SCREEN, EFFECT_METRONOME
	db EFFECT_MIRROR_COAT, EFFECT_MOONLIGHT, EFFECT_MORNING_SUN
	db EFFECT_PERISH_SONG, EFFECT_PROTECT, EFFECT_QUIVER_DANCE
	db EFFECT_RAIN_DANCE, EFFECT_REFLECT, EFFECT_RESET_STATS
	db EFFECT_SAFEGUARD, EFFECT_SANDSTORM, EFFECT_SERENITY
	db EFFECT_SHELL_SMASH, EFFECT_SLEEP_TALK, EFFECT_SPEED_UP_2
	db EFFECT_SPIKES, EFFECT_SPLASH, EFFECT_SP_ATK_UP
	db EFFECT_SP_ATK_UP_2, EFFECT_SP_DEF_UP_2, EFFECT_STEALTH_ROCK
	db EFFECT_STICKY_WEB, EFFECT_SUBSTITUTE, EFFECT_SUNNY_DAY
	db EFFECT_SYNTHESIS, EFFECT_TELEPORT, EFFECT_TOXIC_SPIKES
	db EFFECT_TRICK_ROOM, -1

DoublesChooseTarget:
	sub DOUBLES_ENEMY_LEFT
	push af
	newfarcall EmptyBattleTextbox
	xor a
.draw_row
	push af
	call DoublesSlotAtTargetRow
	jr nc, .next_row
	push af
	newfarcall DoublesSlotNickname
	pop af
	pop bc
	push bc
	push de
	ld a, b
	call .row_address
	inc hl
	inc hl
	pop de
	call PlaceString
.next_row
	pop af
	inc a
	cp 3
	jr c, .draw_row

	call DoublesAimableAlly
	jr nc, .no_label
	hlcoord 14, 16
	ld de, .ally
	call PlaceString
.no_label
	pop af
	ld b, a

.draw_cursor
	hlcoord 1, 14
	ld [hl], ' '
	hlcoord 1, 15
	ld [hl], ' '
	hlcoord 1, 16
	ld [hl], ' '
	ld a, b
	call .row_address
	ld [hl], '▶'
	push bc
	ld a, b
	call DoublesSlotAtTargetRow
	newfarcall DoublesSetFieldMarker
	pop bc
.joy
	push bc
	call WaitBGMap
	call JoyTextDelay
	pop bc
	ldh a, [hJoyPressed]
	bit B_PAD_B, a
	jr nz, .cancel
	bit B_PAD_A, a
	jr nz, .confirm
	and PAD_UP | PAD_LEFT
	jr nz, .previous
	ldh a, [hJoyPressed]
	and PAD_DOWN | PAD_RIGHT
	jr z, .joy
.next
	inc b
	ld a, b
	cp 3
	jr c, .check_next
	ld b, 0
.check_next
	ld a, b
	call DoublesSlotAtTargetRow
	jr nc, .next
	jr .draw_cursor
.previous
	dec b
	bit 7, b
	jr z, .check_previous
	ld b, 2
.check_previous
	ld a, b
	call DoublesSlotAtTargetRow
	jr nc, .previous
	jr .draw_cursor
.confirm
	ld a, b
	call DoublesSlotAtTargetRow
	ld b, a
.ok
	push bc
	ld a, -1
	newfarcall DoublesSetFieldMarker
	newfarcall EmptyBattleTextbox
	pop bc
	ld a, b
	scf
	ret
.cancel
	ld a, -1
	newfarcall DoublesSetFieldMarker
	newfarcall EmptyBattleTextbox
	and a
	ret
.row_address
	hlcoord 1, 14
	push bc
	ld bc, SCREEN_WIDTH
	call AddNTimes
	pop bc
	ret
.ally
	db "Ally@"

DoublesSlotAtTargetRow:
	push bc
	cp 2
	jr z, .ally
	add DOUBLES_ENEMY_LEFT
	newfarcall DoublesSlotAlive
	jr .done
.ally
	call DoublesAimableAlly
.done
	pop bc
	ret

DoublesIsAllySlot:
	ld b, a
	newfarcall DoublesGetActor
	xor b
	and 1 << DOUBLES_ENEMY_SLOT_F
	ld a, b
	ret

DoublesLoadTarget:
	call DoublesIsAllySlot
	jr z, .ally
	newfarjp DoublesLoadSlot
.ally
	push af
	xor 1 << DOUBLES_ENEMY_SLOT_F
	newfarcall DoublesGetLoaded
	newfarcall SaveDoublesBattler
	pop af
	inc a
	ld hl, wDoublesCrossTarget
	newfarcall DoublesWrite
	dec a
	newfarcall LoadDoublesAlly
	call DoublesSwapCrossParty

	call DoublesCrossSideScreens
	ld a, [hl]
	push hl
	push de
	ld hl, wDoublesCrossScreens
	newfarcall DoublesWrite
	pop de
	pop hl
	ld a, [de]
	ld [hl], a

	call DoublesReadCrossSlot
	bit DOUBLES_ENEMY_SLOT_F, a
	jr nz, .player_area
	ld hl, wOTPartyMon1DVs
	ld a, [wCurOTMon]
	call GetPartyLocation
	ld de, wEnemyBackupDVs
	ld bc, 2
	jp CopyBytes
.player_area
	ld hl, wPartyMon1SpeciesHigh
	ld a, [wCurBattleMon]
	call GetPartyLocation
	ld a, [hl]
	ld [wTempBattleMonSpeciesHigh], a
	ret

DoublesCheckTargetKO:
	newfarcall HasUserFainted
	ret z
	ld hl, wEnemyMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .target_hp
	ld hl, wBattleMonHP
.target_hp
	ld a, [hli]
	or [hl]
	ret nz
	newfarcall Aftermath
	scf
	ret

DoublesEndAllyTarget:
	call DoublesReadCrossSlot
	ret nc
	push af
	call DoublesCheckTargetKO
	newfarcall DoublesSaveActor
	pop af
	push af
	bit DOUBLES_ENEMY_SLOT_F, a
	jr nz, .player_area
	call UpdateEnemyMonInParty
	jr .save_ally
.player_area
	call UpdateBattleMonInParty
.save_ally
	pop af
	push af
	newfarcall SaveDoublesAlly
	call DoublesSwapCrossParty
	call DoublesCrossSideScreens
	push hl
	ld hl, wDoublesCrossScreens
	newfarcall DoublesRead
	pop hl
	ld [hl], a
	xor a
	ld hl, wDoublesCrossTarget
	newfarcall DoublesWrite
	pop af
	push af
	xor 1 << DOUBLES_ENEMY_SLOT_F
	newfarcall DoublesGetLoaded
	newfarcall LoadDoublesBattler
	pop af
	call DoublesResolveFriendlyFaint
	ld hl, wDoublesSpreadPass
	newfarcall DoublesRead
	and a
	jr nz, .restore_actor
	newfarcall DoublesGetActor
	call DoublesResolveFriendlyFaint
.restore_actor
	newfarcall DoublesGetActor
	newfarcall DoublesLoadSlot
	scf
	ret

DoublesResolveFriendlyFaint:
	push af
	newfarcall DoublesSlotAlive
	jr c, .alive
	pop af
	push af
	newfarcall DoublesLoadSlot
	newfarcall DoublesRenderField
	pop af
	push af
	bit DOUBLES_ENEMY_SLOT_F, a
	jr nz, .enemy
	newfarcall FaintYourPokemon.draw
	newfarcall UpdateFaintedPlayerMon
	jr .vacate
.enemy
	newfarcall FaintEnemyPokemon.draw
.vacate
	pop af
	ld hl, wDoublesPartySlots
	newfarcall DoublesIndexed
	ld a, -1
	newfarjp DoublesWrite
.alive
	pop af
	ret

DoublesCrossSideScreens:
	ld hl, wEnemyScreens
	ld de, wPlayerScreens
	call DoublesReadCrossSlot
	bit DOUBLES_ENEMY_SLOT_F, a
	ret z
	ld hl, wPlayerScreens
	ld de, wEnemyScreens
	ret

DoublesReadCrossSlot:
	push hl
	ld hl, wDoublesCrossTarget
	newfarcall DoublesRead
	pop hl
	sub 1
	ccf
	ret

DoublesSwapCrossParty:
	call DoublesReadCrossSlot
	newfarcall DoublesReadPartySlot
	push af
	ld hl, wPartyMon1
	call GetPartyLocation
	ld d, h
	ld e, l
	pop af
	ld hl, wOTPartyMon1
	call GetPartyLocation
	ld c, PARTYMON_STRUCT_LENGTH
.loop
	ld a, [de]
	ld b, [hl]
	ld [hli], a
	ld a, b
	ld [de], a
	inc de
	dec c
	jr nz, .loop
	ret

DoublesRetargetChangedMove:
	call DoublesReadCrossSlot
	ret nc
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	call DoublesMoveCanTargetAlly
	ret c
	call DoublesEndAllyTarget
	newfarcall DoublesGetActor
	xor 1 << DOUBLES_ENEMY_SLOT_F
	newfarcall DoublesFirstLivingSlot
	ret nc
	ld hl, wDoublesTarget
	newfarcall DoublesWrite
	newfarcall DoublesLoadSlot
	newfarcall DoublesRenderField
	newfarcall DoublesGetActor
	newfarcall DoublesTurnForSlot
	newfarcall DoublesPrepareMove
	newfarjp UpdateMoveData
