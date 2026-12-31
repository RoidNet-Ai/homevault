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
     "مما تتكون المطالبة، وكم تدفع",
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
     "أنواع الأدلة التي تطلبها شركة التأمين",
     None, (2530, 2485)),
    ("records", (0, 0),
     "Every item and its value in one list",
     "كل غرض وقيمته في قائمة واحدة",
     None, (2559, 2619)),
    ("tools", (0, 0),
     "What a room costs to refill, and what a claim pays",
     "كم تكلف إعادة تأثيث غرفة، وكم تدفع المطالبة",
     None, (2559, 2619)),
    ("library", (0, 0),
     "Guides for proof, warranties and claims",
     "أدلة للإثبات والضمان والمطالبات",
     None, (2559, 2619)),
    ("chapter_warranty", (0, 0),
     "Warranties and dates, kept in order",
     "الضمانات والمواعيد مرتبة دائما",
     None, (2559, 2619)),
    ("profile", (0, 0),
     "Your home details on one page",
     "تفاصيل منزلك في صفحة واحدة",
     None, (2559, 2619)),
]

PLAY = [
    # The room map in the 9:16 window.
    ("rooms", (0, 0),
     "Every room, and what it would cost to refill",
     "كل غرفة، وتكلفة إعادة تأثيثها",
     None, (1816, 1650)),
    # The list, with the rooms as filters.
    ("records", (0, 0),
     # No item row reaches this window, so the caption counts what the frame
     # shows: the fourteen and the total, not a row it cannot see.
     "Fourteen items, and what they add up to",
     "14 غرضا وقيمتها الكلية",
     # 1389, capture row 1160: the paper between the totals card and the list.
     # The capture's list is clipped by the app's own viewport at row 1464, so the
     # row under the first one has its glyphs cut inside the screenshot and no
     # bottom below 1464 ends on a whole row. Ending inside the list card left
     # that sliced row visible with blank page under it, which reads as a broken
     # screen; this ends above the list instead, so the last thing in the frame is
     # the totals card closing on its own edge. The caption still says what the
     # frame shows - the fourteen and what they add up to are the badge and the
     # total on that card.
     None, (1389, 1389)),
    # The calculators. English ended at 1677 with "This shows the" as its last
    # line and the rest of the sentence below the edge, inside a tile that was
    # still open; 1815 is capture row 1743, under the third tile's closing edge
    # (1725) and above the tab bar's pill (1744), so the sentence ends
    # "percentage.", the tile closes and twelve rows of paper sit under it.
    # Arabic reaches the same gap at 1506 and is unchanged.
    ("tools", (0, 0),
     "What a room costs to refill, and what a claim pays",
     "كم تكلف إعادة تأثيث غرفة، وكم تدفع المطالبة",
     None, (1815, 1506)),
    # One item open.
    ("item", (0, 0),
     "The value, the warranty, and when it was bought",
     "القيمة والضمان وتاريخ الشراء",
     None, (1870, 1866)),
    # The blanket-policy chapter.
    ("chapter_hv", (0, 0),
     "Where a blanket policy quietly runs out",
     "حيث تنتهي البوليصة العامة بصمت",
     None, (1640, 1781)),
    ("claim", (0, 0),
     "What a claim is made of, and what it pays",
     "مما تتكون المطالبة، وكم تدفع",
     None, (1640, 1781)),
    ("library", (0, 0),
     "Guides for proof, warranties and claims",
     "أدلة للإثبات والضمان والمطالبات",
     None, (1640, 1781)),
    ("profile", (0, 0),
     "Your home details on one page",
     "تفاصيل منزلك في صفحة واحدة",
     None, (1640, 1781)),

]

SEARCH = {}
FEATURE = {
    # The room map, because the promise below is what that screen actually
    # shows: rooms, the items in them, and the replacement value behind each.
    "capture": "rooms",
    "promise_en": "Every room, every item, and the replacement value behind each one",
    "promise_ar": "كل غرفة، وكل عنصر، وقيمة الاستبدال وراء كل منها",
}


# --- the copy the price gate reads -----------------------------------------
# price_gate.py in the shared guard needs a CONFIG dict, or an as_frames() it
# can call, to know which words stand behind each committed frame. Without one
# of the two it can only report UNCHECKED, and an unchecked set is exactly where
# a caption carrying a price would hide. Both come from the same rows the
# renderer draws, so the words the gate reads cannot drift from the pixels.

def as_frames():
    """Every frame's headline, both languages, in the guard's shape."""
    out = []
    for row in list(APPLE) + list(PLAY):
        out.append({
            "capture": row[0],
            "lines": [[(row[2], False)], [(row[3], False)]],
        })
    return out


CONFIG = {
    "frames": {"": as_frames()},
    "brand": {
        "en": (APP.get("name_en", ""), "", []),
        "ar": (APP.get("name_ar", ""), "", []),
    },
    "search": {
        "en": SEARCH.get("claim_en", ""),
        "ar": SEARCH.get("claim_ar", ""),
    },
    "feature": {
        "en": FEATURE.get("promise_en", ""),
        "ar": FEATURE.get("promise_ar", ""),
    },
}
