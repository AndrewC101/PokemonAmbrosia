BattleCommand_PerishSong:
	ld a, [wEffectFailed]
	and a
	jr nz, .failed
	call StartPerishSong
	jr z, .failed
	call AnimateCurrentMove
	jr AnnouncePerishSong

.failed
	call AnimateFailedMove
	jp PrintButItFailed

PerishSongSwitch:
	call StartPerishSong
	ret z
	ld de, PERISH_SONG
	newfarcall PlayAnimationIfNeeded
AnnouncePerishSong:
	ld hl, StartPerishText
	jp StdBattleTextbox

StartPerishSong:
	ld e, 0
	ld hl, wBattleMonHP
	ld bc, wPlayerPerishCount
	ld a, [hli]
	or [hl]
	ld hl, wPlayerSubStatus1
	call nz, .start

	ld hl, wEnemyMonHP
	ld bc, wEnemyPerishCount
	ld a, [hli]
	or [hl]
	ld hl, wEnemySubStatus1
	call nz, .start

	newfarcall IsDoublesBattle
	jr z, .done
	newfarcall DoublesPerishPartners
.done
	ld a, e
	and a
	ret

.start
	bit SUBSTATUS_PERISH, [hl]
	ret nz
	set SUBSTATUS_PERISH, [hl]
	ld a, PERISH_COUNT_START
	ld [bc], a
	inc e
	ret
