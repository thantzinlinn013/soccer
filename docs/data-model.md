# Data Model — ဘောလုံးကွင်း ဘွတ်ကင် & ဝင်ငွေ/ထွက်ငွေ စာရင်း

> **Status:** မူကြမ်း (Draft v0.8)
> **Database:** MongoDB Atlas (cloud) + SQLite (local)
> **Last updated:** 2026-12-16

---

## 1. Overview

| Collection | အကြောင်းအရာ |
| ---------- | ------------ |
| `settings` | App setting (PIN, recovery, language, slot) — singleton |
| `bookings` | ဘွတ်ကင် / ပွဲ မှတ်တမ်း |
| `expenses` | ထွက်ငွေ မှတ်တမ်း |

**သိမ်းဆည်းမှု မူဝါဒ**

- ငွေပမာဏ = MMK, **integer** (ကျပ်)
- `date` = `"YYYY-MM-DD"` (Myanmar local date) — timezone ပြဿနာ ရှောင်ရန် string သိမ်း
- `startTime` / `endTime` = `"HH:mm"` (24-hour)
- `createdAt` / `updatedAt` = UTC `Date`
- `_id` = **UUID string** (offline မှာ generate လုပ်နိုင်ရန်)
- Local DB = **SQLite** (encryption မသုံး)

---

## 2. Collection: `settings`

Singleton document (၁ ခုတည်း)။ ဒီ document က **server-side copy** ဖြစ်ပြီး device မှာ secure storage နဲ့ သီးသန့် သိမ်းထားမည်။

| Field | Type | Required | Default | မှတ်ချက် |
| ----- | ---- | -------- | ------- | -------- |
| `_id` | string | ✅ | `"app-settings"` | fixed id |
| `pinHash` | string | ✅ | — | PIN hash (bcrypt) |
| `pinSalt` | string | ✅ | — | hash salt |
| `pinUpdatedAt` | Date | ✅ | — | PIN နောက်ဆုံး ပြောင်းချိန် |
| `recoveryCodeHash` | string | ✅ | — | ၁၂ လုံး recovery code hash |
| `recoveryCodeSalt` | string | ✅ | — | recovery code salt |
| `recoveryCodeCreatedAt` | Date | ✅ | — | |
| `biometricEnabled` | boolean | ✅ | `false` | ဒီ device အတွက် |
| `currency` | string | ✅ | `"MMK"` | |
| `slotMinutes` | int | ✅ | `60` | |
| `defaultPrice` | int | ❌ | `null` | booking form အလွယ် ဖြည့်ရန် |
| `language` | string | ✅ | `"my"` | `my` \| `en` |
| `ownerPhone` | string | ❌ | `null` | public schedule page မှာ ပြမယ့် ကွင်းပိုင်ရှင် ဖုန်းနံပါတ် (max 30) |
| `schemaVersion` | int | ✅ | `1` | migration |
| `failedAttempts` | int | ✅ | `0` | server lockout counter (device row မှာလည်း ရှိ) |
| `lockUntil` | Date | ❌ | `null` | နောက်ထပ် ကြိုးစားခွင့်အချိန် (server + device) |
| `createdAt` | Date | ✅ | — | |
| `updatedAt` | Date | ✅ | — | sync |

> Device မှာ PIN hash + recovery code hash ကို Keychain/Keystore မှာ သိမ်း (offline verify အတွက်)။
> SQLite `settings` row မှာ mirror အဖြစ် သိမ်းပြီး `failedAttempts` / `lockUntil` (device-only) ကိုပါ ထည့်ထားသည်။
> Server row မှာ `failedAttempts` / `lockUntil` ကို PIN brute-force lockout အတွက် သိမ်းသည်။
> Biometric setting က device-specific ဖြစ်တာမို့ local မှာပဲ သိမ်းလည်း ရသည်။

---

## 3. Collection: `bookings`

| Field | Type | Required | Default | မှတ်ချက် |
| ----- | ---- | -------- | ------- | -------- |
| `_id` | string (UUID) | ✅ | — | client generate |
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
| `{ date: 1, startTime: 1 }` — partial, `status: { $in: ["booked","completed"] }`, unique | Slot ထပ် မဖြစ်ရန် |
| `{ date: 1 }` | နေ့စဉ် list |
| `{ status: 1, date: 1 }` | report queries |

**Status lifecycle**

```
booked ──(endTime ကုန် / manual)──▶ completed
   │
   ├──(customer cancel / owner cancel)──▶ cancelled
   └──(no-show)──────────────────────────▶ cancelled
```

> No-show ကို သီးသန့် status မထားဘဲ `cancelled` အနေနဲ့ မှတ်မည်။

**ဥပမာ document**

