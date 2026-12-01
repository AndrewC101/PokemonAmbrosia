BattleCommand_StartSun:
	ld a, WEATHER_SUN
	call TryWeatherMove
	ret c
	call AnimateCurrentMove
	ld hl, SunGotBrightText
	jp StdBattleTextbox
