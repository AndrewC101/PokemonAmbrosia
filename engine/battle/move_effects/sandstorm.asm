BattleCommand_StartSandstorm:
	ld a, WEATHER_SANDSTORM
	call TryWeatherMove
	ret c
	farcall _CGB_BattleColors
	call AnimateCurrentMove
	ld hl, SandstormBrewedText
	jp StdBattleTextbox
