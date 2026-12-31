SECTION "Doubles turn engine", ROMX

IsDoublesBattle:
	ld hl, wDoublesActive
	call DoublesRead
	and a
	ret

ResetDoublesBattle:
	xor a
	ld hl, wDoublesActive
	call DoublesWrite
	ld hl, wDoublesSpreadPass
	call DoublesWrite
	ld hl, wDoublesCrossTarget
	call DoublesWrite
	ld hl, wDoublesFieldReady
	call DoublesWrite
	ld hl, wDoublesShown
	call DoublesWrite
	newfarjp DoublesInvalidatePictures

PrepareDoublesBattle:
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .singles
	ld a, [wLinkMode]
	and a
	jr nz, .singles
	ld a, [wBattleScriptFlags]
	bit BATTLESCRIPT_ARCADE_F, a
	jr nz, .option
	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_SINGLES_F, a
	jr nz, .singles
	bit TRAINERTYPE_DOUBLES_F, a
	jr nz, .check_party
.option
	ld a, [wOptions2]
	bit BATTLE_FORMAT_DOUBLES_F, a
	jr z, .singles

.check_party
	ld bc, -1
	ld a, DOUBLES_PLAYER_LEFT
	call DoublesFindReserve
	jr nc, .singles
	ld c, a
	ld b, -1
	ld a, DOUBLES_PLAYER_RIGHT
	call DoublesFindReserve
	jr nc, .singles
	ld a, [wBattleAction]
	sub BATTLEACTION_SWITCH1
	ld c, a
	ld b, -1
	ld a, DOUBLES_ENEMY_LEFT
	call DoublesFindReserve
	jr nc, .singles
	ld a, TRUE
	ld hl, wDoublesActive
	call DoublesWrite
	scf
	ret
.singles
	and a
	ret

StartDoublesBattle:
	hlcoord 18, 0
	ld a, 8
	newfarcall SlideBattlePicOut
	hlcoord 1, 5
	ld a, 9
	newfarcall SlideBattlePicOut
	ld a, [wCurPartyMon]
	newfarcall DoublesPlayerEntrance
	ld a, [wCurOTMon]
	ld c, a
	ld b, -1
	ld a, DOUBLES_ENEMY_LEFT
	call DoublesFindReserve
	push af
	ld hl, wDoublesPartySlots
	ld b, NUM_DOUBLES_SLOTS + 2
	ld a, -1
	call DoublesFill
	xor a
	call DoublesRegisterLoaded
	ld a, DOUBLES_ENEMY_LEFT
	call DoublesRegisterLoaded
	pop af
	ld b, a
	ld a, DOUBLES_ENEMY_RIGHT
	call DoublesEnterSlot

	ld a, DOUBLES_PLAYER_RIGHT
	call DoublesFindSlotReserve
	jr nc, .entrance_effects
	ld b, a
	ld a, DOUBLES_PLAYER_RIGHT
	call DoublesEnterSlot

.entrance_effects
	newfarcall DoublesRenderField
	call DoublesRunEntrances
	call DoublesBattleLoop
	jp ResetDoublesBattle

DoublesBattleLoop:
	call DoublesResolveFaints
.loop
	call DoublesCheckResult
	ret c
	call DoublesFillVacancies
	call DoublesCheckResult
	ret c
	call DoublesBeginTurn
	xor a
.queue
	push af
	call DoublesQueueSlot
	pop af
	inc a
	cp NUM_DOUBLES_SLOTS
	jr c, .queue

.next_action
	call DoublesNextActor
	jr nc, .end_turn
	call DoublesExecuteAction
	call DoublesCheckResult
	ret c
	jr .next_action

.end_turn
	call DoublesEndTurn
	jr .loop

DoublesBeginTurn:
	ld hl, wDoublesSwitches
	ld b, NUM_DOUBLES_SLOTS
	ld a, -1
	call DoublesFill
	ld hl, wDoublesPending
	xor a
	call DoublesWrite
	newfarjp DoublesAIResetPlan

DoublesQueueSlot:
	call DoublesSlotAlive
	ret nc
	ld hl, wDoublesActor
	call DoublesWrite
	call DoublesFocusActor
	call DoublesGetActor
	call DoublesTurnForSlot
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	res SUBSTATUS_PROTECT, [hl]
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVarAddr
	res SUBSTATUS_FLINCHED, [hl]
	xor a
	ld [wEnemyIsSwitching], a
	ld [wPlayerIsSwitching], a
	ld [wBattleHasJustStarted], a
	ld [wBattlePlayerAction], a
	call DoublesGetActor
	bit DOUBLES_ENEMY_SLOT_F, a
	jr nz, .enemy

	ld a, 1
	ld [wBattleMenuCursorPosition], a
.player_menu
	newfarcall CheckPlayerLockedIn
	jr c, .parse_player
	newfarcall BattleMenu
	ld a, [wBattlePlayerAction]
	cp BATTLEPLAYERACTION_SWITCH
	jr z, .switch
	and a
	jr nz, .item
