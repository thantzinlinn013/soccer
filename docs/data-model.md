# Data Model — ဘောလုံးကွင်း ဘွတ်ကင် & ဝင်ငွေ/ထွက်ငွေ စာရင်း

> **Status:** Draft v1.2 — Phase 10 multi-tenant SaaS + online booking/MMQR + owner booking archive/notices + location-based pricing
> **Database:** MongoDB Atlas (cloud) + SQLite (local)
> **Last updated:** 2026-12-24

---

## 1. Overview

| Collection | အကြောင်းအရာ |
| ---------- | ------------ |
| `owners` | ကွင်းပိုင်ရှင် အကောင့် (phone/password hash, field, publicId, status, plan, expiry, locationId) |
| `settings` | Owner တစ်ဦးချင်း app setting (`_id = ownerId`) — language, slot, ownerPhone |
| `bookings` | ဘွတ်ကင် / ပွဲ မှတ်တမ်း (owner-scoped) |
| `onlineBookings` | Client online booking request + MMQR prepayment + archive metadata (owner-scoped) |
| `expenses` | ထွက်ငွေ မှတ်တမ်း (owner-scoped) |
| `payments` | Manual subscription payment notice (pending/approved/rejected) |
| `platformSettings` | Platform-wide location pricing (`locations`: Region/State · Township · monthly fee) + KBZPay/WavePay/bank အချက်အလက် (singleton) |
| `revokedtokens` | Refresh/logout လုပ်ထားတဲ့ `jti` (TTL) |

> PIN/recovery hashes ကို server မှာ လုံးဝ မသိမ်းတော့ပါ။ Device local (Keychain/Keystore + SQLite mirror) မှာပဲ သိမ်းသည်။

**သိမ်းဆည်းမှု မူဝါဒ**

- ငွေပမာဏ = MMK, **integer** (ကျပ်)
- `date` = `"YYYY-MM-DD"` (Myanmar local date) — timezone ပြဿနာ ရှောင်ရန် string သိမ်း
- `startTime` / `endTime` = `"HH:mm"` (24-hour, storage/API) — UI (app + public schedule + admin) တွင် 12-hour AM/PM ဖြင့် ပြသည်
- `createdAt` / `updatedAt` = UTC `Date`; booking `cancelledAt` သည် true UTC instant (sync push မလုပ်ရသေးသော local pending row ပါ true UTC ဖြစ်ပြီး Myanmar wall clock နှင့် နှိုင်းရန် +6:30 ထည့်တွက်သည်)
- `_id` = **UUID string** (offline မှာ generate လုပ်နိုင်ရန်)
- Local DB = **SQLite** (encryption မသုံး)

---

## 2. Collection: `owners`

| Field | Type | Required | Default | မှတ်ချက် |
| ----- | ---- | -------- | ------- | -------- |
| `_id` | string (UUID) | ✅ | — | ownerId (JWT subject) |
| `phone` | string | ✅ | — | normalize လုပ်ထားသော unique ဖုန်းနံပါတ် |
| `passwordHash` | string | ✅ | — | bcrypt hash (စကားဝှက် ≥ ၆ လုံး) |
| `ownerName` | string | ✅ | — | ၁–၁၀၀ စာလုံး |
| `fieldName` | string | ✅ | — | ၁–၁၂၀ စာလုံး |
| `publicId` | string | ✅ | — | unique ၁၀ လုံး hex — public schedule slug |
| `status` | string | ✅ | `"active"` | `active` \| `suspended` |
| `plan` | string | ✅ | `"trial"` | `trial` \| `monthly` \| `yearly` \| `custom-{N}m` (payment approve/admin extend မှ သတ်မှတ်; global plan catalog မရှိ) |
| `planMonths` | int | ✅ | `0` | စုစုပေါင်းခွင့်ပြုလ (cumulative across extend/approve); trial = 0 |
| `planExpiresAt` | Date | ✅ | register + 7d | subscription expiry (UTC) |
| `locationId` | string \| null | ❌ | `null` | admin-assigned pricing location id (`platformSettings.locations`); မသတ်မှတ်ရသေးရင် `null` |
| `createdAt` / `updatedAt` | Date | ✅ | — | timestamps |

**Derived fields (`publicOwner`)**: `id`, `phone`, `ownerName`, `fieldName`, `publicId`, `status`, `plan`, `planMonths`, `planExpiresAt`, `locationId`, `location` (`{ id, region, township, monthlyPrice }` \| `null` — `platformSettings.locations` မှ **live** resolve), `access` (`active` \| `expired` \| `suspended`), `trial` boolean, `remainingMonths` / `remainingDays` / `remainingDaysTotal`။

