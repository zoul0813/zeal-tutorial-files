# Beacon Defender

Press **W** or **S** to switch lanes and tap **Space** to fire. A brief
cooldown spaces out your shots, and up to four can be in flight. Two
enemies make staggered straight passes and speed up as you score. Five
hits win. Each enemy that gets through costs a shield. Purple diamonds at
the upper left show hits, and ships at the upper right show shields.
**R** starts or replays a round and **Q** returns to ZShell.

The game logic uses Zeal Pascal's Turbo Pascal 3 dialect. The supplied
`VIDEO.INC` handles the video board and keeps the game within the pinned
compiler's capacity.

## Play the precompiled game

Copy [`shooter.bin`](shooter.bin) to `hostfs/shooter/`, mount `hostfs/` as
HostFS, then run `H:/shooter/shooter.bin` from ZShell. The binary was built
with the December 4 community image's Zeal Pascal compiler at revision
`2b4356c7326b6a727e10813a796aaa45bd5f643d`.

SHA-256 `7a614d7d51dd337863f6e6a6d84607be716d8b53646064894257c18b53659c67`

## Build in Zeal Native

Use the pinned Software Collection TF image and ZShell setup described in
[the series setup](../README.md#set-up-zeal-native).

### Mount the HostFS root

Mount the **parent directory of `shooter/`** as HostFS. For the layout below,
launch Zeal Native with `--hostfs hostfs` or select `hostfs/` as the HostFS root.

```text
hostfs/                  H:/
└── shooter/             H:/shooter/
    ├── SHOOTER.PAS      H:/shooter/SHOOTER.PAS
    ├── ART.INC          H:/shooter/ART.INC
    └── VIDEO.INC        H:/shooter/VIDEO.INC
```

The source opens both includes by their absolute `H:/shooter/` paths. If
`SHOOTER.PAS` appears at `H:/SHOOTER.PAS`, the mount is one level too deep.
Mount its parent directory and check that `cat H:/shooter/ART.INC` works in
ZShell. A failed include lookup can show compiler error 90.

### Compile and run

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
A playthrough verified concurrent shots, two overlapping enemy passes,
a five-hit win, a shield-loss defeat, replay, and return to ZShell.
In the headless timing check, a straight-on opening shot registered a hit
after about 0.28 emulated seconds, down from 0.96 in the previous build.
