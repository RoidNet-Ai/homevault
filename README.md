# Home Vault: Inventory & Claims

A home inventory by room: photos, receipts, serial numbers, warranty dates and replacement values, with a claim pack you can export after a fire, flood or theft.

خزنة المنزل: الجرد والمطالبات

## What it is

Room by room, item by item: what it is, what it cost, when the warranty ends, and a photo of the receipt. The app totals the replacement value of the home and exports a claim pack as a PDF, so an insurance conversation starts with a list instead of a memory.

## Build

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Store identity

- Package: `com.roidnet.homevault`
- Repo: `homevault`
- Ads and purchases are wired but inert until their ids exist: an empty id means
  no ad is requested and billing stays unconfigured.
