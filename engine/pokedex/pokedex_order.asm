PUSHS
SECTION "Pokedex order", ROMX

DexReadOrderEntry::
	push hl
	push de
	ld d, h
	ld e, l
	ldh a, [rWBK]
	push af
	ld a, BANK(wPokedexOrder)
	ldh [rWBK], a
	ld hl, wPokedexOrderHigh
	add hl, de
	ld b, [hl]
	ld hl, wPokedexOrder
	add hl, de
	ld e, [hl]
	pop af
	ldh [rWBK], a
	ld a, e
	pop de
	pop hl
	ret

DexWriteOrderEntry::
	push hl
	push de
	ld d, h
	ld e, l
	ldh a, [rWBK]
	push af
	ld a, BANK(wPokedexOrder)
	ldh [rWBK], a
	ld hl, wPokedexOrder
	add hl, de
	ld [hl], c
	ld hl, wPokedexOrderHigh
	add hl, de
	ld [hl], b
	pop af
	ldh [rWBK], a
	pop de
	pop hl
	ret

DexIndexInRange::
	ld a, [wDexListingEnd + 1]
	cp h
	jr nz, .different_high
	ld a, [wDexListingEnd]
	cp l
.different_high
	jr c, .outside
	jr z, .outside
	scf
	ret
.outside
	and a
	ret

DexClampIndex::
	call DexIndexInRange
	ret c
	ld a, [wDexListingEnd]
	ld l, a
	ld a, [wDexListingEnd + 1]
	ld h, a
	or l
	ret z
	dec hl
	ret

DexListingIndex::
	ld a, [wDexListingScrollOffset]
	ld l, a
	ld a, [wDexListingScrollOffset + 1]
	ld h, a
	ld a, [wDexListingCursor]
	add l
	ld l, a
	ret nc
	inc h
	ret

DexSetListingIndex::
	push hl
	push de
	push bc
	ld d, h
	ld e, l
	ld a, [wDexListingScrollOffset]
	ld c, a
	ld a, l
	sub c
	ld c, a
	ld a, [wDexListingScrollOffset + 1]
	ld b, a
	ld a, h
	sbc b
	jr c, .start
	and a
	jr nz, .end
	ld a, [wDexListingHeight]
	cp c
	jr z, .end
	jr c, .end
	ld a, c
	jr .cursor
.start
	xor a
	jr .scroll
.end
	ld a, [wDexListingHeight]
	and a
	jr z, .start
	dec a
	ld b, a
	ld a, e
	sub b
	ld e, a
	ld a, d
	sbc 0
	ld d, a
	ld a, b
.scroll
	ld hl, wDexListingScrollOffset
	ld [hl], e
	inc hl
	ld [hl], d
.cursor
	ld [wDexListingCursor], a
	pop bc
	pop de
	pop hl
	ret

DexReadVisibleEntry::
	call DexIndexInRange
	jr nc, .empty
	jp DexReadOrderEntry
.empty
	ld b, 0
	xor a
	ret

POPS
