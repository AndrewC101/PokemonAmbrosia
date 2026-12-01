BattleCommand_StartRain:
	ld a, WEATHER_RAIN
	call TryWeatherMove
	ret c
	call AnimateCurrentMove
	ld hl, DownpourText
	jp StdBattleTextbox
