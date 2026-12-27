CanLearnTMHMMove:
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetBaseData
	jr CanLearnTMHMMoveWithBaseData

CanSelectedPartyLearnTMHM::
	ld a, MON_SPECIES_HIGH
	call GetPartyParamLocation
	ld a, [hl]
	and a
	jr z, CanLearnTMHMMove
	ld a, MON_SPECIES
	call GetPartyParamLocation
	newfarcall GetRecordBaseData
	jr CanLearnTMHMMoveWithBaseData

CanDexMonLearnTMHM::
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	newfarcall GetDexBaseData

CanLearnTMHMMoveWithBaseData::
	ld hl, wBaseTMHM
	push hl

	ld a, [wPutativeTMHMMove]
	ld b, a
	ld c, 0
	ld hl, TMHMMoves
.loop
	ld a, [hli]
	and a
	jr z, .end
	cp b
	jr z, .found
	inc c
	jr .loop

.found
	pop hl
	ld b, CHECK_FLAG
	push de
	ld d, 0
	predef SmallFarFlagAction
	pop de
	ret

.end
	pop hl
	ld c, 0
	ret

GetTMHMMove:
	ld a, [wTempTMHM]
	dec a
	ld hl, TMHMMoves
	ld b, 0
	ld c, a
	add hl, bc
	ld a, [hl]
	ld [wTempTMHM], a
	ret

INCLUDE "data/moves/tmhm_moves.asm"
