# Zeal Pascal

Watch on [YouTube: @zoul0813](https://www.youtube.com/@zoul0813).

Follow the videos in Zeal Native with the files below. The online
[Programming the Zeal with Pascal](https://zoul0813.github.io/zeal-pascal/book/)
book has the full listings, reference material, and an interactive Zeal you
can try in your browser.

## Set up Zeal Native

1. Install [Zeal Native](https://github.com/Zeal8bit/Zeal-NativeEmulator) for
   your computer. Make a new folder for the course.
2. Download `tf-4mib.img.zip` from the pinned
   [Software Collection community release](https://github.com/Zeal8bit/Zeal-Software-Collection/releases/tag/community-image-20261204-140457-47349268042-1).
   Extract `tf-4mib.img` to the course folder. This image already includes
   Pascal and its matching units.
3. Use your existing ZShell ROM with a course copy of your EEPROM, or
   download the [ZShell ROM](https://github.com/zoul0813/zeal-pascal/blob/2b4356c7326b6a727e10813a796aaa45bd5f643d/book/static/media/zshell.img)
   and [startup EEPROM](https://github.com/zoul0813/zeal-pascal/blob/2b4356c7326b6a727e10813a796aaa45bd5f643d/book/static/media/eeprom.img)
   used in the videos. Use GitHub's **Download raw file**. The startup EEPROM
   includes `B:/autoexec.zs`, which adds `T:/apps/` and `T:/bin/` to PATH
   and starts the shell in `H:/`. If you use your own course EEPROM, add
   these lines to its startup file, keeping any other PATH entries you need:

   ```text
   set PATH=T:/apps/,T:/bin/,A:/,B:/
   cd H:/
   ```
4. Create a folder named `hostfs` in the course folder. Put the entire
   [`book` directory](book/) inside it. Keep the project folders and filenames
   as supplied. For the first lesson, check that the path is
   `hostfs/book/lab/START.PAS`. This appears as
   `H:/book/lab/START.PAS` in Zeal.
5. Create `hostfs/work` for personal source files. Inside `work`, create
   `table`, `calc`, `rewired`, `search`, `catalog`, `screen`, `graphics`,
   `sound`, and `game` as you reach those lessons. The search and catalog
   programs also write their outputs in these folders.
6. From a host terminal in the course folder, start the emulator:

   ```sh
   zeal-native --rom zshell.img --eeprom eeprom.img --tf tf-4mib.img --hostfs hostfs
   ```

7. At the Zeal shell, type `zpascal` and press Enter. Press **Y** for
   explanatory compiler messages. In the IDE, use **W** to open a supplied
   file or name a new source file. Use **A** to copy a starter under
   `H:/work/` before editing. Pick an unused filename. **S** saves the active
   source. The videos show the compile mode and run keys for each lesson.

Keep `book/graphics/VIDEO.INC` next to the graphics starter and
`book/search/NOTES.TXT` next to the search starter. The programs refer to
the original locations on H. To back up your own work, copy the files out of
`hostfs/work` on your computer.

In *The Silent Lab*, `H:/book/lab/INSPECT.TXT` contains just the new
`inspect` branch. Inserting it from the editor with **Ctrl-K**, release,
then **R** lets you work through the command without retyping its whole
branch. Put the cursor at the beginning of the unknown-command check
before inserting it.

The other lesson files are byte-for-byte copies from the
[pinned book sources](https://github.com/zoul0813/zeal-pascal/tree/2b4356c7326b6a727e10813a796aaa45bd5f643d/book/static/code).

| Episode | Lesson files | Video |
| --- | --- | --- |
| 001 · The Silent Lab | [lab](book/lab/) | — |
| 002 · Minutes and Seconds | [table](book/table/) | — |
| 003 · The Running Total | [calc](book/calc/) | — |
| 004 · The Lab, Rewired | [rewired](book/rewired/) | — |
| 005 · Search the Notes | [search](book/search/) | — |
| 006 · Keep a Collection | [catalog](book/catalog/) | — |
| 007 · A Panel on the Screen | [screen](book/screen/) | — |
| 008 · A Map in Tiles | [graphics](book/graphics/) | — |
| 009 · A Tune for the Beacon | [sound](book/sound/) | — |
| 010 · Catch the Beacon | [game](book/game/) | — |

## Beacon Defender

Build and play the series' space shooter with the [source, art, and build instructions](shooter/).
