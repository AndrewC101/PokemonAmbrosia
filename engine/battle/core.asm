; Core components of the battle engine.

DoBattle:
	newfarcall ResetDoublesBattle
	newfarcall InvalidateDynamicSpriteCache
	xor a
	ld [wBattleParticipantsNotFainted], a
	ld [wBattleParticipantsIncludingFainted], a
	ld [wBattlePlayerAction], a
	ld [wBattleEnded], a
	ld [wDeferredSwitchHit], a
	inc a
	ld [wBattleHasJustStarted], a
	ld hl, wOTPartyMon1HP
	ld bc, PARTYMON_STRUCT_LENGTH - 1
	ld d, BATTLEACTION_SWITCH1 - 1
.loop
	inc d
	ld a, [hli]
	or [hl]
	jr nz, .alive
	add hl, bc
	jr .loop

.alive
	ld a, d
	ld [wBattleAction], a
	ld a, [wLinkMode]
	and a
	jr z, .not_linked

	ldh a, [hSerialConnectionStatus]
	cp USING_INTERNAL_CLOCK
	jr z, .player_2

.not_linked
	ld a, [wBattleMode]
	dec a
	jr z, .wild
	newfarcall PrepareDoublesBattle
	jr nc, .single_enemy
	ld a, [wBattleAction]
	sub BATTLEACTION_SWITCH1
	newfarcall DoublesEnemyEntrance
	jr .player_2
.single_enemy
	xor a
	ld [wEnemySwitchMonIndex], a
	call NewEnemyMonStatus
	call ResetEnemyStatLevels
	call BreakAttraction
	call EnemySwitch

.wild
	ld c, 40
	call DelayFrames

.player_2
	call LoadTilemapToTempTilemap
	call CheckPlayerPartyForFitMon
	ld a, d
	and a
	jp z, LostBattle
	call SafeLoadTempTilemapToTilemap
	ld a, [wBattleType]
	xor a
	ld [wCurPartyMon], a
.loop2
	call CheckIfCurPartyMonIsFitToFight
	jr nz, .alive2
	ld hl, wCurPartyMon
	inc [hl]
	jr .loop2

.alive2
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	inc a
	ld hl, wPartySpecies - 1
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld [wCurPartySpecies], a
	ld [wTempBattleMonSpecies], a
	newfarcall IsDoublesBattle
	jr z, .single_player
	newfarjp StartDoublesBattle
.single_player
	hlcoord 1, 5
	ld a, 9
	call SlideBattlePicOut
	call LoadTilemapToTempTilemap
	call ResetBattleParticipants
	call InitBattleMon
	call ResetPlayerStatLevels
	call SendOutMonText
	call NewBattleMonStatus
	call BreakAttraction
	call SendOutPlayerMon
	call EmptyBattleTextbox
	call LoadTilemapToTempTilemap

	ld a, [wLinkMode]
	and a
	jr nz, .linked_effects
	call PlayerEffectsFirst
	jr z, .player_first
	call .enemy_then_player
	jr .skip_effects

.linked_effects
	ldh a, [hSerialConnectionStatus]
	cp USING_INTERNAL_CLOCK
	jr nz, .link_enemy_first

	xor a
	ld [wEnemySwitchMonIndex], a
	call NewEnemyMonStatus
	call ResetEnemyStatLevels
	call BreakAttraction
	call EnemySwitch

.player_first
	call .player_effects
	call .enemy_effects
	call SetPlayerTurn
	jr .skip_effects

.link_enemy_first
	call .enemy_then_player
	call SetEnemyTurn

.skip_effects
	call FieldWeather
	jp BattleTurn

.enemy_then_player
	call .enemy_effects
	jr .player_effects

.enemy_effects
	call SetEnemyTurn
	jr .switch_in_effects

.player_effects
	call SetPlayerTurn

.switch_in_effects
	call SpikesDamage
	jp SwitchInEffects

PlayerEffectsFirst:
	ld a, [wBattleType]
	cp BATTLETYPE_SUPER_BOSS_BATTLE
	ret z
	ld a, [wDifficulty]
	cp DIFFICULTY_HARD
	ret

WildFled_EnemyFled_LinkBattleCanceled:
	call SafeLoadTempTilemapToTilemap
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	add DRAW
	ld [wBattleResult], a
	ld a, [wLinkMode]
	and a
	ld hl, BattleText_WildFled
	jr z, .print_text

	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	ld [wBattleResult], a ; WIN
	ld hl, BattleText_EnemyFled
	call CheckMobileBattleError
	jr nc, .print_text

	ld hl, wcd2a
	bit 4, [hl]
	jr nz, .skip_text

	ld hl, BattleText_LinkErrorBattleCanceled

.print_text
	call StdBattleTextbox

.skip_text
	call StopDangerSound
	call CheckMobileBattleError
	jr c, .skip_sfx

; BUG: SFX_RUN does not play correctly when a wild Pokémon flees from battle (see docs/bugs_and_glitches.md)
	ld de, SFX_RUN
	call WaitPlaySFX

.skip_sfx
	call SetPlayerTurn
	ld a, 1
	ld [wBattleEnded], a
	ret

BattleTurn:
.loop
	call Stubbed_Increments5_a89a
	call CheckContestBattleOver
	jp c, .quit

	xor a
	ld [wPlayerIsSwitching], a
	ld [wEnemyIsSwitching], a
	ld [wBattleHasJustStarted], a
	ld [wPlayerJustGotFrozen], a
	ld [wEnemyJustGotFrozen], a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a

; ==================================
; ========== SHADOW TAG ============
; ==================================
    farcall ShadowTag

; clear protect
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVarAddr
	res SUBSTATUS_PROTECT, [hl]
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	res SUBSTATUS_PROTECT, [hl]

	call UpdateBattleMonInParty

	farcall AIChooseMove

	call IsMobileBattle
	jr nz, .not_disconnected
	farcall Function100da5
	farcall StartMobileInactivityTimer
	farcall Function100dd8

	jp c, .quit
.not_disconnected

	call CheckPlayerLockedIn
	jr c, .skip_iteration
.loop1
	call BattleMenu
	jr c, .quit
	ld a, [wBattleEnded]
	and a
	jr nz, .quit
	ld a, [wForcedSwitch] ; roared/whirlwinded/teleported
	and a
	jr nz, .quit
.skip_iteration
	call ParsePlayerAction
    push af
	call ClearSprites
	pop af
	jr nz, .loop1

	call EnemyTriesToFlee
	jr c, .quit

	call DetermineMoveOrder
	jr c, .false
	call Battle_EnemyFirst
	jr .proceed
.false
	call Battle_PlayerFirst
.proceed
	call CheckMobileBattleError
	jr c, .quit

	ld a, [wForcedSwitch]
	and a
	jr nz, .quit

	ld a, [wBattleEnded]
	and a
	jr nz, .quit

	call HandleBetweenTurnEffects
	ld a, [wBattleEnded]
	and a
	jr nz, .quit
	jp .loop

.quit
	ret

Stubbed_Increments5_a89a:
	ret
	ld a, BANK(s5_a89a) ; MBC30 bank used by JP Crystal; inaccessible by MBC3
	call OpenSRAM
	ld hl, s5_a89a + 1 ; address of MBC30 bank
	inc [hl]
	jr nz, .finish
	dec hl
	inc [hl]
	jr nz, .finish
	dec [hl]
	inc hl
	dec [hl]

.finish
	call CloseSRAM
	ret

HandleBetweenTurnEffects:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .CheckEnemyFirst
	call CheckFaint_PlayerThenEnemy
	ret c
	;call HandleFutureSight
	call CheckFaint_PlayerThenEnemy
	ret c
	call HandleWeather
	farcall _CGB_BattleColors
	call CheckFaint_PlayerThenEnemy
	ret c
	call HandleWrap
	call CheckFaint_PlayerThenEnemy
	ret c
	call HandlePerishSong
	call CheckFaint_PlayerThenEnemy
	ret c
	jr .NoMoreFaintingConditions

.CheckEnemyFirst:
	call CheckFaint_EnemyThenPlayer
	ret c
	;call HandleFutureSight
	call CheckFaint_EnemyThenPlayer
	ret c
	call HandleWeather
	farcall _CGB_BattleColors
	call CheckFaint_EnemyThenPlayer
	ret c
	call HandleWrap
	call CheckFaint_EnemyThenPlayer
	ret c
	call HandlePerishSong
	call CheckFaint_EnemyThenPlayer
	ret c

.NoMoreFaintingConditions:
    call HandleRegenerator
	call HandleLeftovers
	call HandleSafeguard
	call HandleScreens
	call HandleTrickRoom
	call HandleHealingItems
	call UpdateBattleMonInParty
	call LoadTilemapToTempTilemap
	jp HandleEncore

HasAnyoneFainted:
	call HasPlayerFainted
	jp nz, HasEnemyFainted
	ret

CheckFaint_PlayerThenEnemy:
.faint_loop
	call .Function
	ret c
	call HasAnyoneFainted
	ret nz
	jr .faint_loop

.Function:
	call HasPlayerFainted
	jr nz, .PlayerNotFainted
	call HandlePlayerMonFaint
	ld a, [wBattleEnded]
	and a
	jr nz, .BattleIsOver

.PlayerNotFainted:
	call HasEnemyFainted
	jr nz, .BattleContinues
	call HandleEnemyMonFaint
	ld a, [wBattleEnded]
	and a
	jr nz, .BattleIsOver

.BattleContinues:
	and a
	ret

.BattleIsOver:
	scf
	ret

CheckFaint_EnemyThenPlayer:
.faint_loop
	call .Function
	ret c
	call HasAnyoneFainted
	ret nz
	jr .faint_loop

.Function:
	call HasEnemyFainted
	jr nz, .EnemyNotFainted
	call HandleEnemyMonFaint
	ld a, [wBattleEnded]
	and a
	jr nz, .BattleIsOver

.EnemyNotFainted:
	call HasPlayerFainted
	jr nz, .BattleContinues
	call HandlePlayerMonFaint
	ld a, [wBattleEnded]
	and a
	jr nz, .BattleIsOver

.BattleContinues:
	and a
	ret

.BattleIsOver:
	scf
	ret

EnemyTriesToFlee:
	ld a, [wLinkMode]
	and a
	jr z, .not_linked
	ld a, [wBattleAction]
	cp BATTLEACTION_FORFEIT
	jr z, .forfeit

.not_linked
	and a
	ret

.forfeit
	call WildFled_EnemyFled_LinkBattleCanceled
	scf
	ret

DetermineMoveOrder:
	ld a, [wLinkMode]
	and a
	jr z, .use_move
	ld a, [wBattleAction]
	cp BATTLEACTION_STRUGGLE
	jr z, .use_move
	cp BATTLEACTION_SKIPTURN
	jr z, .use_move
	sub BATTLEACTION_SWITCH1
	jr c, .use_move
	ld a, [wBattlePlayerAction]
	cp BATTLEPLAYERACTION_SWITCH
	jr nz, .switch
	ldh a, [hSerialConnectionStatus]
	cp USING_INTERNAL_CLOCK
	jr z, .player_2

	call BattleRandom
	cp 50 percent + 1
	jp c, .player_first
	jp .enemy_first

.player_2
	call BattleRandom
	cp 50 percent + 1
	jp c, .enemy_first
	jp .player_first

.switch
	callfar AI_Switch
	call SetEnemyTurn
	call SpikesDamage
	call SwitchInEffects
	jp .enemy_first

.use_move
	ld a, [wBattlePlayerAction]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	jp nz, .player_first
	call CompareMovePriority
	jr z, .equal_priority
	jp c, .player_first ; player goes first
	jp .enemy_first

.equal_priority
	call SetPlayerTurn
	callfar GetUserItem
	push bc
	callfar GetOpponentItem
	pop de
	ld a, d
	cp HELD_QUICK_CLAW
	jr nz, .player_no_quick_claw
	ld a, b
	cp HELD_QUICK_CLAW
	jr z, .both_have_quick_claw
	call BattleRandom
	cp e
	jr nc, .trick_room_check
	jp .player_first

.player_no_quick_claw
	ld a, b
	cp HELD_QUICK_CLAW
	jr nz, .trick_room_check
	call BattleRandom
	cp c
	jr nc, .trick_room_check
	jp .enemy_first

.both_have_quick_claw
	ldh a, [hSerialConnectionStatus]
	cp USING_INTERNAL_CLOCK
	jr z, .player_2b
	call BattleRandom
	cp c
	jp c, .enemy_first
	call BattleRandom
	cp e
	jp c, .player_first
	jr .trick_room_check

.player_2b
	call BattleRandom
	cp e
	jp c, .player_first
	call BattleRandom
	cp c
	jp c, .enemy_first

; DevNote - Trick Room - In Trick Room, the slower Pokemon attacks first.
.trick_room_check
	ld a, [wTrickRoomCount]
	and a
	jr z, .speed_check
	newfarcall CompareBattleEffectiveSpeed
	jr z, .speed_tie
	jp nc, .enemy_first
	jp .player_first

.speed_check
	newfarcall CompareBattleEffectiveSpeed
	jr z, .speed_tie
	jp nc, .player_first
	jp .enemy_first

.speed_tie
	ldh a, [hSerialConnectionStatus]
	cp USING_INTERNAL_CLOCK
	jr z, .player_2c
	call BattleRandom
	cp 50 percent + 1
	jp c, .player_first
	jp .enemy_first

.player_2c
	call BattleRandom
	cp 50 percent + 1
	jp c, .enemy_first
.player_first
	scf
	ret

.enemy_first
	and a
	ret

DoesMonHaveWeatherSpeedAbility:
	push hl
	push de
	push bc
	newfarcall GetBattleSpecies
	ld a, [wBattleWeather]
	jr CheckWeatherSpeedAbility

EnemyHasSwiftSwim:
	push hl
	push de
	push bc
	newfarcall GetEnemySpecies
	ld a, WEATHER_RAIN
CheckWeatherSpeedAbility:
	bit 0, b
	jr nz, .expanded
	ld hl, Core_SwiftSwimPokemon
	cp WEATHER_RAIN
	jr z, .check_array
	ld hl, Core_ChlorophyllPokemon
	cp WEATHER_SUN
	jr z, .check_array
	ld hl, Core_SandRushPokemon
	cp WEATHER_SANDSTORM
	jr z, .check_array
	ld hl, Core_SlushRushPokemon
	cp WEATHER_HAIL
	jr nz, .no
.check_array
	ld a, c
	ld de, 1
	call IsInArray
	jr .done
.expanded
	ld e, c
	ld c, EXT_SWIFT_SWIM_F
	cp WEATHER_RAIN
	jr z, .check_flag
	cp WEATHER_SANDSTORM
	jr nz, .no
	ld c, EXT_SAND_RUSH_F
.check_flag
	ld a, e
	newfarcall CheckExtendedAbility
	jr .done
.no
	and a
.done
	pop bc
	pop de
	pop hl
	ret

CheckContestBattleOver:
	ld a, [wBattleType]
	cp BATTLETYPE_CONTEST
	jr nz, .contest_not_over
	ld a, [wParkBallsRemaining]
	and a
	jr nz, .contest_not_over
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	add DRAW
	ld [wBattleResult], a
	scf
	ret

.contest_not_over
	and a
	ret

CheckPlayerLockedIn:
	ld a, [wPlayerSubStatus4]
	and 1 << SUBSTATUS_RECHARGE
	jp nz, .quit

	ld hl, wEnemySubStatus3
	res SUBSTATUS_FLINCHED, [hl]
	ld hl, wPlayerSubStatus3
	res SUBSTATUS_FLINCHED, [hl]

	ld a, [hl]
	and 1 << SUBSTATUS_CHARGED | 1 << SUBSTATUS_RAMPAGE
	jp nz, .quit

	ld hl, wPlayerSubStatus1
	bit SUBSTATUS_ROLLOUT, [hl]
	jp nz, .quit

	and a
	ret

.quit
	scf
	ret

ParsePlayerAction:
	call CheckPlayerLockedIn
	jp c, .locked_in
	ld hl, wPlayerSubStatus5
	bit SUBSTATUS_ENCORED, [hl]
	jr z, .not_encored
	ld a, [wLastPlayerMove]
	and a
	jr z, .not_encored
	ld [wCurPlayerMove], a
	jr .encored

.not_encored
	ld a, [wBattlePlayerAction]
	cp BATTLEPLAYERACTION_SWITCH
	jr z, .reset_rage
	and a
	jr nz, .reset
	xor a
	ld [wMoveSelectionMenuType], a
	ld [wUnusedBit], a ; force the static DMG icon tiles to upload on first draw
	assert POUND == 1
	inc a
	ld [wFXAnimID], a
	call MoveSelectionScreen
	push af
	newfarcall CloseBattleMoveMenu
	farcall RestoreBattleMoveTypeCategoryFontTiles
	xor a
	ld [wUnusedBit], a
	ld a, [wCurPlayerMove]
	cp STRUGGLE
	jr z, .struggle
	call PlayClickSFX

.struggle
	ld a, $1
	ldh [hBGMapMode], a
	pop af
	ret nz

.encored
	call SetPlayerTurn
	callfar UpdateMoveData
	xor a
	ld [wPlayerCharging], a

.continue_rage
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_PROTECT
	jr z, .continue_protect
	cp EFFECT_KINGS_SHIELD
	jr z, .continue_protect
	xor a
	ld [wPlayerProtectCount], a
	jr .continue_protect

.reset
	ld hl, wPlayerSubStatus3

.locked_in
	xor a
	ld [wPlayerProtectCount], a
	ld hl, wPlayerSubStatus4

.continue_protect
	newfarcall IsDoublesBattle
	call z, ParseEnemyAction
	xor a
	ret

.reset_rage
	xor a
	ld [wPlayerProtectCount], a
	ld hl, wPlayerSubStatus4
	xor a
	ret

HandleEncore:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .player_1
	call .do_player
	jr .do_enemy

.player_1
	call .do_enemy
.do_player
	ld hl, wPlayerSubStatus5
	bit SUBSTATUS_ENCORED, [hl]
	ret z
	ld a, [wPlayerEncoreCount]
	dec a
	ld [wPlayerEncoreCount], a
	jr z, .end_player_encore
	;ld hl, wBattleMonPP
	;ld a, [wCurMoveNum]
	;ld c, a
	;ld b, 0
	;add hl, bc
	;ld a, [hl]
	;and PP_MASK
	;ret nz
	ret ; don't break encore when pp depleted

.end_player_encore
	ld hl, wPlayerSubStatus5
	res SUBSTATUS_ENCORED, [hl]
	call SetEnemyTurn
	ld hl, BattleText_TargetsEncoreEnded
	jp StdBattleTextbox

.do_enemy
	ld hl, wEnemySubStatus5
	bit SUBSTATUS_ENCORED, [hl]
	ret z
	ld a, [wEnemyEncoreCount]
	dec a
	ld [wEnemyEncoreCount], a
	jr z, .end_enemy_encore
;	ld hl, wEnemyMonPP
;	ld a, [wCurEnemyMoveNum]
;	ld c, a
;	ld b, 0
;	add hl, bc
;	ld a, [hl]
;	and PP_MASK
;	ret nz
    ret ; don't break encore when pp deleted

.end_enemy_encore
	ld hl, wEnemySubStatus5
	res SUBSTATUS_ENCORED, [hl]
	call SetPlayerTurn
	ld hl, BattleText_TargetsEncoreEnded
	jp StdBattleTextbox

TryEnemyFlee:
	ld a, [wBattleMode]
	dec a
	jr nz, .Stay

	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_CANT_RUN, a
	jr nz, .Stay

	ld a, [wEnemyWrapCount]
	and a
	jr nz, .Stay

	ld a, [wEnemyMonStatus]
	and 1 << FRZ | SLP
	jr nz, .Stay

	ld a, [wScriptedWildSpeciesHigh]
	and a
	jr nz, .Stay

	ld a, [wTempEnemyMonSpecies]
	ld de, 1
	ld hl, AlwaysFleeMons
	call IsInArray
	jr c, .Flee

	call BattleRandom
	ld b, a
	cp 50 percent + 1
	jr nc, .Stay

	push bc
	ld a, [wTempEnemyMonSpecies]
	ld de, 1
	ld hl, OftenFleeMons
	call IsInArray
	pop bc
	jr c, .Flee

	ld a, b
	cp 10 percent + 1
	jr nc, .Stay

	ld a, [wTempEnemyMonSpecies]
	ld de, 1
	ld hl, SometimesFleeMons
	call IsInArray
	jr c, .Flee

.Stay:
	and a
	ret

.Flee:
	scf
	ret

INCLUDE "data/wild/flee_mons.asm"

CompareMovePriority:
; Compare the priority of the player and enemy's moves.
; Return carry if the player goes first, or z if they match.

	ld a, [wCurPlayerMove]
	call GetPlayerMovePriority
	ld b, a
	push bc
	ld a, [wCurEnemyMove]
	call GetEnemyMovePriority
	pop bc
	cp b
	ret

GetPlayerMovePriority:
; Return the priority (0-3) of move a.

	ld b, a
	cp COUNTER
	jr z, .noPrankster
	cp MIRROR_COAT
	jr z, .noPrankster
	cp ROAR
	jr z, .noPrankster
	cp PROTECT
	jr z, .noPrankster

; DevNote - prankster
; ===== Prankster =======
    call GetNativePlayerSpecies
    cp COTTONEE
    jr z, .prankster
    cp WHIMSICOTT
    jr z, .prankster
    cp RIOLU
    jr z, .prankster
    cp MURKROW
    jr z, .prankster
    cp HONCHKROW
    jr z, .prankster
    jr .noPrankster
.prankster
    push bc
    call GetMovePower
    pop bc
    and a
    jr nz, .noPrankster
    ld a, 2
    ret
.noPrankster
    ld a, b

	call GetMoveEffect
	ld hl, MoveEffectPriorities
.loop
	ld a, [hli]
	cp b
	jr z, .done
	inc hl
	cp -1
	jr nz, .loop

	ld a, BASE_PRIORITY
	ret

.done
	ld a, [hl]
	ret

GetEnemyMovePriority:
; Return the priority (0-3) of move a.

	ld b, a
	cp COUNTER
	jr z, .noPrankster
	cp MIRROR_COAT
	jr z, .noPrankster
	cp ROAR
	jr z, .noPrankster

; DevNote - prankster
; ===== Prankster =======
    call GetNativeEnemySpecies
    cp COTTONEE
    jr z, .prankster
    cp WHIMSICOTT
    jr z, .prankster
    cp RIOLU
    jr z, .prankster
    cp MURKROW
    jr z, .prankster
    cp HONCHKROW
    jr z, .prankster
    jr .noPrankster
.prankster
    push bc
    call GetMovePower
    pop bc
    and a
    jr nz, .noPrankster
    ld a, 2
    ret
.noPrankster
    ld a, b

	call GetMoveEffect
	ld hl, MoveEffectPriorities
.loop
	ld a, [hli]
	cp b
	jr z, .done
	inc hl
	cp -1
	jr nz, .loop

	ld a, BASE_PRIORITY
	ret

.done
	ld a, [hl]
	ret

INCLUDE "data/moves/effects_priorities.asm"

GetMoveEffect:
	ld a, b
	dec a
	ld hl, Moves + MOVE_EFFECT
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld a, BANK(Moves)
	call GetFarByte
	ld b, a
	ret

GetMovePower:
	ld a, b
	dec a
	ld hl, Moves + MOVE_POWER
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld a, BANK(Moves)
	call GetFarByte
	ld b, a
	ret

Battle_EnemyFirst:
	call LoadTilemapToTempTilemap
	call TryEnemyFlee
	jp c, WildFled_EnemyFled_LinkBattleCanceled
	call SetEnemyTurn
	ld a, $1
	ld [wEnemyGoesFirst], a
	callfar AI_SwitchOrTryItem
	jr c, .switch_item
	call EnemyTurn_EndOpponentProtectEndureDestinyBond
	call CheckMobileBattleError
	ret c
	ld a, [wForcedSwitch]
	and a
	ret nz

.switch_item
	; Let the acting battler finish its own residual pass before resolving faints.
	call SetEnemyTurn
	call ResidualDamage
	jr z, .resolve_player_then_enemy
	call RefreshBattleHuds
.resolve_player_then_enemy
	call HasPlayerFainted
	jp z, CheckFaint_PlayerThenEnemy
	call HasEnemyFainted
	jp z, CheckFaint_PlayerThenEnemy
	call PlayerTurn_EndOpponentProtectEndureDestinyBond
	call CheckMobileBattleError
	ret c
	ld a, [wForcedSwitch]
	and a
	ret nz
	call SetPlayerTurn
	call ResidualDamage
	jr z, .resolve_enemy_then_player
	call RefreshBattleHuds
.resolve_enemy_then_player
	call HasEnemyFainted
	jp z, CheckFaint_EnemyThenPlayer
	call HasPlayerFainted
	jp z, CheckFaint_EnemyThenPlayer
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ret

Battle_PlayerFirst:
	xor a
	ld [wEnemyGoesFirst], a
	call SetEnemyTurn
	callfar AI_SwitchOrTryItem
	push af
	call PlayerTurn_EndOpponentProtectEndureDestinyBond
	pop bc
	ld a, [wForcedSwitch]
	and a
	ret nz
	call CheckMobileBattleError
	ret c
	push bc
	call SetPlayerTurn
	call ResidualDamage
	pop bc
	jr z, .after_player_residual
	push bc
	call RefreshBattleHuds
	pop bc

.after_player_residual
	call HasEnemyFainted
	jp z, CheckFaint_EnemyThenPlayer
	call HasPlayerFainted
	jp z, CheckFaint_EnemyThenPlayer
	push bc
	pop af
	jr c, .switched_or_used_item
	call LoadTilemapToTempTilemap
	call TryEnemyFlee
	jp c, WildFled_EnemyFled_LinkBattleCanceled
	call EnemyTurn_EndOpponentProtectEndureDestinyBond
	call CheckMobileBattleError
	ret c
	ld a, [wForcedSwitch]
	and a
	ret nz

.switched_or_used_item
	call SetEnemyTurn
	call ResidualDamage
	jr z, .resolve_player_then_enemy
	call RefreshBattleHuds
.resolve_player_then_enemy
	call HasPlayerFainted
	jp z, CheckFaint_PlayerThenEnemy
	call HasEnemyFainted
	jp z, CheckFaint_PlayerThenEnemy
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ret

PlayerTurn_EndOpponentProtectEndureDestinyBond:
	call SetPlayerTurn
	call EndUserDestinyBond
	callfar DoPlayerTurn
	jp EndOpponentProtectEndureDestinyBond

EnemyTurn_EndOpponentProtectEndureDestinyBond:
	call SetEnemyTurn
	call EndUserDestinyBond
	callfar DoEnemyTurn
	jp EndOpponentProtectEndureDestinyBond

EndOpponentProtectEndureDestinyBond:
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVarAddr
	res SUBSTATUS_PROTECT, [hl]
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	res SUBSTATUS_DESTINY_BOND, [hl]
	ret

EndUserDestinyBond:
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	res SUBSTATUS_DESTINY_BOND, [hl]
	ret

HasUserFainted:
	ldh a, [hBattleTurn]
	and a
	jr z, HasPlayerFainted
HasEnemyFainted:
	ld hl, wEnemyMonHP
	jr CheckIfHPIsZero

HasPlayerFainted:
	ld hl, wBattleMonHP

CheckIfHPIsZero:
	ld a, [hli]
	or [hl]
	ret

BattleUserHasMagicGuard:
	ldh a, [hBattleTurn]
BattleSideHasMagicGuard:
	push hl
	push de
	push bc
	newfarcall GetBattleSpecies
	call HasCoreMagicGuard
	pop bc
	pop de
	pop hl
	ret

HasCoreMagicGuard:
	ld a, c
	bit 0, b
	jr z, .native
	push bc
	ld c, EXT_MAGIC_GUARD_F
	newfarcall CheckExtendedAbility
	pop bc
	ret
.native
	ld hl, Core_MagicGuardPokemon
	ld de, 1
	jp IsInArray

Core_MagicGuardPokemon:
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

Core_MoxiePokemon:
    db GYARADOS
    db DRACOVISH
    db HERACROSS
    db TAUROS
    db LARVITAR
    db PUPITAR
    db TYRANITAR
    db -1

Core_GrimPokemon:
    db RAIKOU
    db GIRATINA
    db CHANDELURE
    db KINGDRA
    db CHARMANDER
    db CHARMELEON
    db CHARIZARD
    db -1

Core_SwiftSwimPokemon:
    db KINGDRA
    db POLIWRATH
    db -1

Core_ChlorophyllPokemon:
    db VENUSAUR
    db EXEGGCUTE
    db EXEGGUTOR
    db -1

Core_SandRushPokemon:
    db DRILBUR
    db EXCADRILL
    db GOLEM
    db -1

Core_SlushRushPokemon:
    db ARCTOZOLT
    db -1

Core_GutsPokemon:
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
    db POLIWRATH
    db -1

ResidualDamage:
; Pokemon who are immune to residual damage (magic guard) take no damage
	call BattleUserHasMagicGuard
	jp c, .check_fainted