```json
{
  "_id": "8f14e45f-ea3b-4c1a-9b1e-2c1d5a7f0001",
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

## 4. Collection: `expenses`

| Field | Type | Required | Default | မှတ်ချက် |
| ----- | ---- | -------- | ------- | -------- |
| `_id` | string (UUID) | ✅ | — | |
| `date` | string `YYYY-MM-DD` | ✅ | — | စရိတ် ကုန်တဲ့ရက် |
| `category` | string | ✅ | — | `electricity` \| `water` \| `maintenance` \| `staff` \| `football` |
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
| `{ date: 1 }` — partial, `deletedAt: null` | နေ့/လ report |
| `{ date: 1, category: 1 }` — partial, `deletedAt: null` | အမျိုးအစားအလိုက် report |
| `{ deletedAt: 1 }` | Tombstone ရှင်းထုတ်ရန် (optional) |

> Expense ဖျက်တာ = **soft delete** (`deletedAt` သတ်မှတ်)။ Query/report အားလုံး `deletedAt = null` ပဲ ယူ။

---

## 5. Report Logic (derived — collection မလို)

### 5.1 နေ့စဉ် (Schedule View)

- `date = D` ဖြစ်တဲ့ booking အားလုံး (status ၃ မျိုးလုံး) ကို အချိန်အလိုက် ပြ
- ကန်ပြီး = count(`completed`)
- ကျန် = count(`booked`)
- ဖျက်သိမ်း = count(`cancelled`) — သီးသန့်
- ဝင်ငွေ = sum(`price`) where `completed`

### 5.2 လစဉ်

- Range: `date >= YYYY-MM-01` and `date <= YYYY-MM-31`
- ပွဲအရေအတွက် = count(`status = "completed"`)
- စုစုပေါင်းဝင်ငွေ = sum(`price`) where `completed`
- ထွက်ငွေ = group by `category`, sum(`amount`) — ၅ မျိုးစလုံး ပြ
- စုစုပေါင်းထွက်ငွေ = sum(`amount`)
- Net = income − expense

### 5.3 နှစ်စဉ်

- Range: `YYYY-01-01` … `YYYY-12-31`
- တစ်နှစ်တာ စုစုပေါင်း + လ ၁၂ လ breakdown

> `booked` နဲ့ `cancelled` booking တွေ income/ပွဲအရေအတွက် report မှာ မပါ။
> Deposit နဲ့ ပြန်အမ်းငွေက income/expense report မှာ မပါ (informational only)။
> Soft delete လုပ်ထားတဲ့ expense (`deletedAt ≠ null`) က report မှာ မပါ။

---

## 6. Offline & Sync Design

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
- **Credential mirror:** offline PIN/recovery change ကို bcrypt hash အနေနဲ့ `sync_outbox` (`entity = credentials`) ထဲ ထည့်၊ token ရှိချိန် `POST /auth/credentials` နဲ့ mirror။ Raw PIN/code မသိမ်း။
- **Settings sync:** owner phone ပြောင်းတာကို `sync_outbox` (`entity = settings`, `entityId = app-settings`) ထဲ ထည့်၊ token ရှိချိန် `PATCH /settings` နဲ့ push။

**Local SQLite tables (device-only, server မပို့)**

| Table | Field | Type | မှတ်ချက် |
| ----- | ----- | ---- | -------- |
| `sync_state` | `deviceId` | string (UUID) | install တစ်ခုလျှင် တစ်ခု၊ setup/login မှာ ပို့ |
| | `lastSyncedAt` | DateTime? | pull cursor (`updatedAt`) |
| | `lastAttemptAt` | DateTime? | နောက်ဆုံး ကြိုးစားချိန် |
| | `lastError` | string? | နောက်ဆုံး error message |
| `sync_outbox` | `entity` | string | `booking` \| `expense` \| `credentials` \| `settings` |
| | `entityId` | string | target id (`app-settings` for credentials/settings) |
| | `op` | string | `create` \| `update` \| `delete` |
| | `payload` | string (JSON) | push `data` |
| | `createdAt` | DateTime | queue order |
| | `lastError` | string? | item-level failure code |

> Schema version 3 မှာ `sync_state` ထည့်သည်။ `sync_outbox` က Phase 1 ကတည်းက ရှိပြီး Phase 6 မှာ အသုံးပြုသည်။
> Schema version 4 (Phase 9) မှာ `settings.ownerPhone` ထည့်သည်။

---

## 7. Validation Rules

| Field | Rule |
| ----- | ---- |
| `teamName` | မလွတ်ရ၊ ၁–၁၀၀ စာလုံး |
| `phone` | optional၊ မြန်မာ ဖုန်းနံပါတ် format (TBD) |
| `date` | မှန်ကန်တဲ့ ရက်စွဲ |
| `startTime` | `00:00`–`23:00` |
| `durationMinutes` | > 0၊ default 60 |
| `price` | integer ≥ 0 |
| `deposit` | optional၊ `0 ≤ deposit ≤ price` |
| `depositRefunded` | `status = cancelled` နဲ့ `deposit ≠ null` ဖြစ်မှသာ `true`/`false` |
| `status` | `booked` / `completed` / `cancelled` |
| `category` | သတ်မှတ် ၅ မျိုးထဲက တစ်ခု |
| `amount` | integer > 0 |
| `language` | `my` / `en` |

---

## 8. Decisions (ဆုံးဖြတ်ပြီး)

- [x] Local DB = SQLite၊ encryption မသုံး (device lock ပေါ်မှီး)
- [x] Expense delete = soft delete (`deletedAt`)
- [x] Booking cancel reason ကို သီးသန့် မခွဲ
- [x] Sync conflict = last-write-wins (`updatedAt`)