.parse_player
	newfarcall ParsePlayerAction
	jr nz, .player_menu
	ld hl, wPlayerSubStatus3
	bit SUBSTATUS_CHARGED, [hl]
	jr z, .pick_target
	ld hl, wDoublesTargets
	call DoublesActorField
	jr .player_priority
.pick_target
	newfarcall DoublesPickPlayerTarget
	jr nc, .player_menu
.player_priority
	push af
	ld a, [wCurPlayerMove]
	newfarcall GetPlayerMovePriority
	jr .priority

.enemy
	newfarcall DoublesAIChooseAction
	push af
	call DoublesLoadSlot
	xor a
	ld [wEnemyFirstKOMove], a
	newfarcall ParseEnemyAction
	ld a, [wCurEnemyMove]
	newfarcall GetEnemyMovePriority

.priority
	add a
	ld b, a
	push bc
	call DoublesGetActor
	call DoublesTurnForSlot
	newfarcall GetUserItem
	ld a, b
	cp HELD_QUICK_CLAW
	jr nz, .no_claw
	call BattleRandom
	cp c
	jr nc, .no_claw
	pop bc
	inc b
	push bc
.no_claw
	pop bc
	jr .store

.switch
	ld b, $ff
	jr .no_target
.item
	call DoublesSavePair
	call DoublesSyncPlayerPartner
	ld b, $fe
.no_target
	ld a, -1
	push af
.store
	call DoublesGetActor
	ld hl, wDoublesPriorities
	call DoublesIndexed
	ld a, b
	call DoublesWrite
	call DoublesGetActor
	ld hl, wDoublesTargets
	call DoublesIndexed
	pop af
	call DoublesWrite
	call DoublesGetActor
	call DoublesSlotMask
	ld b, a
	ld hl, wDoublesPending
	call DoublesRead
	or b
	call DoublesWrite
	call DoublesSaveActor

	call DoublesGetActor
	bit DOUBLES_ENEMY_SLOT_F, a
	jr nz, .enemy_speed
	newfarcall LoadPlayerEffectiveSpeed
	ld de, hMultiplicand + 1
	jr .speed
.enemy_speed
	newfarcall LoadEnemyEffectiveSpeed
	ld de, hEnemyMonSpeed
.speed
	call DoublesGetActor
	add a
	ld hl, wDoublesSpeeds
	call DoublesIndexed
	ld a, [de]
	call DoublesWrite
	inc de
	inc hl
	ld a, [de]
	jp DoublesWrite

DoublesNextActor:
	ld hl, wDoublesPending
	call DoublesRead
	and a
	ret z
	ld c, a
	ld d, -1
	ld e, 0
.scan
	srl c
	jr nc, .next
	ld a, d
	cp -1
	jr z, .best
	push bc
	call DoublesCompareActions
	pop bc
	jr c, .next
	jr nz, .best
	call BattleRandom
	rra
	jr c, .next
.best
	ld d, e
.next
	inc e
	ld a, e
	cp NUM_DOUBLES_SLOTS
	jr c, .scan
	ld a, d
	ld hl, wDoublesActor
	call DoublesWrite
	call DoublesSlotMask
	cpl
	ld b, a
	ld hl, wDoublesPending
	call DoublesRead
	and b
	call DoublesWrite
	scf
	ret

DoublesCompareActions:
	ld a, d
	ld hl, wDoublesPriorities
	call DoublesIndexed
	call DoublesRead
	ld b, a
	ld a, e
	ld hl, wDoublesPriorities
	call DoublesIndexed
	call DoublesRead
	cp b
	ret nz

	ld a, d
	call .speed
	ld a, e
	add a
	ld hl, wDoublesSpeeds
	call DoublesIndexed
	ld a, [wTrickRoomCount]
	and a
	jr nz, .reverse
	call DoublesRead
	cp b
	ret nz
	inc hl
	call DoublesRead
	cp c
	ret
.reverse
	call DoublesRead
	cp b
	jr nz, .carry
	inc hl
	call DoublesRead
	cp c
	ret z
.carry
	ccf
	ret
.speed
	add a
	ld hl, wDoublesSpeeds
	call DoublesIndexed
	call DoublesRead
	ld b, a
	inc hl
	call DoublesRead
	ld c, a
	ret

DoublesExecuteAction:
	call DoublesGetActor
	call DoublesSlotAlive
	ret nc
	call DoublesFocusActor
	ld hl, wDoublesSwitches
	call DoublesActorField
	cp -1
	jp nz, .switch
	ld hl, wDoublesPriorities
	call DoublesActorField
	cp $fe
	ret z
	ld hl, wDoublesTargets
	call DoublesActorField
	call DoublesSlotAlive
	jr c, .target
	newfarcall DoublesIsAllySlot
	jr nz, .other_foe
	ld hl, wPlayerSubStatus3
	bit SUBSTATUS_CHARGED, [hl]
	ret z
	ld a, [hl]
	and ~(1 << SUBSTATUS_CHARGED | 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND)
	ld [hl], a
	jp DoublesSavePlayer