; Return z if the user fainted before
; or as a result of residual damage.
; For Sandstorm damage, see HandleWeather.

	call HasUserFainted
	ret z

	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and 1 << PSN | 1 << BRN | 1 << FRZ
	jr z, .did_psn_brn

	ld hl, HurtByPoisonText
	ld de, ANIM_PSN
	bit BRN, a
	jr z, .check_frostbite
	ld hl, HurtByBurnText
	ld de, ANIM_BRN
	jr .got_anim

.check_frostbite
	bit FRZ, a
	jr z, .got_anim
	ld hl, HurtByFrostbiteText
	ld de, ANIM_FRZ
.got_anim

	call CheckIfFastBattlesIsOn
	jr nz, .skipStatusText

	push de
	call StdBattleTextbox
	pop de

.skipStatusText

	xor a
	ld [wBattleAfterAnim], a
	call Call_PlayBattleAnim_OnlyIfVisible
	call GetEighthMaxHP
	ld de, wPlayerToxicCount
	ldh a, [hBattleTurn]
	and a
	jr z, .check_toxic
	ld de, wEnemyToxicCount
.check_toxic

	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVar
	bit SUBSTATUS_TOXIC, a
	jr z, .did_toxic
	call GetSixteenthMaxHP
	ld a, [de]
	inc a
	ld [de], a
	ld hl, 0
.add
	add hl, bc
	dec a
	jr nz, .add
	ld b, h
	ld c, l
.did_toxic

	call SubtractHPFromUser
.did_psn_brn

	call HasUserFainted
	jp z, .fainted

	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVarAddr
	bit SUBSTATUS_LEECH_SEED, [hl]
	jr z, .not_seeded

	; Leech Seed has no live beneficiary once the other battler has fainted.
	ldh a, [hBattleTurn]
	and a
	jr z, .check_seed_enemy
	call HasPlayerFainted
	jr .check_seed_target
.check_seed_enemy
	call HasEnemyFainted
.check_seed_target
	jr z, .not_seeded

	call SwitchTurnCore
	xor a
	ld [wBattleAfterAnim], a
	ld de, ANIM_SAP
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	call z, Call_PlayBattleAnim_OnlyIfVisible
	call SwitchTurnCore

	call GetEighthMaxHP
	call SubtractHPFromUser
	call HasUserFainted
	jr z, .fainted
	ld a, $1
	ldh [hBGMapMode], a
	call RestoreHP

	call CheckIfFastBattlesIsOn
	jr nz, .not_seeded
	ld hl, LeechSeedSapsText
	call StdBattleTextbox
.not_seeded

	call HasUserFainted
	jr z, .fainted

	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	bit SUBSTATUS_NIGHTMARE, [hl]
	jr nz, .nightmare

; ================================
; ======= Bad Dreams =============
; ================================
    call GetOpposingMonCore
    cp DARKRAI
    jr z, .checkSleep
    cp JYNX
    jr nz, .not_nightmare

.checkSleep
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	and SLP
	jr z, .not_nightmare

.nightmare
	xor a
	ld [wBattleAfterAnim], a
	ld de, ANIM_IN_NIGHTMARE
	call Call_PlayBattleAnim_OnlyIfVisible
	;call GetQuarterMaxHP
	call GetEighthMaxHP ; Nightmare now does 1/8 th hp, to balance Darkrai
	call SubtractHPFromUser
	ld hl, HasANightmareText
	call StdBattleTextbox
.not_nightmare

	call HasUserFainted
	jr z, .fainted

	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	bit SUBSTATUS_CURSE, [hl]
	jr z, .not_cursed

	xor a
	ld [wBattleAfterAnim], a
	ld de, ANIM_IN_NIGHTMARE
	call Call_PlayBattleAnim_OnlyIfVisible
	call GetQuarterMaxHP
	call SubtractHPFromUser
	ld hl, HurtByCurseText
	call StdBattleTextbox

.not_cursed
	ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .check_fainted
	ld hl, wEnemyMonHP

.check_fainted
	ld a, [hli]
	or [hl]
	ret nz

.fainted
	call RefreshBattleHuds
	ld c, 20
	call DelayFrames
	xor a
	ret

HandlePerishSong:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .EnemyFirst
	call SetPlayerTurn
	call .do_it
	call SetEnemyTurn
	jp .do_it

.EnemyFirst:
	call SetEnemyTurn
	call .do_it
	call SetPlayerTurn

.do_it
	ld hl, wPlayerPerishCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_count
	ld hl, wEnemyPerishCount

.got_count
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVar
	bit SUBSTATUS_PERISH, a
	ret z
	dec [hl]
	ld a, [hl]
	ld [wTextDecimalByte], a
	push af
	ld hl, PerishCountText
	call StdBattleTextbox
	pop af
	ret nz
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	res SUBSTATUS_PERISH, [hl]
	ldh a, [hBattleTurn]
	and a
	jr nz, .kill_enemy
	ld hl, wBattleMonHP
	xor a
	ld [hli], a
	ld [hl], a
	ld hl, wPartyMon1HP
	ld a, [wCurBattleMon]
	call GetPartyLocation
	xor a
	ld [hli], a
	ld [hl], a
	ret

.kill_enemy
	ld hl, wEnemyMonHP
	xor a
	ld [hli], a
	ld [hl], a
	ld a, [wBattleMode]
	dec a
	ret z
	ld hl, wOTPartyMon1HP
	ld a, [wCurOTMon]
	call GetPartyLocation
	xor a
	ld [hli], a
	ld [hl], a
	ret

HandleWrap:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .EnemyFirst
	call SetPlayerTurn
	call .do_it
	call SetEnemyTurn
	jp .do_it

.EnemyFirst:
	call SetEnemyTurn
	call .do_it
	call SetPlayerTurn

.do_it
	ld hl, wPlayerWrapCount
	ld de, wPlayerTrappingMove
	ldh a, [hBattleTurn]
	and a
	jr z, .got_addrs
	ld hl, wEnemyWrapCount
	ld de, wEnemyTrappingMove

.got_addrs
	ld a, [hl]
	and a
	ret z

	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVar
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz

	ld a, [de]
	ld [wNamedObjectIndex], a
	ld [wFXAnimID], a
	call GetMoveName
	dec [hl]
	jr z, .release_from_bounds

	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	jr nz, .skip_anim

	call SwitchTurnCore
	xor a
	ld [wBattleAfterAnim], a
	ld [wFXAnimID + 1], a
	predef PlayBattleAnim
	call SwitchTurnCore

.skip_anim
	call GetSixteenthMaxHP
	call SubtractHPFromUser
	ld hl, BattleText_UsersHurtByStringBuffer1
	jr .print_text

.release_from_bounds
	ld hl, BattleText_UserWasReleasedFromStringBuffer1

.print_text
	jp StdBattleTextbox

SwitchTurnCore:
	ldh a, [hBattleTurn]
	xor 1
	ldh [hBattleTurn], a
	ret

HandleRegenerator:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .DoEnemyFirst
	call SetPlayerTurn
	call .do_it
	call SetEnemyTurn
	jr .do_it
.DoEnemyFirst:
	call SetEnemyTurn
	call .do_it
	call SetPlayerTurn
.do_it
	ldh a, [hBattleTurn]
	newfarcall BattleSideHasRegenerator
	jr c, .doRegen
	ld a, [wBattleWeather]
	cp WEATHER_HAIL
	jr z, .checkIceBody
	cp WEATHER_SANDSTORM
	ret nz
	ldh a, [hBattleTurn]
	newfarcall GetBattleSpeciesNumber
    cp GARCHOMP
    jr z, .doRegen
    cp GLIGAR
    jr z, .doRegen
    cp GLISCOR
    jr z, .doRegen
    ret

.checkIceBody
	ldh a, [hBattleTurn]
	newfarcall GetBattleSpeciesNumber
    cp LAPRAS
    jr z, .doRegen
    cp MAMOSWINE
    jr z, .doRegen
    cp FRIGIBAX
    jr z, .doRegen
    cp ARCTIBAX
    jr z, .doRegen
    cp BAXCALIBUR
    jr z, .doRegen
    ret

.doRegen
    ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wEnemyMonHP
.got_hp
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	or b
	ret z
	ld a, [hli]
	cp b
	jr nz, .restore
	ld a, [hl]
	cp c
	ret z
.restore
	call GetSixteenthMaxHP
	call SwitchTurnCore
	call RestoreHP

	ld hl, BattleText_TargetRegenerates
	jp StdBattleTextbox

HandleLeftovers:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .DoEnemyFirst
	call SetPlayerTurn
	call .do_it
	call SetEnemyTurn
	jp .do_it

.DoEnemyFirst:
	call SetEnemyTurn
	call .do_it
	call SetPlayerTurn
.do_it

	callfar GetUserItem
	ld a, [hl]
	ld [wNamedObjectIndex], a
	call GetItemName
	ld a, b
	cp HELD_LEFTOVERS
	jr z, .recover
	cp HELD_HOLY_CROWN
	jr z, .checkArceus
	ret

.checkArceus
    call GetCurrentMonCore
    cp ARCEUS
    jr z, .recoverHolyCrown
    ret

.recover
    farcall RecoverLeftovers
    ret

.recoverHolyCrown
    farcall RecoverHolyCrown
    ret

HandleTrickRoom:
	ld hl, wTrickRoomCount
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret nz
	ld hl, TrickRoomEndedText
	jp StdBattleTextbox

HandleDefrost:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .enemy_first
	call .do_player_turn
	jr .do_enemy_turn

.enemy_first
	call .do_enemy_turn
.do_player_turn
	ld a, [wBattleMonStatus]
	bit FRZ, a
	ret z

	ld a, [wPlayerJustGotFrozen]
	and a
	ret nz

	call BattleRandom
	cp 33 percent
	ret nc
	xor a
	ld [wBattleMonStatus], a
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1Status
	call GetPartyLocation
	ld [hl], 0
	call UpdateBattleHuds
	call SetEnemyTurn
	ld hl, DefrostedOpponentText
	jp StdBattleTextbox

.do_enemy_turn
	ld a, [wEnemyMonStatus]
	bit FRZ, a
	ret z
	ld a, [wEnemyJustGotFrozen]
	and a
	ret nz
	call BattleRandom
	cp 20 percent
	ret nc
	xor a
	ld [wEnemyMonStatus], a

	ld a, [wBattleMode]
	dec a
	jr z, .wild
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1Status
	call GetPartyLocation
	ld [hl], 0
.wild

	call UpdateBattleHuds
	call SetPlayerTurn
	ld hl, DefrostedOpponentText
	jp StdBattleTextbox

HandleSafeguard:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .player1
	call .CheckPlayer
	jr .CheckEnemy

.player1
	call .CheckEnemy
.CheckPlayer:
	ld a, [wPlayerScreens]
	bit SCREENS_SAFEGUARD, a
	ret z
	ld hl, wPlayerSafeguardCount
	dec [hl]
	ret nz
	res SCREENS_SAFEGUARD, a
	ld [wPlayerScreens], a
	xor a
	jr .print

.CheckEnemy:
	ld a, [wEnemyScreens]
	bit SCREENS_SAFEGUARD, a
	ret z
	ld hl, wEnemySafeguardCount
	dec [hl]
	ret nz
	res SCREENS_SAFEGUARD, a
	ld [wEnemyScreens], a
	ld a, $1

.print
	ldh [hBattleTurn], a
	ld hl, BattleText_SafeguardFaded
	jp StdBattleTextbox

HandleScreens:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .Both
	call .CheckPlayer
	jr .CheckEnemy

.Both:
	call .CheckEnemy

.CheckPlayer:
	call SetPlayerTurn
	ld de, .Your
	call .Copy
	ld hl, wPlayerScreens
	ld de, wPlayerLightScreenCount
	jr .TickScreens

.CheckEnemy:
	call SetEnemyTurn
	ld de, .Enemy
	call .Copy
	ld hl, wEnemyScreens
	ld de, wEnemyLightScreenCount

.TickScreens:
	bit SCREENS_LIGHT_SCREEN, [hl]
	call nz, .LightScreenTick
	bit SCREENS_REFLECT, [hl]
	call nz, .ReflectTick
	ret

.Copy:
	ld hl, wStringBuffer1
	jp CopyName2

.Your:
	db "Your@"
.Enemy:
	db "Enemy@"

.LightScreenTick:
	ld a, [de]
	dec a
	ld [de], a
	ret nz
	res SCREENS_LIGHT_SCREEN, [hl]
	push hl
	push de
	ld hl, BattleText_MonsLightScreenFell
	call StdBattleTextbox
	pop de
	pop hl
	ret

.ReflectTick:
	inc de
	ld a, [de]
	dec a
	ld [de], a
	ret nz
	res SCREENS_REFLECT, [hl]
	ld hl, BattleText_MonsReflectFaded
	jp StdBattleTextbox

HandleWeather:
	call TickBattleWeather
	ld a, [wBattleWeather]
	jp HandleWeatherDamage

TickBattleWeather:
	ld a, [wBattleWeather]
	cp WEATHER_NONE
	ret z

	ld hl, wWeatherCount
	dec [hl]
    jr nz, .continues

; ended
	ld hl, HandleWeatherDamage.WeatherEndedMessages
	call HandleWeatherDamage.PrintWeatherMessage

    farcall _CGB_BattleColors
    ld a, 1
	ld [hCGBPalUpdate], a

	xor a
	ld [wBattleWeather], a
	ret

.continues
	call CheckIfFastBattlesIsOn
	ret nz

	ld hl, HandleWeatherDamage.WeatherMessages
    jp HandleWeatherDamage.PrintWeatherMessage

HandleWeatherDamage:
	cp WEATHER_SANDSTORM
	jr nz, .check_hail

	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .enemy_first

; player first
	call SetPlayerTurn
	call .SandstormDamage
	call SetEnemyTurn
	jr .SandstormDamage

.enemy_first
	call SetEnemyTurn
	call .SandstormDamage
	call SetPlayerTurn

.SandstormDamage:
; Pokemon who are immune to residual damage (magic guard) take no damage
	call BattleUserHasMagicGuard
	ret c

	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	bit SUBSTATUS_UNDERGROUND, a
	ret nz

	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wEnemyMonType1
.ok
	ld a, [hli]
	cp ROCK
	ret z
	cp GROUND
	ret z
	cp STEEL
	ret z

	ld a, [hl]
	cp ROCK
	ret z
	cp GROUND
	ret z
	cp STEEL
	ret z

	call SwitchTurnCore
	xor a
	ld [wBattleAfterAnim], a
	ld de, ANIM_IN_SANDSTORM
	call Call_PlayBattleAnim
	call SwitchTurnCore
	;call GetEighthMaxHP
	; DevNote - reduce sandstorm to 1/16
	call GetSixteenthMaxHP
	call SubtractHPFromUser

	ld hl, SandstormHitsText
	jp StdBattleTextbox

.check_hail
	ld a, [wBattleWeather]
	cp WEATHER_HAIL
	ret nz

	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .enemy_first_hail

; player first
	call SetPlayerTurn
	call .HailDamage
	call SetEnemyTurn
	jr .HailDamage

.enemy_first_hail
	call SetEnemyTurn
	call .HailDamage
	call SetPlayerTurn

.HailDamage:
	call BattleUserHasMagicGuard
	ret c

	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	bit SUBSTATUS_UNDERGROUND, a
	ret nz

	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .ok1
	ld hl, wEnemyMonType1
.ok1
	ld a, [hli]
	cp ICE
	ret z

	ld a, [hl]
	cp ICE
	ret z

    call SwitchTurnCore
	xor a
	ld [wBattleAfterAnim], a
	ld de, ANIM_IN_HAIL
	call Call_PlayBattleAnim
	call SwitchTurnCore

	call GetSixteenthMaxHP
	call SubtractHPFromUser

	ld hl, PeltedByHailText
	jp StdBattleTextbox

.WeatherMessages:
; entries correspond to WEATHER_* constants
	dw BattleText_RainContinuesToFall
	dw BattleText_TheSunlightIsStrong
	dw BattleText_TheSandstormRages
	dw BattleText_HailContinuesToFall

.PrintWeatherMessage:
	ld a, [wBattleWeather]
	dec a
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp StdBattleTextbox

.WeatherEndedMessages:
; entries correspond to WEATHER_* constants
	dw BattleText_TheRainStopped
	dw BattleText_TheSunlightFaded
	dw BattleText_TheSandstormSubsided
	dw BattleText_TheHailStopped

SubtractHPFromTarget:
	call SubtractHP
	jp UpdateHPBar

SubtractHPFromUser:
; Subtract HP from mon
	call SubtractHP
	jp UpdateHPBarBattleHuds

SubtractHP:
	ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wEnemyMonHP
.ok
	inc hl
	ld a, [hl]
	ld [wHPBuffer2], a
	sub c
	ld [hld], a
	ld [wHPBuffer3], a
	ld a, [hl]
	ld [wHPBuffer2 + 1], a
	sbc b
	ld [hl], a
	ld [wHPBuffer3 + 1], a
	ret nc

	ld a, [wHPBuffer2]
	ld c, a
	ld a, [wHPBuffer2 + 1]
	ld b, a
	xor a
	ld [hli], a
	ld [hl], a
	ld [wHPBuffer3], a
	ld [wHPBuffer3 + 1], a
	ret

GetSixteenthMaxHP:
	call GetQuarterMaxHP
; quarter result
	srl c
	srl c
; at least 1
	ld a, c
	and a
	jr nz, .ok
	inc c
.ok
	ret

GetEighthMaxHP:
; output: bc
	call GetQuarterMaxHP
; assumes nothing can have 1024 or more hp
; halve result
	srl c
; at least 1
	ld a, c
	and a
	jr nz, .end
	inc c
.end
	ret

GetSixthMaxHP:
	ld a, 6
	jr GetFractionMaxHP

GetTenthMaxHP:
	ld a, 10
GetFractionMaxHP:
	ldh [hDivisor], a
	call GetMaxHP
	ld a, b
	ldh [hDividend + 0], a
	ld a, c
	ldh [hDividend + 1], a
	ld b, 2
	call Divide
	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a
; at least 1
	or b
	jr nz, .end
	inc c
.end
	ret

GetQuarterMaxHP:
; output: bc
	call GetMaxHP

; quarter result
	srl b
	rr c
	srl b
	rr c

; assumes nothing can have 1024 or more hp
; at least 1
	ld a, c
	and a
	jr nz, .end
	inc c
.end
	ret

GetHalfMaxHP:
; output: bc
	call GetMaxHP

; halve result
	srl b
	rr c

; at least 1
	ld a, c
	or b
	jr nz, .end
	inc c
.end
	ret

GetMaxHP:
; output: bc, wHPBuffer1

	ld hl, wBattleMonMaxHP
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wEnemyMonMaxHP
.ok
	ld a, [hli]
	ld [wHPBuffer1 + 1], a
	ld b, a

	ld a, [hl]
	ld [wHPBuffer1], a
	ld c, a
	ret

;GetHalfHP: ; unreferenced
;	ld hl, wBattleMonHP
;	ldh a, [hBattleTurn]
;	and a
;	jr z, .ok
;	ld hl, wEnemyMonHP
;.ok
;	ld a, [hli]
;	ld b, a
;	ld a, [hli]
;	ld c, a
;	srl b
;	rr c
;	ld a, [hli]
;	ld [wHPBuffer1 + 1], a
;	ld a, [hl]
;	ld [wHPBuffer1], a
;	ret

CheckUserHasEnoughHP:
	ld hl, wBattleMonHP + 1
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wEnemyMonHP + 1
.ok
	ld a, c
	sub [hl]
	dec hl
	ld a, b
	sbc [hl]
	ret

RestoreHP:
	ld hl, wEnemyMonMaxHP
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wBattleMonMaxHP
.ok
	ld a, [hli]
	ld [wHPBuffer1 + 1], a
	ld a, [hld]
	ld [wHPBuffer1], a
	dec hl
	ld a, [hl]
	ld [wHPBuffer2], a
	add c
	ld [hld], a
	ld [wHPBuffer3], a
	ld a, [hl]
	ld [wHPBuffer2 + 1], a
	adc b
	ld [hli], a
	ld [wHPBuffer3 + 1], a

	ld a, [wHPBuffer1]
	ld c, a
	ld a, [hld]
	sub c
	ld a, [wHPBuffer1 + 1]
	ld b, a
	ld a, [hl]
	sbc b
	jr c, .overflow
	ld a, b
	ld [hli], a
	ld [wHPBuffer3 + 1], a
	ld a, c
	ld [hl], a
	ld [wHPBuffer3], a
.overflow

	call SwitchTurnCore
	call UpdateHPBarBattleHuds
	jp SwitchTurnCore

UpdateHPBarBattleHuds:
	call UpdateHPBar
	jp UpdateBattleHuds

UpdateHPBar:
	hlcoord 10, 9
	ldh a, [hBattleTurn]
	and a
	ld a, 1
	jr z, .ok
	hlcoord 2, 2
	xor a
.ok
	push bc
	ld [wWhichHPBar], a
	predef AnimateHPBar
	pop bc
	ret

HandleEnemyMonFaint:
	call FaintEnemyPokemon
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	call z, FaintYourPokemon
	xor a
	ld [wWhichMonFaintedFirst], a
	call UpdateBattleStateAndExperienceAfterEnemyFaint
	call CheckPlayerPartyForFitMon
	ld a, d
	and a
	jp z, LostBattle

	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	call nz, UpdatePlayerHUD

	ld a, $1
	ldh [hBGMapMode], a
	ld c, 60
	call DelayFrames

	ld a, [wBattleMode]
	dec a
	jr nz, .trainer

	ld a, 1
	ld [wBattleEnded], a
	ret

.trainer
	call CheckEnemyTrainerDefeated
	jp z, WinTrainerBattle

	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	jr nz, .player_mon_not_fainted

	call AskUseNextPokemon
	jr nc, .dont_flee

	ld a, 1
	ld [wBattleEnded], a
	ret

.dont_flee
	call ForcePlayerMonChoice
	call CheckMobileBattleError
	jp c, WildFled_EnemyFled_LinkBattleCanceled

	ld a, BATTLEPLAYERACTION_USEITEM
	ld [wBattlePlayerAction], a
	call HandleEnemySwitch
	jp z, WildFled_EnemyFled_LinkBattleCanceled
	jr DoubleSwitch

.player_mon_not_fainted
	farcall TryDeferredSwitchHitAfterKO
	jr z, .regular_enemy_switch
	ld a, [wLinkMode]
	and a
	jr nz, .regular_enemy_switch
	ld a, BATTLEPLAYERACTION_USEITEM
	ld [wBattlePlayerAction], a
	ld a, TRUE
	call EnemyPartyMonEntrance
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ret

.regular_enemy_switch
	ld a, BATTLEPLAYERACTION_USEITEM
	ld [wBattlePlayerAction], a
	call HandleEnemySwitch
	jp z, WildFled_EnemyFled_LinkBattleCanceled
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ret

DoubleSwitch:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .player_1
	call ClearSprites
	hlcoord 1, 0
	lb bc, 4, 10
	call ClearBox
	; Both active slots must be populated before either side's switch-in
	; effects run, or opponent-targeting effects would hit a fainted mon.
	call PlayerPartyMonEntrance_NoSwitchInEffects
	ld a, $1
	call EnemyPartyMonEntrance_NoSwitchInEffects
	jr .switch_in_effects

.player_1
	ld a, [wCurPartyMon]
	push af
	ld a, $1
	call EnemyPartyMonEntrance_NoSwitchInEffects
	call ClearSprites
	call LoadTilemapToTempTilemap
	pop af
	ld [wCurPartyMon], a
	call PlayerPartyMonEntrance_NoSwitchInEffects

.switch_in_effects
	; Preserve the original link-clock ordering after both replacements exist.
	farcall DoubleSwitchInEffects
	xor a
	ret

UpdateBattleStateAndExperienceAfterEnemyFaint:
	call UpdateBattleMonInParty
	ld a, [wBattleMode]
	dec a
	jr z, .wild
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1HP
	call GetPartyLocation
	xor a
	ld [hli], a
	ld [hl], a

.wild
	ld hl, wPlayerSubStatus3
	res SUBSTATUS_IN_LOOP, [hl]
	xor a
	ld hl, wEnemyDamageTaken
	ld [hli], a
	ld [hl], a
	call NewEnemyMonStatus
	call BreakAttraction
	ld a, [wBattleMode]
	dec a
	jr z, .wild2
	jr .trainer

.wild2
	call StopDangerSound
	ld a, $1
	ld [wBattleLowHealthAlarm], a

.trainer
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	jr nz, .player_mon_did_not_faint
	ld a, [wWhichMonFaintedFirst]
	and a
	jr nz, .player_mon_did_not_faint
	call UpdateFaintedPlayerMon

.player_mon_did_not_faint
	call CheckPlayerPartyForFitMon
	ld a, d
	and a
	ret z
	ld a, [wBattleMode]
	dec a
	;call z, PlayVictoryMusic
	call EmptyBattleTextbox
	call LoadTilemapToTempTilemap
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	ld [wBattleResult], a ; WIN
	; fallthrough

ApplyExperienceAfterEnemyCaught:
; Preserve bits of non-fainted participants
	xor a
	ld[wExpShare], a
	ld[wExpShareText], a

	ld a, [wBattleParticipantsNotFainted]
	ld d, a
	push de
	call GiveExperiencePoints
	pop de

; ExpShare is on, give exp to non-participants
	ld a, 1
	ld[wExpShare], a
	ld a, [wExpShareToggle]
	and a
	ret z
	ld hl, wEnemyMonBaseExp

; DevNote - ExpShare
; then gives 1/2 exp to all bench Pokemon until all Kanto badges obtained
; then gives full exp to all bench Pokemon
    ld a, [wExpShareUpgrade]
    and a
    jr z, .noUpgrade
    call BoostExp
    jr .continue
.noUpgrade
    ld a, [wHallOfFameCount]
    and a
    jr nz, .continue
    srl [hl] ; halve exp
.continue
	ld a, [wBattleParticipantsNotFainted]
	push af
	ld a, d
	xor %00111111
	ld [wBattleParticipantsNotFainted], a
	call GiveExperiencePoints
	pop af
	ld [wBattleParticipantsNotFainted], a
	ret

StopDangerSound:
	xor a
	ld [wLowHealthAlarm], a
	ret

FaintYourPokemon:
    call Aftermath
    call KOBoost
.draw
	call StopDangerSound
	call WaitSFX

	call CheckIfFastBattlesIsOn
	jr nz, .skipPlayerFaintCry

	ld a, $f0
	ld [wCryTracks], a
	newfarcall PlayPlayerBattleCry
	ld de, SFX_KINESIS
	call PlaySFX
.skipPlayerFaintCry
	xor a
	newfarcall DoublesHideBattler
	jr c, .text

	call PlayerMonFaintedAnimation
	hlcoord 9, 7
	lb bc, 5, 11
	call ClearBox
.text
	; Skip player mon fainted text when minimum battle text is on.
	call CheckIfFastBattlesIsOn
	ret nz

	ld hl, BattleText_MonFainted
	jp StdBattleTextbox

FaintEnemyPokemon:
    call Aftermath
    call KOBoost
.draw
	call WaitSFX

	call CheckIfFastBattlesIsOn
	jr nz, .skipEnemyFaintCry

	ld a, $f
	ld [wCryTracks], a
	newfarcall PlayEnemyBattleCry
	ld de, SFX_KINESIS
	call PlaySFX
.skipEnemyFaintCry
	ld a, 1
	newfarcall DoublesHideBattler
	jr c, .text

	call EnemyMonFaintedAnimation
	ld de, SFX_FAINT
	call PlaySFX
	hlcoord 1, 0
	lb bc, 4, 10
	call ClearBox
	; Wild-battle DVs now start one tile further left, so blank the extra tile
	; that sits outside the standard 10-tile enemy HUD clear box on faint.
	ld a, [wBattleMode]
	cp WILD_BATTLE
	jr nz, .skip_wild_dv_extra
	hlcoord 0, 3
	ld [hl], ' '
.skip_wild_dv_extra
.text
	; Skip foe mon fainted text when minimum battle text is on.
	call CheckIfFastBattlesIsOn
	ret nz

	ld hl, BattleText_EnemyMonFainted
	jp StdBattleTextbox


; ==========================
; ==== Moxie and Grim ======
; ==========================
KOBoost:
	call HasUserFainted
	ret z
	ldh a, [hBattleTurn]
	newfarcall GetBattleSpecies
	ld a, c
	bit 0, b
	jr nz, .expanded
	ld hl, Core_MoxiePokemon
	ld de, 1
	call IsInArray
	jr c, .moxie
	ld a, c
	ld hl, Core_GrimPokemon
	call IsInArray
	jr c, .grim
	ret

.expanded
	ld c, EXT_GRIM_NEIGH_F
	newfarcall CheckExtendedAbility
	ret nc
.grim
    ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerSAtkLevel]
	jr z, .gotGrimLevel
	ld a, [wEnemySAtkLevel]
.gotGrimLevel
	cp BASE_STAT_LEVEL + 3
    ret nc

    call ClearFailures
    ld [wBattleAfterAnim], a
    farcall SpecialAttackUpSwitch
    ret