- `access` = `suspended` (status suspended) သို့မဟုတ် `expired` (`planExpiresAt <= now`) သို့မဟုတ် `active`။
- Trial = register + 7d; durationDays(months) = `months === 12 ? 365 : months * 30`; extend/approve က `max(now, currentExpiry)` ကနေ တွက်။ `planMonths` မရှိတဲ့ legacy owner ကို plan `yearly`=12 / တစ်ခြား=1 ဟု derive။ Extend/approve တိုင်း `planMonths = effectivePlanMonths(owner) + durationMonths`။ Admin correction `setOwnerPlanMonths` က expiry ကို `(new − old) × 30d` ချိန်ညှိသည်။
- `remainingMonths` / `remainingDays` / `remainingDaysTotal` ကို `remainingPlanDuration(planExpiresAt, now)` မှ တွက်သည် — Myanmar calendar date (UTC+6:30) ကွာခြားရက် `totalDays` ကို ၃၀ ရက်လဖြင့် `months = floor(totalDays / 30)`, `days = totalDays % 30`; expiry ကုန်ပြီးဆိုရင် ၀။ ဥပမာ Dec 23, 2026 → May 22, 2027 = 150 ရက် = `5 months 0 days`။ Admin owner card badge သည် ဒီ derived values ကို ပြပြီး expiry နှင့် အမြဲကိုက်ညီသည်။
- `location` သည် derived/live — admin က location fee ပြောင်းလျှင် assigned owners အားလုံး၏ response တွင် ချက်ချင်းထင်ဟပ်; payment record ရဲ့ `amount` ကို မပြောင်းပါ။ Location ဖျက်လျှင် affected owners ၏ `locationId` ကို `null` ပြောင်းသည်။

---

## 3. Collection: `settings`

Owner တစ်ဦးစီအတွက် document တစ်ခု (`_id = ownerId`)။ Server-side copy တွင် PIN/recovery/lockout မရှိတော့။

| Field | Type | Required | Default | မှတ်ချက် |
| ----- | ---- | -------- | ------- | -------- |
| `_id` | string | ✅ | ownerId | owner တစ်ဦးစီအတွက် singleton |
| `currency` | string | ✅ | `"MMK"` | |
| `slotMinutes` | int | ✅ | `60` | |
| `defaultPrice` | int | ❌ | `null` | booking form အလွယ် ဖြည့်ရန် |
| `language` | string | ✅ | `"my"` | `my` \| `en` |
| `ownerPhone` | string | ❌ | `null` | public schedule page မှာ ပြမယ့် ကွင်းပိုင်ရှင် ဖုန်းနံပါတ် (max 30) |
| `onlineBookingEnabled` | boolean | ✅ | `false` | public online booking/MMQR ဖွင့်/ပိတ် (owner active ဖြစ်ရမည်) |
| `onlineBookingPrice` | int | ❌ | `null` | စိတ်ကြိုက် online booking ဈေးနှုန်း; `null` ဆိုရင် `defaultPrice` ပြီးရင် `15000` fallback |
| `paymentAccountName` / `paymentAccountPhone` | string | ❌ | `null` | hold ရသူ client ကိုသာ ပြမည့် MMQR/အကောင့်အချက်အလက် |
| `paymentQrImage` | string | ❌ | `null` | Client က PNG/JPEG/WebP data URL (≤600k chars) သို့မဟုတ် https URL ပို့နိုင်; R2 configured ဆိုရင် server က R2 တင်၍ https URL ကို သိမ်း (legacy data URL များကို migration မလုပ်မချင်း ဆက်ပံ့ပိုး) |
| `paymentInstructions` | string | ❌ | `null` | QR အောက်က ညွှန်ကြားချက် |
| `schemaVersion` | int | ✅ | `1` | migration |
| `createdAt` | Date | ✅ | — | |
| `updatedAt` | Date | ✅ | — | sync |

> Device SQLite `settings` row (singleton `app-settings`) မှာ PIN hash/salt၊ recovery code hash/salt၊ `failedAttempts`/`lockUntil` (device-only lockout)၊ `biometricEnabled`၊ `themeMode` (`system`/`light`/`dark`) နှင့် account profile cache (`accountPhone`, `ownerName`, `fieldName`, `publicId`, `subscriptionPlan`, `subscriptionMonths`, `subscriptionExpiresAt`, `accessMode`) ကို သိမ်းသည်။ Theme/language သည် sign out ပြီးလည်း ကျန်သည်။

---

## 4. Collection: `bookings`

| Field | Type | Required | Default | မှတ်ချက် |
| ----- | ---- | -------- | ------- | -------- |
| `_id` | string (UUID) | ✅ | — | client generate |
| `ownerId` | string | ✅ | — | owner သီးသန့် (JWT subject) |
| `teamName` | string | ✅ | — | အသင်းနာမည် |
| `phone` | string | ❌ | `null` | ဖုန်းနံပါတ် |
| `date` | string `YYYY-MM-DD` | ✅ | — | ကန်မယ့်ရက် |
| `startTime` | string `HH:mm` | ✅ | — | စတင်ချိန် |
| `durationMinutes` | int | ✅ | `60` | ကြာချိန် |
| `endTime` | string `HH:mm` | ✅ | — | start + duration (derive) |
| `price` | int | ✅ | — | ကွင်းခ (ဝင်ငွေ) |
| `deposit` | int | ❌ | `null` | ကြိုတင်ငွေ (optional) |
| `depositRefunded` | boolean | ❌ | `null` | Cancel ရင် အမ်း/မအမ်း (`null` = မသက်ဆိုင်) |
| `status` | string | ✅ | `"booked"` | `booked` \| `completed` \| `cancelled` |
| `completedAt` | Date | ❌ | `null` | completed ဖြစ်ချိန် |
| `cancelledAt` | Date | ❌ | `null` | cancel ဖြစ်ချိန် |
| `note` | string | ❌ | `null` | မှတ်ချက် |
| `createdAt` | Date | ✅ | — | |
| `updatedAt` | Date | ✅ | — | sync အတွက် |

**Indexes**