.other_foe
	xor 1
	call DoublesSlotAlive
	ret nc
.target
	ld hl, wDoublesTarget
	call DoublesWrite
	newfarcall DoublesLoadTarget
	newfarcall DoublesRenderField
	call DoublesGetActor
	call DoublesTurnForSlot
	push af
	ld hl, wDoublesTarget
	call DoublesRead
	call DoublesSlotMask
	ld b, a
	ld hl, wDoublesPending
	call DoublesRead
	and b
	ld a, 0
	jr nz, .order_known
	inc a
.order_known
	ld b, a
	pop af
	push af
	xor b
	ld [wEnemyGoesFirst], a
	xor a
	ld [wBattlePlayerAction], a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ld [wForcedSwitch], a
	ld [wDeferredSwitchHit], a
	call DoublesPrepareMove
	newfarcall EndUserDestinyBond
	pop af
	and a
	jr nz, .enemy
	newfarcall DoPlayerTurn
	jr .after_move
.enemy
	newfarcall DoEnemyTurn
.after_move
	call DoublesGetActor
	call DoublesTurnForSlot
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVarAddr
	res SUBSTATUS_IN_LOOP, [hl]
	ld a, [wDeferredSwitchHit]
	and a
	call nz, DoublesQueuePivot
	newfarcall DoublesEndAllyTarget
	jp c, DoublesApplySwitchEffect
	call DoublesSavePair
	call DoublesSpreadTargets
	call DoublesResolveMoveFaints
	jp DoublesApplySwitchEffect

.switch
	ld b, a
	xor a
	ld hl, wDoublesPassStats
	call DoublesWrite
	call DoublesGetActor
	jp DoublesExecuteSwitch

DoublesPerishPartners:
	ld a, DOUBLES_PLAYER_LEFT
	call .partner
	ld a, DOUBLES_ENEMY_LEFT
.partner
	call DoublesGetLoaded
	xor 1
	call DoublesSlotAlive
	ret nc
	ld hl, wDoublesBattlerStates + DOUBLES_SUBSTATUS_OFFSET
	ld bc, DOUBLES_BATTLER_LENGTH
	call AddNTimes
	call DoublesRead
	bit SUBSTATUS_PERISH, a
	ret nz
	set SUBSTATUS_PERISH, a
	call DoublesWrite
	ld bc, DOUBLES_PERISH_OFFSET - DOUBLES_SUBSTATUS_OFFSET
	add hl, bc
	ld a, PERISH_COUNT_START
	inc e
	jp DoublesWrite

DoublesEndTurn:
	newfarcall HandleSafeguard
	newfarcall HandleScreens
	newfarcall HandleTrickRoom
	newfarcall TickBattleWeather

	xor a
.loop
	push af
	call DoublesEndSlot
	pop af
	inc a
	cp NUM_DOUBLES_SLOTS
	jr c, .loop
	ret

DoublesEndSlot:
	call DoublesSlotAlive
	ret nc
	push af
	call DoublesFocusPair
	pop af
	call DoublesTurnForSlot
	newfarcall ResidualDamage
	newfarcall HasUserFainted
	jr z, .done
	newfarcall DoublesWeatherDamage
	newfarcall HasUserFainted
	jr z, .done
	newfarcall HandleWrap.do_it
	newfarcall HasUserFainted
	jr z, .done
	newfarcall HandlePerishSong.do_it
	newfarcall HasUserFainted
	jr z, .done
	newfarcall DoublesSlotRecovery
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy
	newfarcall HandleEncore.do_player
	jr .done
.enemy
	newfarcall HandleEncore.do_enemy
.done
	call DoublesSavePair
	jp DoublesResolveFaints

DoublesFillVacancies:
	xor a
.loop
	push af
	call DoublesReadPartySlot
	cp -1
	jr nz, .next
	pop af
	push af
	call DoublesFindSlotReserve
	jr nc, .next
	ld hl, sp + 1
	bit DOUBLES_ENEMY_SLOT_F, [hl]
	jr nz, .enter
	newfarcall DoublesPickReplacement
.enter
	ld b, a
	pop af
	push af
	call DoublesEnterSlot
	pop af
	push af
	call DoublesRunEntrance
	call DoublesResolveFaints
.next
	pop af
	inc a
	cp NUM_DOUBLES_SLOTS
	jr c, .loop
	ret

DoublesRunEntrances:
	xor a
.show
	push af
	xor 2
	call DoublesRevealEntrant
	pop af
	inc a
	cp NUM_DOUBLES_SLOTS
	jr c, .show
	newfarcall PlayerEffectsFirst
	ld a, DOUBLES_PLAYER_LEFT
	jr z, .effects
	ld a, DOUBLES_ENEMY_LEFT
