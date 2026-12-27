INCLUDE "macros/ram.asm"

SECTION "Species pilot encounter", WRAM0[$c2ff]
wScriptedWildSpeciesHigh:: db


INCLUDE "ram/vram.asm"
INCLUDE "ram/wram.asm"
INCLUDE "ram/sram.asm"
INCLUDE "ram/hram.asm"
INCLUDE "ram/follower.asm"

INCLUDE "ram/dynamic_pokemon_sprites.asm"
