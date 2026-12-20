# -*- coding: utf-8 -*-
"""The Home Vault store set, frame by frame.

Every frame is a real capture from store/captures, written by the app's own
widget test (test/store_shots_test.dart). Nothing here draws an app screen: if a
capture is missing the frame cannot be built, which is the point.

`offset` moves the capture up inside the card, in capture pixels (the captures
are 1170 wide, three device pixels to the logical point). Every number below was
measured on this app's own captures, never copied from another app's set.
"""

APP = {
    "name_en": "Home Vault: Inventory & Claims",
    "name_ar": "خزنة المنزل: الجرد والمطالبات",
    "palette": dict(primary="#3B4A6B", paper="#F5F2EE", accent="#A8763E", ink="#191A1C"),
    "motif": "registergrid",
    # Captures live here, not in test/goldens: they are store art, not
    # regression goldens.
    "captures_dir": "store/captures",
    # Play is shot at 1080x1920 by the same test, in its own pass.
    "captures_dir_play": "store/captures_play",
    "captures_commit": "e77844452f63c2973008a00e26ec3af6af0ac111",
    # The card's bottom edge is one line for the set, so every frame ends where
    # the next one does; a frame whose language cannot reach it without cutting
    # a card ends in the nearest gap below instead, and says so here.
    "phone_bottom": True,
}

# capture, offset (en, ar), caption en, caption ar, height, bottom (en, ar)
#
# Offsets are capture rows, measured on the captures named above. The rule is
# the same one the set is built on: the first and the last visible row must both
# fall in a band with no card pixel and no ink.
APPLE = [
    # The room map: the app's own home, with the running total.
    ("rooms", (0, 0),
     "Every room, and what it would cost to refill",
     "كل غرفة، وتكلفة إعادة تأثيثها",
     None, (2625, 2564)),
    # The list every item lives in, with the rooms as filters.
    ("records", (0, 0),
     "Every item, with its value and the room it lives in",
     "كل غرض، بقيمته والغرفة التي يوجد فيها",
     None, (2600, 2650)),
    # One high-value item open. The frame ends after the barcode field, in the
    # blank above the receipt section: the receipt button and the note sit
    # below the tallest card the canvas allows, so the frame stops before the
    # section heading rather than dangling it at the card edge.
    ("item", (0, 0),
     "The serial, the value, the warranty: what a claim asks for",
     "الرقم التسلسلي والقيمة والضمان: ما تطلبه المطالبة",
     None, (2529, 2533)),
    # The three calculators.
    ("tools", (0, 0),
     "What a room costs to refill, what a claim pays, what time takes off",
     "كم تكلف إعادة تأثيث غرفة، وكم تدفع المطالبة، وماذا يأخذ الوقت",
     None, (2650, 2650)),
    # The chapter where a blanket policy runs out. English opens 29 rows down:
    # the row above is empty paper, and starting there is what puts its last row
    # in the 2037-2145 band without touching the title.
    ("chapter_hv", (29, 0),
     "Where a blanket policy quietly runs out",
     "حيث تنتهي البوليصة العامة بصمت",
     None, (2500, 2588)),
    # The claim pack: what the pack holds now, the totals, and the payout row.
    # Each language ends at its own card's bottom edge, above "What was lost":
    # English at 2431 (capture row 1790), Arabic at 2347 (capture row 1705),
    # because the Arabic payout row holds one line where English needs two, so
    # the Arabic card is 88 capture rows shorter. The shared bottom that suited
    # English ran the Arabic frame past its card and onto the heading.
    ("claim", (0, 0),
     "What a claim is made of, and what it pays",
     "ممّ تتكوّن المطالبة، وكم تدفع",
     None, (2432, 2348)),
    # The chapter an insurer's questions come from, with its first section open.
    # Both end in the gap after the last accordion row and before the
    # "select all" card below it: English at capture row 2002 (gap 1995-2024),
    # Arabic at 1980 (gap 1950-2009). The shared bottom that suited English put
    # the Arabic frame on the select-all card's top edge, a sliver of a card.
    # The caption names no number: the list has five rows in both languages,
    # English's taller rows put the fifth below the frame, and Arabic's shorter
    # rows fit all five, so "four" would be true of one frame and false of the
    # other. A caption that counts rows is only honest when both crops end at
    # the same row.
    ("chapter", (0, 0),
     "The kinds of proof an insurer asks for",
     "أنواع الأدلة التي يطلبها المؤمِّن",
     None, (2642, 2620)),
]

# Nothing is held back now. `claim` and `chapter` were shot and held while the
# payout row overlapped in English and the chapter title was cut by the app bar;
# both were fixed upstream, both were re-shot on the captures above, and both
# are in the set as 06 and 07. No screen is dropped for either language.

# Play, from store/captures_play: the same five screens and the same seeds,
# shot at 1080x1920 (360x640 logical) instead of 1170x2900.
#
# The bottoms are solved against the Play captures: each lands in a paper band,
# checked on the rendered frame (last paper row = bottom - 1), and no caption
# grew a line that moved the card's top off 540. The captions are written
# against what each Play crop shows, not carried over from the taller Apple
# crop: Play shows less of a screen, so it promises less.
PLAY = [
    ("rooms", (0, 0),
     "The total, and the rooms behind it",
     "الإجمالي، والغرف التي يتكوّن منها",
     None, (1806, 1689)),
    ("records", (0, 0),
     "14 records, and the filters that cut them down",
     "14 سجلاً، والمرشّحات التي تقسّمها",
     None, (1599, 1599)),
    ("item", (0, 0),
     "The value, the warranty, the room: what a claim asks for",
     "القيمة والضمان والغرفة: ما تطلبه المطالبة",
     None, (1860, 1860)),
    ("tools", (0, 0),
     "What a room costs to refill, and what a claim pays",
     "كم تكلف إعادة تأثيث غرفة، وكم تدفع المطالبة، وماذا يأخذ الوقت",
     None, (1664, 1860)),
    ("chapter_hv", (0, 0),
     "Where a blanket policy quietly runs out",
     "حيث تنتهي البوليصة العامة بصمت",
     None, (1694, 1749)),
]

SEARCH = {
    "capture": "rooms",
    "claim_en": "A house, priced room by room",
    "claim_ar": "بيت، مُقيَّم غرفةً غرفة",
    "phone_top": 1080,
    "headline_size": 118,
}

FEATURE = {
    "capture": "records",
    "promise_en": "Photograph it, price it, and the claim pack builds itself.",
    "promise_ar": "صوّره، قيّمه، ويُبنى ملف المطالبة وحده.",
}