.effects
	push af
	call .side
	pop af
	xor 1 << DOUBLES_ENEMY_SLOT_F
	call .side
	newfarjp FieldWeather

.side
	push af
	call DoublesApplyEntrance
	pop af
	inc a
	jr DoublesApplyEntrance

DoublesRunEntrance:
	push af
	call DoublesRevealEntrant
	pop af
DoublesApplyEntrance:
	call DoublesSlotAlive
	ret nc
	push af
	call DoublesFocusPair
	pop af
	call DoublesTurnForSlot
	newfarcall SpikesDamage
	newfarcall HasUserFainted
	jr z, .done
	newfarcall SwitchInEffects
.done
	jp DoublesSavePair

DoublesRevealEntrant:
	call DoublesSlotAlive
	ret nc
	push af
	call DoublesFocusPair
	pop af
	newfarjp DoublesShowEntrance

DoublesEnterSlot:
	push af
	push bc
	call DoublesSlotMask
	cpl
	ld b, a
	ld hl, wDoublesShown
	call DoublesRead
	and b
	call DoublesWrite
	ld hl, sp + 3
	ld a, [hl]
	call DoublesFocusPair
	pop bc
	pop af
	push af
	bit DOUBLES_ENEMY_SLOT_F, a
	ld a, b
	jr nz, .enemy
	newfarcall DoublesPlayerEntrance
	jr .register
.enemy
	newfarcall DoublesEnemyEntrance
.register
	pop af
	push af
	call DoublesRegisterLoaded
	pop af
	xor 2
	call DoublesFirstLivingSlot
	ret nc
	newfarjp LoadDoublesBattler

DoublesRegisterLoaded:
	push af
	call DoublesSetLoaded
	pop af
	push af
	ld hl, wDoublesPartySlots
	call DoublesIndexed
	pop af
	push af
	bit DOUBLES_ENEMY_SLOT_F, a
	ld a, [wCurBattleMon]
	jr z, .write
	ld a, [wCurOTMon]
.write
	call DoublesWrite
	pop af
	newfarjp SaveDoublesBattler

DoublesFocusActor:
	call DoublesGetActor
	call DoublesFocusPair
	ld a, [wCurBattleMon]
	ld [wCurPartyMon], a
	ret

DoublesFocusPair:
	push af
	xor 2
	call DoublesFirstLivingSlot
	call c, DoublesLoadSlot
	pop af
DoublesLoadSlot:
	push af
	call DoublesReadPartySlot
	cp -1
	jr z, .empty
	pop af
	push af
	call DoublesGetLoaded
	cp b
	jr z, .empty
	pop af
	push af
	call DoublesSetLoaded
	pop af
	newfarjp LoadDoublesBattler
.empty
	pop af
	ret

DoublesResolveMoveFaints:
	call DoublesGetActor
	call DoublesTurnForSlot
	newfarcall DoublesCheckTargetKO
	jr nc, DoublesResolveFaints
	newfarcall KOBoost
	call DoublesSaveActor
DoublesResolveFaints:
	ld a, DOUBLES_PLAYER_LEFT
	call DoublesGetLoaded
	call DoublesFaintSlot
	ld a, DOUBLES_ENEMY_LEFT
	call DoublesGetLoaded
DoublesFaintSlot:
	push af
	call DoublesReadPartySlot
	cp -1
	jr z, .not_fainted
	pop af
	push af
	call DoublesSlotAlive
	jr c, .not_fainted
	pop af
	push af
	call DoublesTurnForSlot
	and a
	jr nz, .enemy
	newfarcall FaintYourPokemon.draw
	newfarcall UpdateFaintedPlayerMon
	jr .vacate
.enemy
	newfarcall FaintEnemyPokemon.draw
	call DoublesAwardExperience
.vacate
	pop af
	ld hl, wDoublesPartySlots
	call DoublesIndexed
	ld a, -1
	call DoublesWrite
	jp DoublesSavePair
.not_fainted
	pop af
	ret

DoublesAwardExperience:
	call DoublesAddParticipants
	call DoublesPruneParticipants
	xor a
	ld [wWhichMonFaintedFirst], a
	newfarcall UpdateBattleStateAndExperienceAfterEnemyFaint
	call DoublesSavePlayer
	ld a, DOUBLES_PLAYER_LEFT
	call DoublesGetLoaded
	push af
	xor 1
	call DoublesSlotAlive
	jr nc, .done
	call DoublesLoadSlot
	call DoublesRefreshLeveledPlayer
	call DoublesSavePlayer
.done
	pop af
	jp DoublesLoadSlot

DoublesPruneParticipants:
	ld a, [wPartyCount]
	ld c, a
	ld hl, wPartyMon1HP
	ld b, 1
	ld d, 0
.loop
	ld a, [hli]
	or [hl]
	jr z, .next
	ld a, b
	or d
	ld d, a
.next
	ld a, l
	add PARTYMON_STRUCT_LENGTH - 1
	ld l, a
	jr nc, .advance
	inc h
