# Home Vault: what was measured, and why each frame ends where it does

Captures are `store/captures`, shot by `test/store_shots_test.dart` from
`f82e488` (stamped in `set_config.py` as `captures_commit`). Each capture is
1170x2900: the app's own widget tree at phone size, no drawing on top.

Apple canvas is 1290x2796. The phone card is 396pt at scale 2.9242 = 1158px
wide, so one capture pixel is 0.98974 canvas pixels and the card's top edge is
canvas row 660. A frame's bottom is `660 + row * 0.98974` for the last capture
row it shows.

## Frames

| # | capture | offset (en/ar) | card bottom (en/ar) | where it ends |
|---|---------|----------------|---------------------|----------------|
| 01 | rooms | 0 / 0 | 2625 / 2564 | after the third room card (Office / المكتب), in paper |
| 02 | records | 0 / 0 | 2600 / 2650 | between two rows inside the list card (see below) |
| 03 | item | 0 / 0 | 2529 / 2533 | after the barcode field, in the blank above the receipt section |
| 04 | tools | 0 / 0 | 2650 / 2650 | in the paper under the third calculator |
| 05 | chapter_hv | 29 / 0 | 2500 / 2588 | in paper after the last card each language reaches |

Two frames need saying out loud:

- **02 records.** The item list is one container card taller than the screen,
  so there is no gap outside a card anywhere the card can reach. The frame ends
  between two rows inside that card, in the blank under a complete row: no
  glyph and no divider is cut. The next row starts below the frame.
- **03 item.** The receipt button and the notes box sit below the tallest card
  the canvas allows (canvas 2796). The frame ends after the barcode field
  rather than dangling the "Receipt photo" heading at the card's edge with its
  button cut off.
- **05 chapter_hv.** Arabic reaches one card further than English, because the
  Arabic cards are shorter. Each language ends in paper; the count of cards in
  the crop differs by one and that is the honest crop for each.

## The repeated numbers in the seed

So that a caption can be checked against them:

- **$22,600** is the replacement value of all fourteen items: Bedroom 7,900,
  Living room 4,850, Office 3,750, Kitchen 3,600, Storage 1,400, Bath 1,100.
- **14** is the item count, and the same 14 records the Items list totals.
- **3 items** under the first three room cards is the count in each of those
  rooms, not a total.

The house is priced in USD. The high-value item is a watch at $4,800 with
serial AX-4471-88, and its note records that it was bought at Arden Hill
Furnishings with the serial on the back of the case.

## Shot and held

- `claim`: in English the claim pack prints "Expected payout" and its waiting
  text in one row and the two overlap. Arabic fits. A frame of a collision is a
  frame of the bug, so it is not in the set.
- `chapter` (What an insurer actually asks for): the English title is cut to
  "What an insurer actually asks f..." by the app bar. Arabic fits.
- Google Play: no frame ships. The screens that fit the Apple card at these
  offsets have no band pair at Play's 1080x1920 card height. Play needs the
  captures re-shot at 1080x1920, not a crop of these.

## The sentence that counted

`assets/content.json`, chapter `highvalue`: the subtitle used to say "The five
categories where a blanket policy quietly runs out." over four category items
(`hv-1`..`hv-4`, plus two section items `h4`, `h5`). Fixed in `eb598a3` by
taking the number out of the sentence - "The categories where a blanket policy
quietly runs out." - rather than adding a category (which would mean inventing
how insurers treat it) or saying four (true today, wrong the day a category is
added). The captures were re-shot after the fix (`71f2592`), and only frames 05
changed.

## Play, in progress

Captures: `store/captures_play`, same test, second pass at 1080x1920 (360x640
logical at 3x), same five screens, same seeds.

Geometry, measured on the rendered Play frames, not assumed: the Play canvas is
1080x1920, the card's top edge is canvas row 540, and one capture row is 0.9104
canvas rows (the capture is 1080 wide and the card is 984 wide). So a frame
bottom B shows capture rows `0 .. (B - 540) / 0.9104`, and the default bottom
1760 shows about 1340 of the capture's 1920 rows.

Card top edges in the Play `rooms` frame at bottom 1760: 794 (the home's
details), 1240 (the totals card), 1477 (Bedroom), 1649 (next). Read the gaps
just above those numbers as the candidate cut rows.

Status: not solved. The first pass cut a card in 01, 02, 04 and 05. The PLAY
list in `set_config.py` carries a STATUS line saying so, and no Play PNGs are
in the tree yet.