| Index | အကြောင်းရင်း |
| ----- | ------------ |
| `{ ownerId: 1, date: 1, startTime: 1 }` — partial, `status: { $in: ["booked","completed"] }`, unique | Owner တစ်ဦးအတွင်း slot ထပ် မဖြစ်ရန် |
| `{ ownerId: 1, date: 1 }` | နေ့စဉ် list (owner-scoped) |
| `{ ownerId: 1, status: 1, date: 1 }` | report queries (owner-scoped) |

**Status lifecycle**

```
booked ──(endTime ကုန် / manual)──▶ completed
   │
   ├──(customer cancel / owner cancel)──▶ cancelled
   └──(no-show)──────────────────────────▶ cancelled
```

> No-show ကို သီးသန့် status မထားဘဲ `cancelled` အနေနဲ့ မှတ်မည်။
>
> **Advance cancellation rule (latest):** `cancelledAt` (true UTC → Myanmar wall clock) သည် `date + startTime` မတိုင်မီဖြစ်လျှင် အဲဒီ cancelled booking ကို slot release သာ အဖြစ် သတ်မှတ်သည် — day view slot လွတ်/ပြန်ဘွတ်ကင်ရပြီး နေ့စဉ် cancelled count/list (`/reports/daily` နှင့် app `DayStats`) မှ ဖယ်သည်။ Late cancellation (cancel ချိန် ≥ start) က cancelled စာရင်း/count ထဲ ပါသည်။ Record ကို ဘယ်တော့မှ မဖျက်ဘဲ သိမ်းထားပြီး မအမ်း deposit ကို ဝင်ငွေဆက်တွက်သည်။

**Owner delete cascade (latest)**

Admin က `DELETE /admin/owners/:id` လုပ်ရင် ထို owner ၏ `bookings`, `expenses`, `expenseCategories`, `onlineBookings`, `settings` (`_id = ownerId`) နှင့် `owners` document ကို ဖျက်သည်။ `payments` ကို **မဖျက်ဘဲ** audit အတွက် ချန်ထားသည် — admin payments list တွင် `owner: null` ဖြစ်ပြီး UI က `Deleted owner` ပြသည်။ ဖျက်ခံရသော owner token သည် auth middleware တွင် owner မရှိတော့၍ `401 UNAUTHORIZED` ဖြစ်သည်။

**ဥပမာ document**

```json
{
  "_id": "8f14e45f-ea3b-4c1a-9b1e-2c1d5a7f0001",
  "ownerId": "owner-uuid",
  "teamName": "Yangon United FC",
  "phone": "09xxxxxxxxx",
  "date": "2026-12-13",
  "startTime": "19:00",
  "durationMinutes": 60,
  "endTime": "20:00",
  "price": 30000,
  "deposit": 10000,
  "depositRefunded": false,
  "status": "cancelled",
  "completedAt": null,
  "cancelledAt": "2026-12-13T09:00:00Z",
  "note": "မလာခဲ့ပါ",
  "createdAt": "2026-12-13T08:00:00Z",
  "updatedAt": "2026-12-13T09:00:00Z"
}
```

---

## 5. Collection: `expenses`

| Field | Type | Required | Default | မှတ်ချက် |
| ----- | ---- | -------- | ------- | -------- |
| `_id` | string (UUID) | ✅ | — | |
| `ownerId` | string | ✅ | — | owner သီးသန့် |
| `date` | string `YYYY-MM-DD` | ✅ | — | စရိတ် ကုန်တဲ့ရက် |
| `category` | string | ✅ | — | default ၅ မျိုး သို့မဟုတ် owner custom category UUID |
| `amount` | int | ✅ | — | MMK, > 0 |
| `note` | string | ❌ | `null` | |
| `deletedAt` | Date | ❌ | `null` | Soft delete timestamp (`null` = မဖျက်) |
| `createdAt` | Date | ✅ | — | |
| `updatedAt` | Date | ✅ | — | |

**Category mapping**

| Value | မြန်မာ |
| ----- | ------ |
| `electricity` | မီးဖိုး |
| `water` | ရေဖိုး |
| `maintenance` | ပြုပြင်ထိန်းသိမ်း |
| `staff` | ဝန်ထမ်း |
| `football` | ဘောလုံးဖိုး |

**Indexes**

| Index | အကြောင်းရင်း |
| ----- | ------------ |
| `{ ownerId: 1, date: 1 }` — partial, `deletedAt: null` | နေ့/လ report (owner-scoped) |
| `{ ownerId: 1, date: 1, category: 1 }` — partial, `deletedAt: null` | အမျိုးအစားအလိုက် report |
| `{ deletedAt: 1 }` | Tombstone ရှင်းထုတ်ရန် (optional) |

> Expense ဖျက်တာ = **soft delete** (`deletedAt` သတ်မှတ်)။ Query/report အားလုံး `deletedAt = null` ပဲ ယူ။

---

## 5b. Collection: `expenseCategories` (owner-defined)

| Field | Type | Required | Default | မှတ်ချက် |
| ----- | ---- | -------- | ------- | -------- |
| `_id` | string (UUID) | ✅ | — | client generate = category value |
| `ownerId` | string | ✅ | — | owner သီးသန့် |
| `name` | string | ✅ | — | ၁–၆၀ စာလုံး; owner အတွင်း case-insensitive unique (deleted ပါ စစ်) |
| `deletedAt` | Date | ❌ | `null` | Soft delete tombstone; historical expense/report မှာ name ဆက်ပြ |
| `createdAt` / `updatedAt` | Date | ✅ | — | sync |