.moxie
    ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerAtkLevel]
	jr z, .gotMoxieLevel
	ld a, [wEnemyAtkLevel]
.gotMoxieLevel
	cp BASE_STAT_LEVEL + 3
    ret nc

    call ClearFailures
    ld [wBattleAfterAnim], a
    farcall AttackUpSwitch
    ret

; =====================
; ==== Aftermath ======
; =====================
Aftermath:
    call GetOpposingMonCore
    cp WEEZING
    jr z, .aftermath
    cp GENGAR
    jr z, .aftermath
    ret
.aftermath
	ld hl, BattleText_Aftermath
	call StdBattleTextbox
    call GetQuarterMaxHP
    call SubtractHPFromUser
    ret

CheckEnemyTrainerDefeated:
	ld a, [wOTPartyCount]
	ld b, a
	xor a
	ld hl, wOTPartyMon1HP
	ld de, PARTYMON_STRUCT_LENGTH

.loop
	or [hl]
	inc hl
	or [hl]
	dec hl
	add hl, de
	dec b
	jr nz, .loop

	and a
	ret

HandleEnemySwitch:
	ld hl, wEnemyHPPal
	ld e, HP_BAR_LENGTH_PX
	call UpdateHPPal
	call WaitBGMap
	farcall EnemySwitch_TrainerHud
	ld a, [wLinkMode]
	and a
	jr z, .not_linked

	call LinkBattleSendReceiveAction
	ld a, [wBattleAction]
	cp BATTLEACTION_FORFEIT
	ret z

	call SafeLoadTempTilemapToTilemap

.not_linked
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	ld a, $0
	jr nz, EnemyPartyMonEntrance
	inc a
	ret

EnemyPartyMonEntrance:
	call EnemyPartyMonEntrance_NoSwitchInEffects
	call SwitchInEffects
	xor a
	ld [wEnemyMoveStruct + MOVE_ANIM], a
	ld [wBattlePlayerAction], a
	inc a
	ret

EnemyPartyMonEntrance_NoSwitchInEffects:
	push af
	newfarcall PrepareAbilityFaintReplacement
	call NewEnemyMonStatus
	call ResetEnemyStatLevels
	call BreakAttraction
	pop af
	and a
	jr nz, .set
	call EnemySwitch
	call ApplyStatusEffectOnEnemyStats
	jr .done_switch

.set
	call EnemySwitch_SetMode
.done_switch
	call ResetBattleParticipants
	call SetEnemyTurn
	jp SpikesDamage

WinTrainerBattle:
; Player won the battle
	call StopDangerSound
	ld a, $1
	ld [wBattleLowHealthAlarm], a
	ld [wBattleEnded], a
	ld a, [wLinkMode]
	and a
	ld a, b
	call z, PlayVictoryMusic
	callfar Battle_GetTrainerName
	ld hl, BattleText_EnemyWasDefeated
	call StdBattleTextbox

	call IsMobileBattle
	jr z, .mobile
	ld a, [wLinkMode]
	and a
	ret nz

	ld a, [wInBattleTowerBattle]
	bit IN_BATTLE_TOWER_BATTLE_F, a
	jr nz, .battle_tower

	call BattleWinSlideInEnemyTrainerFrontpic
	ld c, 40
	call DelayFrames

	ld a, [wBattleType]
	cp BATTLETYPE_CANLOSE
	jr nz, .skip_heal
	predef HealParty  ; this isn't strictly needed, just ensures healthy party after loss
.skip_heal

	ld a, [wDebugFlags]
	bit DEBUG_BATTLE_F, a
	jr nz, .skip_win_loss_text
	ld a, [wOtherTrainerID]
	cp FIELD_MON
	jr z, .skip_win_loss_text
	call PrintWinLossText
.skip_win_loss_text

	jp .give_money

.mobile
	call BattleWinSlideInEnemyTrainerFrontpic
	ld c, 40
	call DelayFrames
	ld c, $4 ; win
	farcall Mobile_PrintOpponentBattleMessage
	ret

.battle_tower
	call BattleWinSlideInEnemyTrainerFrontpic
	ld c, 40
	call DelayFrames
	call EmptyBattleTextbox
	ld c, BATTLETOWERTEXT_LOSS_TEXT
	farcall BattleTowerText
	call WaitPressAorB_BlinkCursor
	ld hl, wPayDayMoney
	ld a, [hli]
	or [hl]
	inc hl
	or [hl]
	ret nz
	call ClearTilemap
	call ClearBGPalettes
	ret

.give_money
    ld a, [wBattleType]
    cp BATTLETYPE_BATTLE_FRONTIER
    ret z
    cp BATTLETYPE_WEAK_BATTLE
    ret z

	ld a, [wAmuletCoin]
	and a
	call nz, .DoubleReward
	call .CheckMaxedOutMomMoney
	push af
	ld a, FALSE
	jr nc, .okay
	ld a, [wMomSavingMoney]
	and MOM_SAVING_MONEY_MASK
	cp (1 << MOM_SAVING_SOME_MONEY_F) | (1 << MOM_SAVING_HALF_MONEY_F)
	jr nz, .okay
	inc a ; TRUE

.okay
	ld b, a
	ld c, 4
.loop
	ld a, b
	and a
	jr z, .loop2
	call .AddMoneyToMom
	dec c
	dec b
	jr .loop

.loop2
	ld a, c
	and a
	jr z, .done
	call .AddMoneyToWallet
	dec c
	jr .loop2

.done
	call .DoubleReward
	call .DoubleReward
	pop af
	jr nc, .KeepItAll
	ld a, [wMomSavingMoney]
	and MOM_SAVING_MONEY_MASK
	jr z, .KeepItAll
	ld hl, .SentToMomTexts
	dec a
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp StdBattleTextbox

.KeepItAll:
	ld hl, GotMoneyForWinningText
	ld a, [wOtherTrainerClass]
	cp LORD_OAK
	jr nz, .writeText
	ld hl, GotMaxMoneyForWinningText
.writeText
	jp StdBattleTextbox

.AddMoneyToMom:
	push bc
	ld hl, wBattleReward + 2
	ld de, wMomsMoney + 2
	call AddBattleMoneyToAccount
	pop bc
	ret

.AddMoneyToWallet:
	push bc
; DevNote - beating master oak always maxes money
    ld a, [wOtherTrainerClass]
    cp LORD_OAK
    jr nz, .notOak
    ld hl, MaxMoneyCore
    jr .cont
.notOak
	ld hl, wBattleReward + 2
.cont
	ld de, wMoney + 2
	call AddBattleMoneyToAccount
	pop bc
	ret

.DoubleReward:
	ld hl, wBattleReward + 2
	sla [hl]
	dec hl
	rl [hl]
	dec hl
	rl [hl]
	ret nc
	ld a, $ff
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

.SentToMomTexts:
; entries correspond to MOM_SAVING_* constants
	dw SentSomeToMomText
	dw SentHalfToMomText
	dw SentAllToMomText

.CheckMaxedOutMomMoney:
	ld hl, wMomsMoney + 2
	ld a, [hld]
	cp LOW(MAX_MONEY)
	ld a, [hld]
	sbc HIGH(MAX_MONEY) ; mid
	ld a, [hl]
	sbc HIGH(MAX_MONEY >> 8)
	ret

AddBattleMoneyToAccount:
	ld c, 3
	and a
	push de
	push hl
	push bc
	ld b, h
	ld c, l
	farcall StubbedTrainerRankings_AddToBattlePayouts
	pop bc
	pop hl
.loop
	ld a, [de]
	adc [hl]
	ld [de], a
	dec de
	dec hl
	dec c
	jr nz, .loop
	pop hl
	ld a, [hld]
	cp LOW(MAX_MONEY)
	ld a, [hld]
	sbc HIGH(MAX_MONEY) ; mid
	ld a, [hl]
	sbc HIGH(MAX_MONEY >> 8)
	ret c
	ld [hl], HIGH(MAX_MONEY >> 8)
	inc hl
	ld [hl], HIGH(MAX_MONEY) ; mid
	inc hl
	ld [hl], LOW(MAX_MONEY)
	ret

; DevNote - music - victory music
PlayVictoryMusic:
	push de
	ld de, MUSIC_NONE
	call PlayMusic
	call DelayFrame
	ld de, MUSIC_WILD_VICTORY
	ld a, [wBattleMode]
	dec a
	jr nz, .trainer_victory
	ld hl, wPayDayMoney
	ld a, [hli]
	or [hl]
	jr nz, .play_music
	ld a, [wBattleParticipantsNotFainted]
	and a
	jr z, .lost
	jr .play_music

.trainer_victory
	ld de, MUSIC_GYM_VICTORY
	call IsGymLeader
	jr c, .play_music
	ld de, MUSIC_TRAINER_VICTORY

.play_music
	call PlayMusic

.lost
	pop de
	ret

IsKantoGymLeader:
	ld hl, KantoGymLeaders
	jr IsGymLeaderCommon

IsGymLeader:
	ld hl, GymLeaders
IsGymLeaderCommon:
	push de
	ld a, [wOtherTrainerClass]
	ld de, 1
	call IsInArray
	pop de
	ret

INCLUDE "data/trainers/leaders.asm"

HandlePlayerMonFaint:
	call FaintYourPokemon
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	call z, FaintEnemyPokemon
	ld a, $1
	ld [wWhichMonFaintedFirst], a
	call UpdateFaintedPlayerMon
	call CheckPlayerPartyForFitMon
	ld a, d
	and a
	jp z, LostBattle
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	jr nz, .notfainted
	call UpdateBattleStateAndExperienceAfterEnemyFaint
	ld a, [wBattleMode]
	dec a
	jr nz, .trainer
	ld a, $1
	ld [wBattleEnded], a
	ret

.trainer
	call CheckEnemyTrainerDefeated
	jp z, WinTrainerBattle

.notfainted
	farcall TryDeferredSwitchHitAfterKO
	call AskUseNextPokemon
	jr nc, .switch
	ld a, $1
	ld [wBattleEnded], a
	ret

.switch
	call ForcePlayerMonChoice
	call CheckMobileBattleError
	jp c, WildFled_EnemyFled_LinkBattleCanceled
	ld a, c
	and a
	ret nz
	ld a, BATTLEPLAYERACTION_USEITEM
	ld [wBattlePlayerAction], a
	call HandleEnemySwitch
	jp z, WildFled_EnemyFled_LinkBattleCanceled
	jp DoubleSwitch

UpdateFaintedPlayerMon:
	ld a, [wCurBattleMon]
	ld c, a
	ld hl, wBattleParticipantsNotFainted
	ld b, RESET_FLAG
	predef SmallFarFlagAction
	ld hl, wEnemySubStatus3
	res SUBSTATUS_IN_LOOP, [hl]
	xor a
	ld [wLowHealthAlarm], a
	ld hl, wPlayerDamageTaken
	ld [hli], a
	ld [hl], a
	ld [wBattleMonStatus], a
	call UpdateBattleMonInParty
	ld c, HAPPINESS_FAINTED
	; If TheirLevel > (YourLevel + 30), use a different parameter
	ld a, [wBattleMonLevel]
	add 30
	ld b, a
	ld a, [wEnemyMonLevel]
	cp b
	jr c, .got_param
	ld c, HAPPINESS_BEATENBYSTRONGFOE

.got_param
	ld a, [wCurBattleMon]
	ld [wCurPartyMon], a
	callfar ChangeHappiness
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	add LOSE
	ld [wBattleResult], a
	ld a, [wWhichMonFaintedFirst]
	and a
	ret z
	; code was probably dummied out here
	ret

AskUseNextPokemon:
	call EmptyBattleTextbox
	call LoadTilemapToTempTilemap
; We don't need to be here if we're in a Trainer battle,
; as that decision is made for us.
	ld a, [wBattleMode]
	and a
	dec a
	ret nz

	ld hl, BattleText_UseNextMon
	call StdBattleTextbox
.loop
	lb bc, 1, 7
	call PlaceYesNoBox
	ld a, [wMenuCursorY]
	jr c, .pressed_b
	and a
	ret

.pressed_b
	ld a, [wMenuCursorY]
	cp $1 ; YES
	jr z, .loop
	ld hl, wPartyMon1Speed
	ld de, wEnemyMonSpeed
	jp TryToRunAwayFromBattle

ForcePlayerMonChoice:
	call EmptyBattleTextbox
	call LoadStandardMenuHeader
	call SetUpBattlePartyMenu
	call ForcePickPartyMonInBattle
	ld a, [wLinkMode]
	and a
	jr z, .skip_link
	ld a, BATTLEPLAYERACTION_USEITEM
	ld [wBattlePlayerAction], a
	call LinkBattleSendReceiveAction

.skip_link
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	call CheckMobileBattleError
	jr c, .enemy_fainted_mobile_error
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	jr nz, .send_out_pokemon

.enemy_fainted_mobile_error
	call ClearSprites
	call ClearBGPalettes
	call _LoadHPBar
	call _LoadStatusIcons
	call ExitMenu
	call LoadTilemapToTempTilemap
	call WaitBGMap
	call GetMemSGBLayout
	call SetDefaultBGPAndOBP
	xor a
	ld c, a
	ret

.send_out_pokemon
	call ClearSprites
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	call AddBattleParticipant
	call InitBattleMon
	call ResetPlayerStatLevels
	call ClearPalettes
	call DelayFrame
	call _LoadHPBar
	call _LoadStatusIcons
	call CloseWindow
	call GetMemSGBLayout
	call SetDefaultBGPAndOBP
	call SendOutMonText
	call NewBattleMonStatus
	call BreakAttraction
	call SendOutPlayerMon
	call EmptyBattleTextbox
	call LoadTilemapToTempTilemap
	call SetPlayerTurn
	call SpikesDamage
	call SwitchInEffects
	ld a, $1
	and a
	ld c, a
	ret

PlayerPartyMonEntrance:
	call PlayerPartyMonEntrance_NoSwitchInEffects
	jp SwitchInEffects

PlayerPartyMonEntrance_NoSwitchInEffects:
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	call AddBattleParticipant
	call InitBattleMon
	call ResetPlayerStatLevels
	call SendOutMonText
	call NewBattleMonStatus
	call BreakAttraction
	call SendOutPlayerMon
	call EmptyBattleTextbox
	call LoadTilemapToTempTilemap
	call SetPlayerTurn
	jp SpikesDamage

CheckMobileBattleError:
	ld a, [wLinkMode]
	cp LINK_MOBILE
	jr nz, .not_mobile ; It's not a mobile battle

	ld a, [wcd2b]
	and a
	jr z, .not_mobile

; We have a mobile battle and something else happened
	scf
	ret

.not_mobile
	xor a
	ret

IsMobileBattle:
	ld a, [wLinkMode]
	cp LINK_MOBILE
	ret

SetUpBattlePartyMenu:
	call ClearBGPalettes
SetUpBattlePartyMenu_Loop: ; switch to fullscreen menu?
	farcall LoadPartyMenuGFX
	farcall InitPartyMenuWithCancel
	farcall InitPartyMenuBGPal7
	farcall InitPartyMenuGFX
	ret

JumpToPartyMenuAndPrintText:
	farcall WritePartyMenuTilemap
	farcall PlacePartyMenuText
	call WaitBGMap
	call SetDefaultBGPAndOBP
	call DelayFrame
	ret

SelectBattleMon:
	call IsMobileBattle
	jr z, .mobile
	farcall PartyMenuSelect
	ret

.mobile
	farcall Mobile_PartyMenuSelect
	ret

PickPartyMonInBattle:
.loop
	ld a, PARTYMENUACTION_SWITCH ; Which PKMN?
	ld [wPartyMenuActionText], a
	call JumpToPartyMenuAndPrintText
	call SelectBattleMon
	ret c
	call CheckIfCurPartyMonIsFitToFight
	jr z, .loop
	xor a
	ret

SwitchMonAlreadyOut:
	ld hl, wCurBattleMon
	ld a, [wCurPartyMon]
	cp [hl]
	jr nz, .notout

	ld hl, BattleText_MonIsAlreadyOut
	call StdBattleTextbox
	scf
	ret

.notout
	xor a
	ret

ForcePickPartyMonInBattle:
; Can't back out.

.pick
	call PickPartyMonInBattle
	ret nc
	call CheckMobileBattleError
	ret c

	ld de, SFX_WRONG
	call PlaySFX
	call WaitSFX
	jr .pick

PickSwitchMonInBattle:
.pick
	call PickPartyMonInBattle
	ret c
	call SwitchMonAlreadyOut
	jr c, .pick
	xor a
	ret

ForcePickSwitchMonInBattle:
; Can't back out.

.pick
	call ForcePickPartyMonInBattle
	call CheckMobileBattleError
	ret c
	call SwitchMonAlreadyOut
	jr c, .pick

	xor a
	ret

LostBattle:
	ld a, 1
	ld [wBattleEnded], a

	ld a, [wLinkMode]
	and a
	jr nz, .LostLinkBattle

	ld a, [wInBattleTowerBattle]
	bit IN_BATTLE_TOWER_BATTLE_F, a
	jr nz, .battle_tower

	ld a, [wBattleMode]
	dec a ; wild?
	jr z, .no_loss_text

	ld hl, wLossTextPointer
	ld a, [hli]
	ld h, [hl]
	or h
	jr z, .no_loss_text

; Remove the enemy from the screen.
	hlcoord 0, 0
	lb bc, 8, 21
	call ClearBox
	call BattleWinSlideInEnemyTrainerFrontpic

	ld c, 40
	call DelayFrames

	ld a, [wDebugFlags]
	bit DEBUG_BATTLE_F, a
	jr nz, .skip_win_loss_text
	ld a, [wOtherTrainerID]
	cp FIELD_MON
	jr z, .skip_win_loss_text
	call PrintWinLossText
.skip_win_loss_text
	ret

.battle_tower
; Remove the enemy from the screen.
	hlcoord 0, 0
	lb bc, 8, 21
	call ClearBox
	call BattleWinSlideInEnemyTrainerFrontpic

	ld c, 40
	call DelayFrames

	call EmptyBattleTextbox
	ld c, BATTLETOWERTEXT_WIN_TEXT
	farcall BattleTowerText
	call WaitPressAorB_BlinkCursor
	call ClearTilemap
	call ClearBGPalettes
	ret

.no_loss_text
; Grayscale
	ld b, SCGB_BATTLE_GRAYSCALE
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	jr .end

.LostLinkBattle:
	call UpdateEnemyMonInParty
	call CheckEnemyTrainerDefeated
	jr nz, .not_tied
	ld hl, TiedAgainstText
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	add DRAW
	ld [wBattleResult], a
	jr .text

.not_tied
	ld hl, LostAgainstText
	call IsMobileBattle
	jr z, .mobile

.text
	call StdBattleTextbox

.end
	scf
	ret

.mobile
; Remove the enemy from the screen.
	hlcoord 0, 0
	lb bc, 8, 21
	call ClearBox
	call BattleWinSlideInEnemyTrainerFrontpic

	ld c, 40
	call DelayFrames

	ld c, $3 ; lost
	farcall Mobile_PrintOpponentBattleMessage
	scf
	ret

EnemyMonFaintedAnimation:
	hlcoord 12, 5
	decoord 12, 6
	jp MonFaintedAnimation

PlayerMonFaintedAnimation:
	hlcoord 1, 10
	decoord 1, 11
	jp MonFaintedAnimation

MonFaintedAnimation:
	ld a, [wJoypadDisable]
	push af
	set JOYPAD_DISABLE_MON_FAINT_F, a
	ld [wJoypadDisable], a

	ld b, 7

.OuterLoop:
	push bc
	push de
	push hl
	ld b, 6

.InnerLoop:
	push bc
	push hl
	push de
	ld bc, 7
	call CopyBytes
	pop de
	pop hl
	ld bc, -SCREEN_WIDTH
	add hl, bc
	push hl
	ld h, d
	ld l, e
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	pop bc
	dec b
	jr nz, .InnerLoop

	ld bc, 20
	add hl, bc
	ld de, .Spaces
	call PlaceString
	ld c, 2
	call DelayFrames
	pop hl
	pop de
	pop bc
	dec b
	jr nz, .OuterLoop

	pop af
	ld [wJoypadDisable], a
	ret

.Spaces:
	db "       @"

SlideBattlePicOut:
	ldh [hMapObjectIndex], a
	ld c, a
.loop
	push bc
	push hl
	ld b, $7
.loop2
	push hl
	call .DoFrame
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .loop2
	ld c, 2
	call DelayFrames
	pop hl
	pop bc
	dec c
	jr nz, .loop
	ret

.DoFrame:
	ldh a, [hMapObjectIndex]
	ld c, a
	cp $8
	jr nz, .back
.forward
	ld a, [hli]
	ld [hld], a
	dec hl
	dec c
	jr nz, .forward
	ret

.back
	ld a, [hld]
	ld [hli], a
	inc hl
	dec c
	jr nz, .back
	ret

ForceEnemySwitch:
	call ResetEnemyBattleVars
	ld a, [wEnemySwitchMonIndex]
	dec a
	ld b, a
	call LoadEnemyMonToSwitchTo
	call ClearEnemyMonBox
	call NewEnemyMonStatus
	call ResetEnemyStatLevels
	call ShowSetEnemyMonAndSendOutAnimation
	call BreakAttraction
	call ResetBattleParticipants
	ret

EnemySwitch:
	call CheckWhetherToAskSwitch
	jr nc, EnemySwitch_SetMode
	; Shift Mode
	call ResetEnemyBattleVars
	call CheckWhetherSwitchmonIsPredetermined
	jr c, .skip
	call FindMonInOTPartyToSwitchIntoBattle
.skip
	; 'b' contains the PartyNr of the mon the AI will switch to
	; DevNote - Bug - there may be an issue here where stat effects of para/burn are lost on enemy switch
	call LoadEnemyMonToSwitchTo
	call OfferSwitch
	push af
	call ClearEnemyMonBox

	; Skip ShowBattleTextEnemySentOut text when minimum battle text is on.
	call CheckIfFastBattlesIsOn
	jr nz, .skip2
	call ShowBattleTextEnemySentOut
.skip2

	call ShowSetEnemyMonAndSendOutAnimation
	pop af
	ret c
	; If we're here, then we're switching too
	xor a
	ld [wBattleParticipantsNotFainted], a
	ld [wBattleParticipantsIncludingFainted], a
	ld [wBattlePlayerAction], a
	inc a
	ld [wEnemyIsSwitching], a
	call LoadTilemapToTempTilemap
	jp PlayerSwitch

EnemySwitch_SetMode:
	call ResetEnemyBattleVars
	call CheckWhetherSwitchmonIsPredetermined
	jr c, .skip
	call FindMonInOTPartyToSwitchIntoBattle
.skip
	; 'b' contains the PartyNr of the mon the AI will switch to
	call LoadEnemyMonToSwitchTo
	ld a, 1
	ld [wEnemyIsSwitching], a
	call ClearEnemyMonBox

	; Skip ShowBattleTextEnemySentOut text when minimum battle text is on.
	call CheckIfFastBattlesIsOn
	jr nz, .send_out_animation

	call ShowBattleTextEnemySentOut
.send_out_animation:
	jp ShowSetEnemyMonAndSendOutAnimation

CheckWhetherSwitchmonIsPredetermined:
; returns the enemy switchmon index in b, or
; returns carry if the index is not yet determined.
	ld a, [wLinkMode]
	and a
	jr z, .not_linked

	ld a, [wBattleAction]
	sub BATTLEACTION_SWITCH1
	ld b, a
	jr .return_carry

.not_linked
	ld a, [wEnemySwitchMonIndex]
	and a
	jr z, .check_wBattleHasJustStarted

	dec a
	ld b, a
	jr .return_carry

.check_wBattleHasJustStarted
	ld a, [wBattleHasJustStarted]
	and a
	ld b, 0
	jr nz, .return_carry

	and a
	ret

.return_carry
	scf
	ret

ResetEnemyBattleVars:
; and draw empty Textbox
	xor a
	ld [wLastPlayerCounterMove], a
	ld [wLastEnemyCounterMove], a
	ld [wLastEnemyMove], a
	ld [wCurEnemyMove], a
	dec a
	ld [wEnemyItemState], a
	xor a
	ld [wPlayerWrapCount], a
	hlcoord 18, 0
	ld a, 8
	call SlideBattlePicOut
	call EmptyBattleTextbox
	jp LoadStandardMenuHeader

ResetBattleParticipants:
	xor a
	ld [wBattleParticipantsNotFainted], a
	ld [wBattleParticipantsIncludingFainted], a
AddBattleParticipant:
	ld a, [wCurBattleMon]
	ld c, a
	ld hl, wBattleParticipantsNotFainted
	ld b, SET_FLAG
	push bc
	predef SmallFarFlagAction
	pop bc
	ld hl, wBattleParticipantsIncludingFainted
	predef_jump SmallFarFlagAction

; DevNote - switch - logic for picking switch in
FindMonInOTPartyToSwitchIntoBattle:
	ld b, -1
	ld a, %000001
	ld [wEnemyEffectivenessVsPlayerMons], a
	ld [wPlayerEffectivenessVsEnemyMons], a
.loop ; this loops through enemy pokemon
	ld hl, wEnemyEffectivenessVsPlayerMons
	sla [hl]
	inc hl ; wPlayerEffectivenessVsEnemyMons
	sla [hl]
	inc b ; b is the index of the current poke in loop

	ld a, [wOTPartyCount]
	cp b ; if b is equal to partyCount we have done all pokes
	jp z, ScoreMonTypeMatchups ; get final scores if finished all pokes

	ld a, [wCurOTMon]
	cp b
	jr z, .discourage ; don't switch to the poke already out

	ld hl, wOTPartyMon1HP
	push bc
	ld a, b
	call GetPartyLocation
	ld a, [hli]
	ld c, a
	ld a, [hl]
	or c
	pop bc
	jr z, .discourage

	ld hl, wOTPartyMon1Status
	push bc
	ld a, b
	call GetPartyLocation
	ld a, [hl]
	and 1 << FRZ | SLP
	pop bc
	jr nz, .discourage ; DevNote - discourage switch to a SLP or FRZ mon

	call LookUpTheEffectivenessOfEveryEnemyMove ; DevNote - switch - does the current AI mon have a SE move on the player
	call AreThePlayerMonMovesEffectiveAgainstOTMon ; DevNote - switch - Does the player have a SE move on the current AI mon
	jr .loop
.discourage
	ld hl, wPlayerEffectivenessVsEnemyMons
	set 0, [hl]
	jr .loop

LookUpTheEffectivenessOfEveryEnemyMove:
	push bc
	ld hl, wOTPartyMon1Moves
	ld a, b ; b is index of current enemy mon in the loop, now in a
	call GetPartyLocation ; increments hl so we have the current enemy mon moves
	pop bc
	ld e, NUM_MOVES + 1
.loop
	dec e
	jr z, .done ; done when we are out of moves
	ld a, [hli] ; a is the current move
	and a
	jr z, .done
	push hl
	push de
	push bc
	dec a
	ld hl, Moves
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld de, wEnemyMoveStruct
	ld a, BANK(Moves)
	call FarCopyBytes
	call SetEnemyTurn
	callfar BattleCheckTypeMatchup
	pop bc
	pop de
	pop hl
	ld a, [wTypeMatchup]
	cp EFFECTIVE + 1
	jr c, .loop
	ld hl, wEnemyEffectivenessVsPlayerMons
	set 0, [hl]
	ret
.done
	ret

AreThePlayerMonMovesEffectiveAgainstOTMon:
    ld a, [wOtherTrainerClass]
    cp LORD_OAK
    jr nz, .notLordOak
    ret
.notLordOak
; Calculates the effectiveness of the types of the PlayerMon
; against the OTMon
	push bc
	ld hl, wOTPartyCount ; how many enemy mon are there
	ld a, b ; a is now current enemy poke index
	inc a
	ld c, a ; c is index of the next enemy mon
	ld b, 0
	add hl, bc ; increment hl to to current enemy mon in the loop
	ld a, [hl] ; a is the current enemy mon
	push af
	dec a
	ld hl, BaseData + BASE_TYPES
	ld bc, BASE_DATA_SIZE
	call AddNTimes ; increment hl to the current enemy mon type
	ld de, wEnemyMonType
	ld bc, BASE_CATCH_RATE - BASE_TYPES
	ld a, BANK(BaseData)
	call FarCopyBytes ; at this point wEnemyMonType contains both enemy types in de
	pop af
	ld c, a
    ld hl, wBattleMonMoves ; load player moves
	ld e, NUM_MOVES + 1 ; didn't have much choice but to override e
.checkmove
	dec e ; e is num moves on 1st pass
	jr z, .done ; if b is 0 return we are done
	ld a, [hl] ; load the move
	and a
	jr z, .done ; return if no move
	inc hl ; increment to next move
	push hl
	push de
	push bc
	dec a
	ld hl, Moves
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld de, wPlayerMoveStruct
	ld a, BANK(Moves)
	call FarCopyBytes
	call SetPlayerTurn
	pop bc
	ld hl, wEnemyMonType1
	newfarcall BattleCheckTypeMatchupForSpecies
	pop de
	pop hl
	ld a, [wTypeMatchup]
	cp EFFECTIVE + 1
	jr nc, .super_effective
	jr .checkmove