.advance
	sla b
	dec c
	jr nz, .loop
	ld a, [wBattleParticipantsNotFainted]
	and d
	ld [wBattleParticipantsNotFainted], a
	ret

DoublesRefreshLeveledPlayer:
	ld a, [wCurBattleMon]
	ld [wCurPartyMon], a
	ld a, MON_LEVEL
	call GetPartyParamLocation
	ld a, [wBattleMonLevel]
	cp [hl]
	ret z
	ld a, [hl]
	ld [wBattleMonLevel], a
	ld a, MON_HP
	call GetPartyParamLocation
	ld de, wBattleMonHP
	ld bc, MON_ATK - MON_HP
	call CopyBytes
	ld de, wPlayerStats
	ld bc, 2 * NUM_BATTLE_STATS
	call CopyBytes
	xor a
	ld [wApplyStatLevelMultipliersToEnemy], a
	newfarcall ApplyStatLevelMultiplierOnAllStats
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	ret nz
	ld a, MON_MOVES
	call GetPartyParamLocation
	ld de, wBattleMonMoves
	ld bc, NUM_MOVES
	call CopyBytes
	newfarjp BattleRestorePP.UpdateBattleMonPP

DoublesAddParticipants:
	ld a, DOUBLES_PLAYER_LEFT
	call .add
	ld a, DOUBLES_PLAYER_RIGHT
.add
	call DoublesSlotAlive
	ret nc
	call DoublesReadPartySlot
	call DoublesSlotMask
	ld b, a
	ld a, [wBattleParticipantsNotFainted]
	or b
	ld [wBattleParticipantsNotFainted], a
	ld a, [wBattleParticipantsIncludingFainted]
	or b
	ld [wBattleParticipantsIncludingFainted], a
	ret

DoublesCheckResult:
	newfarcall CheckPlayerPartyForFitMon
	ld a, d
	and a
	jr z, .lost
	newfarcall CheckEnemyTrainerDefeated
	jr z, .won
	and a
	ret
.lost
	newfarcall DoublesLeaveField
	newfarcall LostBattle
	scf
	ret
.won
	newfarcall DoublesLeaveField
	newfarcall WinTrainerBattle
	scf
	ret

DoublesSaveActor:
	call DoublesGetActor
	bit DOUBLES_ENEMY_SLOT_F, a
	jr nz, DoublesSaveEnemy
	jr DoublesSavePlayer

DoublesSavePair:
	call DoublesSavePlayer
DoublesSaveEnemy:
	ld a, DOUBLES_ENEMY_LEFT
	call DoublesGetLoaded
	push af
	call DoublesReadPartySlot
	cp -1
	jr z, DoublesSkipSave
	call UpdateEnemyMonInParty
	pop af
	newfarjp SaveDoublesBattler

DoublesSavePlayer:
	ld a, DOUBLES_PLAYER_LEFT
	call DoublesGetLoaded
	push af
	call DoublesReadPartySlot
	cp -1
	jr z, DoublesSkipSave
	call UpdateBattleMonInParty
	pop af
	newfarjp SaveDoublesBattler

DoublesSkipSave:
	pop af
	ret

CheckDoublesPlayerSwitch:
	ld hl, wDoublesActive
	call DoublesRead
	and a
	ret z
	ld a, [wCurPartyMon]
	ld b, a
	ld hl, wDoublesPartySlots
	call DoublesRead
	cp b
	jr z, .reject
	inc hl
	call DoublesRead
	cp b
	jr z, .reject
	call DoublesGetActor
	xor 1
	ld hl, wDoublesSwitches
	call DoublesIndexed
	call DoublesRead
	cp b
	jr z, .reject
	call DoublesGetActor
	ld hl, wDoublesSwitches
	call DoublesIndexed
	ld a, b
	call DoublesWrite
	ld a, BATTLEPLAYERACTION_SWITCH
	ld [wBattlePlayerAction], a
	and a
	scf
	ret
.reject
	xor a
	scf
	ret

DoublesSlotNickname:
	ld hl, wDoublesBattlerStates + DOUBLES_MON_LENGTH + MOVE_LENGTH
	ld bc, DOUBLES_BATTLER_LENGTH
	call AddNTimes
	ld de, wStringBuffer1
	ld b, MON_NAME_LENGTH - 1
.copy
	call DoublesRead
	ld [de], a
	inc hl
	inc de
	dec b
	jr nz, .copy
	ld a, '@'
	ld [de], a
	ld de, wStringBuffer1
	ret

DoublesFindSlotReserve:
	push af
	and 2
	call DoublesReadPartySlot
	ld b, a
	pop af
	push af
	or 1
	call DoublesReadPartySlot
	ld c, a
	pop af
DoublesFindReserve:
	bit DOUBLES_ENEMY_SLOT_F, a
	ld hl, wPartyCount
	ld de, wPartyMon1HP
	jr z, .start
	ld hl, wOTPartyCount
	ld de, wOTPartyMon1HP