- Default ၅ မျိုးကို server/db မသိမ်း — client built-in; custom categories သာ sync (`collection: "expenseCategories"`).
- Expense `category` တွင် custom UUID ကို လက်ခံရန် server က owner ရဲ့ active/deleted category ရှိမရှိ စစ်။
- Report `expenseByCategory` တွင် custom category UUID key များ ပါနိုင်သည်; client က `allExpenseCategoriesProvider` (deleted ပါ) ဖြင့် အမည်ဖြင့် ပြသည်။

---

## 5c. Collection: `onlineBookings` (client online booking + MMQR prepayment)

| Field | Type | Required | Default | မှတ်ချက် |
| ----- | ---- | -------- | ------- | -------- |
| `_id` | string (UUID) | ✅ | — | request id |
| `ownerId` | string | ✅ | — | owner သီးသန့် |
| `teamName` / `phone` | string | ✅ | — | client အသင်းအမည် + ဖုန်း |
| `date` / `startTime` / `endTime` | string | ✅ | — | Myanmar date, `HH:mm` 24h; public slot grid (06:00–23:00, today + 7 days) |
| `durationMinutes` | int | ✅ | `60` | slot length |
| `price` | int | ✅ | — | effective online price (MMK int; default 15000) |
| `status` | string | ✅ | `awaiting_payment` | `awaiting_payment` \| `pending_review` \| `confirmed` \| `rejected` \| `cancelled` \| `expired` |
| `holdExpiresAt` | Date | ✅ | +10 min | payment မတင်မီ hold deadline (ယခု **10 minutes**) |
| `payment` | object \| null | ❌ | `null` | `{ senderName, senderPhone, transactionRef, slipImage, submittedAt }` (`senderPhone` = မြန်မာ mobile ဖုန်း; `transactionRef` = ဂဏန်း ၁၅–၂၅ လုံး; `slipImage` = client ပို့သော data URL/https ≤600k chars ကို R2 configured ဆိုရင် R2 https URL အဖြစ် သိမ်း; legacy data URL များ migration အထိ ဆက်ရှိနိုင်) |
| `reviewNote` | string | ❌ | `null` | owner approve/reject note |
| `reviewedAt` | Date | ❌ | `null` | owner review/reject timestamp |
| `bookingId` | string \| null | ❌ | `null` | approve လုပ်ရင် ဖန်တီးသော linked `Booking._id` (paid pending cancel တွင် retained cancelled Booking id) |
| `cancelledAt` / `cancelledBy` | Date \| null / `client` \| `owner` | ❌ | `null` | cancel metadata; paid cancel ဆိုရင် `noRefund: true` (derived) |
| `deletedAt` | Date | ❌ | `null` | soft-delete/archive timestamp — owner list မှသာ ဖျောက်သည် |
| `deletedBy` | string | ❌ | `null` | `owner` (manual Delete) \| `system` (auto-archive) |
| `deleteReason` | string | ❌ | `null` | `manual` \| `confirmed_ended` \| `stale_24h` \| `pending_timeout` |
| `createdAt` / `updatedAt` | Date | ✅ | — | timestamps |

**Indexes**

| Index | အကြောင်းရင်း |
| ----- | ------------ |
| `{ ownerId: 1, date: 1, startTime: 1 }` — unique partial, `status: { $in: ["awaiting_payment","pending_review"] }` | active online hold တစ်ခုသာ slot တစ်ခုကို ကိုင်နိုင်ရန် |
| `{ ownerId: 1, createdAt: -1 }` | owner list |
| `{ ownerId: 1, status: 1, createdAt: -1 }` | status filter / admin-owner queries |
| `{ status: 1, holdExpiresAt: 1 }` | expired hold sweep |
| `{ ownerId: 1, deletedAt: 1 }` | list/notices archive filter |

**Auto-archive rules (lazy sweep on owner list/notices, sync pull, public schedule):**

| Status | Archive trigger |
| ------ | --------------- |
| `confirmed` | scheduled `date` + `endTime` (Asia/Yangon) ကုန်ဆုံးပြီးနောက် (`confirmed_ended`) |
| `pending_review` | `payment.submittedAt + 24h` → `status: expired` + archive (`pending_timeout`); slot ပြန်လွတ်; payment data archive record တွင် ကျန်; `Booking`/income မဖန်တီး |
| `rejected` | `reviewedAt + 24h` (`stale_24h`) |
| `cancelled` | `cancelledAt + 24h` (`stale_24h`) |
| `expired` | `holdExpiresAt + 24h` (`stale_24h`) |
| `awaiting_payment` | 10-minute hold ကုန်ရင် `expired`; ထိုမှ 24h အကြာ archive; manual delete မလုပ်နိုင် |

- Manual owner Delete (`DELETE /online-bookings/:id`) ကို `confirmed` / `rejected` / `cancelled` / `expired` တွင်သာ ခွင့်ပြု; `deletedAt`, `deletedBy: 'owner'`, `deleteReason: 'manual'` သတ်မှတ်ပြီး **linked `Booking` ledger/report/history ကို မထိပါ**။
- `OnlineBooking` archive သည် record ကို MongoDB မှ မဖျက်ပါ; sync pull တွင် archived record ကို `collection: "onlineBookings"`, `op: "delete"` + metadata ဖြင့် ပို့သည်။ Client web auto-delete notice မပြပါ; owner app notice ကို Online booking screen အတွင်းသာ ပြသည်။

