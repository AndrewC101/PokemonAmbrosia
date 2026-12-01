BattleCommand_StartHail:
	ld a, WEATHER_HAIL
	call TryWeatherMove
	ret c
	call AnimateCurrentMove
	ld hl, ItStartedToSnowText
	jp StdBattleTextbox
