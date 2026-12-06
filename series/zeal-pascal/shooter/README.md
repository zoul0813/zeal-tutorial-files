# Beacon Defender

Move up and down with **W** and **S**, and fire with **Space**. You have one
shot in flight at a time. Stop three enemies to win. If an enemy crosses the
ship's horizontal position, the round ends. **R** starts or replays a round,
and **Q** returns to the text screen.

The game logic uses Zeal Pascal's Turbo Pascal 3 dialect. The supplied
`VIDEO.INC` handles the video board and keeps the game within the pinned
compiler's capacity.

## Build in Zeal Native

Use the pinned Software Collection TF image and ZShell setup described in
[the series setup](../README.md#set-up-zeal-native). Copy `SHOOTER.PAS`, `ART.INC`, and
`VIDEO.INC` into a `shooter` folder in the emulator's HostFS directory.
For example, the source should be at `hostfs/shooter/SHOOTER.PAS`. The
includes open from `H:/shooter/`.

1. From ZShell, enter `zpascal` and press **Y** to open the workbench.
2. Press **W**, enter `H:/shooter/SHOOTER.PAS`, and press **Enter**.
3. Press **O** for Options, **C** for Bin-file mode, and **Q** to close Options.
4. Press **C** in the main menu to compile. Once compilation succeeds,
   press **Q** to exit Pascal and run `H:/shooter/shooter.bin` from ZShell.

`ART.INC` contains the RGB565 palette and five packed 4-bit tiles derived
from [Opus's indexed art](art/README.md). The tile order is ship,
enemy, shot, unlit marker, lit marker. Each tile holds 128 bytes, with the
left pixel in the high nibble. Index zero is transparent for sprites.
`VIDEO.INC` sets up 320×240 graphics, draws sprites during vertical blank,
and restores the text screen. It uses the bounded VRAM transfer routine
credited in [ZVB-NOTICE.md](ZVB-NOTICE.md).

## Verification

Built with the pinned community image's Pascal compiler in `zeal-headless`.
A playthrough verified movement in both directions, a visible shot, score
markers lighting on impact, a three-hit win, a loss, a clean replay, and
return to ZShell from an active round.