---

## 6. Collection: `payments`

Manual subscription payment notice (owner ငွေလွှဲပြီး admin အတည်ပြုရန် တင်သည်)။

| Field | Type | Required | Default | မှတ်ချက် |
| ----- | ---- | -------- | ------- | -------- |
| `_id` | string (UUID) | ✅ | — | |
| `ownerId` | string | ✅ | — | |
| `plan` | string | ✅ | — | `monthly` \| `yearly` \| `custom-{N}m` (owner custom months; payment approve/extend) |
| `durationMonths` | int | ✅ | — | duration in months (1–120); legacy payment ဆို 0 → derive (`yearly`=12, အခြား=1) |
| `amount` | int | ✅ | — | တင်ချိန်ရှိ owner location monthly fee × durationMonths (server derive; client amount လက်မခံ); fee နောက်မှပြောင်းလည်း ဤ record amount မပြောင်း |
| `method` | string | ✅ | — | `kbzpay` \| `wavepay` \| `bank` |
| `senderPhone` | string | ✅ | — | လွှဲငွေသုံးဖုန်း (မြန်မာ mobile ဖုန်း) |
| `senderName` | string | ✅ | — | ငွေလွှဲအကောင့် အမည် (၁–၁၀၀ စာလုံး) |
| `reference` | string | ❌ | `null` | ငွေလွှဲ အမှတ်စဉ် (max 100) |
| `note` | string | ❌ | `null` | owner မှတ်ချက် (max 500) |
| `status` | string | ✅ | `"pending"` | `pending` \| `approved` \| `rejected` |
| `reviewNote` | string | ❌ | `null` | admin မှတ်ချက် (max 500) |
| `reviewedAt` | Date | ❌ | `null` | admin စစ်ချိန် |
| `deletedByOwnerAt` | Date | ❌ | `null` | owner က history မှ ဖျက်ချိန် (soft delete; admin audit တွင် ဆက်ရှိ) |
| `createdAt` / `updatedAt` | Date | ✅ | — | |

**Indexes:** `{ ownerId: 1, createdAt: -1 }` (owner history)၊ `{ status: 1, createdAt: -1 }` (admin queue)၊ unique partial `{ ownerId: 1 }` where `{ status: "pending" }` (owner တစ်ဦး pending notice တစ်စောင်သာ)။

**Rules**

- တင်ချိန် validation — owner တွင် `locationId` မရှိ သို့မဟုတ် ထို location ၏ `monthlyPrice <= 0` ဖြစ်ရင် `409 PRICING_NOT_SET` (message: "Subscription pricing is not configured for your location. Please contact admin.")။
- Approve → owner plan = payment.plan၊ `planMonths = effectivePlanMonths + durationMonths` (cumulative)၊ `planExpiresAt = max(now, currentExpiry) + durationDays(durationMonths)`၊ payment.status = approved။
- Reject → status = rejected သာ (owner expiry မပြောင်း)။
- Reviewed payment ကို ထပ်ပြောင်းရင် `409 PAYMENT_ALREADY_REVIEWED`။
- Admin list response မှာ `owner` summary（id/ownerName/fieldName/phone/publicId）ပါ။
- Owner pending notice ရှိနေစဉ် ထပ်တင်ရင် `409 PAYMENT_PENDING_EXISTS` (DB unique partial index + route check)။
- Owner က reviewed (approved/rejected) payment ကို `DELETE /account/payments/:id` ဖြင့် ဖျက်နိုင်သည် → `deletedByOwnerAt` set; pending ကို ဖျက်ရင် `409 PAYMENT_REVIEW_PENDING`။ Owner GET `/account/payments` က `deletedByOwnerAt: null` သာ ပြ; admin list တွင် အားလုံးပြ။

---

## 7. Collection: `platformSettings`

Singleton (`_id = "platform-settings"`)။ Admin panel မှ ပြင်နိုင်; public `/api/v1/public/platform` မှာ timestamps မပါဘဲ ပြ။

| Field | Type | Default | မှတ်ချက် |
| ----- | ---- | ------- | -------- |
| `_id` | string | `"platform-settings"` | fixed |
| `locations` | Array<{id, region, township, monthlyPrice}> | seed ၅၂ ခု (fee 0) | Location-based pricing — Region/State + Township + monthly fee (MMK, int `0..100000000`); `0` = fee not set; max 100; admin CRUD; id သို့မဟုတ် `region + township` (case-insensitive) ထပ် မရ |
| `locationsInitialized` | boolean | `false` → seed ပြီး `true` | Default starter locations (တိုင်းဒေသကြီး/ပြည်နယ် ၁၅ ခုမှ မြို့နယ် ၅၂ ခု) ကို တစ်ကြိမ်သာ seed လုပ်ရန် flag; admin ဖျက်ထားသည်များကို ပြန်မဖြည့်ပါ |
| `adminContactPhone` | string | `09-450516036` | Owner app တွင် ပြသော admin ဖုန်းနံပါတ် (`tel:` link) |
| `adminTelegramUrl` | string | `https://t.me/thant013` | Owner app တွင် ပြသော admin Telegram link (`https://t.me/...` သို့ `@username`) |
| `adminContactNote` | string | `""` | Admin chat/blocked notice တွင် ပြသော မှတ်ချက် (max 500) |
| `kbzpayName` / `kbzpayPhone` | string | `""` | KBZPay လွှဲရမည့် အကောင့် |
| `wavepayName` / `wavepayPhone` | string | `""` | WavePay အကောင့် |
| `bankName` / `bankAccountName` / `bankAccountNumber` | string | `""` | ဘဏ်အကောင့် |
| `instructions` | string | `""` | owner တွေကို ပြမည့် လမ်းညွှန် (max 1000) |
| `createdAt` / `updatedAt` | Date | — | public view မပါ |

