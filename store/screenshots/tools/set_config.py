# -*- coding: utf-8 -*-
"""The Home Vault store set, frame by frame.

Every frame is a real capture from store/captures, written by the app's own
widget test (test/store_shots_test.dart). Nothing here draws an app screen: if a
capture is missing the frame cannot be built, which is the point.

`offset` moves the capture up inside the card, in capture pixels (the captures
are 1170 wide, three device pixels to the logical point). Every number below was
measured on this app's own captures, never copied from another app's set.

Re-measured at c215853. The app changed under the old set (Arabic prose
corrected, the insurer chapter's proofs and terms rewritten, an empty list no
longer drawing a totals card), so every row below moved and the old bottoms were
void. Two screens that filled an Apple frame before cannot any more: `records`
has no full-width gap between rows 1184 and the end of the capture, and `tools`
none between 1193 and the end, so on Apple both would be a card a third of the
canvas tall. They are in the Play set, whose window reaches a gap on both, and
they are named as missing from Apple rather than cropped short.
"""

APP = {
    "name_en": "Home Vault: Inventory & Claims",
    "name_ar": "خزنة المنزل: الجرد والمطالبات",
    "palette": dict(primary="#3B4A6B", paper="#F5F2EE", accent="#A8763E", ink="#191A1C"),
    "motif": "registergrid",
    "captures_dir": "store/captures",
    "captures_dir_play": "store/captures_play",
    "captures_commit": "ae2defa",
    "phone_bottom": True,
}

# capture, offset (en, ar), caption en, caption ar, height, bottom (en, ar)
APPLE = [
    # The room map: the app's own home, with the running total.
    ("rooms", (0, 0),
     "Every room, and what it would cost to refill",
     "كل غرفة، وتكلفة إعادة تأثيثها",
     None, (2639, 2571)),
    # One high-value item open: what a claim asks for.
    ("item", (0, 0),
     "The serial, the value, the warranty: what a claim asks for",
     "الرقم التسلسلي والقيمة والضمان: ما تطلبه المطالبة",
     None, (2653, 2657)),
    # The claim pack: what it holds, the totals, and the payout row.
    ("claim", (0, 0),
     "What a claim is made of, and what it pays",
     "ممّ تتكوّن المطالبة، وكم تدفع",
     None, (2489, 2475)),
    # The chapter where a blanket policy runs out.
    ("chapter_hv", (0, 0),
     "Where a blanket policy quietly runs out",
     "حيث تنتهي البوليصة العامة بصمت",
     None, (2559, 2619)),
    # The chapter an insurer's questions come from, first section open. The
    # caption counts nothing: the row count differs by language below the crop.
    ("chapter", (0, 0),
     "The kinds of proof an insurer asks for",
     "أنواع الأدلة التي يطلبها المؤمِّن",
     None, (2530, 2485)),
]

PLAY = [
    # The room map in the 9:16 window.
    ("rooms", (0, 0),
     "Every room, and what it would cost to refill",
     "كل غرفة، وتكلفة إعادة تأثيثها",
     None, (1816, 1699)),
    # The list, with the rooms as filters.
    ("records", (0, 0),
     # No item row reaches this window, so the caption counts what the frame
     # shows: the fourteen and the total, not a row it cannot see.
     "Fourteen items, and what they add up to",
     "أربعة عشر غرضاً، وما تجمعه",
     # 1640, in the paper between two rows. 1615 sat inside a line: the ink band
     # in this capture runs 1575-1616 (en) and 1575-1624 (ar), so the card's
     # bottom edge sliced the row's glyphs in both languages. The gap under it is
     # 1617-1663 in English and 1625-1663 in Arabic, and 1640 is in both.
     None, (1640, 1640)),
    # The calculators.
    ("tools", (0, 0),
     "What a room costs to refill, and what a claim pays",
     "كم تكلف إعادة تأثيث غرفة، وكم تدفع المطالبة",
     None, (1677, 1506)),
    # One item open.
    ("item", (0, 0),
     "The value, the warranty, and when it was bought",
     "القيمة والضمان وتاريخ الشراء",
     None, (1870, 1866)),
    # The blanket-policy chapter.
    ("chapter_hv", (0, 0),
     "Where a blanket policy quietly runs out",
     "حيث تنتهي البوليصة العامة بصمت",
     None, (1726, 1781)),
]

SEARCH = {}
FEATURE = {
    # The room map, because the promise below is what that screen actually
    # shows: rooms, the items in them, and the replacement value behind each.
    "capture": "rooms",
    "promise_en": "Every room, every item, and the replacement value behind each one",
    "promise_ar": "كل غرفة، وكل عنصر، وقيمة الاستبدال وراء كل منها",
}