.super_effective ; here the current enemy mon is discouraged due to being weak to player type
	pop bc
	ld hl, wEnemyEffectivenessVsPlayerMons
	bit 0, [hl]
	jr nz, .reset
	inc hl ; wPlayerEffectivenessVsEnemyMons
	set 0, [hl]
	ret
.reset
	res 0, [hl]
	ret
.done
	pop bc
	ret

; DevNote - switch - score type matchups for switch
ScoreMonTypeMatchups:
.loop1
	ld hl, wEnemyEffectivenessVsPlayerMons
	sla [hl]
	inc hl ; wPlayerEffectivenessVsEnemyMons
	sla [hl]
	jr nc, .loop1
	ld a, [wOTPartyCount]
	ld b, a
	ld c, [hl]
.loop2
	sla c
	jr nc, .okay
	dec b
	jr z, .loop5
	jr .loop2

.okay
	ld a, [wEnemyEffectivenessVsPlayerMons]
	and a
	jr z, .okay2
	ld b, -1
	ld c, a
.loop3
	inc b
	sla c
	jr nc, .loop3
	jr .quit

.okay2
	ld b, -1
	ld a, [wPlayerEffectivenessVsEnemyMons]
	ld c, a
.loop4
	inc b
	sla c
	jr c, .loop4
	jr .quit

.loop5
    call FindRandomMonForSwitch
.quit
	ret

FindRandomMonForSwitch:
.randLoop
	ld a, [wOTPartyCount]
	ld b, a
	call BattleRandom
	and $7
	cp b
	jr nc, .randLoop
	ld b, a
	ld a, [wCurOTMon]
	cp b
	jr z, .randLoop
	ld hl, wOTPartyMon1HP
	push bc
	ld a, b
	call GetPartyLocation
	pop bc
	ld a, [hli]
	ld c, a
	ld a, [hl]
	or c
	jr z, .randLoop
	ret

LoadEnemyMonToSwitchTo:
	; 'b' contains the PartyNr of the mon the AI will switch to
	ld a, [wCurOTMon]
	cp b
	jr z, .resample
	ld hl, wOTPartyMon1HP
	push bc
	ld a, b
	call GetPartyLocation
	pop bc
	ld a, [hli]
	ld c, a
	ld a, [hl]
	or c
	jr z, .resample
	jr LoadSelectedEnemyMon
.resample
    call FindRandomMonForSwitch
LoadSelectedEnemyMon:
	ld a, b
	ld [wCurPartyMon], a
	ld hl, wOTPartyMon1Level
	call GetPartyLocation
	ld a, [hl]
	ld [wCurPartyLevel], a
	ld a, [wCurPartyMon]
	inc a
	ld hl, wOTPartyCount
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld [wTempEnemyMonSpecies], a
	ld [wCurPartySpecies], a
	call LoadEnemyMon

	call GetNativeEnemySpecies
	cp UNOWN
	jr nz, .skip_unown
	ld a, [wFirstUnownSeen]
	and a
	jr nz, .skip_unown
	ld hl, wEnemyMonDVs
	predef GetUnownLetter
	ld a, [wUnownLetter]
	ld [wFirstUnownSeen], a
.skip_unown

	ld hl, wEnemyMonHP
	ld a, [hli]
	ld [wEnemyHPAtTimeOfPlayerSwitch], a
	ld a, [hl]
	ld [wEnemyHPAtTimeOfPlayerSwitch + 1], a
	ret

CheckWhetherToAskSwitch:
	ld a, [wBattleHasJustStarted]
	dec a
	jp z, .return_nc
	ld a, [wPartyCount]
	dec a
	jp z, .return_nc
	ld a, [wLinkMode]
	and a
	jp nz, .return_nc

	ld a, [wEnemyIsSwitching]
	and a
	jp nz, .return_nc

	ld a, [wOptions]
	bit BATTLE_SHIFT, a
	jr nz, .return_nc
	call GetBattleDifficultyMode
	cp DIFFICULTY_EASY
	jr nz, .check_standard_restrictions
	ld a, [wBattleType]
	cp BATTLETYPE_SUPER_BOSS_BATTLE
	jr z, .return_nc
	cp BATTLETYPE_BATTLE_FRONTIER
	jr z, .return_nc
	jr .check_active_mon

.check_standard_restrictions
	ld a, [wDifficulty]
	cp DIFFICULTY_HARD
	jr z, .return_nc
	ld a, [wOtherTrainerClass]
	cp SOLDIER
	jr z, .return_nc
	ld a, [wBattleType]
    cp BATTLETYPE_SETNOITEMS
    jr z, .return_nc
    cp BATTLETYPE_BOSS_BATTLE
    jr z, .return_nc
    cp BATTLETYPE_SUPER_BOSS_BATTLE
    jr z, .return_nc
    cp BATTLETYPE_REMATCH
    jr z, .return_nc
    cp BATTLETYPE_BATTLE_FRONTIER
    jr z, .return_nc

.check_active_mon
	ld a, [wCurPartyMon]
	push af
	ld a, [wCurBattleMon]
	ld [wCurPartyMon], a
	farcall CheckCurPartyMonFainted
	pop bc
	ld a, b
	ld [wCurPartyMon], a
	jr c, .return_nc
	scf
	ret

.return_nc
	and a
	ret

GetBattleDifficultyMode:
	ld a, [wDifficulty]
	ret

OfferSwitch:
	ld a, [wCurPartyMon]
	push af
	callfar Battle_GetTrainerName
	ld a, [wEnemyMonSpeciesHigh]
	and a
	ld a, [wEnemyMonSpecies]
	jr nz, .expanded_name
	ld [wNamedObjectIndex], a
	call GetPokemonName
	jr .got_name
.expanded_name
	newfarcall GetExtendedSpeciesName
.got_name
	ld hl, wStringBuffer1
	ld de, wStringBuffer2
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	ld hl, BattleText_EnemyIsAboutToUseWillPlayerChangeMon
	call StdBattleTextbox
	lb bc, 1, 7
	call PlaceYesNoBox
	ld a, [wMenuCursorY]
	dec a
	jr nz, .said_no
	call SetUpBattlePartyMenu
	call PickSwitchMonInBattle
	jr c, .canceled_switch
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	call ClearPalettes
	call DelayFrame
	call _LoadHPBar
	call _LoadStatusIcons
    call GetBattleMonBackpic
	call WaitBGMap
	pop af
	ld [wCurPartyMon], a
	xor a
	ld [wCurEnemyMove], a
	ld [wCurPlayerMove], a
	and a
	ret

.canceled_switch
	call ClearPalettes
	call DelayFrame
	call _LoadHPBar
	call _LoadStatusIcons
    call GetBattleMonBackpic
	call WaitBGMap

.said_no
	pop af
	ld [wCurPartyMon], a
	scf
	ret

ClearEnemyMonBox:
	xor a
	ldh [hBGMapMode], a
	call ExitMenu
	call ClearSprites
	hlcoord 1, 0
	lb bc, 4, 10
	call ClearBox
	call WaitBGMap
	jp FinishBattleAnim

ShowBattleTextEnemySentOut:
	callfar Battle_GetTrainerName
	ld hl, BattleText_EnemySentOut
	call StdBattleTextbox
	jp WaitBGMap

ShowSetEnemyMonAndSendOutAnimation:
	ld a, [wTempEnemyMonSpecies]
	ld [wCurPartySpecies], a
	newfarcall GetEnemyMonBaseData
	ld a, OTPARTYMON
	ld [wMonType], a
	predef CopyMonToTempMon
	call GetEnemyMonFrontpic

	xor a
	ld [wBattleAfterAnim], a
	ld [wBattleAnimParam], a
	call SetEnemyTurn
	ld de, ANIM_SEND_OUT_MON
	call Call_PlayBattleAnim

	call BattleCheckEnemyShininess
	jr nc, .not_shiny

	ld a, 1 ; shiny anim
	ld [wBattleAnimParam], a
	ld de, ANIM_SEND_OUT_MON
	call Call_PlayBattleAnim

.not_shiny
	ld bc, wTempMonSpecies
	farcall CheckFaintedFrzSlp
	jr c, .skip_cry
	call CheckIfFastBattlesIsOn
	jr nz, .skip_cry

	ld a, $f
	ld [wCryTracks], a
	newfarcall PlayEnemyBattleCry

.skip_cry
	call UpdateEnemyHUD
	ld a, $1
	ldh [hBGMapMode], a
	ret

NewEnemyMonStatus:
	xor a
	ld [wLastPlayerCounterMove], a
	ld [wLastEnemyCounterMove], a
	ld [wLastEnemyMove], a
	ld hl, wEnemySubStatus1
rept 4
	ld [hli], a
endr
	ld [hl], a
	ld [wEnemyDisableCount], a
	ld [wEnemyProtectCount], a
	ld [wEnemyDisabledMove], a
	ld [wEnemyMinimized], a
	ld [wPlayerWrapCount], a
	ld [wEnemyWrapCount], a
	ld [wEnemyTurnsTaken], a
    ld [wEnemyTauntCount], a
	ld hl, wPlayerSubStatus5
	res SUBSTATUS_CANT_RUN, [hl]
	ld hl, wEnemyMonStatus
	ld de, wEnemySubStatus5
	ld bc, wEnemyToxicCount
	call RestorePersistedToxicSubstatus
	ret

ResetEnemyStatLevels:
	ld a, BASE_STAT_LEVEL
	ld b, NUM_LEVEL_STATS
	ld hl, wEnemyStatLevels
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	ret

CheckPlayerPartyForFitMon:
; Has the player any mon in his Party that can fight?
	ld a, [wPartyCount]
	ld e, a
	xor a
	ld hl, wPartyMon1HP
	ld bc, PARTYMON_STRUCT_LENGTH - 1
.loop
	or [hl]
	inc hl ; + 1
	or [hl]
	add hl, bc
	dec e
	jr nz, .loop
	ld d, a
	ret

CheckIfCurPartyMonIsFitToFight:
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1HP
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	ret nz

	ld a, [wBattleHasJustStarted]
	and a
	jr nz, .finish_fail
	ld hl, wPartySpecies
	ld a, [wCurPartyMon]
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	cp EGG
	ld hl, BattleText_AnEGGCantBattle
	jr z, .print_textbox

	ld hl, BattleText_TheresNoWillToBattle

.print_textbox
	call StdBattleTextbox

.finish_fail
	xor a
	ret

InitBattleMon:
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld de, wBattleMonSpecies
	ld bc, MON_OT_ID
	call CopyBytes
	ld bc, MON_DVS - MON_OT_ID
	add hl, bc
	ld de, wBattleMonDVs
	ld bc, MON_POKERUS - MON_DVS
	call CopyBytes
	inc hl
	inc hl
	inc hl
	ld de, wBattleMonLevel
	ld bc, PARTYMON_STRUCT_LENGTH - MON_LEVEL
	call CopyBytes
	ld a, [wBattleMonSpecies]
	ld [wTempBattleMonSpecies], a
	ld [wCurPartySpecies], a
	ld a, [wBattleMonSpeciesHigh]
	ld [wTempBattleMonSpeciesHigh], a
	newfarcall GetBattleMonBaseData
	ld a, [wBaseType1]
	ld [wBattleMonType1], a
	ld a, [wBaseType2]
	ld [wBattleMonType2], a
	ld hl, wPartyMonNicknames
	ld a, [wCurBattleMon]
	call SkipNames
	ld de, wBattleMonNickname
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	ld hl, wBattleMonAttack
	ld de, wPlayerStats
	ld bc, PARTYMON_STRUCT_LENGTH - MON_ATK
	call CopyBytes
	call ApplyStatusEffectOnPlayerStats
	ret

BattleCheckPlayerShininess:
	call GetPartyMonDVs
	jr BattleCheckShininess

BattleCheckEnemyShininess:
; DevNote - Lord Oaks Pokemon are shiny regardless of stats
	ld a, [wLinkMode]
	and a
	jr nz, .normal

    ld a, [wOtherTrainerClass]
    cp LORD_OAK
    jr nz, .normal
    scf
    ret
.normal
	call GetEnemyMonDVs

BattleCheckShininess:
	ld b, h
	ld c, l
	callfar CheckShininess
	ret

GetPartyMonDVs:
	ld hl, wBattleMonDVs
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	ret z
	ld hl, wPartyMon1DVs
	ld a, [wCurBattleMon]
	jp GetPartyLocation

GetEnemyMonDVs:
	ld hl, wEnemyMonDVs
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	ret z
	ld hl, wEnemyBackupDVs
	ld a, [wBattleMode]
	dec a
	ret z
	ld hl, wOTPartyMon1DVs
	ld a, [wCurOTMon]
	jp GetPartyLocation

ResetPlayerStatLevels:
	ld a, BASE_STAT_LEVEL
	ld b, NUM_LEVEL_STATS
	ld hl, wPlayerStatLevels
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	ret

InitEnemyMon:
	newfarcall CopyEnemyPartyBattleFields
	newfarcall GetEnemyMonBaseData
	ld hl, wOTPartyMonNicknames
	ld a, [wCurPartyMon]
	call SkipNames
	ld de, wEnemyMonNickname
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	ld hl, wEnemyMonAttack
	ld de, wEnemyStats
	ld bc, PARTYMON_STRUCT_LENGTH - MON_ATK
	call CopyBytes
	call ApplyStatusEffectOnEnemyStats
	ld hl, wBaseType1
	ld de, wEnemyMonType1
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	; The enemy mon's base Sp. Def isn't needed since its base
	; Sp. Atk is also used to calculate Sp. Def stat experience.
	ld hl, wBaseStats
	ld de, wEnemyMonBaseStats
	ld b, NUM_STATS - 1
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .loop
	ld a, [wCurPartyMon]
	ld [wCurOTMon], a
	ret

SwitchPlayerMon:
	call ClearSprites
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	call AddBattleParticipant
	call InitBattleMon
	call ResetPlayerStatLevels
	call NewBattleMonStatus
	call BreakAttraction
	call SendOutPlayerMon
	call EmptyBattleTextbox
	call LoadTilemapToTempTilemap
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	ret

SendOutPlayerMon:
	ld hl, wBattleMonDVs
	predef GetUnownLetter
	hlcoord 1, 5
	ld b, 7
	ld c, 8
	call ClearBox
	call WaitBGMap
	xor a
	ldh [hBGMapMode], a
	call GetBattleMonBackpic
	xor a
	ldh [hGraphicStartTile], a
	ld [wBattleMenuCursorPosition], a
	ld [wCurMoveNum], a
	ld [wTypeModifier], a
	ld [wPlayerMoveStruct + MOVE_ANIM], a
	ld [wLastPlayerCounterMove], a
	ld [wLastEnemyCounterMove], a
	ld [wLastPlayerMove], a
	callfar CheckAmuletCoin
	call FinishBattleAnim
	xor a
	ld [wEnemyWrapCount], a
	call SetPlayerTurn
	xor a
	ld [wBattleAfterAnim], a
	ld [wBattleAnimParam], a
	ld de, ANIM_SEND_OUT_MON
	call Call_PlayBattleAnim
	call BattleCheckPlayerShininess
	jr nc, .not_shiny
	ld a, 1
	ld [wBattleAnimParam], a
	ld de, ANIM_SEND_OUT_MON
	call Call_PlayBattleAnim

.not_shiny
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld b, h
	ld c, l
	farcall CheckFaintedFrzSlp
	jr c, .statused
	call CheckIfFastBattlesIsOn
	jr nz, .statused
	ld a, $f0
	ld [wCryTracks], a
	ld a, [wTempBattleMonSpeciesHigh]
	and a
	jr z, .native_cry
	ld a, [wTempBattleMonSpecies]
	newfarcall PlayExtendedSpeciesCry
	jr .statused
.native_cry
	ld a, [wCurPartySpecies]
	call PlayStereoCry

.statused
	call UpdatePlayerHUD
	ld a, $1
	ldh [hBGMapMode], a
	ret

NewBattleMonStatus:
	xor a
	ld [wEnemyFirstKOMove], a
	ld [wLastPlayerCounterMove], a
	ld [wLastEnemyCounterMove], a
	ld [wLastPlayerMove], a
	ld hl, wPlayerSubStatus1
rept 4
	ld [hli], a
endr
	ld [hl], a
	ld hl, wPlayerUsedMoves
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld [wPlayerDisableCount], a
	ld [wPlayerProtectCount], a
	ld [wDisabledMove], a
	ld [wPlayerMinimized], a
	ld [wEnemyWrapCount], a
	ld [wPlayerWrapCount], a
	ld [wPlayerTurnsTaken], a
	ld [wPlayerTauntCount], a
	ld hl, wEnemySubStatus5
	res SUBSTATUS_CANT_RUN, [hl]
	ld hl, wBattleMonStatus
	ld de, wPlayerSubStatus5
	ld bc, wPlayerToxicCount
	call RestorePersistedToxicSubstatus
	ret

RestorePersistedToxicSubstatus:
	; hl = active mon status byte, de = side's substatus5, bc = toxic counter.
	ld a, [hl]
	bit PSN, a
	ret z
	bit MON_TOXIC_F, [hl]
	ret z
	ld h, d
	ld l, e
	set SUBSTATUS_TOXIC, [hl]
	xor a
	ld [bc], a
	ret

BreakAttraction:
	ld hl, wPlayerSubStatus1
	res SUBSTATUS_IN_LOVE, [hl]
	ld hl, wEnemySubStatus1
	res SUBSTATUS_IN_LOVE, [hl]
	ret

SpikesDamage:
	ld a, [wBattleHasJustStarted]
	and a
	ret nz

	callfar GetUserItem
	ld a, b
	cp HELD_HEAVY_BOOTS
	ret z

    call ClearFailures

	ld hl, wPlayerScreens
	ld de, wBattleMonType
	ld bc, UpdatePlayerHUD
	ldh a, [hBattleTurn]
	and a
	ld a, [wBattleMonSpecies]
	jr z, .ok
	ld hl, wEnemyScreens
	ld de, wEnemyMonType
	ld bc, UpdateEnemyHUD
	ld a, [wEnemyMonSpecies]
.ok
	call .Spikes
	call .StealthRock
	call .ToxicSpikes
	jp .StickyWeb

.Spikes
	bit SCREENS_SPIKES, [hl]
	ret z

	; Flying-types aren't affected by Spikes.
	ld a, [de]
	cp FLYING
	ret z
	inc de
	ld a, [de]
	dec de
	cp FLYING
	ret z

    push hl
    push de
	push bc
	ldh a, [hBattleTurn]
	newfarcall GetBattleSpecies
	newfarcall HasSpikesImmunity
	pop bc
	pop de
	pop hl
	ret c

	push bc
	push hl
	push de

	call CheckIfFastBattlesIsOn
	jr nz, .skipSpikesText

	ld hl, BattleText_UserHurtBySpikes ; "hurt by SPIKES!"
	call StdBattleTextbox
.skipSpikesText

	call GetMaxHP
	newfarcall DivideHPByEight
	call SubtractHPFromTarget
	call WaitBGMap
	jp .pop

.StealthRock
	bit SCREENS_STEALTH_ROCK, [hl]
	ret z

	call BattleUserHasMagicGuard
	ret c

	push bc
	push hl
	push de

	call CheckIfFastBattlesIsOn
	jr nz, .skipStealthRockText

	ld hl, BattleText_UserHurtByStealthRock
	call StdBattleTextbox

.skipStealthRockText

    pop de
    ld h, d
	ld l, e
	callfar CheckStealthRockTypeMatchup
	push de
	call GetMaxHP
	newfarcall GetStealthRockHazardHP
	call SubtractHPFromTarget
	call WaitBGMap
	jp .pop

.levitates
	push bc
	ld b, GROUND
	ldh a, [hBattleTurn]
	newfarcall BattleSideHasTypeAbilityImmunity
	pop bc
	ret

.ToxicSpikes:

; End if there aren't Toxic Spikes down.
	bit SCREENS_TOXIC_SPIKES, [hl]
	ret z

	call .levitates
	ret c

; Toxic Spikes can't poison a Flying-, Steel-, or Poison-type
	ld a, [de]
	cp FLYING
	ret z
	cp STEEL
	ret z
	cp POISON
	jr z, .AbsorbToxicSpikes
	inc de
	ld a, [de]
	dec de
	cp FLYING
	ret z
	cp STEEL
	ret z
	cp POISON
	jr z, .AbsorbToxicSpikes

	push bc
	push hl
	push de

; Toxic Spikes can't poison a Safeguarded target
	call CheckSafeguardOwnSide
	jp nz, .pop

; Toxic Spikes can't poison a status immune Pokemon
    call GetCurrentMonCore
    cp ARCEUS
    jp z, .pop
    cp SYLVEON
    jp z, .pop

; Toxic Spikes can't poison a Pokemon that already has a status condition
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	and a
	jp nz, .pop

; Apply Toxic poison and persist that this poison should stay toxic on later switch-ins.
	set PSN, [hl]
	set MON_TOXIC_F, [hl]
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	set SUBSTATUS_TOXIC, [hl]
	ld de, wPlayerToxicCount
	ldh a, [hBattleTurn]
	and a
	jr z, .gotToxicCounter
	ld de, wEnemyToxicCount
.gotToxicCounter
	xor a
	ld [de], a
	ld de, ANIM_PSN
	call Call_PlayBattleAnim
	call RefreshBattleHuds

	call CheckIfFastBattlesIsOn
	jr nz, .skipToxicSpikesText

	ld hl, BadlyPoisonedText
	call SwitchTurnCore
	call StdBattleTextbox
	call SwitchTurnCore

.skipToxicSpikesText
	jr .pop

.AbsorbToxicSpikes:
; Poison/Flying Pokemon won't absorb toxic spikes
	inc de
	ld a, [de]
	dec de
	cp FLYING
	ret z

	push bc
	push hl
	push de

	res SCREENS_TOXIC_SPIKES, [hl]
	ld hl, AbsorbedToxicSpikesText
	call StdBattleTextbox
	jr .pop

.StickyWeb:

; End if there isn't a Sticky Web down.
	bit SCREENS_STICKY_WEB, [hl]
	ret z

	call .levitates
	ret c

; Flying-types aren't affected by Sticky Web.
	ld a, [de]
	cp FLYING
	ret z
	inc de
	ld a, [de]
	dec de
	cp FLYING
	ret z

	push bc
	push hl
	push de

	call SwitchTurnCore
	ld de, ANIM_ENEMY_STAT_DOWN
	call HasUserFainted
	jr nz, .play_stat_down
	ld de, ANIM_STAT_DOWN_TARGET_ONLY
.play_stat_down
	call Call_PlayBattleAnim
	farcall BattleCommand_SpeedDown
	farcall BattleCommand_StatDownMessage
	call SwitchTurnCore

.pop
    pop de
	pop hl
	pop bc
	ret

FieldWeather:
; is weather already set up
    ld a, [wBattleWeather]
	cp WEATHER_NONE
	jr nz, .doWeather
	newfarcall IsBattleWeatherProtected
	ret c

; set weather and count to 255 turns
    ld a, 255
	ld [wWeatherCount], a
	ld a, [wFieldWeather]
    ld [wBattleWeather], a
.doWeather
    cp WEATHER_RAIN
    jr z, .rain
    cp WEATHER_SUN
    jr z, .sun
    cp WEATHER_SANDSTORM
    jr z, .sand
    cp WEATHER_HAIL
    jr z, .hail
    ret

.sand
	ld de, ANIM_IN_SANDSTORM
	call Call_PlayBattleAnim
	ld hl, SandstormBrewedText
	jp StdBattleTextbox
.rain
	ld de, RAIN_DANCE
	call Call_PlayBattleAnim
	ld hl, DownpourText
	jp StdBattleTextbox
.sun
; Match Drought-style switch-in sun: force the battle colors to day.
    ld a, 0
	ld [wBattleTimeOfDay], a
	farcall _CGB_BattleColors
	ld de, SUNNY_DAY
	call Call_PlayBattleAnim
	ld hl, SunGotBrightText
	jp StdBattleTextbox
.hail
	ld de, HAIL
	call Call_PlayBattleAnim
	ld hl, ItStartedToHailText
	jp StdBattleTextbox

; DevNote - function for Pokemon with effects on switching in
SwitchInEffects:
    call ClearFailures

	farcall BattleCommand_FlameOrb

	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_species
	newfarcall GetPlayerSpecies
	jr .check_expanded
.enemy_species
	newfarcall GetEnemySpecies
.check_expanded
	bit 0, b
	jp nz, .expanded_switch
    call GetCurrentMonCore
	ld c, a
	ld de, 1
; DevNote - abilities that activate on switching in
    cp DITTO
    jp z, .imposter

    cp KYOGRE
    jp z, .rain
    cp POLITOED
    jp z, .politoed

    cp GROUDON
    jp z, .sun
    cp CHARIZARD
    jp z, .sun

    cp TYRANITAR
    jp z,  .sand
    cp GLISCOR
    jp z, .sand

    cp RAYQUAZA
    jp z, .clearField
    cp VAPOREON
    jp z, .clearField

    cp ABOMASNOW
    jp z, .abomasnow
    cp ARTICUNO
    jp z, .hail

    ld a, c
    cp UMBREON
    jp z, .umbreon
    cp DARKRAI
    jp z, .darkrai
	ld a, c
	ld hl, .TauntMons
	call IsInArray
	jp c, .taunt

	ld a, c
	ld hl, .SpecialAttackUpMons
	call IsInArray
	jp c, .spAtkUp

	ld a, c
	ld hl, .DefenseUpMons
	call IsInArray
	jp c, .defUp

	ld a, c
    cp MIMIKYU
    jp z, .subSwitch

	ld a, c
    cp SCOLIPEDE
    jp z, .scolipede
	ld a, c
	ld hl, .SpeedUpMons
	call IsInArray
	jp c, .spdUp

	ld a, c
	ld hl, .AttackUpMons
	call IsInArray
	jp c, .atkUp

	ld a, c
	newfarcall GetDefensiveSwitchInEffects
	and SWITCH_IN_ATTACK_DOWN | SWITCH_IN_SPECIAL_ATTACK_DOWN
	jp nz, .lowerOffenses

	ld a, c
    cp WEEZING
    jp z, .hazeSwitch
    cp ZYGARDE
    jp z, .hazeSwitch

	ld a, c
    cp AEGISLASH
    jp z, .defenseMode

	ld a, c
    cp CELEBI
    jp z, .celebi
    cp WHIMSICOTT
    jp z, .leechSeed

	ld a, c
	ld hl, .SpecialDefenseUpMons
	call IsInArray
	jp c, .spDefUp

	ld a, c
	ld hl, .EvasionUpMons
	call IsInArray
	jp c, .evasionUp

	ld a, c
    cp EEVEE
    jp z, .randomStatUp

	ld a, c
    cp SMEARGLE
    jp z, .smeargle

	ld a, c
	ld hl, .SpikesMons
	call IsInArray
	jp c, .spikes

	ld a, c
	ld hl, .StealthRockMons
	call IsInArray
	jp c, .stealthrock

	ld a, c
    cp NIDOQUEEN
    jp z, .toxicspikes
    cp TENTACRUEL
    jp z, .toxicspikes
    cp VICTREEBEL
    jp z, .toxicspikes

    cp REUNICLUS
    jp z, .trickroom

	ld a, c
	ld hl, .ScreenBreakMons
	call IsInArray
	jp c, .screenBreak

	ld a, c
	newfarcall GetDefensiveSwitchInEffects
	and SWITCH_IN_REFLECT | SWITCH_IN_LIGHT_SCREEN
	jr z, .noScreens
	cp SWITCH_IN_REFLECT
	jp z, .reflect
	cp SWITCH_IN_LIGHT_SCREEN
	jp z, .lightScreen
	jp .bothScreens
.noScreens

	ld a, c
	ld hl, .SafeguardMons
	call IsInArray
	jp c, .safeguard

	ld a, c
	ld hl, .NaturalCureMons
	call IsInArray
	jp c, .naturalCure
    ret

.TauntMons
	db SNEASLER, HAWLUCHA, DEINO, ZWEILOUS, HYDREIGON, -1

.SpecialAttackUpMons
	db GENESECT, RAICHU, HOUNDOOM, -1

.DefenseUpMons
	db SUICUNE, NOCTOWL, BLASTOISE, -1

.SpeedUpMons
	db RAIKOU, YANMA, YANMEGA, PONYTA, RAPIDASH, VENIPEDE, -1

.AttackUpMons
	db ENTEI, LUCARIO, KINGAMBIT, -1

.SpecialDefenseUpMons
	db CLEFABLE, SLOWPOKE, SLOWBRO, -1

.EvasionUpMons
	db SNEASEL, WEAVILE, ZUBAT, GOLBAT, CROBAT, -1

.SpikesMons
	db FERROTHORN, SKARMORY, STEELIX, -1

.StealthRockMons
	db DIALGA, NIDOKING, KLEAVOR, -1

.ScreenBreakMons
	db MEWTWO, DEOXYS, NOWN, -1

.SafeguardMons
	db MOLTRES, ESPEON, POLTEGEIST, PALKIA, -1