> Global plan catalog (`plans`) ကို ဖယ်ရှားပြီး `locations` ဖြင့် အစားထိုးထားသည်။ `effectiveLocations(settings)` သည် `locationsInitialized` မဖြစ်သေးရင် `DEFAULT_LOCATIONS` (fee 0) ကို ပြန်ပေးပြီး ပထမဆုံး save/read တွင် seed လုပ်သည်။ Owner payment submit သည် သက်ဆိုင်ရာ location ၏ `monthlyPrice` ကို live ဖတ်ပြီး `amount = monthlyPrice × durationMonths` (`monthly` = 1, `yearly` = 12, `custom` = N) တွက်သည်။ Owner တွင် location မရှိ သို့မဟုတ် fee ≤ 0 ဆို `409 PRICING_NOT_SET`။ Admin location ဖျက်လျှင် affected owners အားလုံး၏ `locationId` ကို `null` ပြောင်းသည်။

---

## 7b. Collection: `supportMessages`

Owner တစ်ဦးနှင့် platform admin အကြား text-only private support thread။ Expired/suspended owner လည်း သုံးနိုင်သည်။

| Field | Type | Default | မှတ်ချက် |
| ----- | ---- | ------- | -------- |
| `_id` | string | UUID | fixed id |
| `ownerId` | string | required | thread ပိုင်ရှင် owner; owner-scoped isolation |
| `sender` | `owner` / `admin` | required | message ပို့သူ |
| `body` | string | required | 1–1000 characters |
| `readByOwnerAt` | Date / null | `null` | owner ဖတ်ပြီးချိန် (admin reply ပေါ် mark) |
| `readByAdminAt` | Date / null | `null` | admin ဖတ်ပြီးချိန် (owner message ပေါ် mark); admin unread count = `sender: 'owner', readByAdminAt: null` |
| `createdAt` / `updatedAt` | Date | — | timestamps |

Indexes: `{ ownerId: 1, createdAt: 1 }`, `{ sender: 1, readByAdminAt: 1 }`။ Admin threads list သည် `ownerId` အလိုက် group လုပ်ပြီး last message + unread count ကို aggregate ဖြင့် တွက်သည်။

---

## 7c. Collection: `pushTokens`

Owner app device တစ်လုံးစီ၏ FCM token။

| Field | Type | Default | မှတ်ချက် |
| ----- | ---- | ------- | -------- |
| `_id` | string | required | FCM registration token (device တစ်လုံးလျှင် တစ်ခု) |
| `ownerId` | string | required | လက်ရှိ token ပိုင်ရှင် owner; device ပေါ် owner အသစ် login ဝင်ရင် reassign |
| `platform` | `android` / `ios` | `android` | device platform |
| `createdAt` / `updatedAt` | Date | — | timestamps |

Index: `{ ownerId: 1 }`။ Sign-out မတိုင်မီ app က `POST /push/unregister` ခေါ်ပြီး ဖျက်သည်; invalid token များကို FCM send error မှ ဖျက်သည်။

---

## 8. Report Logic (derived — collection မလို)

### 5.1 နေ့စဉ် (Schedule View)

- `date = D` ဖြစ်တဲ့ booking အားလုံး (status ၃ မျိုးလုံး) ကို အချိန်အလိုက် ပြ — ဒါပေမယ့် advance-cancelled booking (cancel timestamp < scheduled start) ကို cancelled list/tile မှ ဖယ်ပြီး slot ကို free အဖြစ် ပြသည် (record DB ထဲ ကျန်)
- ကန်ပြီး = count(`completed`)
- ကျန် = count(`booked`)
- ဖျက်သိမ်း = count(`cancelled` where not advance cancellation) — သီးသန့်
- ဝင်ငွေ = sum(`price`) where `completed` + cancelled booking ရဲ့ မအမ်း deposit (advance cancellation ဖြစ်လည်း ဆက်တွက်)

### 5.2 လစဉ်

- Range: `date >= YYYY-MM-01` and `date <= YYYY-MM-31`
- ပွဲအရေအတွက် = count(`status = "completed"`)
- စုစုပေါင်းဝင်ငွေ = sum(`price`) where `completed`
- ထွက်ငွေ = group by `category`, sum(`amount`) — data/API တွင် default ၀ keys ပါနိုင်သည်; app UI သည် > 0 ရှိသော category များကိုသာ ပြသည်
- စုစုပေါင်းထွက်ငွေ = sum(`amount`)
- Net = income − expense

### 5.3 နှစ်စဉ်

- Range: `YYYY-01-01` … `YYYY-12-31`
- တစ်နှစ်တာ စုစုပေါင်း + လ ၁၂ လ breakdown

