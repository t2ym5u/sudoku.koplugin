# Changelog

All notable changes to this project will be documented in this file.

## [2.10.2] - 2026-12-09

### Changed
- Picks up sudoku-common 1.17.0: in the board zoom several short drags add
  up.

## [2.10.1] - 2026-12-09

### Changed
- Picks up sudoku-common 1.16.0: on small cells (16×16, and 12×12 on a
  6-inch reader) a zoom shows part of the grid magnified; board refreshes go
  through the screen.

## [2.10.0] - 2026-12-09

### Added
- Records (menu → Records), from sudoku-common: grids solved and the streak
  of days with a solve; a grid solved with a hint or the solution shown does
  not count. The Daily Challenge solved is reported to the Dashboard, which
  marks it done on the solve rather than on launch (`reports_solves`).

### Changed
- Picks up sudoku-common 1.15.0: Records (puzzles solved, best times,
  streaks), Daily Challenge solves counted, and the shared Display setting.


## [2.9.0] - 2026-11-30

### Added
- Rule menu on 9×9 (not in the Daily Challenge): Classic, Anti-knight (two
  cells a knight's move apart never hold the same digit) or Anti-king (two
  cells touching diagonally never do). The solution is filled with the
  rule and the solver reads it, so every grid is still solved by reasoning
  alone; about 37, 28, 22 and 16-20 given digits from Easy to Expert. Check
  flags the rule's conflicts, and hints name it. Classic grids are dealt
  exactly as before. Needs sudoku-common 1.14.0.

## [2.8.6] - 2026-11-26

### Changed
- Plugin Manager shows this plugin's description in French, Spanish and
  German: its translations are now in i18n_fr.lua, where the catalogue
  (manifest.json) picks them up.

## [2.8.5] - 2026-11-24

### Changed
- The game is saved a few seconds after a move instead of after every one (a
  full rewrite of the settings file each time), and at once on close,
  suspend or power-off. Needs sudoku-common 1.12.0.

## [2.8.4] - 2026-11-24

### Changed
- Picks up sudoku-common 1.11.0: with the Dashboard installed, the title
  bar's close icon becomes a house that goes back to it.

## [2.8.3] - 2026-11-09

### Changed
- Shared sudoku-common 1.10.0: on 16×16, Expert is harder than Hard again
  (Hard keeps more clues). Other sizes are unchanged.

## [2.8.2] - 2026-11-06

### Changed
- Shared sudoku-common 1.9.0: Medium, Hard and Expert now each need their
  own kind of reasoning on 9×9 and larger grids, not only fewer givens. Easy
  is unchanged. The Daily Challenge grid may change once after updating.

## [2.8.1] - 2026-11-04

### Fixed
- A game no longer crashes when an outdated plugin is installed alongside:
  shared modules left behind by an older plugin are replaced by this
  plugin's own copy instead of being used as they are.

## [2.8.0] - 2026-11-04

### Changed
- 16×16 Hard and Expert games are generated about 1.5× faster, with exactly
  the same puzzles (the Daily Challenge is unchanged): worst case on a
  desktop, 16×16 Expert 0.21 → 0.14 s, 16×16 Hard 0.13 → 0.08 s — on a Kobo
  about 3.5 s instead of 5 s for the slowest grid. Smaller grids gain a few
  percent. The progress bar still shows when it takes a while.
- Shared sudoku-common 1.7.0 (incremental clue digging).
- Uses less memory: the game loads when you open it, not when KOReader
  starts, so it no longer takes memory or startup time while unplayed.

## [2.7.0] - 2026-11-04

### Changed
- New games are generated faster, with the same puzzles (the Daily Challenge
  is unchanged): worst case on a desktop, 16×16 Expert 1.06 → 0.21 s,
  16×16 Hard 0.9 → 0.13 s, 12×12 Expert 167 → 90 ms, 9×9 Expert 54 → 35 ms.
  On a Kobo that is about 5 s instead of 26 s for the slowest grid; the
  progress bar still shows when it takes a while.
- Shared sudoku-common 1.6.0: the deduction check behind every clue the
  generator digs out runs about twice as fast, with exactly the same
  deductions, so a given seed still deals the same puzzle.

## [2.6.0] - 2026-11-02

### Changed
- Listed under **Tools → Games → Sudoku** with the rest of the collection
  instead of its own Tools entry. Installed without any other game, it keeps
  its own entry.

## [2.5.0] - 2026-10-30

### Changed
- Redesigned play screen (sudoku-common 1.5.0): the board is larger, filling
  the room the controls leave, with the digit pad on one even row (two for
  12×12 and 16×16) and Note / Erase / Check / Hint / Undo in a full-width bar
  under the status line.
- The status line reads "9×9 · Medium · Empty: 45" and wraps in landscape
  instead of being cut off.
- The title-bar menu follows the order every game uses: New game, "Size: …",
  "Difficulty: …", "Show solution" / "Hide solution", Daily Challenge, Rules
  (it read "Grid: …", "Diff: …" and "Show result" / "Hide result", with Daily
  Challenge second).
