CheckIfMinimumBattleText::
CheckIfFastBattlesIsOn::
	ld a, [wOptions2]
	and BATTLE_ENGINE_SPEED_MASK
	cp GAME_SPEED_X4 << BATTLE_ENGINE_SPEED_SHIFT
	ld a, 0
	jr nz, .done
	inc a
.done
	or a
	ret