.NaturalCureMons
	db STARMIE, SCEPTILE, CHANSEY, BLISSEY, SHAYMIN, TOGEKISS, MEW, -1

.politoed
    farcall SpecialDefenseUpSwitch
    ; fallthrough
.rain
    farcall RainSwitch
    ret
.sun
    farcall SunSwitch
    ret
.sand
    farcall SandSwitch
    ret
.abomasnow
    farcall LeechSeedSwitch
    ; fallthrough
.hail
    farcall HailSwitch
    ret
.spikes
    farcall SpikesSwitch
    ret
.stealthrock
    farcall StealthRockSwitch
    ret
.scolipede
    farcall SpeedUpSwitch
    ; fallthrough
.toxicspikes
    farcall ToxicSpikesSwitch
    ret
.trickroom
    farcall TrickRoomSwitch
    ret
.bothScreens
    farcall ReflectSwitch
    farcall LightScreenSwitch
    ret
.screenBreak
    farcall ScreenBreakSwitch
    ret
.reflect
    farcall ReflectSwitch
    ret
.lightScreen
    farcall LightScreenSwitch
    ret
.expanded_switch
	ld a, c
	newfarcall GetExtendedSwitchEffects
	bit SWITCH_IN_SUBSTITUTE_F - 8, b
	jp nz, .subSwitch
	bit SWITCH_IN_PERISH_SONG_F - 8, b
	jr z, .stat_boosts
	newfarjp PerishSongSwitch
.stat_boosts
	bit SWITCH_IN_SPECIAL_DEFENSE_UP_F - 8, b
	jp nz, .spDefUp
	bit SWITCH_IN_SPECIAL_ATTACK_UP_F, a
	jp nz, .spAtkUp
	bit SWITCH_IN_SPEED_UP_F, a
	jp nz, .spdUp
	bit SWITCH_IN_STEALTH_ROCK_F, a
	jp nz, .stealthrock
	bit SWITCH_IN_TRICK_ROOM_F, a
	jp nz, .trickroom
	ld c, a
	and SWITCH_IN_ATTACK_DOWN | SWITCH_IN_SPECIAL_ATTACK_DOWN
	jp nz, .lowerOffenses
	ld a, c
	and SWITCH_IN_REFLECT | SWITCH_IN_LIGHT_SCREEN
	ret z
	cp SWITCH_IN_REFLECT
	jr z, .reflect
	cp SWITCH_IN_LIGHT_SCREEN
	jr z, .lightScreen
	jr .bothScreens
.safeguard
    farcall SafeguardSwitch
    ret
.imposter
    farcall TransformSwitch
    ret
.clearField
    newfarjp DefogSwitch
.umbreon
    farcall SpecialDefenseUpSwitch
    ; fallthrough
.taunt
    farcall TauntSwitch
    ret
.darkrai
    farcall TauntSwitch
    call ClearFailures
    jp .spAtkUp
.spAtkUp
    farcall SpecialAttackUpSwitch
	ret
.naturalCure
    farcall NaturalCureSwitch
    ret
.celebi
    farcall NaturalCureSwitch
    ; fallthrough
.leechSeed
    farcall LeechSeedSwitch
    ret
.spDefUp
    farcall SpecialDefenseUpSwitch
	ret
.defUp
    farcall DefenseUpSwitch
	ret
.spdUp
    farcall SpeedUpSwitch
	ret
.atkUp
    farcall AttackUpSwitch
	ret
.evasionUp
    farcall EvasionUpSwitch
	ret
.smeargle
    farcall SafeguardSwitch
    ; fallthrough
.randomStatUp
    call BattleRandom
    cp 43
    jr c, .atkUp
    cp 86
    jr c, .defUp
    cp 129
    jr c, .spAtkUp
    cp 172
    jr c, .spDefUp
    cp 215
    jr c, .spdUp
    cp 255
    jr c, .evasionUp
    ret
.lowerOffenses
	newfarjp DoublesLowerFoeStats
.hazeSwitch
    farcall HazeSwitch
	ret
.defenseMode
    farcall BattleCommand_DefenseUp2
    farcall BattleCommand_SpecialDefenseUp2
	ld hl, DefenseModeText
	jp StdBattleTextbox
    ret
.subSwitch
    farcall SubSwitch
    ret

GetSwitchInStatBoost:
	ld de, 1
	ld hl, SwitchInEffects.SpecialAttackUpMons
	call IsInArray
	ld a, SP_ATTACK
	ret c
	ld a, c
	ld hl, SwitchInEffects.DefenseUpMons
	call IsInArray
	ld a, DEFENSE
	ret c
	ld a, c
	ld hl, SwitchInEffects.SpeedUpMons
	call IsInArray
	ld a, SPEED
	ret c
	ld a, c
	ld hl, SwitchInEffects.AttackUpMons
	call IsInArray
	ld a, ATTACK
	ret c
	ld a, c
	ld hl, SwitchInEffects.SpecialDefenseUpMons
	call IsInArray
	ld a, SP_DEFENSE
	ret c
	ld a, c
	ld hl, SwitchInEffects.EvasionUpMons
	call IsInArray
	ld a, EVASION
	ret

;PursuitSwitch:
;	ld a, BATTLE_VARS_MOVE
;	call GetBattleVar
;	ld b, a
;	call GetMoveEffect
;	ld a, b
;	cp EFFECT_PURSUIT
;	jr nz, .done
;	ld a, [wCurBattleMon]
;	push af
;	ld hl, DoPlayerTurn
;	ldh a, [hBattleTurn]
;	and a
;	jr z, .do_turn
;	ld hl, DoEnemyTurn
;	ld a, [wLastPlayerMon]
;	ld [wCurBattleMon], a
;.do_turn
;	ld a, BANK(DoPlayerTurn) ; aka BANK(DoEnemyTurn)
;	rst FarCall
;	ld a, BATTLE_VARS_MOVE
;	call GetBattleVarAddr
;	ld a, $ff
;	ld [hl], a
;	pop af
;	ld [wCurBattleMon], a
;	ldh a, [hBattleTurn]
;	and a
;	jr z, .check_enemy_fainted
;	ld a, [wLastPlayerMon]
;	call UpdateBattleMon
;	ld hl, wBattleMonHP
;	ld a, [hli]
;	or [hl]
;	jr nz, .done
;	ld a, $f0
;	ld [wCryTracks], a
;	ld a, [wBattleMonSpecies]
;	call PlayStereoCry
;	ld a, [wLastPlayerMon]
;	ld c, a
;	ld hl, wBattleParticipantsNotFainted
;	ld b, RESET_FLAG
;	predef SmallFarFlagAction
;	call PlayerMonFaintedAnimation
;	ld hl, BattleText_MonFainted
;	jr .done_fainted
;.check_enemy_fainted
;	ld hl, wEnemyMonHP
;	ld a, [hli]
;	or [hl]
;	jr nz, .done
;	ld de, SFX_KINESIS
;	call PlaySFX
;	call WaitSFX
;	ld de, SFX_FAINT
;	call PlaySFX
;	call WaitSFX
;	call EnemyMonFaintedAnimation
;	ld hl, BattleText_EnemyMonFainted
;.done_fainted
;	call StdBattleTextbox
;	scf
;	ret
;.done
;	and a
;	ret

RecallPlayerMon:
	ldh a, [hBattleTurn]
	push af
	xor a
	ldh [hBattleTurn], a
	ld [wBattleAfterAnim], a
	ld de, ANIM_RETURN_MON
	call Call_PlayBattleAnim
	pop af
	ldh [hBattleTurn], a
	ret

HandleHealingItems:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .player_1
	call SetPlayerTurn
	call HandleHPHealingItem
	call UseHeldStatusHealingItem
	call UseConfusionHealingItem
	call SetEnemyTurn
	call HandleHPHealingItem
	call UseHeldStatusHealingItem
	jp UseConfusionHealingItem

.player_1
	call SetEnemyTurn
	call HandleHPHealingItem
	call UseHeldStatusHealingItem
	call UseConfusionHealingItem
	call SetPlayerTurn
	call HandleHPHealingItem
	call UseHeldStatusHealingItem
	jp UseConfusionHealingItem

HandleHPHealingItem:
	callfar GetOpponentItem
	ld a, b
	cp HELD_GOLD_BERRY
	jr z, .goldBerry
	cp HELD_BERRY
	jr z, .proceed
	ret

.goldBerry
	ld a, [hBattleTurn]
	and a
	push bc
	jr z, .swapZeroToOne2
.swapOneToZero
	call SetPlayerTurn
	call GetQuarterMaxHP ; This will set the value of "c" to 1/4th of the max HP of the mon
	call SetEnemyTurn
	jr .preproceed
.swapZeroToOne2
	call SetEnemyTurn
	call GetQuarterMaxHP ; This will set the value of "c" to 1/4th of the max HP of the mon
	call SetPlayerTurn
.preproceed
	ld a, c
	pop bc ;Restore b's value while keeping c
	ld c, a
.proceed
	ld de, wEnemyMonHP + 1
	ld hl, wEnemyMonMaxHP
	ldh a, [hBattleTurn]
	and a
	jr z, .go
	ld de, wBattleMonHP + 1
	ld hl, wBattleMonMaxHP

.go
; If, and only if, Pokemon's HP is less than half max, use the item.
; Store current HP in Buffer 3/4
	push bc
	ld a, [de]
	ld [wHPBuffer2], a
	add a
	ld c, a
	dec de
	ld a, [de]
	inc de
	ld [wHPBuffer2 + 1], a
	adc a
	ld b, a
	ld a, b
	cp [hl]
	ld a, c
	pop bc
	jr z, .equal
	jr c, .less
	ret

.equal
	inc hl
	cp [hl]
	dec hl
	ret nc

.less
	call ItemRecoveryAnim
	; store max HP in wHPBuffer1
	ld a, [hli]
	ld [wHPBuffer1 + 1], a
	ld a, [hl]
	ld [wHPBuffer1], a
	ld a, [de]
	add c
	ld [wHPBuffer3], a
	ld c, a
	dec de
	ld a, [de]
	adc 0
	ld [wHPBuffer3 + 1], a
	ld b, a
	ld a, [hld]
	cp c
	ld a, [hl]
	sbc b
	jr nc, .okay
	ld a, [hli]
	ld [wHPBuffer3 + 1], a
	ld a, [hl]
	ld [wHPBuffer3], a

.okay
	ld a, [wHPBuffer3 + 1]
	ld [de], a
	inc de
	ld a, [wHPBuffer3]
	ld [de], a
	ldh a, [hBattleTurn]
	ld [wWhichHPBar], a
	and a
	hlcoord 2, 2
	jr z, .got_hp_bar_coords
	hlcoord 10, 9

.got_hp_bar_coords
	ld [wWhichHPBar], a
	predef AnimateHPBar
UseOpponentItem:
	call RefreshBattleHuds
	callfar GetOpponentItem
	ld a, [hl]
	ld [wNamedObjectIndex], a
	call GetItemName
	callfar ConsumeHeldItem
	ld hl, RecoveredUsingText
	jp StdBattleTextbox

ItemRecoveryAnim:
	push hl
	push de
	push bc
	call EmptyBattleTextbox
	ld a, RECOVER
	ld [wFXAnimID], a
	call SwitchTurnCore
	xor a
	ld [wBattleAfterAnim], a
	ld [wFXAnimID + 1], a
	predef PlayBattleAnim
	call SwitchTurnCore
	pop bc
	pop de
	pop hl
	ret

BattleFlinchAnimation:
	push hl
	push de
	push bc
	call EmptyBattleTextbox
	ld de, ANIM_FLINCH
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	call SwitchTurnCore
	xor a
	ld [wBattleAfterAnim], a
	predef PlayBattleAnim
	call SwitchTurnCore
	pop bc
	pop de
	pop hl
	ret

UseHeldStatusHealingItem:
	callfar GetOpponentItem
	ld hl, HeldStatusHealingEffects
.loop
	ld a, [hli]
	cp $ff
	ret z
	inc hl
	cp b
	jr nz, .loop
	dec hl
	ld b, [hl]
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	and b
	ret z
	xor a
	ld [hli], a
	push bc
	call UpdateOpponentInParty
	pop bc
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	and [hl]
	res SUBSTATUS_TOXIC, [hl]
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVarAddr
	and [hl]
	res SUBSTATUS_NIGHTMARE, [hl]
	ld a, b
	cp ALL_STATUS
	jr nz, .skip_confuse
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVarAddr
	res SUBSTATUS_CONFUSED, [hl]

.skip_confuse
	ld hl, CalcEnemyStats
	ldh a, [hBattleTurn]
	and a
	jr z, .got_pointer
	ld hl, CalcPlayerStats

.got_pointer
	call SwitchTurnCore
	ld a, BANK(CalcPlayerStats) ; aka BANK(CalcEnemyStats)
	rst FarCall
	call SwitchTurnCore
	call ItemRecoveryAnim
	call UseOpponentItem
	ld a, $1
	and a
	ret

INCLUDE "data/battle/held_heal_status.asm"

UseConfusionHealingItem:
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	bit SUBSTATUS_CONFUSED, a
	ret z
	callfar GetOpponentItem
	ld a, b
	cp HELD_HEAL_CONFUSION
	jr z, .heal_status
	cp HELD_HEAL_STATUS
	ret nz

.heal_status
	ld a, [hl]
	ld [wNamedObjectIndex], a
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVarAddr
	res SUBSTATUS_CONFUSED, [hl]
	call GetItemName
	call ItemRecoveryAnim
	ld hl, BattleText_ItemHealedConfusion
	call StdBattleTextbox
	ldh a, [hBattleTurn]
	and a
	jr nz, .do_partymon
	call GetOTPartymonItem
	xor a
	ld [bc], a
	ld a, [wBattleMode]
	dec a
	ret z
	ld [hl], $0
	ret

.do_partymon
	call GetPartymonItem
	xor a
	ld [bc], a
	ld [hl], a
	ret

HandleStatBoostingHeldItems:
; The effects handled here are not used in-game.
;	ldh a, [hSerialConnectionStatus]
;	cp USING_EXTERNAL_CLOCK
;	jr z, .player_1
;	call .DoPlayer
;	jp .DoEnemy

;.player_1
;	call .DoEnemy
;	jp .DoPlayer

;.DoPlayer:
;	call GetPartymonItem
;	ld a, $0
;	jp .HandleItem

;.DoEnemy:
;	call GetOTPartymonItem
;	ld a, $1
;.HandleItem:
;	ldh [hBattleTurn], a
;	ld d, h
;	ld e, l
;	push de
;	push bc
;	ld a, [bc]
;	ld b, a
;	callfar GetItemHeldEffect
;	ld hl, HandleStatBoostingHeldItems
;.loop
;	ld a, [hli]
;	cp -1
;	jr z, .finish
;	inc hl
;	inc hl
;	cp b
;	jr nz, .loop
;	pop bc
;	ld a, [bc]
;	ld [wNamedObjectIndex], a
;	push bc
;	dec hl
;	dec hl
;	ld a, [hli]
;	ld h, [hl]
;	ld l, a
;	ld a, BANK(BattleCommand_AttackUp)
;	rst FarCall
;	pop bc
;	pop de
;	ld a, [wFailedMessage]
;	and a
;	ret nz
;	xor a
;	ld [bc], a
;	ld [de], a
;	call GetItemName
;	ld hl, BattleText_UsersStringBuffer1Activated
;	call StdBattleTextbox
;	callfar BattleCommand_StatUpMessage
;	ret

;.finish
;	pop bc
;	pop de
;	ret

;INCLUDE "data/battle/held_stat_up.asm"

GetPartymonItem:
	ld hl, wPartyMon1Item
	ld a, [wCurBattleMon]
	call GetPartyLocation
	ld bc, wBattleMonItem
	ret

GetOTPartymonItem:
	ld hl, wOTPartyMon1Item
	ld a, [wCurOTMon]
	call GetPartyLocation
	ld bc, wEnemyMonItem
	ret

UpdateBattleHUDs:
	newfarcall DoublesDrawHUDIfReady
	ret c
	push hl
	push de
	push bc
	call DrawPlayerHUD
	ld hl, wPlayerHPPal
	call SetHPPal
	call CheckDanger
	call DrawEnemyHUD
	ld hl, wEnemyHPPal
	call SetHPPal
	pop bc
	pop de
	pop hl
	ret

UpdatePlayerHUD::
	newfarcall DoublesDrawHUDIfReady
	ret c
	push hl
	push de
	push bc
	call DrawPlayerHUD
	call UpdatePlayerHPPal
	call CheckDanger
	pop bc
	pop de
	pop hl
	ret

DrawPlayerHUD:
	xor a
	ldh [hBGMapMode], a

	; Clear the area
	hlcoord 9, 7
	lb bc, 5, 11
	call ClearBox

	; The player HUD rebuild uses the active battler's species for gender and
	; palette-related lookups, but callers do not expect that species context
	; to replace the current mon being processed elsewhere.
	ld a, [wCurPartySpecies]
	push af
	ld a, [wCurSpecies]
	push af
	farcall DrawPlayerHUDBorder

	hlcoord 18, 9
	ld [hl], $73 ; vertical bar
	call PrintPlayerHUD

	; HP bar
	hlcoord 10, 9
	ld b, 1
	xor a ; PARTYMON
	ld [wMonType], a
	predef DrawPlayerHP

	; Exp bar
	push de
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1Exp + 2
	call GetPartyLocation
	ld d, h
	ld e, l

	hlcoord 10, 11
	ld a, [wTempMonLevel]
	ld b, a
	call FillInExpBar
	pop de

	; Status icon
	farcall LoadPlayerStatusIcon
	hlcoord 12, 8
	ld a, $db ; corresponds to vTiles1 tile $5e
	ld [hli], a
	ld [hl], $dc ; corresponds to vTiles1 tile $5f
	pop af
	ld [wCurSpecies], a
	pop af
	ld [wCurPartySpecies], a
	ret

UpdatePlayerHPPal:
	ld hl, wPlayerHPPal
	jp UpdateHPPal

CheckDanger:
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	jr z, .no_danger
	ld a, [wBattleLowHealthAlarm]
	and a
	jr nz, .done
	ld a, [wPlayerHPPal]
	cp HP_RED
	jr z, .danger

.no_danger
	ld hl, wLowHealthAlarm
	res DANGER_ON_F, [hl]
	jr .done

.danger
	ld hl, wLowHealthAlarm
	set DANGER_ON_F, [hl]

.done
	ret

PrintPlayerHUD:
	ld de, wBattleMonNickname
	hlcoord 10, 7
	call Battle_DummyFunction
	call PlaceString

	push bc

	ld a, [wCurBattleMon]
	ld hl, wPartyMon1DVs
	call GetPartyLocation
	ld de, wTempMonDVs
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ld hl, wBattleMonLevel
	ld de, wTempMonLevel
	ld bc, wTempMonStructEnd - wTempMonLevel
	call CopyBytes ; battle_struct and party_struct end with the same data
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1Species
	call GetPartyLocation
	ld a, [hl]
	ld [wCurPartySpecies], a
	newfarcall GetRecordBaseData

	pop hl
	dec hl

	ld a, TEMPMON
	ld [wMonType], a
	callfar GetGender
	ld a, ' '
	jr c, .got_gender_char
	ld a, '♂'
	jr nz, .got_gender_char
	ld a, '♀'

.got_gender_char
	hlcoord 18, 8
	ld [hl], a
	hlcoord 11, 8

	;push af ; back up gender
	;push hl
	;; print status condition
	;ld de, wBattleMonStatus
	;predef PlaceNonFaintStatus
	;pop hl
	;pop bc

	;print level
	hlcoord 15, 8
	ld a, [wBattleMonLevel]
	ld [wTempMonLevel], a
	jp PrintLevel

UpdateEnemyHUD::
	newfarcall DoublesDrawHUDIfReady
	ret c
	push hl
	push de
	push bc
	call DrawEnemyHUD
	call UpdateEnemyHPPal
	pop bc
	pop de
	pop hl
	ret

DrawEnemyHUD:
	xor a
	ldh [hBGMapMode], a

	hlcoord 1, 0
	lb bc, 5, 11
	call ClearBox

	; The enemy HUD needs enemy species context for name/gender/palette data,
	; but callers do not expect that context to survive the redraw.
	ld a, [wCurPartySpecies]
	push af
	ld a, [wCurSpecies]
	push af
	ld a, [wTempEnemyMonSpecies]
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a
	newfarcall GetEnemyMonBaseData
	ld de, wEnemyMonNickname
	hlcoord 1, 0
	call Battle_DummyFunction
	call PlaceString
	ld h, b
	ld l, c
	dec hl

	ld hl, wEnemyMonDVs
	ld de, wTempMonDVs
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr z, .ok
	ld hl, wEnemyBackupDVs
.ok
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a

	ld a, [wBattleMode]
	cp WILD_BATTLE
	ld a, [wScriptedWildSpeciesHigh]
	jr z, .gender_species
	ld hl, wOTPartyMon1SpeciesHigh
	ld a, [wCurOTMon]
	call GetPartyLocation
	ld a, [hl]
.gender_species
	ld [wTempMonSpeciesHigh], a
	ld a, TEMPMON
	ld [wMonType], a
	callfar GetGender
	ld a, ' '
	jr c, .got_gender
	ld a, '♂'
	jr nz, .got_gender
	ld a, '♀'

.got_gender
	hlcoord 9, 1
	ld [hl], a

	ld a, [wBattleMode]
	dec a
	jr nz, .skip_caught_icon
	newfarcall CheckOriginalWildCaught
	jr z, .skip_caught_icon
	hlcoord 1, 1
	ld [hl], $5d
.skip_caught_icon

	; print pokemon status (if any)
	;hlcoord 2, 1
	;push af ;backup gender
	;push hl
	;ld de, wEnemyMonStatus
	;predef PlaceNonFaintStatus
	;pop hl
	;pop bc

	; print pokemon level
	hlcoord 6, 1
	ld a, [wEnemyMonLevel]
	ld [wTempMonLevel], a
	call PrintLevel
.skip_level

	ld hl, wEnemyMonHP
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld a, [hld]
	ldh [hMultiplicand + 2], a
	or [hl]
	jr nz, .not_fainted

	ld c, a
	ld e, a
	ld d, HP_BAR_LENGTH
	jp .draw_bar

.not_fainted
	xor a
	ldh [hMultiplicand + 0], a
	ld a, HP_BAR_LENGTH_PX
	ldh [hMultiplier], a
	call Multiply
	ld hl, wEnemyMonMaxHP
	ld a, [hli]
	ld b, a
	ld a, [hl]
	ldh [hMultiplier], a
	ld a, b
	and a
	jr z, .less_than_256_max
	ldh a, [hMultiplier]
	srl b
	rr a
	srl b
	rr a
	ldh [hDivisor], a
	ldh a, [hProduct + 2]
	ld b, a
	srl b
	ldh a, [hProduct + 3]
	rr a
	srl b
	rr a
	ldh [hProduct + 3], a
	ld a, b
	ldh [hProduct + 2], a

.less_than_256_max
	ldh a, [hProduct + 2]
	ldh [hDividend + 0], a
	ldh a, [hProduct + 3]
	ldh [hDividend + 1], a
	ld a, 2
	ld b, a
	call Divide
	ldh a, [hQuotient + 3]
	ld e, a
	ld a, HP_BAR_LENGTH
	ld d, a
	ld c, a

.draw_bar
	xor a
	ld [wWhichHPBar], a
	hlcoord 2, 2
	ld b, 0
	call DrawBattleHPBar

	ld a, [wOptions2]
	and 1 << BATTLE_INFO
	jr z, .skip_hp_numbers

	ld a, [wBattleMode]
	cp WILD_BATTLE
	jr z, .print_wild_dvs

	push de
	hlcoord 4, 3
	ld de, wEnemyMonHP
	lb bc, 2, 3
	call PrintNum
	ld a, '/'
	ld [hli], a
	ld de, wEnemyMonMaxHP
	lb bc, 2, 3
	call PrintNum
	pop de
	jr .skip_hp_numbers

.print_wild_dvs
	farcall PrintEnemyWildDVs
.skip_hp_numbers

	farcall LoadEnemyStatusIcon
	hlcoord 2, 1
	ld a, $dd ; corresponds to vTiles1 tile $5d
	ld [hli], a
	ld [hl], $de ; corresponds to vTiles1 tile $5e
	pop af
	ld [wCurSpecies], a
	pop af
	ld [wCurPartySpecies], a
	jp FinishBattleAnim
	ret

UpdateEnemyHPPal:
	ld hl, wEnemyHPPal
	call UpdateHPPal
	ret

UpdateHPPal:
	ld b, [hl]
	call SetHPPal
	ld a, [hl]
	cp b
	ret z
	jp FinishBattleAnim

Battle_DummyFunction:
; called before placing either battler's nickname in the HUD
	ret

BattleMenu:
	xor a
	ld [wCurrentBattleWindow], a
	ldh [hBGMapMode], a
	newfarcall IsDoublesBattle
	jr z, .singles
	newfarcall DoublesRenderField
.doubles_ready
	newfarcall DoublesGetActor
	newfarcall DoublesSetFieldMarker
	jr .ok
.singles
	call LoadTempTilemapToTilemap

	ld a, [wBattleType]
	call EmptyBattleTextbox
	call UpdateBattleHuds
	call EmptyBattleTextbox
	call LoadTilemapToTempTilemap
.ok

.loop
	ld a, [wBattleType]
	cp BATTLETYPE_CONTEST
	jr nz, .not_contest
	farcall ContestBattleMenu
	jr .next
.not_contest

	; Auto input: choose "ITEM"
	ld a, [wInputType]
	or a
	jr z, .skip_dude_pack_select
	farcall _DudeAutoInput_DownA
.skip_dude_pack_select
    ;farcall PlaceSelectIcon
	call LoadBattleMenu2
	ret c

.next
	ld a, $1
	ldh [hBGMapMode], a
	ld a, [wBattleMenuCursorPosition]
	cp $1
	jp z, BattleMenu_Fight
	cp $3
	jp z, BattleMenu_Pack
	cp $2
	jp z, BattleMenu_PKMN
	cp $4
	jp z, BattleMenu_Run
	jr .loop

BattleMenu_Fight:
	ld a, 1
	ld [wCurrentBattleWindow], a
	call ClearSprites
	xor a
	ld [wNumFleeAttempts], a
	call SafeLoadTempTilemapToTilemap
	and a
	ret

LoadBattleMenu2:
	call IsMobileBattle
	jr z, .mobile

	farcall LoadBattleMenu
	and a
	ret

.mobile
	farcall Mobile_LoadBattleMenu
	ld a, [wcd2b]
	and a
	ret z

	ld hl, wcd2a
	bit 4, [hl]
	jr nz, .error
	ld hl, BattleText_LinkErrorBattleCanceled
	call StdBattleTextbox
	ld c, 60
	call DelayFrames
.error
	scf
	ret

BattleMenu_Pack:
	ld a, [wLinkMode]
	and a
	jp nz, .ItemsCantBeUsed

	ld a, [wBattleMode]
	dec a
	jr z, .canUseItems

	call GetBattleDifficultyMode
	cp DIFFICULTY_EASY
	jr nz, .standard_item_restrictions
	ld a, [wBattleType]
	cp BATTLETYPE_SUPER_BOSS_BATTLE
	jp z, .ItemsCantBeUsed
	cp BATTLETYPE_BATTLE_FRONTIER
	jp z, .ItemsCantBeUsed
	jr .check_battle_tower

.standard_item_restrictions
	ld a, [wDifficulty]
	cp DIFFICULTY_HARD
	jp z, .ItemsCantBeUsed
	ld a, [wOtherTrainerClass]
	cp SOLDIER
	jr z, .ItemsCantBeUsed
	ld a, [wBattleType]
	cp BATTLETYPE_SETNOITEMS
	jp z, .ItemsCantBeUsed
	cp BATTLETYPE_BOSS_BATTLE
	jp z, .ItemsCantBeUsed
	cp BATTLETYPE_SUPER_BOSS_BATTLE
	jp z, .ItemsCantBeUsed
	cp BATTLETYPE_REMATCH
	jp z, .ItemsCantBeUsed
	cp BATTLETYPE_BATTLE_FRONTIER
	jp z, .ItemsCantBeUsed
	cp BATTLETYPE_WEAK_BATTLE
	jp z, .ItemsCantBeUsed

.check_battle_tower
	ld a, [wInBattleTowerBattle]
	and a
	jp nz, .ItemsCantBeUsed

.canUseItems
	newfarcall DoublesInvalidatePictures
	call LoadStandardMenuHeader

	ld a, [wBattleType]
	cp BATTLETYPE_CONTEST
	jr z, .contest

	ld a, 2
	ld [wCurrentBattleWindow], a

	farcall BattlePack
	ld a, [wCurItem]
	cp TYPE_CHART
	jr nz, .check_player_action
	xor a
	ld [wBattlePlayerAction], a

.check_player_action
	ld a, [wBattlePlayerAction]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	jr z, .didnt_use_item
	jr .got_item

.contest
	ld a, PARK_BALL
	ld [wCurItem], a
	call DoItemEffect

.got_item
	call .UseItem
	ret

