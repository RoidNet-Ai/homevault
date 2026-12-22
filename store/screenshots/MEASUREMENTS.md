# How these frames were measured

Captures are the app's own widget tree at phone size, written by
`test/store_shots_test.dart` into `store/captures` (Apple) and
`store/captures_play` (Play). This set was shot from
**53d72db4f67f8084a16740d7d159c6595ab24460**, on c215853, where the icon font
became a hard requirement: a capture with no icon font now fails instead of
drawing empty boxes and passing.

## Geometry

| | canvas | card top | scale (device px per capture px) |
|---|---|---|---|
| Apple 6.7in | 1290x2796 | 660 | 0.98974 (1158/1170) |
| Play 9:16 | 1080x1920 | 540 | 0.9078 measured |

`bottom` is a canvas y, not a capture row: `canvas_y = card_top + capture_row *
scale`. Put it inside a gap.

## Method

1. Delete both capture dirs, run the widget test, commit the captures alone.
2. On the capture, find the gaps: rows where every sampled pixel is the page
   background. A card edge is not a gap; a shadow or a hairline divider closes
   one.
3. Render, then map the rendered card's bottom edge back to a capture row and
   confirm it is inside the gap.
4. Look at every frame in both languages.

A frame is evidence, a layout test is a shape check, and neither substitutes for
the other.

## The set

Apple, five frames:

| # | capture | bottom en | bottom ar | ends in |
|---|---|---|---|---|
| 01 | rooms | 2639 | 2571 | the gap under the last room row |
| 02 | item | 2653 | 2657 | the gap under the barcode field |
| 03 | claim | 2489 | 2475 | the gap under the export button, before "What was lost" |
| 04 | chapter_hv | 2559 | 2619 | the gap under the last category row |
| 05 | chapter | 2530 | 2485 | the gap under the last proof row |

Play, five frames: rooms 1816/1699, records 1615/1615, tools 1677/1506, item
1870/1866, chapter_hv 1726/1781.

## What is missing, and why

`records` and `tools` are in the Play set and not in the Apple set. At c215853
neither screen has a full-width gap inside the rows an Apple canvas can show:
records' last gap ends at row 1184 and tools' at 1193, both leaving a card
around 42 percent of the canvas tall, and the next gap on either is past row
2400. A shorter card is not a frame this set ships, so Apple names them missing
rather than cropping them short. Play's window reaches a real gap on both.

Two captions are written against the crop rather than the screen. Play's records
frame reaches no item row, so its caption counts what the frame shows, the
fourteen and the total. Play's item frame stops at the warranty date, so its
caption does not promise the serial number.

## Re-stamped at ae2defa (origin/main merged into the set branch)

The set was stamped 53d72db, shot on c215853, and the set branch never carried the app code
merged since (lib/core/l10n.dart gained arUnit and countedNoun, plus the manifest and plist
escapes). origin/main has no store/ directory at all: the harness and the set live only on
store-art/homevault2, so main was merged into the branch and both capture dirs were deleted and
re-shot at ae2defa.

The captures came back byte-identical, and so did all twenty frames, in both languages. The l10n
change does not reach any screen this set shows. Only the stamp moved, which is now what proves the
frames describe the merged build rather than the one they were shot on.

The set now carries a feature graphic, graphics/<lang>/feature.png, built from the `rooms` capture
with a promise line that names only what that screen shows: rooms, their items, and the replacement
value behind each. `SEARCH` stays empty: a 1290x2796 ad creative is not a store asset.

render.py used to die on an empty `FEATURE` or `SEARCH` block with a KeyError, after the English
frames and before Arabic, leaving ten files that looked like a set. Both call sites now return 0 on
an empty block. That failure mode is worth remembering: the output was not an error a person would
notice, it was a set with a language missing.