- Once the puzzle is solved, the tool bar shows "New game" in place of
  Note/Erase/Check/Hint/Undo; an Undo that un-solves the grid brings the tools
  back.
- The rules now cover the other grid sizes (4×4 to 16×16) and the letters A
  to G that stand for 10 to 16.

### Fixed
- Digits overflowed their cells: the shared font fit accepted every size.
  Digits and notes now fit their cell on every screen.
- 16×16 notes were clipped: their font was too big for the tiny note cells,
  and box lines covered the first row of notes. Notes are now laid out inside
  the grid lines.
- "New game" in the Daily Challenge replaced today's puzzle with a random
  one. It now leaves the challenge for the regular game.

## [2.4.1] - 2026-10-02

### Fixed
- Restored the hint and status translations. This plugin shipped its own
  `i18n.lua` carrying 28 strings -- the hint explanations, "Tap a cell, then
  pick a number.", "There is a wrong value on the board." and the technique
  names. `package.loaded` is keyed by module name alone, so every
  `require("i18n")` on the device resolves to one module and the first plugin
  loaded wins it. Every plugin's `i18n_fr.lua` merges into that one shared
  table, where plugins silently overwrite each other's translations. On any
  install that also had an alphabetically earlier plugin, this plugin's module
  was never the one consulted and those 28 strings rendered in English even in
  French. They now live in `i18n_fr.lua`, which is merged into whichever
  module won, so they resolve either way. `i18n.lua` stays as the fallback for
  an install carrying no other plugin, but holds no strings of its own any
  more.

## [2.4.0] - 2026-10-01

### Added
- Play sessions are now recorded in the shared `game_stats.lua`, so the game
  finally appears in Dashboard's statistics. Every variant tracked its own
  saved grid but none of them ever reported a session, which is why they were
  all missing from the "most played" list however long you had played.
- `stopPlugin()` and `deletePluginSettings()`, the hooks KOReader 2026.07
  calls when a plugin is deleted from the device (PR #15240): the first closes
  an open game screen, the second drops this game's statistics row.

## [2.3.2] - 2026-09-30

### Fixed
- A digit conflicting with another was meant to stand out, but was painted
  with `Blitbuffer.COLOR_RED` -- a constant KOReader does not define. Its
  palette is greyscale only, so the colour came out `nil` and `renderUtf8Text`
  fell back to black: exactly the colour of a given digit. The conflict was
  invisible. It is now signalled by shape rather than colour -- the digit turns
  bold and gets a bar underneath it.

## [2.3.0] - 2026-09-30

### Added
- Generated puzzles are now guaranteed solvable by **pure deduction** — no
  guessing, ever. Previously only the uniqueness of the solution was checked,
  which is weaker: measured before the change, 35% of 9x9 "expert" grids and
  5% of "hard" ones could only be cracked by trying a digit and backtracking.
- Each difficulty is now a promise about technique, not just clue count:
  Easy never needs more than naked/hidden singles, Medium adds locked
  candidates and naked pairs, Hard adds hidden pairs and triples/quads,
  Expert adds X-Wing, Swordfish and XY-Wing.
- **Hint** button. Three taps: which row/column/box is about to give, then the
  technique and digit, then the value itself (undoable like any other move).
  Hints refuse to run while an entered value contradicts the solution, so they
  can never reason from a false premise.

### Changed
- Large grids generate considerably faster, since a dead end is now rejected by
  constraint propagation instead of a full backtracking search: 12x12 Expert
  3.5s -> 0.13s, 16x16 Expert over 60s -> 1.1s per grid.

### Fixed
- The shared game UI now speaks French (and Spanish/German) again. Its strings
  were going straight to KOReader's gettext, which knows none of them, so
  messages like "Hide result to keep playing." stayed English whatever the
  device language.

## [2.2.1] - 2026-07-15

### Fixed
- `require("grid_utils")` collided with the unrelated `grid_utils` module
  used by other game plugins sharing the same Lua VM, which could make the
  plugin fail to load depending on plugin load order. Renamed the shared
  module to `sudoku_grid_utils`.

## [2.2.0] - 2026-07-13

### Added
- "Expert" difficulty tier (~23-25 givens on 9×9), scaled proportionally for
  other grid sizes.

## [2.1.0] - 2026-07-08

### Added
- FR/EN translation via shared `i18n` module: buttons, menus, and status messages
  now appear in French when KOReader language is set to French.

## [2.0.0] - 2026-02-18

### Added
- Grid size selection: 4×4, 6×6, 9×9, 12×12 and 16×16 in a single plugin
- Landscape orientation: keypad and action buttons displayed to the right of the grid
- Digit buttons are greyed out and disabled when all instances of a digit are placed
- Code split into logical modules: `board.lua`, `board_widget.lua`, `screen.lua`


## [1.2.1]

### Fixed
- Notes overlap issue

## [1.2.0]

### Added
- Note mode improvements

## [1.1.0]

### Added
- Undo button

## [1.0.1]

### Fixed
- Selected row is darker; pins are bigger

## [1.0.0]

- Initial release