.didnt_use_item
	call ClearPalettes
	call DelayFrame
	call _LoadBattleFontsHPBar
	call GetBattleMonBackpic
	call GetEnemyMonFrontpic
	call ExitMenu
	call WaitBGMap
	call FinishBattleAnim
	call LoadTilemapToTempTilemap
	jp BattleMenu

.ItemsCantBeUsed:
	ld hl, BattleText_ItemsCantBeUsedHere
	call StdBattleTextbox
	jp BattleMenu

.UseItem:
	ld a, [wWildMon]
	and a
	jr nz, .run
	callfar CheckItemPocket
	ld a, [wItemAttributeValue]
	cp BALL
	jr z, .ball
	call ClearBGPalettes

.ball
	xor a
	ldh [hBGMapMode], a
	call _LoadBattleFontsHPBar
	call ClearSprites
	ld a, [wBattleType]
	call GetBattleMonBackpic
	call GetEnemyMonFrontpic
	ld a, $1
	ld [wMenuCursorY], a
	call ExitMenu
	call UpdateBattleHUDs
	call WaitBGMap
	call LoadTilemapToTempTilemap
	call ClearWindowData
	call FinishBattleAnim
	and a
	ret

.run
	xor a
	ld [wWildMon], a
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	ld [wBattleResult], a ; WIN
	call ClearWindowData
	call SetDefaultBGPAndOBP
	scf
	ret

BattleMenu_PKMN:
	newfarcall DoublesInvalidatePictures
	ld a, 3
	ld [wCurrentBattleWindow], a
	call LoadStandardMenuHeader
BattleMenuPKMN_ReturnFromStats:
	call ExitMenu
	call LoadStandardMenuHeader
	call ClearBGPalettes
BattleMenuPKMN_Loop:
	call SetUpBattlePartyMenu_Loop
	xor a
	ld [wPartyMenuActionText], a
	call JumpToPartyMenuAndPrintText
	call SelectBattleMon
	jr c, .Cancel
.loop
	farcall FreezeMonIcons
	call .GetMenu
	jr c, .PressedB
	call PlaceHollowCursor
	ld a, [wMenuCursorY]
	cp $1 ; SWITCH
	jp z, TryPlayerSwitch
	cp $2 ; STATS
	jr z, .Stats
    cp $3 ; MOVES
	jr z, .Moves
	cp $4 ; CANCEL
	jr z, .Cancel
	jr .loop

.PressedB:
	call CheckMobileBattleError
	jr c, .Cancel
	jr BattleMenuPKMN_Loop

.Stats:
	call Battle_StatsScreen
	call CheckMobileBattleError
	jr c, .Cancel
	jp BattleMenuPKMN_ReturnFromStats

.Moves:
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .Cancel
	farcall ManagePokemonMoves
	jp BattleMenuPKMN_ReturnFromStats

.Cancel:
	newfarcall IsDoublesBattle
	jr z, .singles
	newfarcall DoublesExitPartyMenu
	jp BattleMenu.doubles_ready
.singles
	call ClearSprites
	call ClearPalettes
	call DelayFrame
	call _LoadHPBar
	call _LoadStatusIcons
	call CloseWindow
    call GetBattleMonBackpic
	call WaitBGMap
	call LoadTilemapToTempTilemap
	call GetMemSGBLayout
	call SetDefaultBGPAndOBP
	jp BattleMenu

.GetMenu:
	call IsMobileBattle
	jr z, .mobile
	farcall BattleMonMenu
	ret

.mobile
	farcall MobileBattleMonMenu
	ret

Battle_StatsScreen:
	call DisableLCD

	ld hl, vTiles2 tile $31
	ld de, vTiles0
	ld bc, $11 tiles
	call CopyBytes

	ld hl, vTiles2
	ld de, vTiles0 tile $11
	ld bc, $31 tiles
	call CopyBytes

	call EnableLCD

	call ClearSprites
	call LowVolume
	xor a ; PARTYMON
	ld [wMonType], a
	farcall BattleStatsScreenInit
	call MaxVolume

	call DisableLCD

	ld hl, vTiles0
	ld de, vTiles2 tile $31
	ld bc, $11 tiles
	call CopyBytes

	ld hl, vTiles0 tile $11
	ld de, vTiles2
	ld bc, $31 tiles
	call CopyBytes

	call EnableLCD
	ret

TryPlayerSwitch:
	ld a, [wCurBattleMon]
	ld d, a
	ld a, [wCurPartyMon]
	cp d
	jr nz, .check_trapped
	ld hl, BattleText_MonIsAlreadyOut
	call StdBattleTextbox
	jp BattleMenuPKMN_Loop

.check_trapped
	newfarcall CheckPlayerSwitchTrap
	jr z, .try_switch

.trapped
	ld hl, BattleText_MonCantBeRecalled
	call StdBattleTextbox
	jp BattleMenuPKMN_Loop

.try_switch
	call CheckIfCurPartyMonIsFitToFight
	jp z, BattleMenuPKMN_Loop
	newfarcall CheckDoublesPlayerSwitch
	jr nc, .single_switch
	jr nz, .queued
	ld hl, BattleText_MonIsAlreadyOut
	call StdBattleTextbox
	jp BattleMenuPKMN_Loop
.queued
	newfarjp DoublesExitPartyMenu
.single_switch
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	ld a, BATTLEPLAYERACTION_SWITCH
	ld [wBattlePlayerAction], a
	call ClearPalettes
	call DelayFrame
	call ClearSprites
	call _LoadHPBar
	call _LoadStatusIcons
	call CloseWindow
    call GetBattleMonBackpic
	call WaitBGMap
	call GetMemSGBLayout
	call SetDefaultBGPAndOBP
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
PlayerSwitch:
	ld a, 1
	ld [wPlayerIsSwitching], a
	ld a, [wLinkMode]
	and a
	jr z, .not_linked
	call LoadStandardMenuHeader
	call LinkBattleSendReceiveAction
	call CloseWindow

.not_linked
	call ParseEnemyAction
	ld a, [wLinkMode]
	and a
	jr nz, .linked

.switch
	call BattleMonEntrance
	and a
	ret

.linked
	ld a, [wBattleAction]
	cp BATTLEACTION_STRUGGLE
	jp z, .switch
	cp BATTLEACTION_SKIPTURN
	jp z, .switch
	cp BATTLEACTION_SWITCH1
	jp c, .switch
	cp BATTLEACTION_FORFEIT
	jr nz, .dont_run
	call WildFled_EnemyFled_LinkBattleCanceled
	ret

.dont_run
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .player_1
	call BattleMonEntrance
	call EnemyMonEntrance
	and a
	ret

.player_1
	call EnemyMonEntrance
	call BattleMonEntrance
	and a
	ret

EnemyMonEntrance:
	callfar AI_Switch
	call SetEnemyTurn
	call SpikesDamage
	jp SwitchInEffects

BattleMonEntrance:
	call WithdrawMonText

	ld c, 50
	call DelayFrames

	ld hl, wPlayerSubStatus4

	call SetEnemyTurn
	;call PursuitSwitch
	jr c, .ok
	call RecallPlayerMon
.ok

	hlcoord 9, 7
	lb bc, 5, 11
	call ClearBox

	ld a, [wCurBattleMon]
	ld [wCurPartyMon], a
	call AddBattleParticipant
	call InitBattleMon
	call ResetPlayerStatLevels
	call SendOutMonText
	call NewBattleMonStatus
	call BreakAttraction
	call SendOutPlayerMon
	call EmptyBattleTextbox
	call LoadTilemapToTempTilemap
	call SetPlayerTurn
	call SpikesDamage
	call SwitchInEffects
	ld a, $2
	ld [wMenuCursorY], a
	ret

PassedBattleMonEntrance:
	ld c, 50
	call DelayFrames

	hlcoord 9, 7
	lb bc, 5, 11
	call ClearBox

	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	call AddBattleParticipant
	call InitBattleMon
	xor a ; FALSE
	ld [wApplyStatLevelMultipliersToEnemy], a
	call ApplyStatLevelMultiplierOnAllStats
	call SendOutPlayerMon
	call EmptyBattleTextbox
	call LoadTilemapToTempTilemap
	call SetPlayerTurn
	call SpikesDamage
	jp SwitchInEffects

BattleMenu_Run:
	newfarcall DoublesInvalidatePictures
	call SafeLoadTempTilemapToTilemap
	ld a, $3
	ld [wMenuCursorY], a
	inc a
	ld [wCurrentBattleWindow], a
	ld hl, wBattleMonSpeed
	ld de, wEnemyMonSpeed
	call TryToRunAwayFromBattle
	ld a, FALSE
	ld [wFailedToFlee], a
	ret c
	ld a, [wBattlePlayerAction]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	ret nz
	jp BattleMenu

MoveSelectionScreen:
	call IsMobileBattle
	jr nz, .not_mobile
	farcall Mobile_MoveSelectionScreen
	ret

.not_mobile
	ld hl, wEnemyMonMoves
	ld a, [wMoveSelectionMenuType]
	dec a
	jr z, .got_menu_type
	dec a
	jr z, .ether_elixer_menu
	call CheckPlayerHasUsableMoves
	ret z ; use Struggle
	ld hl, wBattleMonMoves
	jr .got_menu_type

.ether_elixer_menu
	ld a, MON_MOVES
	call GetPartyParamLocation

.got_menu_type
	ld de, wListMoves_MoveIndicesBuffer
	ld bc, NUM_MOVES
	call CopyBytes
	xor a
	ldh [hBGMapMode], a

	hlcoord 4, 17 - NUM_MOVES - 1
	ld b, 4
	ld c, 14
	ld a, [wMoveSelectionMenuType]
	cp $2
	jr nz, .got_dims
	hlcoord 4, 17 - NUM_MOVES - 1 - 4
	ld b, 4
	ld c, 14
.got_dims
	push hl
	push bc
	newfarcall DoublesDrawMoveFrame
	pop bc
	pop hl
	call nc, Textbox

	hlcoord 6, 17 - NUM_MOVES
	ld a, [wMoveSelectionMenuType]
	cp $2
	jr nz, .got_start_coord
	hlcoord 6, 17 - NUM_MOVES - 4
.got_start_coord
	push hl
	newfarcall DoublesMoveListOrigin
	jr c, .compact
	pop hl
	jr .list
.compact
	inc sp
	inc sp
.list
	ld a, SCREEN_WIDTH
	ld [wListMovesLineSpacing], a
	predef ListMoves

	ld b, 5
	ld a, [wMoveSelectionMenuType]
	cp $2
	ld a, 17 - NUM_MOVES
	jr nz, .got_default_coord
	ld b, 5
	ld a, 17 - NUM_MOVES - 4

.got_default_coord
	newfarcall DoublesMoveCursorOrigin
	ld [w2DMenuCursorInitY], a
	ld a, b
	ld [w2DMenuCursorInitX], a
	ld a, [wMoveSelectionMenuType]
	cp $1
	jr z, .skip_inc
	ld a, [wCurMoveNum]
	inc a

.skip_inc
	ld [wMenuCursorY], a
	ld a, 1
	ld [wMenuCursorX], a
	ld a, [wNumMoves]
	inc a
	ld [w2DMenuNumRows], a
	ld a, 1
	ld [w2DMenuNumCols], a
	ld c, STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP
	ld a, [wMoveSelectionMenuType]
	dec a
	ld b, PAD_DOWN | PAD_UP | PAD_A
	jr z, .okay
	dec a
	ld b, PAD_DOWN | PAD_UP | PAD_A | PAD_B
	jr z, .okay
	ld a, [wLinkMode]
	and a
	jr nz, .okay
	ld b, PAD_DOWN | PAD_UP | PAD_A | PAD_B | PAD_SELECT

.okay
	ld a, b
	ld [wMenuJoypadFilter], a
	ld a, c
	ld [w2DMenuFlags1], a
	xor a
	ld [w2DMenuFlags2], a
	ld a, $10
	ld [w2DMenuCursorOffsets], a
.menu_loop
	ld a, [wMoveSelectionMenuType]
	and a
	jr z, .battle_player_moves
	dec a
	jr nz, .interpret_joypad
	hlcoord 11, 14
	ld de, .empty_string
	call PlaceString
	jr .interpret_joypad

.battle_player_moves
	newfarcall DoublesDrawMoveInfo
	jr c, .interpret_joypad
	farcall MoveInfoBox
	farcall GetWeatherImage
	ld a, [wSwappingMove]
	and a
	jr z, .interpret_joypad
	hlcoord 5, 13
	ld bc, SCREEN_WIDTH
	dec a
	call AddNTimes
	ld [hl], '▷'

.interpret_joypad
	ld a, $1
	ldh [hBGMapMode], a
	call ScrollingMenuJoypad
	bit B_PAD_UP, a
	jp nz, .pressed_up
	bit B_PAD_DOWN, a
	jp nz, .pressed_down
	bit B_PAD_SELECT, a
	jp nz, .pressed_select
	bit B_PAD_B, a
	; A button
	push af

	xor a
	ld [wSwappingMove], a
	ld a, [wMenuCursorY]
	dec a
	ld [wMenuCursorY], a
	ld b, a
	ld a, [wMoveSelectionMenuType]
	dec a
	jr nz, .not_enemy_moves_process_b

	pop af
	ret

.not_enemy_moves_process_b
	dec a
	ld a, b
	ld [wCurMoveNum], a
	jr nz, .use_move

	pop af
	ret

.use_move
	pop af
	ret nz

	ld hl, wBattleMonPP
	ld a, [wMenuCursorY]
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	and PP_MASK
	jr z, .no_pp_left
	ld a, [wPlayerDisableCount]
	swap a
	and $f
	dec a
	cp c
	jr z, .move_disabled

	ld a, [wUnusedPlayerLockedMove]
	and a
	jr nz, .skip2
	ld a, [wMenuCursorY]
	ld hl, wBattleMonMoves
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]

	; DevNote - Taunt - Here we actually block the use of moves with 0 power when taunted
	; maybe we can just use the taunt count and not actually care about the taunt substatus
	ld b, a                         ; a and b are the index of the current move
	ld a, [wPlayerTauntCount]       ; a is now the player taunt count
	and a                           ; is the player taunt count 0
    ld a, b                         ; a is again the index of the current move
	jr z, .skip2                    ; if player taunt count is 0 we continue
	push bc                         ; save b
    call GetMovePower               ; get the move power in a
    pop bc                          ; retrieve b
    and a                           ; is the move power 0
    ld a, b                         ; a in now index of the current move
    jr z, .move_disabled            ; if power is 0 the move is disabled

.skip2
	ld [wCurPlayerMove], a
	xor a
	ret

.move_disabled
	ld hl, BattleText_TheMoveIsDisabled
	jr .place_textbox_start_over

.no_pp_left
	ld hl, BattleText_TheresNoPPLeftForThisMove

.place_textbox_start_over
    push hl
	call ClearSprites
	pop hl
	call StdBattleTextbox
	call SafeLoadTempTilemapToTilemap
	jp MoveSelectionScreen

.empty_string
	db "@"

.pressed_up
	ld a, [wMenuCursorY]
	and a
	jp nz, .menu_loop
	ld a, [wNumMoves]
	inc a
	ld [wMenuCursorY], a
	jp .menu_loop

.pressed_down
	ld a, [wMenuCursorY]
	ld b, a
	ld a, [wNumMoves]
	inc a
	inc a
	cp b
	jp nz, .menu_loop
	ld a, $1
	ld [wMenuCursorY], a
	jp .menu_loop

.pressed_select
	ld a, [wSwappingMove]
	and a
	jr z, .start_swap
	ld hl, wBattleMonMoves
	call .swap_bytes
	ld hl, wBattleMonPP
	call .swap_bytes
	ld hl, wPlayerDisableCount
	ld a, [hl]
	swap a
	and $f
	ld b, a
	ld a, [wMenuCursorY]
	cp b
	jr nz, .not_swapping_disabled_move
	ld a, [hl]
	and $f
	ld b, a
	ld a, [wSwappingMove]
	swap a
	add b
	ld [hl], a
	jr .swap_moves_in_party_struct

.not_swapping_disabled_move
	ld a, [wSwappingMove]
	cp b
	jr nz, .swap_moves_in_party_struct
	ld a, [hl]
	and $f
	ld b, a
	ld a, [wMenuCursorY]
	swap a
	add b
	ld [hl], a

.swap_moves_in_party_struct
; Fixes the COOLTRAINER glitch
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .transformed
	ld hl, wPartyMon1Moves
	ld a, [wCurBattleMon]
	call GetPartyLocation
	push hl
	call .swap_bytes
	pop hl
	ld bc, MON_PP - MON_MOVES
	add hl, bc
	call .swap_bytes

.transformed
	xor a
	ld [wSwappingMove], a
	jp MoveSelectionScreen

.swap_bytes
	push hl
	ld a, [wSwappingMove]
	dec a
	ld c, a
	ld b, 0
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld a, [wMenuCursorY]
	dec a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [de]
	ld b, [hl]
	ld [hl], a
	ld a, b
	ld [de], a
	ret

.start_swap
	ld a, [wMenuCursorY]
	ld [wSwappingMove], a
	jp MoveSelectionScreen

CheckPlayerHasUsableMoves:

	; DevNote - Taunt - here we would force struggle if there are no usable moves
	; if the move has 0 power and we are taunted maybe we can jump to disabled

;	ld a, [wPlayerTauntCount]
;	and a
;	jr z, .continue
;	ld a, [wCurPlayerMove]
;	push bc
;	call GetMovePower
;	pop bc
;	and a
;	jr z, .disabled

.continue
	ld a, STRUGGLE
	ld [wCurPlayerMove], a
	ld a, [wPlayerDisableCount]
	and a
	ld hl, wBattleMonPP
	jr nz, .disabled

	ld a, [hli]
	or [hl]
	inc hl
	or [hl]
	inc hl
	or [hl]
	and PP_MASK
	ret nz
	jr .force_struggle

.disabled
	swap a
	and $f
	ld b, a
	ld d, NUM_MOVES + 1
	xor a
.loop
	dec d
	jr z, .done
	ld c, [hl]
	inc hl
	dec b
	jr z, .loop
	or c
	jr .loop

.done
	; Bug: this will result in a move with PP Up confusing the game.
	;and a ; should be "and PP_MASK"
	and PP_MASK
	ret nz

.force_struggle
	ld hl, BattleText_MonHasNoMovesLeft
	call StdBattleTextbox
	ld c, 60
	call DelayFrames
	xor a
	ret

ParseEnemyAction:
	ld a, [wEnemyIsSwitching]
	and a
	ret nz
	ld a, [wLinkMode]
	and a
	jr z, .not_linked
	call EmptyBattleTextbox
	call LoadTilemapToTempTilemap
	ld a, [wBattlePlayerAction]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	call z, LinkBattleSendReceiveAction
	call SafeLoadTempTilemapToTilemap
	ld a, [wBattleAction]
	cp BATTLEACTION_STRUGGLE
	jp z, .struggle
	cp BATTLEACTION_SKIPTURN
	jp z, .skip_turn
	cp BATTLEACTION_SWITCH1
	jp nc, ResetVarsForSubstatusRage
	ld [wCurEnemyMoveNum], a
	ld c, a
	ld a, [wEnemySubStatus1]
	bit SUBSTATUS_ROLLOUT, a
	jp nz, .skip_load
	ld a, [wEnemySubStatus3]
	and 1 << SUBSTATUS_CHARGED | 1 << SUBSTATUS_RAMPAGE
	jp nz, .skip_load

	ld hl, wEnemySubStatus5
	bit SUBSTATUS_ENCORED, [hl]
	jr z, .linked_choose_slot
	ld a, [wLastEnemyMove]
	and a
	jr z, .linked_choose_slot
	call ParseEnemyAction_TryLoadLockedEnemyMove
	jp c, .finish
.linked_choose_slot
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	jp .finish

.not_linked
; here we are not linked - AI enemy turn
	ld hl, wEnemySubStatus5
	bit SUBSTATUS_ENCORED, [hl]
	jr z, .skip_encore
	ld a, [wLastEnemyMove]
	and a
	jr z, .skip_encore
	call ParseEnemyAction_TryLoadLockedEnemyMove
	jp c, .finish

.skip_encore
	call CheckEnemyLockedIn
	jp nz, ResetVarsForSubstatusRage
	jr .continue

.skip_turn
	ld a, $ff
	jr .finish

.continue
	ld hl, wEnemyMonMoves
	ld de, wEnemyMonPP
	ld b, NUM_MOVES
.loop
	ld a, [hl]
	and a
	jp z, .struggle
	ld a, [wEnemyDisabledMove]
	cp [hl]
	jr z, .disabled
	ld a, [de]
	and PP_MASK
	jr nz, .enough_pp

.disabled
	inc hl
	inc de
	dec b
	jr nz, .loop
	jr .struggle

.enough_pp
	ld a, [wBattleMode]
	dec a
	jr nz, .skip_load
; wild
.loop2
	ld hl, wEnemyMonMoves
	call BattleRandom
	maskbits NUM_MOVES
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [wEnemyDisableCount]
	swap a
	and $f
	dec a
	cp c
	jr z, .loop2

	ld a, [hl]
	and a
	jr z, .loop2
	ld hl, wEnemyMonPP
	add hl, bc
	ld b, a
	ld a, [hl]
	and PP_MASK
	jr z, .loop2
	ld a, c
	ld [wCurEnemyMoveNum], a
	ld a, b

.finish
	ld [wCurEnemyMove], a

.skip_load
	call SetEnemyTurn
	callfar UpdateMoveData
	call CheckEnemyLockedIn
	jr nz, .raging
	xor a
	ld [wEnemyCharging], a

.raging
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_RAGE
	jr z, .no_rage

.no_rage
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_PROTECT
	ret z
	xor a
	ld [wEnemyProtectCount], a
	ret

.struggle
	ld a, STRUGGLE
	jr .finish

ResetVarsForSubstatusRage:
	xor a
	ld [wEnemyProtectCount], a
	ld hl, wEnemySubStatus4
	ret

ParseEnemyAction_TryLoadLockedEnemyMove:
; a = locked move id, hl = wEnemySubStatus5
; If the locked move is present, update wCurEnemyMoveNum to the matching
; slot and return carry with a preserved as the move id.
; If it is no longer present, clear the lock state and return nc so the
; normal move-selection path can recover.
	push hl
	ld b, a
	ld c, 0
	ld hl, wEnemyMonMoves
.find_locked_move
	ld a, [hli]
	cp b
	jr z, .got_locked_move
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .find_locked_move

	pop hl
	res SUBSTATUS_ENCORED, [hl]
	xor a
	ld [wEnemyEncoreCount], a
	and a
	ret

.got_locked_move
	pop hl
	ld a, c
	ld [wCurEnemyMoveNum], a
	ld a, b
	scf
	ret

CheckEnemyLockedIn:
	ld a, [wEnemySubStatus4]
	and 1 << SUBSTATUS_RECHARGE
	ret nz

	ld hl, wEnemySubStatus3
	ld a, [hl]
	and 1 << SUBSTATUS_CHARGED | 1 << SUBSTATUS_RAMPAGE
	ret nz

	ld hl, wEnemySubStatus1
	bit SUBSTATUS_ROLLOUT, [hl]
	ret

LinkBattleSendReceiveAction:
	farcall _LinkBattleSendReceiveAction
	ret

_LoadStatusIcons:
	farcall LoadStatusIcons
	ret

LoadEnemyMon:
; Initialize enemy monster parameters
; To do this we pull the species from wTempEnemyMonSpecies

; Notes:
;   BattleRandom is used to ensure sync between Game Boys

; Clear the whole enemy mon struct (wEnemyMon)
	xor a
	ld hl, wEnemyMonSpecies
	ld bc, wEnemyMonEnd - wEnemyMon
	call ByteFill

; We don't need to be here if we're in a link battle
	ld a, [wLinkMode]
	and a
	jp nz, InitEnemyMon

; and also not in a Battle Tower battle
	ld a, [wInBattleTowerBattle]
	bit IN_BATTLE_TOWER_BATTLE_F, a
	jp nz, InitEnemyMon

; Make sure everything knows what species we're working with
	ld a, [wTempEnemyMonSpecies]
	ld [wEnemyMonSpecies], a
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a

; Grab the BaseData for this species
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .wild_species
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1SpeciesHigh
	call GetPartyLocation
	ld a, [hl]
	jr .got_species
.wild_species
	ld a, [wScriptedWildSpeciesHigh]
.got_species
	ld [wEnemyMonSpeciesHigh], a
	newfarcall GetEnemyMonBaseData

; Let's get the item:

; Is the item predetermined?
	ld a, [wBattleMode]
	dec a
	jr z, .WildItem

; If we're in a trainer battle, the item is in the party struct
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1Item
	call GetPartyLocation ; bc = PartyMon[wCurPartyMon] - wPartyMons
	ld a, [hl]
	jr .UpdateItem

.WildItem:
; In a wild battle, we pull from the item slots in BaseData
; DevNote - Items for wild Pokemon are redone
; if item 2 is defined then 100% to have it
; otherwise 10% for item 1
    ld a, [wBaseItem2]
    cp NO_ITEM
    jr nz, .UpdateItem

; 10% chance of getting an item
	call BattleRandom
	cp 90 percent + 1
	ld a, NO_ITEM
	jr c, .UpdateItem
	ld a, [wBaseItem1]

.UpdateItem:
	ld [wEnemyMonItem], a

; Initialize DVs

; If we're in a trainer battle, DVs are predetermined
	ld a, [wBattleMode]
	and a
	jr z, .InitDVs

	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr z, .InitDVs

; Unknown
	ld hl, wEnemyBackupDVs
	ld de, wEnemyMonDVs
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	jp .Happiness

.InitDVs:
    farcall GetTrainerDVs
	ld a, [wBattleMode]
	dec a
	jr nz, .UpdateDVs

; Wild DVs
; Here's where the fun starts
	ld a, [wBattleType]
; Register a contains wBattleType

; Forced shiny battle type
; Used by Red Gyarados at Lake of Rage

; DevNote - shiny - all Pokemon have 2% chance to be shiny
    ld b, a
	call BattleRandom
    cp 2 percent
    ld a, b
    jr c, .GenerateShinyDVs

	cp BATTLETYPE_SHINY
	jr z, .GenerateShinyDVs
	cp BATTLETYPE_PERFECT
	jr z, .GeneratePerfectDVs
	cp BATTLETYPE_PERFECT_ESCAPE
	jr z, .GeneratePerfectDVs
	jr .GenerateDVs

.GenerateShinyDVs
    call BattleRandom
    cp 50 percent
    jr c, .shiny_2
	ld b, ATKDEFDV_SHINY_1 ; $FD
	ld c, SPDSPCDV_SHINY_1 ; $FE
	jr .UpdateDVs
.shiny_2
	ld b, ATKDEFDV_SHINY_2 ; $FC
	ld c, SPDSPCDV_SHINY_2 ; $FF
	jr .UpdateDVs

.GeneratePerfectDVs
	ld b, $ff
	ld c, $ff
	jr .UpdateDVs

.GenerateDVs:
; Generate new random DVs
	call BattleRandom
	ld b, a
	call BattleRandom
	ld c, a
	jr .UpdateDVs

.UpdateDVs:
    farcall SetUpSelfDVs
; Input DVs in register bc
	ld hl, wEnemyMonDVs
	ld a, b
	ld [hli], a
	ld [hl], c

; We've still got more to do if we're dealing with a wild monster
	ld a, [wBattleMode]
	dec a
	jr nz, .Happiness

; Species-specfic:

; Unown
	call GetNativeEnemySpecies
	cp UNOWN
	jr nz, .Magikarp

; Get letter based on DVs
	ld hl, wEnemyMonDVs
	predef GetUnownLetter
; Can't use any letters that haven't been unlocked
; If combined with forced shiny battletype, causes an infinite loop
	call CheckUnownLetter
	jr c, .GenerateDVs ; try again

.Magikarp:
; Finally done with DVs

.Happiness:
; Set happiness
	ld a, 255 ; DevNote - Happiness for enemy trainers is max
	ld [wEnemyMonHappiness], a
; Set level
	ld a, [wCurPartyLevel]
	ld [wEnemyMonLevel], a
; Fill stats
	newfarcall CalculateIncomingEnemyStats

; If we're in a trainer battle,
; get the rest of the parameters from the party struct
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr z, .OpponentParty

; If we're in a wild battle, check wild-specific stuff
	and a
	jr z, .TreeMon

	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jp nz, .Moves

.TreeMon:
; If we're headbutting trees, some monsters enter battle asleep
;	call CheckSleepingTreeMon
;	ld a, TREEMON_SLEEP_TURNS
;	jr c, .UpdateStatus
; Otherwise, no status
	xor a

;.UpdateStatus:
	ld hl, wEnemyMonStatus
	ld [hli], a

	inc hl

; Full HP..
	ld a, [wEnemyMonMaxHP]
	ld [hli], a
	ld a, [wEnemyMonMaxHP + 1]
	ld [hl], a

	ld a, [wBattleType]
	jr .Moves

.OpponentParty:
; Get HP from the party struct
	ld hl, (wOTPartyMon1HP + 1)
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld a, [hld]
	ld [wEnemyMonHP + 1], a
	ld a, [hld]
	ld [wEnemyMonHP], a