.start
	ld a, [hl]
	and a
	ret z
	ld h, d
	ld l, e
	ld d, a
	ld e, 0
.loop
	ld a, e
	cp b
	jr z, .next
	cp c
	jr z, .next
	ld a, [hli]
	or [hl]
	dec hl
	jr nz, .found
.next
	ld a, l
	add PARTYMON_STRUCT_LENGTH
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	inc e
	dec d
	jr nz, .loop
	and a
	ret
.found
	ld a, e
	scf
	ret

DoublesFirstLivingSlot:
	and 2
	call DoublesSlotAlive
	ret c
	inc a
DoublesSlotAlive:
	push bc
	push af
	call DoublesReadPartySlot
	cp -1
	jr z, .no
	ld b, a
	pop af
	push af
	bit DOUBLES_ENEMY_SLOT_F, a
	ld hl, wPartyMon1HP
	jr z, .hp
	ld hl, wOTPartyMon1HP
.hp
	ld a, b
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	jr z, .no
	pop af
	pop bc
	scf
	ret
.no
	pop af
	pop bc
	and a
	ret

DoublesActiveSlotSpecies:
	call DoublesSlotAlive
	jr nc, .none
	newfarcall DoublesReadPictureKey
	ld c, a
	ret
.none
	ld bc, 0
	ret

DoublesTurnForSlot:
	and 2
	rrca
	ldh [hBattleTurn], a
	ret

DoublesReadPartySlot:
	ld hl, wDoublesPartySlots
	call DoublesIndexed
	jr DoublesRead

DoublesGetLoaded:
	ld b, a
	and 2
	rrca
	ld hl, wDoublesLoadedSlots
	call DoublesIndexed
	jr DoublesRead

DoublesSetLoaded:
	ld b, a
	and 2
	rrca
	ld hl, wDoublesLoadedSlots
	call DoublesIndexed
	ld a, b
	jr DoublesWrite

DoublesActorField:
	push hl
	call DoublesGetActor
	pop hl
	call DoublesIndexed
	jr DoublesRead

DoublesGetActor:
	ld hl, wDoublesActor
	jr DoublesRead

DoublesSlotMask:
	push bc
	ld b, a
	inc b
	xor a
	scf
.loop
	rla
	dec b
	jr nz, .loop
	pop bc
	ret

DoublesIndexed:
	add l
	ld l, a
	ret nc
	inc h
	ret

DoublesFill:
	call DoublesWrite
	inc hl
	dec b
	jr nz, DoublesFill
	ret

DoublesRead:
	push bc
	ldh a, [rIE]
	ld b, a
	xor a
	ldh [rIE], a
	ldh a, [rWBK]
	ld c, a
	ld a, BANK(wDoublesTurnState)
	ldh [rWBK], a
	ld a, [hl]
	push af
	ld a, c
	ldh [rWBK], a
	ld a, b
	ldh [rIE], a
	pop af
	pop bc
	ret

DoublesWrite:
	push bc
	ld c, a
	ldh a, [rIE]
	push af
	xor a
	ldh [rIE], a
	ldh a, [rWBK]
	ld b, a
	ld a, BANK(wDoublesTurnState)
	ldh [rWBK], a
	ld [hl], c
	ld a, b
	ldh [rWBK], a
	pop af
	ldh [rIE], a
	ld a, c
	pop bc
	ret

DoublesPrepareMove:
	ld hl, wDoublesForcedReserve
	ld a, -1
	call DoublesWrite
	ld hl, wDoublesPassStats
	xor a
	call DoublesWrite
	ld hl, wDoublesLifeOrbUsed
	call DoublesWrite
	ld hl, wDoublesSpreadPass
	call DoublesWrite
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	ld hl, wDoublesSpreadMove
	call DoublesWrite
	call DoublesCheckSpreadMove
	ret nc
	ld hl, wDoublesTarget
	call DoublesRead
	xor 1
	call DoublesSlotAlive
	jr c, .spread
	call DoublesIsExplosion
	ret nz
	call DoublesGetActor
	xor 1
	call DoublesSlotAlive
	ret nc
.spread
	ld hl, wDoublesSpreadPass
	ld a, 1
	jp DoublesWrite

DoublesIsExplosion:
	ld hl, wDoublesSpreadMove
	call DoublesRead
	cp SELFDESTRUCT
	ret z
	cp EXPLOSION
	ret

DoublesSpreadTargets:
	ld hl, wDoublesSpreadPass
	call DoublesRead
	and a
	ret z
	ld a, [wTurnEnded]
	and a
	jr nz, .done
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	ld b, a
	ld hl, wDoublesSpreadMove
	call DoublesRead
	cp b
	jr nz, .done
	call DoublesGetActor
	call DoublesSlotAlive
	jr c, .target
	call DoublesIsExplosion
	jr nz, .done
	call DoublesGetActor
	xor 1
	call DoublesSlotAlive
	jr nc, .target
	newfarcall DoublesLoadTarget
	call .repeat
	newfarcall DoublesEndAllyTarget