> `booked` နဲ့ `cancelled` booking တွေ ပွဲအရေအတွက် (`matchCount`/`completedCount`) မှာ မပါ။ cancelled booking ရဲ့ **မအမ်း deposit** (`deposit > 0`, `depositRefunded ≠ true`) က ဝင်ငွေထဲ ပါသည်; ပြန်အမ်း deposit မပါ။
> Soft delete လုပ်ထားတဲ့ expense (`deletedAt ≠ null`) က report မှာ မပါ။

---

## 9. Offline & Sync Design

```
Flutter App (SQLite)  ←→  Sync Queue  ←→  Node.js API  ←→  MongoDB Atlas
        ▲
        └── Connectivity watcher (online ရလျှင် auto push/pull)
```

- **Local-first:** အားလုံး SQLite မှာ အရင် ရေး။
- **UUID `_id`:** retry လုပ်လည်း duplicate မဖြစ်။
- **Outbox:** offline လုပ်ထားတဲ့ create/update/delete တွေ queue ထဲ၊ online ရလျှင် အစဉ်လိုက် push။
- **Auto trigger:** connectivity ပြောင်းလဲတာနဲ့ sync အလိုအလျောက် စ။
- **Pull:** `updatedAt > lastSyncAt` record တွေ ဆွဲ။
- **Conflict:** single device — last-write-wins (`updatedAt`)။
- **Soft delete sync:** expense delete ကို `deletedAt` သတ်မှတ်ပြီး pull/push နှစ်ဖက်လုံး tombstone အနေနဲ့ ပို့။
- **Local-only fields:** `syncStatus` (`pending` / `synced` / `error`), `lastError`။
- **Retry:** မအောင်မြင်ရင် backoff နဲ့ ထပ်ကြိုးစား၊ data မဖျက်။
- **Auto-complete:** client က app ဖွင့်ချိန်/sync ချိန်မှာ `endTime` ကုန်ပြီးသား `booked` booking တွေကို `completed` ပြောင်း။ Server ကလည်း read/sync ချိန်မှာ အတူတူ လုပ်။
- **Profile gate:** `syncNow()` က `/account/me` ကို အရင် fetch လုပ်ပြီး account profile/subscription state ကို local settings မှာ သိမ်း။ `access != active` ဆို `restricted` ပြန်ပြီး push/pull မလုပ်။
- **PIN/recovery:** device-local သာ; sync မလုပ်၊ server မပို့။ Old `credentials` outbox rows ကို schema v5 migration မှာ ဖျက်သည်။
- **Settings sync:** owner phone ပြောင်းတာကို `sync_outbox` (`entity = settings`, `entityId = app-settings`) ထဲ ထည့်၊ active token ရှိချိန် `PATCH /settings` နဲ့ push။
- **Custom category sync:** `createCustomCategory`/`softDeleteCustomCategory` က `expense_category` outbox row ထည့်ပြီး push တွင် `expenseCategories` collection အဖြစ် ပို့; pull/conflict တွင် local `expense_categories` table ကို upsert; deleted categories ကို name resolution အတွက် keep။

**Local SQLite tables (device-only, server မပို့)**

| Table | Field | Type | မှတ်ချက် |
| ----- | ----- | ---- | -------- |
| `sync_state` | `deviceId` | string (UUID) | install တစ်ခုလျှင် တစ်ခု၊ setup/login မှာ ပို့ |
| | `lastSyncedAt` | DateTime? | pull cursor (`updatedAt`) |
| | `lastAttemptAt` | DateTime? | နောက်ဆုံး ကြိုးစားချိန် |
| | `lastError` | string? | နောက်ဆုံး error message |
| `sync_outbox` | `entity` | string | `booking` \| `expense` \| `expense_category` \| `settings` (`credentials` မရှိတော့) |
| | `entityId` | string | target id (`app-settings` for credentials/settings) |
| | `op` | string | `create` \| `update` \| `delete` |
| | `payload` | string (JSON) | push `data` |
| | `createdAt` | DateTime | queue order |
| | `lastError` | string? | item-level failure code |

> Schema version 3 မှာ `sync_state` ထည့်သည်။ `sync_outbox` က Phase 1 ကတည်းက ရှိပြီး Phase 6 မှာ အသုံးပြုသည်။
> Schema version 4 (Phase 9) မှာ `settings.ownerPhone` ထည့်သည်။
> Schema version 5 (Phase 10) မှာ `settings` ထဲ account profile/subscription cache columns (`accountPhone`, `ownerName`, `fieldName`, `publicId`, `subscriptionPlan`, `subscriptionExpiresAt`, `accessMode`) ထည့်ပြီး `credentials` outbox rows ကို ဖျက်သည်။
> Schema version 6 (Requirements ၄–၇) မှာ `expense_categories` table (`id`, `name`, `deletedAt`, timestamps, `syncStatus`, `lastError`) နှင့် `settings.themeMode`, `settings.subscriptionMonths` columns ထည့်သည်။
> **Image storage (2026-12-30):** MongoDB collection များဖြစ်သော `settings.paymentQrImage` နှင့် `onlinebookings.payment.slipImage` (Mongoose model `OnlineBooking`) တွင် image data URL အစား Cloudflare R2 public https URL ကို သိမ်းသည်။ Object key များ — `soccer/qr/<ownerId>/<uuid>.<ext>` နှင့် `soccer/slips/<ownerId>/<uuid>.<ext>`; Model `maxlength: 600_000` ကို ဆက်ထားသည် (legacy data URL များ အတွက်)။
>
> Schema version 7 မှာ online booking/MMQR settings columns (`onlineBookingEnabled`, `onlineBookingPrice`, `paymentAccountName`, `paymentAccountPhone`, `paymentQrImage`, `paymentInstructions`) နှင့် `bookings.source/paymentStatus/paidAmount/cancelledBy/onlineBookingId` ထည့်သည်။
> Schema version 8 မှာ `online_bookings` cache table (owner view + full payment/slip) ထည့်သည်။
> Schema version 9 (owner Delete + auto-delete) မှာ `online_booking_notices` (`id`, `teamName`, `date`, `startTime`, `endTime`, `deleteReason`, `deletedAt`, `dismissedAt`; auto-delete in-app notice) နှင့် `online_booking_alerts` (`bookingId`, `notifiedAt`; pending-review phone notification dedupe) table နှစ်ခုထည့်သည်။ Sign-out cleanup တွင် ဖျက်သည်။
> Server `bookings`/`expenses` sync push တွင် foreign ownerId ပါလာရင် အဆိုပါ item ကို `FORBIDDEN` ပြန်။