; Make sure everything knows which monster the opponent is using
	ld a, [wCurPartyMon]
	ld [wCurOTMon], a

; Get status from the party struct
	dec hl
	ld a, [hli] ; OTPartyMonStatus
	ld [wEnemyMonStatus], a
	ld a, [hl] ; OTPartyMonUnused, used to persist Toxic poison
	ld [wEnemyMonStatus + 1], a
	ld hl, wEnemyMonStatus
	ld de, wEnemySubStatus5
	ld bc, wEnemyToxicCount
	call RestorePersistedToxicSubstatus

.Moves:
	ld hl, wBaseType1
	ld de, wEnemyMonType1
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a

; Get moves
	ld de, wEnemyMonMoves
; Are we in a trainer battle?
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .WildMoves
; Then copy moves from the party struct
	ld hl, wOTPartyMon1Moves
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld bc, NUM_MOVES
	call CopyBytes
	jr .PP

.WildMoves:
; Clear wEnemyMonMoves
	xor a
	ld h, d
	ld l, e
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld [wSkipMovesBeforeLevelUp], a
; Fill moves based on level
	predef FillMoves

.PP:
; Trainer battle?
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr z, .TrainerPP

; Fill wild PP
	ld hl, wEnemyMonMoves
	ld de, wEnemyMonPP
	predef FillPP
	jr .Finish

.TrainerPP:
; Copy PP from the party struct
	ld hl, wOTPartyMon1PP
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld de, wEnemyMonPP
	ld bc, NUM_MOVES
	call CopyBytes

.Finish:
; Copy the first five base stats (the enemy mon's base Sp. Atk
; is also used to calculate Sp. Def stat experience)
	ld hl, wBaseStats
	ld de, wEnemyMonBaseStats
	ld b, NUM_STATS - 1
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .loop

	ld a, [wBaseCatchRate]
	ld [de], a
	inc de

	ld a, [wBaseExp]
	ld [de], a

	ld a, [wTempEnemyMonSpecies]
	ld [wNamedObjectIndex], a

; Did we catch it?
	ld a, [wBattleMode]
	and a
	ret z

; Update enemy nickname
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE?
	jr z, .no_nickname
	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_NICKNAME_F, a
	jr z, .no_nickname
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMonNicknames
	ld bc, MON_NAME_LENGTH
	call AddNTimes
	jr .got_nickname
.no_nickname
	newfarcall GetEnemySpecies
	newfarcall GetSpeciesName
	ld hl, wStringBuffer1
.got_nickname
	ld de, wEnemyMonNickname
	ld bc, MON_NAME_LENGTH
	call CopyBytes

; Saw this mon
    ld a, [wBattleType]
    cp BATTLETYPE_BATTLE_FRONTIER
    jr z, .skipSeen

	ld a, [wEnemyMonSpeciesHigh]
	and a
	jr z, .nativeSeen
	ld a, [wEnemyMonSpecies]
	newfarcall SetExpandedSeenMon
	jr .skipSeen
.nativeSeen
	ld a, [wTempEnemyMonSpecies]
	dec a
	ld c, a
	ld b, SET_FLAG
	ld hl, wPokedexSeen
	predef SmallFarFlagAction

.skipSeen
	ld hl, wEnemyMonStats
	ld de, wEnemyStats
	ld bc, NUM_BATTLE_STATS * 2
	call CopyBytes

    call ApplyStatusEffectOnEnemyStats
	ret

;CheckSleepingTreeMon:
; Return carry if species is in the list
; for the current time of day

; Don't do anything if this isn't a tree encounter
;	ld a, [wBattleType]
;	cp BATTLETYPE_TREE
;	jr nz, .NotSleeping

; Get list for the time of day
;	ld hl, AsleepTreeMonsMorn
;	ld a, [wTimeOfDay]
;	cp DAY_F
;	jr c, .Check
;	ld hl, AsleepTreeMonsDay
;	jr z, .Check
;	ld hl, AsleepTreeMonsNite

;.Check:
;	ld a, [wTempEnemyMonSpecies]
;	ld de, 1 ; length of species id
;	call IsInArray
; If it's a match, the opponent is asleep
;	ret c

;.NotSleeping:
;	and a
;	ret

;INCLUDE "data/wild/treemons_asleep.asm"

CheckUnownLetter:
; Return carry if the Unown letter hasn't been unlocked yet
	ld a, [wUnlockedUnowns]
	ld c, a
	ld de, 0
.loop
; Don't check this set unless it's been unlocked
	srl c
	jr nc, .next
; Is our letter in the set?
	ld hl, UnlockedUnownLetterSets
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push de
	ld a, [wUnownLetter]
	ld de, 1
	push bc
	call IsInArray
	pop bc
	pop de
	jr c, .match
.next
; Make sure we haven't gone past the end of the table
	inc e
	inc e
	ld a, e
	cp NUM_UNLOCKED_UNOWN_SETS * 2
	jr c, .loop
; Hasn't been unlocked, or the letter is invalid
	scf
	ret
.match
; Valid letter
	and a
	ret

INCLUDE "data/wild/unlocked_unowns.asm"

;SwapBattlerLevels: ; unreferenced ; DevNote - WFT would this be used for
;	push bc
;	ld a, [wBattleMonLevel]
;	ld b, a
;	ld a, [wEnemyMonLevel]
;	ld [wBattleMonLevel], a
;	ld a, b
;	ld [wEnemyMonLevel], a
;	pop bc
;	ret

BattleWinSlideInEnemyTrainerFrontpic:
	xor a
	ld [wTempEnemyMonSpecies], a
	call FinishBattleAnim
	ld a, [wOtherTrainerClass]
	ld [wTrainerClass], a
	call LoadEnemyTrainerFrontpic
	hlcoord 19, 0
	ld c, 0

.outer_loop
	inc c
	ld a, c
	cp 7
	ret z
	xor a
	ldh [hBGMapMode], a
	ldh [hBGMapThird], a
	ld d, $0
	push bc
	push hl

.inner_loop
	call .CopyColumn
	inc hl
	ld a, 7
	add d
	ld d, a
	dec c
	jr nz, .inner_loop

	ld a, $1
	ldh [hBGMapMode], a
	ld c, 4
	call DelayFrames
	pop hl
	pop bc
	dec hl
	jr .outer_loop

.CopyColumn:
	push hl
	push de
	push bc
	ld e, 7

.loop
	ld [hl], d
	ld bc, SCREEN_WIDTH
	add hl, bc
	inc d
	dec e
	jr nz, .loop

	pop bc
	pop de
	pop hl
	ret

LoadEnemyTrainerFrontpic:
; CAL and CAL_F use the player's current appearance, but keep their trainer
; class identity for party/text/palette handling outside the graphics load.
	ld de, vTiles2
	ld a, [wOtherTrainerClass]
	cp CAL
	jr z, .self
	cp CAL_F
	jr z, .self
	callfar GetTrainerPic
	ret

.self
	callfar LoadSelectedSelfTrainerPic
	ret

ApplyStatusEffectOnPlayerStats:
	ld a, 1
	jr ApplyStatusEffectOnStats

ApplyStatusEffectOnEnemyStats:
	xor a

ApplyStatusEffectOnStats:
	ldh [hBattleTurn], a
	call ApplyPrzEffectOnSpeed
	call ApplyBrnEffectOnAttack
	jp ApplyFrzEffectOnSpclAtk

ApplyPrzEffectOnSpeed:
	ldh a, [hBattleTurn]
	and a
	jr z, .enemy
	ld a, [wBattleMonStatus]
	and 1 << PAR
	ret z
	ld hl, wBattleMonSpeed + 1
	ld a, [hld]
	ld b, a
	ld a, [hl]
	srl a
	rr b
	srl a
	rr b
	ld [hli], a
	or b
	jr nz, .player_ok
	ld b, $1 ; min speed

.player_ok
	ld [hl], b
	ret

.enemy
	ld a, [wEnemyMonStatus]
	and 1 << PAR
	ret z
	ld hl, wEnemyMonSpeed + 1
	ld a, [hld]
	ld b, a
	ld a, [hl]
	srl a
	rr b
	srl a
	rr b
	ld [hli], a
	or b
	jr nz, .enemy_ok
	ld b, $1 ; min speed

.enemy_ok
	ld [hl], b
	ret

ApplyBrnEffectOnAttack:
	ldh a, [hBattleTurn]
	and a
	jr z, .enemy

	call GetNativePlayerSpecies
    call DoesMonHaveGuts
    ret c

	ld a, [wBattleMonStatus]
	and 1 << BRN
	ret z
	ld hl, wBattleMonAttack + 1
	ld a, [hld]
	ld b, a
	ld a, [hl]
	srl a
	rr b
	ld [hli], a
	or b
	jr nz, .player_ok
	ld b, $1 ; min attack

.player_ok
	ld [hl], b
	ret

.enemy
	call GetNativeEnemySpecies
    call DoesMonHaveGuts
    ret c

	ld a, [wEnemyMonStatus]
	and 1 << BRN
	ret z
	ld hl, wEnemyMonAttack + 1
	ld a, [hld]
	ld b, a
	ld a, [hl]
	srl a
	rr b
	ld [hli], a
	or b
	jr nz, .enemy_ok
	ld b, $1 ; min attack

.enemy_ok
	ld [hl], b
	ret

ApplyFrzEffectOnSpclAtk:
	ldh a, [hBattleTurn]
	and a
	jr z, .enemy

	ld a, [wBattleMonStatus]
	and 1 << FRZ
	ret z
	ld hl, wBattleMonSpclAtk + 1
	ld a, [hld]
	ld b, a
	ld a, [hl]
	srl a
	rr b
	ld [hli], a
	or b
	jr nz, .player_ok
	ld b, $1 ; min special attack

.player_ok
	ld [hl], b
	ret

.enemy
	ld a, [wEnemyMonStatus]
	and 1 << FRZ
	ret z
	ld hl, wEnemyMonSpclAtk + 1
	ld a, [hld]
	ld b, a
	ld a, [hl]
	srl a
	rr b
	ld [hli], a
	or b
	jr nz, .enemy_ok
	ld b, $1 ; min special attack

.enemy_ok
	ld [hl], b
	ret

DoesMonHaveGuts:
	push hl
    push de
	push bc
	ld hl, Core_GutsPokemon
	ld de, 1
	call IsInArray
	pop bc
	pop de
	pop hl
	jr c, .yes
    xor a
    ret
.yes
    scf
    ret

ApplyStatLevelMultiplierOnAllStats:
; Apply StatLevelMultipliers on all 5 Stats
	ld c, 0
.stat_loop
	call ApplyStatLevelMultiplier
	inc c
	ld a, c
	cp NUM_BATTLE_STATS
	jr nz, .stat_loop
	ret

ApplyStatLevelMultiplier:
	push bc
	push bc
	ld a, [wApplyStatLevelMultipliersToEnemy]
	and a
	ld a, c
	ld hl, wBattleMonAttack
	ld de, wPlayerStats
	ld bc, wPlayerAtkLevel
	jr z, .got_pointers
	ld hl, wEnemyMonAttack
	ld de, wEnemyStats
	ld bc, wEnemyAtkLevel

.got_pointers
	add c
	ld c, a
	jr nc, .okay
	inc b
.okay
	ld a, [bc]
	pop bc
	ld b, a
	push bc
	sla c
	ld b, 0
	add hl, bc
	ld a, c
	add e
	ld e, a
	jr nc, .okay2
	inc d
.okay2
	pop bc
	push hl
	ld hl, StatLevelMultipliers_Applied
	dec b
	sla b
	ld c, b
	ld b, 0
	add hl, bc
	xor a
	ldh [hMultiplicand + 0], a
	ld a, [de]
	ldh [hMultiplicand + 1], a
	inc de
	ld a, [de]
	ldh [hMultiplicand + 2], a
	ld a, [hli]
	ldh [hMultiplier], a
	call Multiply
	ld a, [hl]
	ldh [hDivisor], a
	ld b, 4
	call Divide
	pop hl

; Cap at 999.
	ldh a, [hQuotient + 3]
	sub LOW(MAX_STAT_VALUE)
	ldh a, [hQuotient + 2]
	sbc HIGH(MAX_STAT_VALUE)
	jp c, .okay3

	ld a, HIGH(MAX_STAT_VALUE)
	ldh [hQuotient + 2], a
	ld a, LOW(MAX_STAT_VALUE)
	ldh [hQuotient + 3], a

.okay3
	ldh a, [hQuotient + 2]
	ld [hli], a
	ld b, a
	ldh a, [hQuotient + 3]
	ld [hl], a
	or b
	jr nz, .okay4
	inc [hl]

.okay4
	pop bc
	ret

StatLevelMultipliers_Applied:
INCLUDE "data/battle/stat_multipliers.asm"

_LoadBattleFontsHPBar:
	callfar LoadBattleFontsHPBar
	ret

_LoadHPBar:
	callfar LoadHPBar
	ret

EmptyBattleTextbox:
	ld hl, .empty
	jp BattleTextbox

.empty:
	text_end

_BattleRandom::
; If the normal RNG is used in a link battle it'll desync.
; To circumvent this a shared PRNG is used instead.

; But if we're in a non-link battle we're safe to use it
	ld a, [wLinkMode]
	and a
	jp z, Random

; The PRNG operates in streams of 10 values.

; Which value are we trying to pull?
	push hl
	push bc
	ld a, [wLinkBattleRNCount]
	ld c, a
	ld b, 0
	ld hl, wLinkBattleRNs
	add hl, bc
	inc a
	ld [wLinkBattleRNCount], a

; If we haven't hit the end yet, we're good
	cp SERIAL_RNS_LENGTH - 1 ; Exclude last value. See the closing comment
	ld a, [hl]
	pop bc
	pop hl
	ret c

; If we have, we have to generate new pseudorandom data
; Instead of having multiple PRNGs, ten seeds are used
	push hl
	push bc
	push af

; Reset count to 0
	xor a
	ld [wLinkBattleRNCount], a
	ld hl, wLinkBattleRNs
	ld b, SERIAL_RNS_LENGTH ; number of seeds

; Generate next number in the sequence for each seed
; a[n+1] = (a[n] * 5 + 1) % 256
.loop
	; get last #
	ld a, [hl]

	; a * 5 + 1
	ld c, a
	add a
	add a
	add c
	inc a

	; update #
	ld [hli], a
	dec b
	jr nz, .loop

; This has the side effect of pulling the last value first,
; then wrapping around. As a result, when we check to see if
; we've reached the end, we check the one before it.

	pop af
	pop bc
	pop hl
	ret

Call_PlayBattleAnim_OnlyIfVisible:
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ret nz

Call_PlayBattleAnim:
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	call WaitBGMap
	predef_jump PlayBattleAnim

FinishBattleAnim:
	push af
	push bc
	push de
	push hl
	ld b, SCGB_BATTLE_COLORS
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	call DelayFrame
	pop hl
	pop de
	pop bc
	pop af
	ret

EvenlyDivideExpAmongParticipants:
; count number of battle participants
	ld a, [wBattleParticipantsNotFainted]
	ld b, a
	ld c, PARTY_LENGTH
	ld d, 0
.count_loop
	xor a
	srl b
	adc d
	ld d, a
	dec c
	jr nz, .count_loop
	cp 2
	ret c
	ld [wTempByteValue], a
	ld hl, wEnemyMonBaseStats
	ld c, wEnemyMonEnd - wEnemyMonBaseStats
.base_stat_division_loop
	xor a
	ldh [hDividend + 0], a
	ld a, [hl]
	ldh [hDividend + 1], a
	ld a, [wTempByteValue]
	ldh [hDivisor], a
	ld b, 2
	call Divide
	ldh a, [hQuotient + 3]
	ld [hli], a
	dec c
	jr nz, .base_stat_division_loop
	ret

GiveExperiencePoints:
; Give experience.
; Don't give experience if linked or in the Battle Tower.
	ld a, [wLinkMode]
	and a
	ret nz

	ld a, [wInBattleTowerBattle]
	bit IN_BATTLE_TOWER_BATTLE_F, a
	ret nz

    ld a, [wBattleType]
    cp BATTLETYPE_BATTLE_FRONTIER
    ret z
    cp BATTLETYPE_WEAK_BATTLE
    ret z

    ld a, [wExpShareToggle]
	and a
	jr nz, .skipDivision
    call EvenlyDivideExpAmongParticipants
.skipDivision
	xor a
	ld [wCurPartyMon], a
	ld bc, wPartyMon1Species

.loop
	ld hl, MON_HP
	add hl, bc
	ld a, [hli]
	or [hl]
	jp z, .next_mon ; fainted

	push bc
	ld hl, wBattleParticipantsNotFainted
	ld a, [wCurPartyMon]
	ld c, a
	ld b, CHECK_FLAG
	ld d, 0
	predef SmallFarFlagAction
	ld a, c
	and a
	pop bc
	jp z, .next_mon

; give stat exp
	ld hl, MON_STAT_EXP + 1
	add hl, bc
	ld d, h
	ld e, l
	ld hl, wEnemyMonBaseStats - 1
	push bc
	ld c, NUM_EXP_STATS
.stat_exp_loop
	inc hl
	ld a, [de]
	add [hl]
	ld [de], a
	jr nc, .no_carry_stat_exp
	dec de
	ld a, [de]
	inc a
	jr z, .stat_exp_maxed_out
	ld [de], a
	inc de

.no_carry_stat_exp
; DevNote - Stat Exp
    ld a, [wDoubleExp]
    and a
    jr nz, .double

	push hl
	push bc
	ld a, MON_POKERUS
	call GetPartyParamLocation
	ld a, [hl]
	and MON_POKERUS_MASK
	pop bc
	pop hl
	jr z, .stat_exp_awarded

.double
	ld a, [de]
	add [hl]
	ld [de], a
	jr nc, .stat_exp_awarded
	dec de
	ld a, [de]
	inc a
	jr z, .stat_exp_maxed_out
	ld [de], a
	inc de
	jr .stat_exp_awarded

.stat_exp_maxed_out
	ld a, $ff
	ld [de], a
	inc de
	ld [de], a

.stat_exp_awarded
	inc de
	inc de
	dec c
	jr nz, .stat_exp_loop
    pop bc
	ld hl, MON_LEVEL
	add hl, bc
	ld a, [wLevelCap]
    push bc
    ld b, a
    ld a, [hl]
    cp b
    pop bc
	jp nc, .next_mon
	push bc
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
    ld a, [wEnemyMonBaseExp]
	ld b, a
	ldh [hMultiplicand + 2], a
	ld a, [wEnemyMonLevel]
	ldh [hMultiplier], a
	call Multiply
	ld a, 7
	ldh [hDivisor], a
	ld b, 4
	call Divide
	pop bc
; Boost Experience for traded Pokemon
	ld hl, MON_OT_ID
	add hl, bc
	ld a, [wPlayerID]
	cp [hl]
	jr nz, .boosted
	inc hl
	ld a, [wPlayerID + 1]
	cp [hl]
	ld a, 0
	jr z, .no_boost

.boosted
	call BoostExp
	ld a, 1

.no_boost
    ld [wStringBuffer2 + 2], a
	ld a, [wBattleMode]
	dec a
	call nz, BoostExp

; DevNote - Exp - Multipliers
    call BoostExp

    ld a, [wDoubleExp]
    and a
    jr nz, .skipReduction

   	ld a, [wKantoBadges]
   	cp %11111111 ; all badges
    jr z, .skipReduction
    call HalfExp
.skipReduction

; Boost experience for Lucky Egg
	push bc
	ld a, MON_ITEM
	call GetPartyParamLocation
	ld a, [hl]
	cp LUCKY_EGG
	call z, BoostExp
	ldh a, [hQuotient + 3]
	ld [wStringBuffer2 + 1], a
	ldh a, [hQuotient + 2]
	ld [wStringBuffer2], a
	ld a, [wCurPartyMon]
	ld hl, wPartyMonNicknames
	call GetNickname

	ld a, [wExpShare]
	and a
	jr nz, .ExpShareON

	; Skip regular exp text when minimum battle text is on.
	call CheckIfFastBattlesIsOn
	jr nz, .ExpShareON
	ld hl, Text_MonGainedExpPoint
	jr .Text
.ExpShareON
	ld a, [wExpShareText]
	and a
	jr nz, .AfterText

	; Skip exp share text when minimum battle text is on.
	call CheckIfFastBattlesIsOn
	jr nz, .AfterText
	inc a
	ld [wExpShareText], a
	ld hl, Text_TeamGainedExpPoint
.Text
	call BattleTextbox
.AfterText
	ld a, [wStringBuffer2 + 1]
	ldh [hQuotient + 3], a
	ld a, [wStringBuffer2]
	ldh [hQuotient + 2], a
	pop bc
	call AnimateExpBar
	push bc
	call LoadTilemapToTempTilemap
	pop bc
	ld hl, MON_EXP + 2
	add hl, bc
	ld d, [hl]
	ldh a, [hQuotient + 3]
	add d
	ld [hld], a
	ld d, [hl]
	ldh a, [hQuotient + 2]
	adc d
	ld [hl], a
	jr nc, .no_exp_overflow
	dec hl
	inc [hl]
	jr nz, .no_exp_overflow
	ld a, $ff
	ld [hli], a
	ld [hli], a
	ld [hl], a

.no_exp_overflow
	ld h, b
	ld l, c
	newfarcall GetRecordBaseData
	push bc
	ld a, [wLevelCap]
    ld d, a
	callfar CalcExpAtLevel
	pop bc
	ld hl, MON_EXP + 2
	add hl, bc
	push bc
	ldh a, [hQuotient + 1]
	ld b, a
	ldh a, [hQuotient + 2]
	ld c, a
	ldh a, [hQuotient + 3]
	ld d, a
	ld a, [hld]
	sub d
	ld a, [hld]
	sbc c
	ld a, [hl]
	sbc b
	jr c, .not_max_exp
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, d
	ld [hld], a

.not_max_exp
; Check if the mon leveled up
	xor a ; PARTYMON
	ld [wMonType], a
	predef CopyMonToTempMon
	callfar CalcLevel
	pop bc
	ld hl, MON_LEVEL
	add hl, bc
	ld a, [wLevelCap]
    push bc
    ld b, a
	ld a, [hl]
    cp b
	pop bc
	jp nc, .next_mon
	cp d
	jp z, .next_mon
; <NICKNAME> grew to level ##!
	ld [wTempLevel], a
	ld a, [wCurPartyLevel]
	push af
	ld a, d
	ld [wCurPartyLevel], a
	ld [hl], a
	ld hl, MON_SPECIES
	add hl, bc
	ld a, [hl]
	ld [wCurSpecies], a
	ld [wTempSpecies], a ; unused?
	newfarcall GetRecordBaseData
	ld hl, MON_MAXHP + 1
	add hl, bc
	ld a, [hld]
	ld e, a
	ld d, [hl]
	push de
	ld hl, MON_MAXHP
	add hl, bc
	ld d, h
	ld e, l
	ld hl, MON_STAT_EXP - 1
	add hl, bc
	push bc
	ld b, TRUE
	predef CalcMonStats
	pop bc
	pop de
	ld hl, MON_MAXHP + 1
	add hl, bc
	ld a, [hld]
	sub e
	ld e, a
	ld a, [hl]
	sbc d
	ld d, a
	dec hl
	ld a, [hl]
	add e
	ld [hld], a
	ld a, [hl]
	adc d
	ld [hl], a
	ld a, [wCurBattleMon]
	ld d, a
	ld a, [wCurPartyMon]
	cp d
	jr nz, .skip_active_mon_update
	ld de, wBattleMonHP
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld de, wBattleMonMaxHP
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH - MON_MAXHP
	call CopyBytes
	pop bc
	ld hl, MON_LEVEL
	add hl, bc
	ld a, [hl]
	ld [wBattleMonLevel], a
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .transformed
	ld hl, MON_ATK
	add hl, bc
	ld de, wPlayerStats
	ld bc, PARTYMON_STRUCT_LENGTH - MON_ATK
	call CopyBytes

.transformed
	xor a ; FALSE
	ld [wApplyStatLevelMultipliersToEnemy], a
	call ApplyStatLevelMultiplierOnAllStats
	callfar ApplyStatusEffectOnPlayerStats
	callfar UpdatePlayerHUD
	call EmptyBattleTextbox
	call LoadTilemapToTempTilemap
	ld a, $1
	ldh [hBGMapMode], a

.skip_active_mon_update
	farcall LevelUpHappinessMod
	ld a, [wCurBattleMon]
	ld b, a
	ld a, [wCurPartyMon]
	cp b
	jr z, .skip_exp_bar_animation
	ld de, SFX_HIT_END_OF_EXP_BAR
	call PlaySFX
	call WaitSFX

	; Skip GrewToLevel text when minimum battle text is on.
	call CheckIfFastBattlesIsOn
	jr nz, .next
	ld hl, BattleText_StringBuffer1GrewToLevel
	call StdBattleTextbox
.next
	call LoadTilemapToTempTilemap

.skip_exp_bar_animation
	xor a ; PARTYMON
	ld [wMonType], a
	predef CopyMonToTempMon

	call CheckIfFastBattlesIsOn
	jr nz, .skip

	hlcoord 9, 0
	ld b, 10
	ld c, 9
	call Textbox
	hlcoord 11, 1
	ld bc, 4
	predef PrintTempMonStats
;	ld c, 30
;	call DelayFrames
	call WaitPressAorB_BlinkCursor

.skip
	call SafeLoadTempTilemapToTilemap
	newfarcall DoublesRefreshAfterAnimation
	xor a ; PARTYMON
	ld [wMonType], a
	ld a, [wCurSpecies]
	ld [wTempSpecies], a ; unused?
	ld a, [wCurPartyLevel]
	push af
	ld c, a
	ld a, [wTempLevel]
	ld b, a

.level_loop
	inc b
	ld a, b
	ld [wCurPartyLevel], a
	push bc
	predef LearnLevelMoves
	pop bc
	ld a, b
	cp c
	jr nz, .level_loop
	pop af
	ld [wCurPartyLevel], a
	; Wild battles stay on the old deferred evolution path to avoid
	; interrupting the wild KO/cleanup flow mid-battle.
	ld a, [wBattleMode]
	cp WILD_BATTLE
	jr z, .defer_in_battle_evolution
	; Active transformed battlers keep the old deferred path.
	ld a, [wCurBattleMon]
	ld b, a
	ld a, [wCurPartyMon]
	cp b
	jr nz, .try_in_battle_evolution
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr z, .try_in_battle_evolution

.defer_in_battle_evolution
	ld hl, wEvolvableFlags
	ld a, [wCurPartyMon]
	ld c, a
	ld b, SET_FLAG
	predef SmallFarFlagAction
	jr .done_in_battle_evolution

.try_in_battle_evolution
	xor a
	ld [wMonTriedToEvolve], a
	farcall TryEvolveCurPartyMon
	jr c, .evolved_in_battle
	ld a, [wMonTriedToEvolve]
	and a
	jr z, .done_in_battle_evolution
	jr .restore_battle_screen

.evolved_in_battle
	ld a, [wCurBattleMon]
	ld b, a
	ld a, [wCurPartyMon]
	cp b
	jr nz, .restore_battle_screen
	; Rebuild the live battler without resetting stat stages.
	call InitBattleMon
	xor a ; FALSE
	ld [wApplyStatLevelMultipliersToEnemy], a
	call ApplyStatLevelMultiplierOnAllStats

.restore_battle_screen
	call RestoreBattleScreenAfterEvolution
	; Keep the generic current-species globals aligned with the battler on screen.
	ld a, [wBattleMonSpecies]
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a

.done_in_battle_evolution
	pop af
	ld [wCurPartyLevel], a

.next_mon
	ld a, [wPartyCount]
	ld b, a
	ld a, [wCurPartyMon]
	inc a
	cp b
	jr z, .done
	ld [wCurPartyMon], a
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld b, h
	ld c, l
	jp .loop

.done
	jp ResetBattleParticipants

RestoreBattleScreenAfterEvolution:
	newfarcall DoublesRestoreEvolutionField
	ret c
	call ClearPalettes
	call DelayFrame
	call _LoadBattleFontsHPBar
	call ClearSprites
	call GetBattleMonBackpic
	call GetEnemyMonFrontpic
	call UpdatePlayerHUD
	call WaitBGMap
	call LoadTilemapToTempTilemap
	call ClearWindowData
	call FinishBattleAnim
	ldh a, [hBattleTurn]
	push af
	xor a
	ldh [hBattleTurn], a
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .raise_sub
	farcall _AppearUserLowerSub
	jr .done_player_appear

.raise_sub
	farcall _AppearUserRaiseSub

.done_player_appear
	pop af
	ldh [hBattleTurn], a
	farcall PlayBattleMusic
	jp LoadTilemapToTempTilemap

BoostExp:
; Multiply experience by 1.5x
	push bc
; load experience value
	ldh a, [hProduct + 2]
	ld b, a
	ldh a, [hProduct + 3]
	ld c, a
; halve it
	srl b
	rr c
; add it back to the whole exp value
	add c
	ldh [hProduct + 3], a
	ldh a, [hProduct + 2]
	adc b
	ldh [hProduct + 2], a
	pop bc
	ret