.target
	ld hl, wDoublesTarget
	call DoublesRead
	xor 1
	call DoublesSlotAlive
	jr nc, .done
	call DoublesLoadSlot
	call .repeat
	call DoublesSavePair
	call .done
	call DoublesResolveMoveFaints
	ld hl, wDoublesTarget
	call DoublesRead
	jp DoublesLoadSlot
.done
	xor a
	ld hl, wDoublesSpreadPass
	jp DoublesWrite

.repeat
	call DoublesGetActor
	call DoublesTurnForSlot
	ld hl, wDoublesSpreadPass
	ld a, 2
	call DoublesWrite
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld [wAlreadyFailed], a
	ld [wBattleAnimParam], a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ld a, EFFECTIVE
	ld [wTypeModifier], a
	newfarcall UpdateMoveData
	newfarjp DoMoveEffect

DoublesCheckSpreadMove:
	ld hl, .moves
	ld de, 1
	jp IsInArray
.moves
	db ACID, BLIZZARD, DISCHARGE, EARTHQUAKE, EXPLOSION, ICY_WIND
	db LAVA_PLUME, MAGNITUDE, POWDER_SNOW, RAZOR_LEAF, ROCK_SLIDE
	db SELFDESTRUCT, SURF, SWIFT, -1

DoublesSpreadDamageVariation:
	ld hl, wDoublesSpreadPass
	call DoublesRead
	and a
	ret z

DoublesScaleSpreadDamage:
	ld hl, wCurDamage
	ld a, [hli]
	ld d, a
	ld e, [hl]
	or e
	ret z
	ld h, d
	ld l, e
	add hl, hl
	add hl, de
	srl h
	rr l
	srl h
	rr l
	ld a, h
	ld [wCurDamage], a
	or l
	jr nz, .store
	inc l
.store
	ld a, l
	ld [wCurDamage + 1], a
	ret

DoublesSkipSecondaryCommand:
	ld b, a
	ld hl, wDoublesSpreadPass
	call DoublesRead
	cp 2
	jr nz, .allow
	ld a, b
	cp checkobedience_command
	jr z, .skip
	cp usedmovetext_command
	jr z, .skip
	cp doturn_command
	jr z, .skip
	cp moveanim_command
	jr z, .skip
	cp moveanimnosub_command
	jr z, .skip
	cp selfdestruct_command
	jr z, .skip
.allow
	ld a, b
	and a
	ret
.skip
	scf
	ret

DoublesQueueForcedSwitch:
	ld a, [wAttackMissed]
	and a
	ret nz
	ld hl, wDoublesTarget
	call DoublesRead
	jr DoublesQueueSwitchEffect

DoublesQueuePivot:
	call DoublesGetActor
	jr DoublesQueueSwitchEffect

DoublesQueueBatonPass:
	call DoublesGetActor
	call DoublesQueueSwitchEffect
	ret nc
	ld hl, wDoublesPassStats
	ld a, TRUE
	call DoublesWrite
	scf
	ret

DoublesQueueSwitchEffect:
	push af
	call DoublesFindSlotReserve
	jr nc, .cancel
	ld hl, wDoublesForcedReserve
	call DoublesWrite
	pop af
	ld hl, wDoublesForcedSlot
	call DoublesWrite
	scf
	ret
.cancel
	pop af
	and a
	ret

DoublesApplySwitchEffect:
	ld hl, wDoublesForcedReserve
	call DoublesRead
	cp -1
	ret z
	ld b, a
	ld hl, wDoublesForcedSlot
	call DoublesRead
	call DoublesSlotAlive
	ret nc
	bit DOUBLES_ENEMY_SLOT_F, a
	jr nz, .ready
	push af
	ld c, a
	call DoublesGetActor
	cp c
	jr nz, .forced
	push bc
	newfarcall CheckEnemyTrainerDefeated
	pop bc
	jr z, .finished
	ld a, b
	newfarcall DoublesPickReplacement
	ld b, a
.forced
	pop af
.ready
	push af
	push bc
	call DoublesSlotMask
	cpl
	ld b, a
	ld hl, wDoublesPending
	call DoublesRead
	and b
	call DoublesWrite
	pop bc
	pop af
	jr DoublesExecuteSwitch
.finished
	pop af
	ret
DoublesExecuteSwitch:
	push af
	push bc
	call DoublesCanSwitchTo
	pop bc
	jr nc, .cancel
	pop af
	push af
	push bc
	newfarcall DoublesClearFieldPicture
	call CopyTilemapAtOnce
	call DoublesSavePassState
	pop bc
	pop af
	push af
	call DoublesEnterSlot
	pop af
	push af
	call DoublesRestorePassState
	pop af
	call DoublesRunEntrance
	jp DoublesResolveFaints
.cancel
	pop af
	ret

