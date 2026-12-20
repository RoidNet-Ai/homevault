# Home Vault: what was measured, and why each frame ends where it does

Two capture passes, both from `test/store_shots_test.dart` at `71f2592`
(stamped in `set_config.py` as `captures_commit`): `store/captures` at
1170x2900 for Apple, `store/captures_play` at 1080x1920 for Play. Same five
screens, same seeds, same taps. Each capture is the app's own widget tree at
phone size, with nothing drawn on top.

Apple canvas is 1290x2796. The phone card is 396pt at scale 2.9242 = 1158px
wide, so one capture pixel is 0.98974 canvas pixels and the card's top edge is
canvas row 660. A frame's bottom is `660 + row * 0.98974` for the last capture
row it shows.

## The method, so the next set measures rather than copies

Every number in this file came from the frame it describes, in this order:

1. **Find the card's top row in a rendered frame**, not in the canvas code: scan
   the PNG for the first row where the app's paper colour spans most of the
   card's width. Apple 660, Play 540. If a caption grows a line, this moves, so
   it is measured again after any caption change.
2. **Find the scale from two known features**, one in the capture and the same
   one in the frame. Apple 0.98974 (capture 1170 wide into a 1158 card), Play
   0.9104 (1080 into 984). A bottom B then shows capture rows
   `0 .. (B - card top) / scale`, and an offset o shows `o .. o + that`.
3. **Find the bands in the capture**: rows that are pure paper across the card
   width. A frame may only end on one of those. Blank rows *inside* a card are
   not bands - a card's fill is a different colour from the paper, and a card's
   border row is not paper either, which is what catches a cut that slices a
   card instead of stopping between two.
4. **Pick the band nearest the shared bottom line**, write the bottom, render,
   and **check on the rendered frame that the last paper row equals the bottom
   minus one**. That last check is the one that catches a card starting where
   the numbers said there was paper; it has caught it three times.
5. Where no band is reachable - the records list is one container taller than
   the card - the frame ends in the blank between two rows of that container,
   with no glyph and no divider cut, and this file says so for that frame.

## One set, two languages

The two languages do not show the same amount of a screen, and that is the
rule, not an exception. Arabic cards are usually shorter, so an Arabic frame at
the same bottom line reaches further down the same list: Play 04 shows three
calculators in Arabic and two in English, and 05 shows one more chapter card in
Arabic. Each frame is the honest crop for its own language, and its caption
names only what that crop shows. Where a caption would have to promise the same
thing in both languages, the shorter crop sets the words for both.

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

## Play

Captures: `store/captures_play`, same test, second pass at 1080x1920 (360x640
logical at 3x), same five screens, same seeds, same taps.

Geometry, measured on the rendered Play frames: canvas 1080x1920, card top row
540, and one capture row is 0.9104 canvas rows (the capture is 1080 wide, the
card 984). A bottom B shows capture rows `0 .. (B - 540) / 0.9104`; at B=1860
that is 1450 of the capture's 1920 rows, so a Play frame shows less of a screen
than an Apple frame and its caption has to be written for what it shows.

| # | capture | card bottom (en/ar) | what the frame shows |
|---|---------|---------------------|----------------------|
| 01 | rooms | 1806 / 1689 | the home's details, the $22,600 / 14 totals, and the Bedroom card complete |
| 02 | records | 1599 / 1599 | the header, the search, the room filters, and the $22,600 totals card |
| 03 | item | 1860 / 1860 | Item, Room, Category, Replacement value, Bought on, Warranty ends |
| 04 | tools | 1664 / 1860 | English reaches two calculators, Arabic three |
| 05 | chapter_hv | 1694 / 1749 | the chapter's intro and the first expanded card with its two answered steps |

Every one of the ten ends on a paper row (checked on the rendered frame, last
paper row = bottom - 1), and every caption names only what its own crop shows:
02 says "14 records, and the filters that cut them down" because the list
itself is below the Play card, and 03 says "the value, the warranty, the room"
because the serial is below it. Those are the Play captions, not the Apple ones.

No screen was dropped for Play: all five have an honest frame at this height.