---

## 10. Validation Rules

| Field | Rule |
| ----- | ---- |
| `teamName` | မလွတ်ရ၊ ၁–၁၀၀ စာလုံး |
| `phone` (booking/online/customer/sender) | optional/required က endpoint အလိုက်; မြန်မာ mobile ဖုန်း — နေရာလွတ်/`-`/`()` ဖယ်ပြီး `09xxxxxxxxx` / `959xxxxxxxxx` / `+959xxxxxxxxx` (prefix + ၉ ဂဏန်း); `123456`, `091234`, `0998765432a`, `+95998765432` စသည် ငြင်း; landline/နိုင်ငံခြား မရ |
| `ownerPhone` / `paymentAccountPhone` / admin phone fields | empty/null သို့မဟုတ် မြန်မာ mobile ဖုန်း (max 30) |
| `senderPhone` (subscription payment) | မလွတ်ရ၊ မြန်မာ mobile ဖုန်း |
| `transactionRef` (online booking payment) | မလွတ်ရ၊ ဂဏန်းသာ ၁၅–၂၅ လုံး (`^\d{15,25}$`); စာလုံး/တို/ရှည် ငြင်း |
| `reference` (subscription payment) | optional၊ ≤ ၁၀၀ (ယခင်အတိုင်း မပြောင်း) |
| `date` | မှန်ကန်တဲ့ ရက်စွဲ |
| `startTime` | `00:00`–`23:00` |
| `durationMinutes` | > 0၊ default 60 |
| `price` | integer ≥ 0 |
| `deposit` | optional၊ `0 ≤ deposit ≤ price` |
| `depositRefunded` | `status = cancelled` နဲ့ `deposit ≠ null` ဖြစ်မှသာ `true`/`false` |
| `status` | `booked` / `completed` / `cancelled` |
| `category` | default ၅ မျိုးထဲက တစ်ခု သို့မဟုတ် owner custom category UUID |
| `category name` (custom) | မလွတ်ရ၊ ≤ ၆၀ စာလုံး၊ owner အတွင်း case-insensitive unique |
| `senderName` | မလွတ်ရ၊ ၁–၁၀၀ စာလုံး |
| `themeMode` | `system` / `light` / `dark` |
| `amount` | integer > 0 |
| `language` | `my` / `en` |

---

## 11. Decisions (ဆုံးဖြတ်ပြီး)

- [x] Local DB = SQLite၊ encryption မသုံး (device lock ပေါ်မှီး)
- [x] Expense delete = soft delete (`deletedAt`)
- [x] Booking cancel reason ကို သီးသန့် မခွဲ
- [x] Sync conflict = last-write-wins (`updatedAt`)
- [x] Multi-tenant isolation — every owner-scoped query filters by JWT `ownerId`; cross-tenant ids → 404 / sync `FORBIDDEN`
- [x] PIN/recovery hashes device-local only; server stores account password hash (bcrypt)
- [x] Payment amount derived from `platformSettings`; admin review once only
- [x] Location-based pricing — `PlatformSettings.locations` (Region/State + Township + monthlyPrice, default starters fee 0, all admin add/edit/delete-able); owner `locationId` assignment; missing/unpriced location → `PRICING_NOT_SET`; fee changes live for assigned owners while payment records keep original amount
- [x] Expired/suspended → read-only (write guard on server + UI guard + sync push skip)
- [x] Online booking owner Delete = list-only soft delete (`deletedAt`) — linked `Booking` ledger/report untouched; active holds can never be manually deleted
- [x] Auto-archive stale `OnlineBooking` via lazy sweep; system notices stored locally and shown only in the Online booking screen; phone pending notification dedupes per booking id
- [x] Owner ↔ admin support chat = text-only per-owner `SupportMessage` thread; admin contact links (`adminContactPhone`, `adminTelegramUrl`, `adminContactNote`) in `PlatformSettings`; support chat available even when expired/suspended
- [x] Android FCM push (`pushTokens` collection + `firebase-admin`); killed-app notifications for online booking pending/cancelled + payment approved/rejected; tokens registered after unlock, unregistered before sign-out
- [x] Shared Myanmar mobile phone validation (`09`/`959`/`+959` + 9 digits after removing spaces/dashes/parentheses) across auth/account/settings/bookings/sync/public online booking + admin platform phone fields; online booking `transactionRef` digits-only 15–25; `Payment.reference` unchanged; no OTP/real-number existence check (format only)
