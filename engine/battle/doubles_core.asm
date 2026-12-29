SECTION "Doubles battle core bridges", ROMX

DoublesEnemyEntrance:
	ld b, a
	newfarcall LoadSelectedEnemyMon
	newfarcall NewEnemyMonStatus
	newfarcall ResetEnemyStatLevels
	ld a, -1
	ld [wEnemyItemState], a
	xor a
	ld [wCurEnemyMove], a
	ld [wCurEnemyMoveNum], a
	ld [wEnemyCharging], a
	ld [wEnemyJustGotFrozen], a
	ld [wEnemyDamageTaken], a
	ld [wEnemyDamageTaken + 1], a
	newfarcall ResetBattleParticipants
	newfarcall ApplyStatusEffectOnEnemyStats
	jp SetEnemyTurn

DoublesPickReplacement:
	inc a
	ld [wPartyMenuCursor], a
	newfarcall DoublesInvalidatePictures
	call LoadStandardMenuHeader
	newfarcall SetUpBattlePartyMenu
.pick
	newfarcall ForcePickPartyMonInBattle
	ld a, [wCurPartyMon]
	ld b, a
	ld a, DOUBLES_PLAYER_LEFT
	newfarcall DoublesCanSwitchTo
	jr c, .chosen
	ld hl, BattleText_MonIsAlreadyOut
	call StdBattleTextbox
	jr .pick
.chosen
	ld a, [wCurPartyMon]
	push af
	call DoublesExitPartyMenu
	pop af
	ret

DoublesExitPartyMenu:
	call ClearSprites
	call ClearPalettes
	call DelayFrame
	call ExitMenu
	xor a
	ld [wCurrentBattleWindow], a
	newfarjp DoublesRestoreMenuField

DoublesPlayerEntrance:
	ld [wCurPartyMon], a
	ld [wCurBattleMon], a
	newfarcall InitBattleMon
	newfarcall ResetPlayerStatLevels
	newfarcall NewBattleMonStatus
	xor a
	ld [wCurPlayerMove], a
	ld [wCurMoveNum], a
	ld [wPlayerCharging], a
	ld [wPlayerJustGotFrozen], a
	ld [wPlayerDamageTaken], a
	ld [wPlayerDamageTaken + 1], a
	newfarcall CheckAmuletCoin
	jp SetPlayerTurn

DoublesShowEntrance:
	push af
	call CheckIfFastBattlesIsOn
	jr nz, .show
	ld hl, sp + 1
	bit DOUBLES_ENEMY_SLOT_F, [hl]
	jr nz, .enemy_text
	newfarcall SendOutMonText
	jr .show
.enemy_text
	newfarcall ShowBattleTextEnemySentOut
.show
	pop af
	push af
	newfarcall DoublesRevealSlot
	pop af
	bit DOUBLES_ENEMY_SLOT_F, a
	jr nz, .enemy
	ld a, $f0
	ld [wCryTracks], a
	newfarjp PlayPlayerBattleCry
.enemy
	ld a, $0f
	ld [wCryTracks], a
	newfarjp PlayEnemyBattleCry

DoublesWeatherDamage:
	ld a, [wBattleWeather]
	cp WEATHER_SANDSTORM
	jr z, .sandstorm
	cp WEATHER_HAIL
	ret nz
	newfarjp HandleWeatherDamage.HailDamage
.sandstorm
	newfarjp HandleWeatherDamage.SandstormDamage

DoublesSlotRecovery:
	ldh a, [hBattleTurn]
	push af
	and a
	jr nz, .enemy
	newfarcall GetNativePlayerSpecies
	jr .recover
.enemy
	newfarcall GetNativeEnemySpecies
.recover
	newfarcall HandleRegenerator.do_it
	pop af
	ldh [hBattleTurn], a
	push af
	newfarcall HandleLeftovers.do_it
	pop af
	xor 1
	ldh [hBattleTurn], a
	newfarcall HandleHPHealingItem
	newfarcall UseHeldStatusHealingItem
	newfarcall UseConfusionHealingItem
	newfarjp SwitchTurnCore
