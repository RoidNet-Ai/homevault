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
    "captures_commit": "71f2592c66c092df2583a9a13f5a36ec6b9d87b5",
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
]

# Not in the set, and why:
# - `claim`: the claim pack, in English, prints "Expected payout" and its
#   waiting text in one row and the two overlap ("Expected payout tick what was
#   lost"). Arabic fits. A frame of a collision is a frame of the bug.
# - `chapter` (What an insurer actually asks for): the English title is cut to
#   "What an insurer actually asks f..." by the app bar in one line. Arabic
#   fits. Shot, held for the same reason.
# - `chapter_hv_ar` and the other Arabic frames are in the set; nothing else was
#   dropped for language reasons.

# Play, from store/captures_play: the same five screens and the same seeds,
# shot at 1080x1920 (360x640 logical) instead of 1170x2900.
#
# STATUS: provisional. The captures exist and these frames build, but the
# bottoms below are a first pass, not a solved set: the Play card shows about
# 1240-1340 capture rows and the first pass cuts the Bedroom card (01), the
# list card (02), the second calculator (04) and the expanded chapter card
# (05). They are measured next and the Play set ships only once each frame
# ends in a band. Do not list from this list yet.
PLAY = [
    ("rooms", (0, 0),
     "Every room, and what it would cost to refill",
     "كل غرفة، وتكلفة إعادة تأثيثها",
     None, (1670, 1699)),
    ("records", (0, 0),
     "Every item, with its value and the room it lives in",
     "كل غرض، بقيمته والغرفة التي يوجد فيها",
     None, (1647, 1644)),
    ("item", (0, 0),
     "The serial, the value, the warranty: what a claim asks for",
     "الرقم التسلسلي والقيمة والضمان: ما تطلبه المطالبة",
     None, (1683, 1687)),
    ("tools", (0, 0),
     "What a room costs to refill, what a claim pays, what time takes off",
     "كم تكلف إعادة تأثيث غرفة، وكم تدفع المطالبة، وماذا يأخذ الوقت",
     None, (1677, 1501)),
    ("chapter_hv", (0, 0),
     "Where a blanket policy quietly runs out",
     "حيث تنتهي البوليصة العامة بصمت",
     None, (1701, 1747)),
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