DoublesCanSwitchTo:
	push af
	and 2
	call DoublesReadPartySlot
	cp b
	jr z, .reject
	pop af
	push af
	or 1
	call DoublesReadPartySlot
	cp b
	jr z, .reject
	pop af
	bit DOUBLES_ENEMY_SLOT_F, a
	ld hl, wPartyMon1HP
	jr z, .hp
	ld hl, wOTPartyMon1HP
.hp
	ld a, b
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	ret z
	scf
	ret
.reject
	pop af
	and a
	ret

DoublesSavePassState:
	ld hl, wDoublesPassStats
	call DoublesRead
	and a
	ret z
	call DoublesGetActor
	call DoublesTurnForSlot
	call DoublesPassAddresses
	ld bc, NUM_LEVEL_STATS
	ld de, wDoublesPassState
.loop
	ld a, [hli]
	push hl
	ld h, d
	ld l, e
	call DoublesWrite
	pop hl
	inc de
	dec c
	jr nz, .loop
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVar
	and 1 << SUBSTATUS_SUBSTITUTE
	ld hl, wDoublesPassState + NUM_LEVEL_STATS
	call DoublesWrite
	ld a, [wPlayerSubstituteHP]
	ld b, a
	ldh a, [hBattleTurn]
	and a
	ld a, b
	jr z, .write_hp
	ld a, [wEnemySubstituteHP]
.write_hp
	inc hl
	jp DoublesWrite

DoublesRestorePassState:
	ld hl, wDoublesPassStats
	call DoublesRead
	and a
	ret z
	xor a
	call DoublesWrite
	call DoublesGetActor
	call DoublesTurnForSlot
	ld [wApplyStatLevelMultipliersToEnemy], a
	call DoublesPassAddresses
	ld d, h
	ld e, l
	ld hl, wDoublesPassState
	ld b, NUM_LEVEL_STATS
.loop
	call DoublesRead
	ld [de], a
	inc de
	inc hl
	dec b
	jr nz, .loop
	call DoublesRead
	and a
	jr z, .stats
	inc hl
	call DoublesRead
	push af
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVarAddr
	set SUBSTATUS_SUBSTITUTE, [hl]
	ld hl, wPlayerSubstituteHP
	ldh a, [hBattleTurn]
	and a
	jr z, .restore_hp
	ld hl, wEnemySubstituteHP
.restore_hp
	pop af
	ld [hl], a
.stats
	newfarcall ApplyStatLevelMultiplierOnAllStats
	jp DoublesSavePair

DoublesPassAddresses:
	ld hl, wPlayerStatLevels
	and a
	ret z
	ld hl, wEnemyStatLevels
	ret

DoublesLowerFoeStats:
	push af
	call .apply
	pop af
	push af
	call IsDoublesBattle
	jr z, .done
	ldh a, [hBattleTurn]
	xor 1
	add a
	call DoublesGetLoaded
	push af
	xor 1
	call DoublesSlotAlive
	jr nc, .restore
	push af
	call DoublesSavePair
	pop af
	call DoublesLoadSlot
	pop bc
	pop af
	push bc
	call .apply
	call DoublesSavePair
	pop af
	jp DoublesLoadSlot
.restore
	pop af
.done
	pop af
	ret

.apply
	push af
	newfarcall ClearFailures
	pop af
	bit 0, a
	jr z, .special
	push af
	newfarcall AttackDownSwitch
	pop af
	bit 1, a
	ret z
	newfarcall ClearFailures
.special
	newfarjp SpecialAttackDownSwitch

DoublesCanUseLifeOrb:
	ld hl, wDoublesSpreadPass
	call DoublesRead
	and a
	ret z
	ld hl, wDoublesLifeOrbUsed
	call DoublesRead
	and a
	ret nz
	ld a, TRUE
	call DoublesWrite
	xor a
	ret

DoublesSyncPlayerPartner:
	call DoublesGetActor
	push af
	xor 1
	call DoublesSlotAlive
	jr nc, .done
	push af
	call DoublesLoadSlot
	ld a, [wCurBattleMon]
	ld [wCurPartyMon], a
	ld a, MON_HP
	call GetPartyParamLocation
	ld de, wBattleMonHP
	ld bc, 2
	call CopyBytes
	ld a, MON_STATUS
	call GetPartyParamLocation
	ld a, [wBattleMonStatus]
	cp [hl]
	jr z, .pp
	ld a, [hl]
	ld [wBattleMonStatus], a
	ld hl, wPlayerSubStatus5
	res SUBSTATUS_TOXIC, [hl]
	ld hl, wPlayerSubStatus1
	res SUBSTATUS_NIGHTMARE, [hl]
	xor a
	ld [wPlayerToxicCount], a
	ld [wApplyStatLevelMultipliersToEnemy], a
	newfarcall ApplyStatLevelMultiplierOnAllStats
.pp
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .save
	newfarcall BattleRestorePP.UpdateBattleMonPP
.save
	pop af
	newfarcall SaveDoublesBattler
.done
	pop af
	jp DoublesLoadSlot
