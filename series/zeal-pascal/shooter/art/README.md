# Shooter sprite source

Opus drew these five original 16×16 tiles for the graphical shooter.
`sprites.json` holds the palette and editable pixel rows. The indexed GIFs
share a fixed 16-entry palette and use index 0 for transparency. The two markers share one
silhouette. The playfield colors are reserved palette entries.

| Index | Color | Use |
| --- | --- | --- |
| 0 | `#000000` | Transparent pixels |
| 1 | `#141923` | Playfield ground |
| 2 | `#1d2533` | Playfield wash |
| 3 | `#51405b` | Ship window and unlit marker fill |
| 4 | `#6b5176` | Ship and unlit marker outline |
| 5 | `#9b7fa8` | Ship shading and lit marker outline |
| 6 | `#c6add1` | Ship body, shot tail and lit marker fill |
| 7 | `#f4eef7` | Ship nose, shot and lit marker center |
| 8 | `#b4442a` | Enemy outline |
| 9 | `#e8743b` | Enemy body |
| A | `#ffb347` | Enemy highlight |
| B | `#fff0a0` | Enemy eye |

Use the GIFs as inputs to the Zeal GIF-to-ZTS toolchain. The game loads the
packed palette and tiles from [`ART.INC`](../ART.INC).
