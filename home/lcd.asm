; LCD handling

LCDGeneric::
	push af
; At this point it's assumed we're in BANK(wLYOverrides)!
	push bc
	ldh a, [rLY]
	ld c, a
	ld b, HIGH(wLYOverrides)
	ld a, [bc]
	ld b, a
	ldh a, [hLCDCPointer]
	ld c, a
	ld a, b
	ldh [c], a
	pop bc
	pop af
	reti

PUSHS
SECTION "Registered Item Palette Hooks", ROM0

VBlankRegisteredItemIcons::
	call .palettes_active
	ret nz
	ldh a, [rWBK]
	push af
	ld a, BANK(wRegisteredItemIconColors)
	ldh [rWBK], a
	ld hl, wRegisteredItemIconColors
	ld a, BGPI_AUTOINC | (PAL_BG_TEXT palettes + PAL_COLOR_SIZE)
	ldh [rBGPI], a
	ld c, LOW(rBGPD)
	rept 2 * PAL_COLOR_SIZE
		ld a, [hli]
		ldh [c], a
	endr
	pop af
	ldh [rWBK], a
	ret

.palettes_active
	ldh a, [hFunctionTargetLo]
	cp LOW(LCDRegisteredItemIcons)
	ret nz
	ldh a, [hFunctionTargetHi]
	cp HIGH(LCDRegisteredItemIcons)
	ret

VBlankNormalUpdateSound::
	call VBlankRegisteredItemIcons.palettes_active
	jp nz, _UpdateSound
	; A long sound update can run into the next icon row.
	ldh a, [rIE]
	push af
	ld a, IE_STAT
	ldh [rIE], a
	ei
	call _UpdateSound
	di
	pop af
	ldh [rIE], a
	ret

LCDRegisteredItemIcons::
	push af
	ldh a, [hROMBank]
	push af
	ld a, BANK(ApplyRegisteredItemIconColors)
	rst Bankswitch
	call ApplyRegisteredItemIconColors
	pop af
	rst Bankswitch
	pop af
	reti

POPS

LCDBillsPC1::
	; Write boxmon palettes
	push af
	ldh a, [rSTAT]
	bit B_STAT_LYCF, a
	jr z, .donepc
	push hl
	push bc
	ld c, LOW(rBGPD)
	ld hl, wBillsPC_CurMonPals + 4

	; start of VRAM writes
	; second box mon
	ld a, BGPI_AUTOINC | $2a
	ldh [rBGPI], a
rept 4
	ld a, [hli]
	ldh [c], a
endr

	; third box mon
	ld a, BGPI_AUTOINC | $32
	ldh [rBGPI], a
rept 4
	ld a, [hli]
	ldh [c], a
endr

	; fourth box mon
	ld a, BGPI_AUTOINC | $3a
	ldh [rBGPI], a
rept 4
	ld a, [hli]
	ldh [c], a
endr
	; end of VRAM writes

	; prepare for partymon write
	ld a, LOW(LCDBillsPC2)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDBillsPC2)
	ldh [hFunctionTargetHi], a
	ld a, JP_INSTRUCTION
	ldh [hFunctionInstruction], a
	pop bc
	pop hl
.donepc
	pop af
	reti

LCDBillsPC2::
	push af
	push hl
	push bc
	ld c, LOW(rBGPD)
	ld hl, wBillsPC_CurPartyPals

	; start of VRAM writes
	; first party mon
	ld a, BGPI_AUTOINC | $12
	ldh [rBGPI], a
rept 4
	ld a, [hli]
	ldh [c], a
endr

	; second party mon
	ld a, BGPI_AUTOINC | $1a
	ldh [rBGPI], a
rept 4
	ld a, [hli]
	ldh [c], a
endr

	; first box mon
	ld a, BGPI_AUTOINC | $22
	ldh [rBGPI], a
rept 4
	ld a, [hli]
	ldh [c], a
endr
	; end of VRAM writes

	; prepare for next write
	push de
	ldh a, [rLYC]
	cp 135
	jr nz, .increase_lyc
	sub 16 * 5
.increase_lyc
	add 16
	ldh [rLYC], a

	; Since we write the next palette at the bottom row, we actually want to
	; copy not the upcoming palette, but the one after that.
	sub 55
	cp $50
	jr c, .got_result
	xor a
.got_result
	rrca
	ld c, a
	add a
	add c
	ld c, a
	ld b, 0

	; Copies party+mon palettes
	ld hl, wBillsPC_PalList
	add hl, bc
	ld de, wBillsPC_CurPals
	ld c, 24
	call CopyBytes
	ld a, LOW(LCDBillsPC3)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDBillsPC3)
	ldh [hFunctionTargetHi], a
	ld a, JP_INSTRUCTION
	ldh [hFunctionInstruction], a
	pop de
	pop bc
	pop hl
	pop af
	reti

LCDBillsPC3:
; Writes white or box background to color0 for BG3
	push af
	push hl
	push bc
	push de
	ldh a, [rWBK]
	push af
	ld a, BANK("GBC Video")
	ldh [rWBK], a

	ld c, LOW(rBGPD)
	ldh a, [rLY]
	cp $8a
	ld hl, wBGPals1
	jr nc, .got_pal
	ld hl, wBGPals1 palette 4
.got_pal

	; start of VRAM writes
	; BG3 color 0
	ld a, BGPI_AUTOINC | $18
	ldh [rBGPI], a
rept 2
	ld a, [hli]
	ldh [c], a
endr
	; end of VRAM writes

	pop af
	ldh [rWBK], a
	ld a, LOW(LCDBillsPC1)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDBillsPC1)
	ldh [hFunctionTargetHi], a
	ld a, JP_INSTRUCTION
	ldh [hFunctionInstruction], a
	pop de
	pop bc
	pop hl
	pop af
	reti

DisableLCD::
; Turn the LCD off

; Don't need to do anything if the LCD is already off
	ldh a, [rLCDC]
	bit B_LCDC_ENABLE, a
	ret z

	xor a
	ldh [rIF], a
	ldh a, [rIE]
	ld b, a

; Disable VBlank
	res B_IE_VBLANK, a
	ldh [rIE], a

.wait
; Wait until VBlank would normally happen
	ldh a, [rLY]
	cp LY_VBLANK + 1
	jr nz, .wait

	ldh a, [rLCDC]
	and ~LCDC_ON
	ldh [rLCDC], a

	xor a
	ldh [rIF], a
	ld a, b
	ldh [rIE], a
	ret

EnableLCD::
	ldh a, [rLCDC]
	set B_LCDC_ENABLE, a
	ldh [rLCDC], a
	ret