HalfExp:
	push bc
; load experience value
	ldh a, [hProduct + 2]
	ld b, a
	ldh a, [hProduct + 3]
	ld c, a
; halve it
	srl b
	rr c
; load it back to the exp value
    ld a, c
	ldh [hProduct + 3], a
	ld a, b
	ldh [hProduct + 2], a
	pop bc
	ret

Text_MonGainedExpPoint:
	text_far Text_Gained
	text_asm
	ld hl, ExpPointsText
	ld a, [wStringBuffer2 + 2] ; IsTradedMon
	and a
	ret z

	ld hl, BoostedExpPointsText
	ret

Text_TeamGainedExpPoint:
	text_asm
	ld hl, TeamGainedExpPointText
	ret

TeamGainedExpPointText:
	text_far _TeamGainedExpText
	text_end

BoostedExpPointsText:
	text_far _BoostedExpPointsText
	text_end

ExpPointsText:
	text_far _ExpPointsText
	text_end

AnimateExpBar:
	push bc
	newfarcall IsDoublesBattle
	jp nz, .finish

	ld hl, wCurPartyMon
	ld a, [wCurBattleMon]
	cp [hl]
	jp nz, .finish

    ld a, [wLevelCap]
	push bc
	ld b, a
	ld a, [wBattleMonLevel]
	cp b
    pop bc
	jp nc, .finish

	ldh a, [hProduct + 3]
	ld [wExperienceGained + 2], a
	push af
	ldh a, [hProduct + 2]
	ld [wExperienceGained + 1], a
	push af
	xor a
	ld [wExperienceGained], a
	xor a ; PARTYMON
	ld [wMonType], a
	predef CopyMonToTempMon
	ld a, [wTempMonLevel]
	ld b, a
	ld e, a
	push de
	ld de, wTempMonExp + 2
	call CalcExpBar
	push bc
	ld hl, wTempMonExp + 2
	ld a, [wExperienceGained + 2]
	add [hl]
	ld [hld], a
	ld a, [wExperienceGained + 1]
	adc [hl]
	ld [hld], a
	jr nc, .NoOverflow
	inc [hl]
	jr nz, .NoOverflow
	ld a, $ff
	ld [hli], a
	ld [hli], a
	ld [hl], a

.NoOverflow:
	ld a, [wLevelCap]
    ld d, a
	callfar CalcExpAtLevel
	ldh a, [hProduct + 1]
	ld b, a
	ldh a, [hProduct + 2]
	ld c, a
	ldh a, [hProduct + 3]
	ld d, a
	ld hl, wTempMonExp + 2
	ld a, [hld]
	sub d
	ld a, [hld]
	sbc c
	ld a, [hl]
	sbc b
	jr c, .AlreadyAtMaxExp
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, d
	ld [hld], a

.AlreadyAtMaxExp:
	callfar CalcLevel
	ld a, d
	pop bc
	pop de
	ld d, a
	cp e
	jr nc, .LoopLevels
	ld a, e
	ld d, a

.LoopLevels:
    ld a, [wLevelCap]
	push bc
	ld b, a
	ld a, e
	cp b
    pop bc
	jr nc, .FinishExpBar
	cp d
	jr z, .FinishExpBar
	inc a
	ld [wTempMonLevel], a
	ld [wCurPartyLevel], a
	ld [wBattleMonLevel], a
	push de
	call .PlayExpBarSound
	ld c, $40
	call .LoopBarAnimation
	call PrintPlayerHUD
	ld hl, wBattleMonNickname
	ld de, wStringBuffer1
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	call TerminateExpBarSound
	ld de, SFX_HIT_END_OF_EXP_BAR
	call PlaySFX
	farcall AnimateEndOfExpBar
	call WaitSFX

	; Skip GrewToLevel text when minimum battle text is on.
	call CheckIfFastBattlesIsOn
	jr nz, .next2
	ld hl, BattleText_StringBuffer1GrewToLevel
	call StdBattleTextbox
.next2
	pop de
	inc e
	ld b, $0
	jr .LoopLevels

.FinishExpBar:
	push bc
	ld b, d
	ld de, wTempMonExp + 2
	call CalcExpBar
	ld a, b
	pop bc
	ld c, a
	call .PlayExpBarSound
	call .LoopBarAnimation
	call TerminateExpBarSound
	pop af
	ldh [hProduct + 2], a
	pop af
	ldh [hProduct + 3], a

.finish
	pop bc
	ret

.PlayExpBarSound:
	push bc
	call WaitSFX
	ld de, SFX_EXP_BAR
	call PlaySFX
	ld c, 10
	call DelayFrames
	pop bc
	ret

.LoopBarAnimation:
	ld d, 3
	dec b
.anim_loop
	inc b
	push bc
	push de
	hlcoord 17, 11
	call PlaceExpBar
	pop de
	ld a, $1
	ldh [hBGMapMode], a
	ld c, d
	call DelayFrames
	xor a
	ldh [hBGMapMode], a
	pop bc
	ld a, c
	cp b
	jr z, .end_animation
	inc b
	push bc
	push de
	hlcoord 17, 11
	call PlaceExpBar
	pop de
	ld a, $1
	ldh [hBGMapMode], a
	ld c, d
	call DelayFrames
	xor a
	ldh [hBGMapMode], a
	dec d
	jr nz, .min_number_of_frames
	ld d, 1
.min_number_of_frames
	pop bc
	ld a, c
	cp b
	jr nz, .anim_loop
.end_animation
	ld a, $1
	ldh [hBGMapMode], a
	ret

; DevNote - Space can be saved in core by commenting out most of below so message is always go ... as in link battles.
SendOutMonText:
	ld hl, GoMonText
	jp BattleTextbox

GoMonText:
	text_far _GoMonText
	text_asm
	ld hl, BattleMonNicknameText
	ret

BattleMonNicknameText:
	text_far _BattleMonNicknameText
	text_end

WithdrawMonText:
	ld hl, GoodComeBackText
	jp BattleTextbox

GoodComeBackText:
	text_far _GoodComeBackText
	text_end

FillInExpBar:
	push hl
	call CalcExpBar
	pop hl
	ld de, 7
	add hl, de
	jp PlaceExpBar

CalcExpBar:
; Calculate the percent exp between this level and the next
; Level in b

; don't draw exp in battle tower
	ld a, [wInBattleTowerBattle]
	and a
	jr z, .continue
	xor a
	ld b, a
	ret

.continue
	push de
	ld d, b
	push de
	callfar CalcExpAtLevel
	pop de
; exp at current level gets pushed to the stack
	ld hl, hMultiplicand
	ld a, [hli]
	push af
	ld a, [hli]
	push af
	ld a, [hl]
	push af
; next level
	inc d
	callfar CalcExpAtLevel
; back up the next level exp, and subtract the two levels
	ld hl, hMultiplicand + 2
	ld a, [hl]
	ldh [hMathBuffer + 2], a
	pop bc
	sub b
	ld [hld], a
	ld a, [hl]
	ldh [hMathBuffer + 1], a
	pop bc
	sbc b
	ld [hld], a
	ld a, [hl]
	ldh [hMathBuffer], a
	pop bc
	sbc b
	ld [hl], a
	pop de

	ld hl, hMultiplicand + 1
	ld a, [hli]
	push af
	ld a, [hl]
	push af

; get the amount of exp remaining to the next level
	ld a, [de]
	dec de
	ld c, a
	ldh a, [hMathBuffer + 2]
	sub c
	ld [hld], a
	ld a, [de]
	dec de
	ld b, a
	ldh a, [hMathBuffer + 1]
	sbc b
	ld [hld], a
	ld a, [de]
	ld c, a
	ldh a, [hMathBuffer]
	sbc c
	ld [hld], a
	xor a
	ld [hl], a
	ld a, 64
	ldh [hMultiplier], a
	call Multiply
	pop af
	ld c, a
	pop af
	ld b, a
.loop
	ld a, b
	and a
	jr z, .done
	srl b
	rr c
	ld hl, hProduct
	srl [hl]
	inc hl
	rr [hl]
	inc hl
	rr [hl]
	inc hl
	rr [hl]
	jr .loop

.done
	ld a, c
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 3]
	ld b, a
	ld a, $40
	sub b
	ld b, a
	ret

PlaceExpBar:
	ld c, $8 ; number of tiles
.loop1
	ld a, b
	sub $8
	jr c, .next
	ld b, a
	ld a, $6a ; full bar
	ld [hld], a
	dec c
	jr z, .finish
	jr .loop1
.next
	add $8
	jr z, .loop2
	add $54 ; tile to the left of small exp bar tile
	jr .skip
.loop2
	ld a, $62 ; empty bar
.skip
	ld [hld], a
	ld a, $62 ; empty bar
	dec c
	jr nz, .loop2
.finish
	ret

GetBattleMonBackpic:
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ld hl, BattleAnimCmd_RaiseSub
	jr nz, GetBattleMonBackpic_DoAnim ; substitute

DropPlayerSub:
	ld a, [wPlayerMinimized]
	and a
	ld hl, BattleAnimCmd_MinimizeOpp
	jr nz, GetBattleMonBackpic_DoAnim
	ld a, [wBattleMonSpeciesHigh]
	and a
	jr z, .native_pic
	ld a, [wBattleMonSpecies]
	newfarjp LoadExtendedBackpic
.native_pic
	ld a, [wCurPartySpecies]
	push af
	ld a, [wBattleMonSpecies]
	ld [wCurPartySpecies], a
	ld hl, wBattleMonDVs
	predef GetUnownLetter
	ld de, vTiles2 tile $31
	predef GetMonBackpic
	pop af
	ld [wCurPartySpecies], a
	ret

GetBattleMonBackpic_DoAnim:
	ldh a, [hBattleTurn]
	push af
	xor a
	ldh [hBattleTurn], a
	ld a, BANK(BattleAnimCommands)
	rst FarCall
	pop af
	ldh [hBattleTurn], a
	ret

GetEnemyMonFrontpic:
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ld hl, BattleAnimCmd_RaiseSub
	jr nz, GetEnemyMonFrontpic_DoAnim

DropEnemySub:
	ld a, [wEnemyMinimized]
	and a
	ld hl, BattleAnimCmd_MinimizeOpp
	jr nz, GetEnemyMonFrontpic_DoAnim
	ld a, [wEnemyMonSpeciesHigh]
	and a
	jr z, .native_pic
	ld a, [wEnemyMonSpecies]
	newfarjp LoadExtendedFrontpic
.native_pic

	; This redraw helper needs enemy species context to rebuild the frontpic,
	; but callers do not expect it to leak that species into generic globals.
	ld a, [wCurPartySpecies]
	push af
	ld a, [wCurSpecies]
	push af
	ld a, [wEnemyMonSpecies]
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a
	call GetBaseData
	ld hl, wEnemyMonDVs
	predef GetUnownLetter
	ld de, vTiles2
	predef GetAnimatedFrontpic
	pop af
	ld [wCurSpecies], a
	pop af
	ld [wCurPartySpecies], a
	ret

GetEnemyMonFrontpic_DoAnim:
	ldh a, [hBattleTurn]
	push af
	call SetEnemyTurn
	ld a, BANK(BattleAnimCommands)
	rst FarCall
	pop af
	ldh [hBattleTurn], a
	ret

StartBattle:
; This check prevents you from entering a battle without any Pokemon.
; Those using walk-through-walls to bypass getting a Pokemon experience
; the effects of this check.
	ld a, [wPartyCount]
	and a
	ret z

	newfarcall ResetDoublesBattle
	ld a, [wTimeOfDayPal]
	push af
	call BattleIntro
	call DoBattle
	call ExitBattle
	pop af
	ld [wTimeOfDayPal], a
	scf
	ret

BattleIntro:
	farcall StubbedTrainerRankings_Battles ; mobile
	call LoadTrainerOrWildMonPic
	xor a
	ld [wTempBattleMonSpecies], a
	ld [wBattleMenuCursorPosition], a
	xor a
	ldh [hMapAnims], a
	farcall PlayBattleMusic
	farcall ShowLinkBattleParticipants
	farcall FindFirstAliveMonAndStartBattle
	call DisableSpriteUpdates
	farcall ClearBattleRAM
	call InitEnemy
	call BackUpBGMap2

	; DevNote - Hand of God
	; Don't copy for wild mon
	; For field mon the hand is turned off in InitEnemy
	ld a, [wOtherTrainerClass]
    and a
    jr z, .noCopy

	ld a, [wHandOfGod]
	dec a ; BATTLETOWER_MIRROR_EXACT_COPY
	jr nz, .noCopy
    farcall ReadCopyOfTrainerParty
.noCopy

	ld b, SCGB_BATTLE_GRAYSCALE
	call GetSGBLayout
	ld hl, rLCDC
	res B_LCDC_WIN_MAP, [hl] ; select vBGMap0/vBGMap2
	call InitBattleDisplay
	call BattleStartMessage
	ld hl, rLCDC
	set B_LCDC_WIN_MAP, [hl] ; select vBGMap1/vBGMap3
	xor a
	ldh [hBGMapMode], a
	call EmptyBattleTextbox
	hlcoord 9, 7
	lb bc, 5, 11
	call ClearBox
	hlcoord 1, 0
	lb bc, 4, 10
	call ClearBox
	call ClearSprites
	ld a, [wBattleMode]
	cp WILD_BATTLE
	call z, UpdateEnemyHUD
	ld a, $1
	ldh [hBGMapMode], a
	ret

LoadTrainerOrWildMonPic:
; DevNote - Field Mon, check if this is a field mon
	ld a, [wOtherTrainerID]
	cp FIELD_MON
	jr z, .field_mon

	ld a, [wOtherTrainerClass]
	and a
	jr nz, .Trainer
	ld a, [wTempWildMonSpecies]
	ld [wCurPartySpecies], a
	jr .Trainer

; DevNote - Field Mon, here we swap trainer and wild mon variables
.field_mon
    ld a, [wSeenTrainerDistance]
    ld [wCurPartyLevel], a
    ld a, [wOtherTrainerClass]
    ld [wTempWildMonSpecies], a
    ld [wCurPartySpecies], a

.Trainer:
	ld [wTempEnemyMonSpecies], a
	ret

InitEnemy:
; DevNote - Field Mon, check if this is a field mon
	ld a, [wOtherTrainerID]
	cp FIELD_MON
	jr z, .fieldMon

	ld a, [wOtherTrainerClass]
	and a
	jp nz, InitEnemyTrainer ; trainer
	jr .wild
.fieldMon
; this is a hack to prevent bugs from HandOfGod and field mon
    xor a
    ld [wHandOfGod], a
.wild
	jp InitEnemyWildmon ; wild

BackUpBGMap2:
	ldh a, [rWBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rWBK], a
	ld hl, wDecompressScratch
	ld bc, $40 tiles ; vBGMap3 - vBGMap2
	ld a, $2
	call ByteFill
	ldh a, [rVBK]
	push af
	ld a, $1
	ldh [rVBK], a
	ld de, wDecompressScratch
	hlbgcoord 0, 0 ; vBGMap2
	lb bc, BANK(BackUpBGMap2), $40
	call Request2bpp
	pop af
	ldh [rVBK], a
	pop af
	ldh [rWBK], a
	ret

InitEnemyTrainer:
	ld [wTrainerClass], a
	farcall StubbedTrainerRankings_TrainerBattles
	xor a
	ld [wOtherTrainerType], a
	ld [wTempEnemyMonSpecies], a
	callfar GetTrainerAttributes
	ld a, [wOtherTrainerClass]
	cp CAL
	jr z, .self
	cp CAL_F
	jr nz, .notCal
.self
	callfar ReadPlayerPartyAsTrainerParty
	jr .ok
.notCal
	callfar ReadTrainerParty
.ok
	call LoadEnemyTrainerFrontpic
	xor a
	ldh [hGraphicStartTile], a
	dec a
	ld [wEnemyItemState], a
	hlcoord 12, 0
	lb bc, 7, 7
	predef PlaceGraphic
	ld a, -1
	ld [wCurOTMon], a
	ld a, TRAINER_BATTLE
	ld [wBattleMode], a

	call IsGymLeader
	jr nc, .done
	xor a
	ld [wCurPartyMon], a
	ld a, [wPartyCount]
	ld b, a
.partyloop
	push bc
	ld a, MON_HP
	call GetPartyParamLocation
	ld a, [hli]
	or [hl]
	jr z, .skipfaintedmon
	ld c, HAPPINESS_GYMBATTLE
	callfar ChangeHappiness
.skipfaintedmon
	pop bc
	dec b
	jr z, .done
	ld hl, wCurPartyMon
	inc [hl]
	jr .partyloop
.done
	ret

InitEnemyWildmon:
	ld a, WILD_BATTLE
	ld [wBattleMode], a
	farcall StubbedTrainerRankings_WildBattles
	call LoadEnemyMon
	ld hl, wEnemyMonMoves
	ld de, wWildMonMoves
	ld bc, NUM_MOVES
	call CopyBytes
	ld hl, wEnemyMonPP
	ld de, wWildMonPP
	ld bc, NUM_MOVES
	call CopyBytes
	ld hl, wEnemyMonDVs
	predef GetUnownLetter
	call GetNativeEnemySpecies
	cp UNOWN
	jr nz, .skip_unown
	ld a, [wFirstUnownSeen]
	and a
	jr nz, .skip_unown
	ld a, [wUnownLetter]
	ld [wFirstUnownSeen], a
.skip_unown
	call GetEnemyMonFrontpic
	xor a
	ld [wTrainerClass], a
	ldh [hGraphicStartTile], a
	hlcoord 12, 0
	lb bc, 7, 7
	predef PlaceGraphic
	ret

.clear
	xor a
	ld [hli], a

.clearpp
	push bc
	push hl
	ld bc, wEnemyMonPP - (wEnemyMonMoves + 1)
	add hl, bc
	xor a
	ld [hl], a
	pop hl
	pop bc
	dec b
	jr nz, .clear
	ret

ExitBattle:
	call .HandleEndOfBattle
	call CleanUpBattleRAM
	ret

.HandleEndOfBattle:
	ld a, [wLinkMode]
	and a
	jr z, .not_linked
	call ShowLinkBattleParticipantsAfterEnd
	ld c, 150
	call DelayFrames
	;call DisplayLinkBattleResult
	ret

.not_linked
	ld a, [wBattleResult]
	and $f
	ret nz
	xor a
	ld [wForceEvolution], a
	predef EvolveAfterBattle
	farcall GivePokerusAndConvertBerries
	ret

ClearFailures:
	xor a
	ld [wFailedMessage], a
	ld [wEffectFailed], a
	ld [wAttackMissed], a
	ret

CleanUpBattleRAM:
	xor a
	ld [wStatsScreenFlags], a
	ld [wBattleWeather], a
    ld [wBattleTimeOfDay], a
	ld [wLowHealthAlarm], a
	ld [wBattleMode], a
	ld [wBattleType], a
	ld [wBattleMusicOverride], a
	ld [wBattleMusicOverride + 1], a
	ld [wAttackMissed], a
	ld [wTempWildMonSpecies], a
	ld [wOtherTrainerID], a
	ld [wOtherTrainerClass], a
	ld [wFailedToFlee], a
	ld [wNumFleeAttempts], a
	ld [wForcedSwitch], a
	ld [wPartyMenuCursor], a
	ld [wKeyItemsPocketCursor], a
	ld [wItemsPocketCursor], a
	ld [wBattleMenuCursorPosition], a
	ld [wCurMoveNum], a
	ld [wBallsPocketCursor], a
	ld [wLastPocket], a
	ld [wMenuScrollPosition], a
	ld [wKeyItemsPocketScrollPosition], a
	ld [wItemsPocketScrollPosition], a
	ld [wBallsPocketScrollPosition], a
	ld [wTrickRoomCount], a
	ld hl, wPlayerSubStatus1
	ld b, wEnemyTauntCount - wPlayerSubStatus1
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	call WaitSFX
	ret

ShowLinkBattleParticipantsAfterEnd:
	farcall StubbedTrainerRankings_LinkBattles
	farcall BackupGSBallFlag
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1Status
	call GetPartyLocation
	ld a, [wEnemyMonStatus]
	ld [hl], a
	call ClearTilemap
	farcall _ShowLinkBattleParticipants
	ret

InitBattleDisplay:
	call .InitBackPic
	hlcoord 0, 12
	ld b, 4
	ld c, 18
	call Textbox
	farcall MobileTextBorder
	hlcoord 1, 5
	lb bc, 3, 7
	call ClearBox
	call LoadStandardFont
	call _LoadBattleFontsHPBar
	call .BlankBGMap
	xor a
	ldh [hMapAnims], a
	ldh [hSCY], a
	ld a, $90
	ldh [hWY], a
	ldh [rWY], a
	call WaitBGMap
	xor a
	ldh [hBGMapMode], a
	farcall BattleIntroSlidingPics
	ld a, $1
	ldh [hBGMapMode], a
	ld a, $31
	ldh [hGraphicStartTile], a
	hlcoord 2, 6
	lb bc, 6, 6
	predef PlaceGraphic
	xor a
	ldh [hWY], a
	ldh [rWY], a
	call WaitBGMap
	call HideSprites
	ld b, SCGB_BATTLE_COLORS
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	ld a, $90
	ldh [hWY], a
	xor a
	ldh [hSCX], a
	ret

.BlankBGMap:
	ldh a, [rWBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rWBK], a

	ld hl, wDecompressScratch
	ld bc, TILEMAP_AREA
	ld a, ' '
	call ByteFill

	ld de, wDecompressScratch
	hlbgcoord 0, 0
	lb bc, BANK(@), TILEMAP_AREA / TILE_SIZE
	call Request2bpp

	pop af
	ldh [rWBK], a
	ret

.InitBackPic:
	farcall GetTrainerBackpic
	farcall CopyBackpic
	ret

BattleStartMessage:
	ld a, [wBattleMode]
	dec a
	jr z, .wild

	ld de, SFX_SHINE
	call PlaySFX
	call WaitSFX

	ld c, 20
	call DelayFrames

	farcall Battle_GetTrainerName

	ld hl, WantsToBattleText
	jr .PrintBattleStartText

.wild
	call BattleCheckEnemyShininess
	jr nc, .not_shiny

	xor a
	ld [wBattleAfterAnim], a
	ld a, 1
	ldh [hBattleTurn], a
	ld a, 1
	ld [wBattleAnimParam], a
	ld de, ANIM_SEND_OUT_MON
	call Call_PlayBattleAnim

.not_shiny
;	farcall CheckSleepingTreeMon
;	jr c, .skip_cry

	ld a, $f
	ld [wCryTracks], a
	newfarcall PlayEnemyBattleCry

;.skip_cry
	; Skip PokemonAttacked text when minimum battle text is on.
	call CheckIfFastBattlesIsOn
	jr nz, .PrintBattleStartText

	ld a, [wBattleType]
	cp BATTLETYPE_FISH
	jr nz, .NotFishing

	farcall StubbedTrainerRankings_HookedEncounters

	ld hl, HookedPokemonAttackedText
	jr .PrintBattleStartText

.NotFishing:
	ld hl, PokemonFellFromTreeText
	cp BATTLETYPE_TREE
	jr z, .PrintBattleStartText
	ld hl, WildPokemonAppearedText

.PrintBattleStartText:
	push hl
	farcall BattleStart_TrainerHuds
	pop hl

	; Skip PokemonAttacked text when minimum battle text is on.
	; need to do this or the game would crash
	call CheckIfFastBattlesIsOn
	jr nz, .skip
	call StdBattleTextbox

.skip
	ld a, [wLinkMode]
    cp LINK_MOBILE
	ret nz

	ld c, $2 ; start
	farcall Mobile_PrintOpponentBattleMessage

	ret

GetCurrentMonCore:
    farcall HasWildBattleBegun
    jr nc, .trainer
	ld a, [wScriptedWildSpeciesHigh]
	and a
	ld a, 0
	ret nz
	ld a, [wTempWildMonSpecies]
	ret
.trainer
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonHP
	jr z, .player
	ld hl, wEnemyMonHP
	jp GetNativeEnemySpecies
.player
	jp GetNativePlayerSpecies

GetOpposingMonCore:
    ldh a, [hBattleTurn]
	and a
	call GetNativePlayerSpecies
	jr nz, .done
	call GetNativeEnemySpecies
.done
    ret

MaxMoneyCore:
	dt MAX_MONEY

TryToRunAwayFromBattle:
; Run away from battle, with or without item
	ld a, [wBattleType]
	cp BATTLETYPE_SHINY
	jp z, .cant_escape
	cp BATTLETYPE_SUICUNE
	jp z, .cant_escape
	cp BATTLETYPE_PERFECT
	jp z, .cant_escape

	ld a, [wLinkMode]
	and a
	jp nz, .can_escape

	ld a, [wBattleMode]
	dec a
	jp nz, .cant_run_from_trainer

	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_CANT_RUN, a
	jp nz, .cant_escape

	ld a, [wPlayerWrapCount]
	and a
	jp nz, .cant_escape

	ld a, [wNumFleeAttempts]
	inc a
	ld [wNumFleeAttempts], a
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld a, [hl]
	ldh [hMultiplicand + 2], a
	ld a, [de]
	inc de
	ldh [hEnemyMonSpeed + 0], a
	ld a, [de]
	ldh [hEnemyMonSpeed + 1], a
	call SafeLoadTempTilemapToTilemap
	ld de, hMultiplicand + 1
	ld hl, hEnemyMonSpeed
	ld c, 2
	call CompareBytes
	jr nc, .can_escape

	xor a
	ldh [hMultiplicand + 0], a
	ld a, 32
	ldh [hMultiplier], a
	call Multiply
	ldh a, [hProduct + 2]
	ldh [hDividend + 0], a
	ldh a, [hProduct + 3]
	ldh [hDividend + 1], a
	ldh a, [hEnemyMonSpeed + 0]
	ld b, a
	ldh a, [hEnemyMonSpeed + 1]
	srl b
	rr a
	srl b
	rr a
	and a
	jr z, .can_escape
	ldh [hDivisor], a
	ld b, 2
	call Divide
	ldh a, [hQuotient + 2]
	and a
	jr nz, .can_escape
	ld a, [wNumFleeAttempts]
	ld c, a
.loop
	dec c
	jr z, .cant_escape_2
	ld b, 30
	ldh a, [hQuotient + 3]
	add b
	ldh [hQuotient + 3], a
	jr c, .can_escape
	jr .loop

.cant_escape_2
	call BattleRandom
	ld b, a
	ldh a, [hQuotient + 3]
	cp b
	jr nc, .can_escape
	ld a, BATTLEPLAYERACTION_USEITEM
	ld [wBattlePlayerAction], a
	ld hl, BattleText_CantEscape2
	jr .print_inescapable_text

.cant_escape
	ld hl, BattleText_CantEscape
	jr .print_inescapable_text

.cant_run_from_trainer
    farcall BattleChoiceMenu
	jp c, SetEnemyTurn
	ret

.print_inescapable_text
	call StdBattleTextbox
	ld a, TRUE
	ld [wFailedToFlee], a
	call LoadTilemapToTempTilemap
	and a
	ret

.can_escape
	ld a, [wLinkMode]
	and a
	ld a, DRAW
	jr z, .fled
	call LoadTilemapToTempTilemap
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ld a, $f
	ld [wCurMoveNum], a
	xor a
	ld [wCurPlayerMove], a
	call LinkBattleSendReceiveAction
	call SafeLoadTempTilemapToTilemap
	call CheckMobileBattleError
	jr c, .mobile

	; Got away safely
	ld a, [wBattleAction]
	cp BATTLEACTION_FORFEIT
	ld a, DRAW
	jr z, .fled
	dec a ; LOSE
.fled
	ld b, a
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	add b
	ld [wBattleResult], a
	call StopDangerSound
	push de
	ld de, SFX_RUN
	call WaitPlaySFX
	pop de
	call WaitSFX

	; Skip GotAwaySafely text when minimum battle text is on.
	call CheckIfFastBattlesIsOn
	jr nz, .skip
	ld hl, BattleText_GotAwaySafely
	call StdBattleTextbox
	call WaitSFX
.skip:

	call LoadTilemapToTempTilemap
	scf
	ret

.mobile
	call StopDangerSound
	ld hl, wcd2a
	bit 4, [hl]
	jr nz, .skip_link_error
	ld hl, BattleText_LinkErrorBattleCanceled
	call StdBattleTextbox

.skip_link_error
	call WaitSFX
	call LoadTilemapToTempTilemap
	scf
	ret

BattleMissAnim:
	push hl
	push de
	push bc
	call EmptyBattleTextbox
	ld a, ANIM_DODGE
	ld [wFXAnimID], a
	call SwitchTurnCore
	xor a
	ld [wBattleAfterAnim], a
	ld [wFXAnimID + 1], a
	predef PlayBattleAnim
	call SwitchTurnCore
	pop bc
	pop de
	pop hl
	ret

CheckSafeguardOwnSide:
	push hl
	ld hl, wEnemyScreens
	ldh a, [hBattleTurn]
	and a
	jr nz, .got_turn
	ld hl, wPlayerScreens
.got_turn
	bit SCREENS_SAFEGUARD, [hl]
	pop hl
	ret
