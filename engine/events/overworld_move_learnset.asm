OW_CheckLvlUpMoves::
; move looking for in a
	ld d, a
	newfarcall GetSelectedPartySpecies
	newfarcall GetSpeciesLearnset
.find_move
	call .GetNextEvoAttackByte
	and a
	jr z, .notfound ; end of mon's lvl up learnset
	call .GetNextEvoAttackByte
	cp d
	jr z, .found
	jr .find_move
.found
	xor a
	ret ; move is in lvl up learnset
.notfound
	scf ; move isnt in lvl up learnset
	ret

.GetNextEvoAttackByte
	ld a, b
	call GetFarByte
	inc hl
	ret
