# API — ဘောလုံးကွင်း ဘွတ်ကင် & ဝင်ငွေ/ထွက်ငွေ စာရင်း

> **Status:** မူကြမ်း (Draft v1.0 — Phase 10 SaaS + Requirements ၄–၁၀ + latest ၁–၃)
> **Base URL:** `https://api.<domain>/api/v1` (TBD)
> **Last updated:** 2026-12-23

---

## 1. Conventions

| အချက် | သတ်မှတ်ချက် |
| ------ | ----------- |
| Format | JSON (UTF-8) |
| Auth | `Authorization: Bearer <token>` — owner token (role `owner`) / admin token (role `admin`) |
| Tenant scope | Owner endpoints အားလုံး JWT `sub` (= `ownerId`) နဲ့ ကန့်သတ်သည်; body ထဲက `ownerId` ကို လက်မခံ။ Cross-tenant id → `404 NOT_FOUND`; sync push → `403`/`FORBIDDEN` |
| Write guard | Expired/suspended owner ရဲ့ write endpoint အားလုံး `403 SUBSCRIPTION_EXPIRED` / `ACCOUNT_SUSPENDED` (`{access, planExpiresAt}` ပါ); GET/read ဆက်ရ |
| Rate limit | Auth/admin login = ၁ မိနစ်လျှင် request ၃၀ (default)၊ public = ၁၂၀/min/IP |
| Date | `YYYY-MM-DD` (Myanmar local date) |
| Time | `HH:mm` (24-hour, API/storage) — app/public/admin UI မှာ `7:00 PM` ကဲ့သို့ 12-hour AM/PM ဖြင့် ပြသည် |
| Timestamp | ISO 8601 UTC (`2026-12-13T10:00:00Z`) |
| Money | integer, MMK |
| ID | UUID string |

**Error response format**

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "ဖုန်းနံပါတ် မမှန်ကန်ပါ",
    "details": [{ "field": "phone", "message": "invalid format" }]
  }
}
```

**Status codes**

| Code | အဓိပ္ပာယ် |
| ---- | ---------- |
| 200 | OK |
| 201 | Created |
| 400 | Validation error |
| 401 | Unauthorized (token မမှန် / credentials မှား) |
| 403 | Forbidden (expired/suspended write / foreign ownerId) |
| 404 | Not found |
| 409 | Conflict (slot ထပ် / pricing မသတ်မှတ် / payment reviewed ဖြစ်ပြီး) |
| 429 | Too many attempts (rate limit) |
| 500 | Server error |

**Error codes**

| Code | HTTP | အဓိပ္ပာယ် |
| ---- | ---- | ---------- |
| `VALIDATION_ERROR` | 400 | Body/query မမှန် (details တွင် field ပါ) |
| `UNAUTHORIZED` | 401 | Token မပါ / မမှန် / သက်တမ်းကုန် / role မကိုက် / owner account ဖျက်ခံရပြီး |
| `TOKEN_REVOKED` | 401 | Refresh/logout လုပ်ပြီးသား token |
| `INVALID_CREDENTIALS` | 401 | Owner phone/password သို့ admin username/password မမှန် |
| `PHONE_TAKEN` | 409 | ဖုန်းနံပါတ်နဲ့ owner အကောင့် ရှိပြီးသား |
| `ACCOUNT_SUSPENDED` | 403 | Admin မှ suspend လုပ်ထားသော အကောင့် (`access`, `planExpiresAt` ပါ) |
| `SUBSCRIPTION_EXPIRED` | 403 | Trial/plan သက်တမ်းကုန် (`access`, `planExpiresAt` ပါ) |
| `PRICING_NOT_SET` | 409 | Owner ရဲ့ location မသတ်မှတ်ရသေးခြင်း သို့မဟုတ် ထို location ရဲ့ monthly fee `0` ဖြစ်သဖြင့် payment submit ပိတ် |
| `PAYMENT_ALREADY_REVIEWED` | 409 | Admin က ထပ် approve/reject လုပ်ရန် ကြိုးစားမှု |
| `PAYMENT_PENDING_EXISTS` | 409 | Owner တွင် pending payment notice တစ်စောင် ရှိနေပြီး ထပ်တင်ရန် ကြိုးစားမှု |
| `PAYMENT_REVIEW_PENDING` | 409 | Pending payment notice ကို admin မစစ်ခင် owner က ဖျက်ရန် ကြိုးစားမှု |
| `NOT_FOUND` | 404 | Record/route မရှိ (သို့) အခြား owner ရဲ့ record |
| `OWNER_NOT_FOUND` | 404 | Public schedule `publicId` မမှန် |
| `SLOT_TAKEN` | 409 | အချိန် ထပ်နေသည် (details တွင် ရှိပြီးသား booking id) |
| `CANCELLED_CANNOT_COMPLETE` | 409 | Cancel လုပ်ထားတဲ့ booking ကို complete မလုပ်နိုင် |
| `DELETED_CANNOT_EDIT` | 409 | Soft-delete လုပ်ထားတဲ့ expense ကို ပြင်/မရ |
| `FORBIDDEN` | 403 | Sync item တွင် foreign `ownerId` / ပိုင်ခွင့်မရှိ |
| `RATE_LIMITED` | 429 | Auth/public endpoint rate limit |
| `INTERNAL_ERROR` | 500 | Server error |

---

## 2. Owner Auth & Account

> PIN/recovery code/lockout ကို server မှာ လုံးဝ မကိုင်တွယ်တော့ပါ။ PIN သည် device-local lock သာ။
> Account login = ဖုန်းနံပါတ် + စကားဝှက် (bcrypt)။ Owner token သက်တမ်း = **၆ လ** + auto refresh။

### POST `/auth/register`

Owner အကောင့်အသစ် ဖွင့်သည်။ ၇ ရက် free trial စတင်၊ သီးသန့် settings row နဲ့ unique ၁၀ လုံး hex `publicId` ရသည်။

**Request**

```json
{
  "ownerName": "U Aung",
  "fieldName": "Aung Football Field",
  "phone": "09 123 456 789",
  "password": "secret123"
}
```

- `ownerName` ၁–၁၀၀၊ `fieldName` ၁–၁၂၀၊ `phone` မြန်မာ mobile ဖုန်းနံပါတ် (နေရာလွတ်/`-`/`()` ဖယ်ပြီး `09xxxxxxxxx` / `959xxxxxxxxx` / `+959xxxxxxxxx`; ၉ ဂဏန်း + prefix)၊ `password` ≥ ၆ လုံး (max ၁၀၀)။ `123456`, `091234`, `0998765432a`, `+95998765432` စသည့် မမှန်သော ဖုန်းများကို `400 VALIDATION_ERROR` ပြန်။

**Response 201**

```json
{
  "token": "jwt...",
  "expiresAt": "2027-06-18T10:00:00Z",
  "owner": {
    "id": "owner-uuid",
    "phone": "09123456789",
    "ownerName": "U Aung",
    "fieldName": "Aung Football Field",
    "publicId": "a1b2c3d4e5",
    "status": "active",
    "plan": "trial",
    "planExpiresAt": "2026-12-27T10:00:00Z",
    "locationId": null,
    "location": null,
    "access": "active",
    "trial": true
  }
}
```

**Errors:** `409 PHONE_TAKEN`, `400 VALIDATION_ERROR`။

### POST `/auth/login`

**Request**

```json
{ "phone": "09 123 456 789", "password": "secret123" }
```

**Response 200**

```json
{ "token": "jwt...", "expiresAt": "2027-06-18T10:00:00Z", "owner": { "...": "publicOwner" } }
```

**Errors:** `400 VALIDATION_ERROR` (မမှန်သော ဖုန်းပုံစံပါ — register နှင့် တူသော မြန်မာ mobile စစ်ဆေးမှု)၊ `401 INVALID_CREDENTIALS`။ Suspended/expired အကောင့်လည်း login ဝင်နိုင်သည် (read-only)။

### POST `/auth/refresh`

Auth required။ Token အဟောင်းကို revoke လုပ်ပြီး အသစ်ထုတ်သည်။

**Response 200:** `{ "token", "expiresAt", "owner" }`

### POST `/auth/logout`

Auth required။ Token ကို revoke။

**Response 200:** `{ "ok": true }`

### GET `/account/me`

Auth required။ လက်ရှိ owner profile + derived `access` (`active`/`expired`/`suspended`) ကို ပြန်သည်။

**Response 200**

```json
{
  "owner": {
    "id": "...",
    "phone": "...",
    "ownerName": "...",
    "fieldName": "...",
    "publicId": "...",
    "status": "active",
    "plan": "custom-3m",
    "planMonths": 3,
    "planExpiresAt": "2027-03-19T10:00:00Z",
    "locationId": "yangon-hlaing",
    "location": {
      "id": "yangon-hlaing",
      "region": "Yangon Region",
      "township": "Hlaing",
      "monthlyPrice": 30000
    },
    "access": "active",
    "trial": false,
    "remainingMonths": 2,
    "remainingDays": 25,
    "remainingDaysTotal": 85
  }
}
```

> `location` ကို `PlatformSettings.locations` မှ **live** resolve လုပ်သည် — admin fee ပြောင်းလဲမှုကို owner profile response တွင် ချက်ချင်းတွေ့ရသည်။ Owner ကို location မသတ်မှတ်ရသေးရင် `locationId: null`, `location: null`။ App ရဲ့ sync engine က ဒီ endpoint ကို အရင် fetch ပြီး profile/subscription cache ကို local မှာ သိမ်းသည်။ `access != active` ဆို read-only mode ဝင်သည်။

### PATCH `/account/me`

Auth required (write guard မလို)။ Owner က အကောင့် display name နှင့် login phone ကို ပြင်သည်။

**Request** (at least one field)

```json
{ "ownerName": "Ko Aung", "phone": "09 777 111 222" }
```

- `ownerName`: 1–100 chars (trim); `phone`: မြန်မာ mobile ဖုန်းနံပါတ် (`09`/`959`/`+959` + ၉ ဂဏန်း; spaces/dashes/parentheses ဖယ်ပြီး စစ်/normalize; stored compact), max 30 chars
- Phone အခြား owner နှင့် ထပ်နေရင် `409 PHONE_TAKEN`; empty body/invalid → `400 VALIDATION_ERROR`

**Response 200:** `{ "owner": publicOwner }` — updated profile; current JWT ဆက်သုံးနိုင်ပြီး နောက် login မှ ဖုန်းအသစ်ဖြင့် ဝင်ရမည်။

### GET `/account/payments`

Auth required။ ကိုယ့် payment notices နောက်ဆုံး ၅၀ ခု (အသစ်ဆုံးအရင်)။ Owner က ဖျက်ထားသော record (`deletedByOwnerAt != null`) မပါ။

**Response 200**

```json
{ "items": [ { "id": "pay-uuid", "ownerId": "owner-uuid", "plan": "monthly", "durationMonths": 1, "amount": 30000, "method": "kbzpay", "senderPhone": "09123456789", "senderName": "U Kyaw", "reference": "REF123", "note": null, "status": "pending", "reviewNote": null, "reviewedAt": null, "createdAt": "2026-12-20T10:00:00Z" } ] }
```

### POST `/account/payments`

Auth required (write guard မလို — expired/suspended owner လည်း renew ရန် payment notice တင်နိုင်သည်)။ Manual transfer အကြောင်းကြားစာ တင်သည်။

**Request**

```json
{
  "plan": "custom",
  "durationMonths": 3,
  "method": "kbzpay",
  "senderName": "U Kyaw",
  "senderPhone": "09 123 456 789",
  "reference": "REF123",
  "note": "ဒီနေ့ လွှဲထားသည်"
}
```

- `plan`: `monthly` (1 month)၊ `yearly` (12 months) **သို့မဟုတ် `"custom"`**။ Global plan catalog ကို location-based pricing ဖြင့် အစားထိုးထားသည်။
- `durationMonths`: `plan = "custom"` ဖြစ်ရင် မဖြစ်မနေ ပို့ရမည် (int ၁–၁၂၀); `monthly`/`yearly` အတွက် မလိုပါ။
- Server က owner ရဲ့ assigned location ကို `PlatformSettings.locations` မှ live ဖတ်ပြီး `amount = location.monthlyPrice × durationMonths` ကို တွက်သည် — `monthly` = fee × 1, `yearly` = fee × 12, `custom` = fee × N; `plan = "custom-{N}m"` သိမ်းသည်။
- Owner တွင် location မရှိ သို့မဟုတ် location ရဲ့ `monthlyPrice <= 0` ဖြစ်ရင် `409 PRICING_NOT_SET` (message တွင် admin ကို ဆက်သွယ်ရန် ပါသည်)။
- `method`: `kbzpay` \| `wavepay` \| `bank`; `senderName` (ငွေလွှဲအကောင့် အမည်) မဖြစ်မနေ ၁–၁၀၀ စာလုံး; `senderPhone` မြန်မာ mobile ဖုန်းနံပါတ် (`09`/`959`/`+959` + ၉ ဂဏန်း); `reference` ≤ ၁၀၀ (မပြောင်း); `note` ≤ ၅၀၀။
- `amount` ကို client မပို့ရ — server က သတ်မှတ်ထားသော location fee မှ derive လုပ်သည်။ Fee ပြောင်းလဲမှုသည် assigned owner အားလုံးအတွက် ချက်ချင်း live ဖြစ်ပြီး တင်ပြီး/approve ပြီး payment records များရဲ့ `amount` ကို မပြောင်းပါ။
- Owner တစ်ဦးတွင် `pending` notice တစ်စောင်သာ ရှိနိုင်သည် — ရှိနေစဉ် ထပ်တင်ရင် `409 PAYMENT_PENDING_EXISTS`။

**Response 201:** `{ "payment": { ...publicPayment } }` (`senderName`, `durationMonths`, `deletedByOwnerAt: null` ပါ)

**Errors:** `409 PRICING_NOT_SET`, `409 PAYMENT_PENDING_EXISTS`, `400 VALIDATION_ERROR` (plan/durationMonths မမှန် / senderName မပါ)။

### DELETE `/account/payments/:id`

Auth required (write guard မလို)။ Admin approve/reject ပြီးသား payment record ကို owner ရဲ့ history မှ ဖျက်သည် (soft delete — `deletedByOwnerAt` သတ်မှတ်)။ Owner GET list မှ ပျောက်မည်; admin audit list တွင် ဆက်ရှိမည်။

**Response 200:** `{ "ok": true }`

**Errors:** `404 NOT_FOUND` (မရှိ / အခြား owner / ဖျက်ပြီးသား), `409 PAYMENT_REVIEW_PENDING` (pending notice ကို မဖျက်နိုင်)။

---

## 3. Settings

### GET `/settings`

**Response 200**

```json
{
  "currency": "MMK",
  "slotMinutes": 60,
  "defaultPrice": 30000,
  "language": "my",
  "ownerPhone": "09 123 456 789",
  "schemaVersion": 2
}
```

### PATCH `/settings`

`language`, `defaultPrice`, `slotMinutes`, `currency`, `ownerPhone` ကို partial update။ (auth + `requireActiveSubscription`; expired/suspended ဆို `403`)
Settings document က owner တစ်ဦးစီအတွက် `_id = ownerId` ဖြစ်သည်။

- `ownerPhone`: string/null၊ အများဆုံး ၃၀ လုံး၊ empty/null သို့မဟုတ် မြန်မာ mobile ဖုန်း (`09`/`959`/`+959` + ၉ ဂဏန်း; spaces/dashes/parentheses ဖယ်ပြီး စစ်)။ ဖျက်ရင် `null`/`""` ပို့။ Public page မှာ ပြမည်။

**Request**

```json
{ "language": "en", "defaultPrice": 35000, "ownerPhone": "09 123 456 789" }
```

---

## 4. Bookings

> Bookings/expenses အားလုံး owner-scoped (JWT `sub`)။ Response မှာ `ownerId` မပါ။ အခြား owner ရဲ့ id ခေါ်ရင် `404 NOT_FOUND`။ Create/update/complete/cancel/delete တွေက `requireActiveSubscription` ဖြစ်သည်။

### GET `/bookings`

**Query**

| Param | ဖော်ပြချက် |
| ----- | ---------- |
| `date` | `YYYY-MM-DD` (တစ်ရက်တည်း) |
| `from`, `to` | range |
| `status` | `booked` / `completed` / `cancelled` |
| `page`, `limit` | pagination (default 1/50) |

**Response 200**

```json
{
  "items": [ { "_id": "...", "teamName": "Yangon United", "status": "booked" } ],
  "total": 1,
  "page": 1,
  "limit": 50
}
```

### POST `/bookings`

**Request**

```json
{
  "_id": "8f14e45f-ea3b-4c1a-9b1e-2c1d5a7f0001",
  "teamName": "Yangon United",
  "phone": "09xxxxxxxxx",
  "date": "2026-12-13",
  "startTime": "19:00",
  "durationMinutes": 60,
  "price": 30000,
  "deposit": 10000,
  "note": ""
}
```

**Response 201:** booking object (status = `booked`, `endTime` = `startTime + durationMinutes`)

**Errors**

- `409 SLOT_TAKEN` — အချိန်အပိုင်းအခြား ထပ်နေပြီး (တူညီ slot မဟုတ်လည်း range overlap စစ်)
- `400 VALIDATION_ERROR`

> ကုန်ဆုံးသွားတဲ့ `booked` booking တွေကို server က list/get/report ဖတ်ချိန်မှာ `completed` auto ပြောင်းသည်
> (Myanmar time, `endTime` ကုန်ပြီးသား)။ Manual complete/cancel က အမြဲ ခွင့်ပြု။

### GET `/bookings/{id}`

**Response 200:** booking object

### PATCH `/bookings/{id}`

Partial update (teamName, phone, date, startTime, durationMinutes, price, deposit, note)။ `phone` သည် optional/empty/null သို့မဟုတ် မြန်မာ mobile ဖုန်း (`09`/`959`/`+959` + ၉ ဂဏန်း) — မမှန် → `400 VALIDATION_ERROR`; sync push `bookings` တွင်လည်း တူညီသော စစ်ဆေးမှု။

> `date`/`startTime` ပြောင်းရင် overlap ပြန်စစ်။

### POST `/bookings/{id}/complete`

**Request**

```json
{ "completedAt": "2026-12-13T13:30:00Z" }
```

**Response 200:** booking object (status = `completed`)

### POST `/bookings/{id}/cancel`

**Request**

```json
{ "depositRefunded": true }
```

> `depositRefunded` မပါရင် `false` (မအမ်း) — ထို deposit ကို ဝင်ငွေထဲ ထည့်တွက်သည်။ Deposit မရှိရင် ထည့်စရာ မလို။

**Response 200:** booking object (status = `cancelled`)

### DELETE `/bookings/{id}`

> မ‌ထောက်ပံ့ပါ။ Cancel ကိုပဲ သုံး (မှတ်တမ်း ထိန်း)။ (Route မရှိ → `404 NOT_FOUND`; sync `op: "delete"` ကို `VALIDATION_ERROR` ပြန်)။

---

## 5. Expenses

> Expenses အားလုံး owner-scoped။ Create/update/delete တွေက `requireActiveSubscription`။

### GET `/expenses`

**Query:** `from`, `to`, `category`, `page`, `limit`

### POST `/expenses`

**Request**

```json
{
  "_id": "a1b2c3d4-...",
  "date": "2026-12-13",
  "category": "electricity",
  "amount": 50000,
  "note": "ဒီလ မီးဖိုး"
}
```

- `category` က default ၅ မျိုး (`electricity`/`water`/`maintenance`/`staff`/`football`) သို့မဟုတ် owner ရဲ့ custom category UUID ဖြစ်နိုင်သည်။ Custom category မရှိ/အခြားသူပိုင်ဖြစ်ရင် `400 VALIDATION_ERROR`။

### PATCH `/expenses/{id}`

Partial update။

### DELETE `/expenses/{id}`

Soft delete — `deletedAt` သတ်မှတ် (record ဖျက်မပစ်)။

**Response 200**

```json
{ "ok": true, "deletedAt": "2026-12-13T10:10:00Z" }
```

> Query/report အားလုံး `deletedAt = null` ပဲ ပြ။ Tombstone ကို sync မှာ ပို့။

---

## 6. Reports

### GET `/reports/daily?date=YYYY-MM-DD`

```json
{
  "date": "2026-12-13",
  "completedCount": 5,
  "bookedCount": 2,
  "cancelledCount": 1,
  "income": 150000,
  "expense": 20000,
  "net": 130000,
  "bookings": [
    {
      "_id": "...",
      "teamName": "Yangon United",
      "startTime": "19:00",
      "endTime": "20:00",
      "price": 30000,
      "status": "completed"
    }
  ]
}
```

### GET `/reports/monthly?month=YYYY-MM`

```json
{
  "month": "2026-12",
  "matchCount": 42,
  "income": 1260000,
  "expenseByCategory": {
    "electricity": 50000,
    "water": 10000,
    "maintenance": 30000,
    "staff": 100000,
    "football": 20000,
    "<custom-category-uuid>": 15000
  },
  "totalExpense": 210000,
  "net": 1050000
}
```

### GET `/reports/yearly?year=YYYY`

```json
{
  "year": 2026,
  "matchCount": 480,
  "income": 14400000,
  "expenseByCategory": { "electricity": 600000, "water": 120000, "maintenance": 360000, "staff": 1200000, "football": 240000 },
  "totalExpense": 2520000,
  "net": 11880000,
  "months": [
    { "month": "2026-01", "matchCount": 40, "income": 1200000, "totalExpense": 210000, "net": 990000 }
  ]
}
```

> Report response တွင် `expenseByCategory` ထဲက default 0 keys ပါနိုင်သော်လည်း app UI သည် ထွက်ငွေ > 0 ရှိသော category များကိုသာ ပြသည်။
>
> Report အားလုံး: ဝင်ငွေ = `completed` booking ရဲ့ `price` + `cancelled` booking ရဲ့ မအမ်း deposit (`deposit > 0`, `depositRefunded ≠ true`)။ `matchCount`/`completedCount` = `completed` booking သာ; `booked` မပါ။
> Soft delete လုပ်ထားတဲ့ expense (`deletedAt ≠ null`) က report မှာ မပါ။
> Yearly response ရဲ့ `months` က လ ၁၂ လစလုံး ပါသည် (data မရှိရင် 0)။
> **Advance cancellation (latest):** `cancelledAt` သည် ပွဲ `date` + `startTime` (Myanmar wall clock) မတိုင်မီဖြစ်သော cancelled booking များကို `/reports/daily` ရဲ့ `bookings` array နှင့် `cancelledCount` မှ ဖယ်ထားသည် (slot release သာ; record မဖျက်)။ Late cancellation (cancel ချိန် ≥ start) က ဆက်ပါသည်။ `income` သည် cancelled booking ရဲ့ မအမ်း deposit အပါအဝင် အားလုံးကို ဆက်တွက်သည်။ App ရဲ့ local day stats/booking slot ကလည်း ထိုစည်းမျဉ်းအတိုင်း ဖြစ်သည်။

---

## 7. Sync

> **Phase 6 ✅ implemented** — server (`/api/v1/sync`) နဲ့ Flutter client (outbox + pull) နှစ်ဖက်လုံး။
> Sync အားလုံး auth required။ Offline မှာ local SQLite ကို ဆက်သုံးပြီး online ရချိန် outbox ကို တင်သည်။

**Client flow (Flutter)**

1. Account register/login/refresh ကနေ token ရယူ (token မရှိရင် push/pull မလုပ်)။
2. `GET /account/me` ကို fetch → profile + `access` ကို local settings မှာ သိမ်း။ `access != active` ဆို `restricted` status ပြ၊ push/pull မလုပ်။
3. Active ဆို outbox (`settings` + pending `bookings`/`expenses`) ကို entity အလိုက် နောက်ဆုံး change တစ်ခုအဖြစ် ပေါင်းပြီး batch (အများဆုံး 100) push။ (`credentials` entity မရှိတော့ — PIN/recovery local only)
4. `since` (နောက်ဆုံး applied `updatedAt`) ကနေ pull; `hasMore` ရှိရင် ဆက်ဆွဲ။
5. Pending count နဲ့ status (synced/pending/offline/restricted/error) ကို home banner/settings မှာ ပြ။

> `POST /sync/push` က `requireActiveSubscription` — expired/suspended ဆို request တစ်ခုလုံး `403 SUBSCRIPTION_EXPIRED`/`ACCOUNT_SUSPENDED`။ `GET /sync/pull` နဲ့ read endpoints ဆက်ရနိုင်သည်။

### POST `/sync/push`

**Request**

```json
{
  "deviceId": "uuid-device",
  "changes": [
    {
      "collection": "bookings",
      "op": "create",
      "id": "uuid-1",
      "data": {
        "teamName": "Yangon United",
        "phone": null,
        "date": "2026-12-20",
        "startTime": "19:00",
        "durationMinutes": 60,
        "price": 30000,
        "deposit": 10000,
        "depositRefunded": null,
        "status": "booked",
        "completedAt": null,
        "cancelledAt": null,
        "note": null,
        "createdAt": "2026-12-14T01:00:00Z"
      },
      "updatedAt": "2026-12-14T01:00:00Z"
    },
    {
      "collection": "expenses",
      "op": "delete",
      "id": "uuid-2",
      "data": {
        "date": "2026-12-14",
        "category": "water",
        "amount": 5000,
        "deletedAt": "2026-12-14T02:00:00Z"
      },
      "updatedAt": "2026-12-14T02:00:00Z"
    }
  ]
}
```

- `changes` = ၁–၂၀၀ ခု။ `data` မှာ `endTime` မပါ — server က `startTime + durationMinutes` ကနေ တွက်။
- Booking `op: "delete"` ကို server က ငြင်း (`VALIDATION_ERROR`) — cancel ပဲ လုပ်ရမည်။
- Past slot အတွက် app က local တွင် `status: "completed"` (completedAt ပါ) သို့မဟုတ် `status: "cancelled"` (cancelledAt, depositRefunded ပါ) ဖြင့် `op: "create"` ပို့ပြီး sync push က လက်ခံသည်။

**Response 200**

```json
{
  "results": [
    { "collection": "bookings", "id": "uuid-1", "ok": true, "status": "applied" },
    {
      "collection": "expenses",
      "id": "uuid-2",
      "ok": false,
      "code": "CONFLICT",
      "message": "The server copy is newer",
      "serverUpdatedAt": "2026-12-14T02:03:00Z",
      "data": { "_id": "uuid-2", "date": "2026-12-14", "category": "water", "amount": 7000, "deletedAt": null, "createdAt": "2026-12-14T02:00:00Z", "updatedAt": "2026-12-14T02:03:00Z" }
    }
  ],
  "serverTime": "2026-12-14T02:04:00Z",
  "deviceId": "uuid-device"
}
```

| Code | အဓိပ္ပာယ် |
| ---- | ---------- |
| `status: "applied"` | အောင်မြင် (create/update/delete) |
| `CONFLICT` | Server copy ပိုသစ် — `data` မှာ server copy ပါ၊ client က local row ကို အစားထိုး |
| `SLOT_TAKEN` | အချိန်ထပ်နေသည် — `details` မှာ ရှိပြီးသား booking |
| `FORBIDDEN` | Item ရဲ့ `ownerId` (သို့) ownership က လက်ရှိ token owner နှင့် မကိုက် — အခြား tenant data ကို မပြင်နိုင် |
| `VALIDATION_ERROR` | Payload မမှန် (သို့) booking delete ကြိုးစားမှု |

- UUID နဲ့ idempotent။ `updatedAt` တူရင် server က ထပ် မရေးဘဲ `ok: true` ပြန်။
- LWW: server `updatedAt` က ပိုသစ်ရင် conflict။ Client က conflict `data` ကို apply ပြီး outbox row ကို ဖျက်။
- `SLOT_TAKEN` ဖြစ်ရင် outbox ကို မဖျက် — user က local row ကို ပြင်ပြီး retry လုပ်နိုင်။

### GET `/sync/pull?deviceId=...&since=ISO&limit=500`

- `since` မပါရင် အစကနေ အားလုံး။ `limit` default 500 (max 1000)။
- မဖတ်ခင် expired `booked` bookings ကို auto-`completed` လုပ်သည်။
- `bookings` changes တွင် `source`, `paymentStatus`, `paidAmount`, `cancelledBy`, `onlineBookingId` ပါသည်။
- `onlineBookings` collection လည်း ပါသည် — owner view (`ownerOnlineBooking`: `id`, customer `phone`, full `payment` + `slipImage`, `reviewNote`, `noRefund`, `deletedAt`, `deletedBy`, `deleteReason`...) ကို `updatedAt` အလိုက် ပို့ပြီး app က local cache (`online_bookings`) တွင် သိမ်းသည် (offline review list + notification badge အတွက်)။
- Pull မလုပ်မီ auto-archive sweep အလုပ်လုပ်သည်။ System/owner က soft-delete လုပ်ထားသော `onlineBookings` ကို `op: 'delete'` + archive metadata ပါ ပို့သည်; app က local cache row ကို ဖျက်ပြီး system auto-delete ဆိုရင် in-app notice (`online_booking_notices`) အဖြစ် မှတ်တမ်းတင်သည်။

**Response 200**

```json
{
  "changes": [
    {
      "collection": "bookings",
      "op": "update",
      "id": "uuid-1",
      "data": {
        "_id": "uuid-1",
        "teamName": "Yangon United",
        "phone": null,
        "date": "2026-12-20",
        "startTime": "19:00",
        "durationMinutes": 60,
        "endTime": "20:00",
        "price": 30000,
        "deposit": 10000,
        "depositRefunded": null,
        "status": "completed",
        "completedAt": "2026-12-20T13:30:00Z",
        "cancelledAt": null,
        "note": null,
        "createdAt": "2026-12-14T01:00:00Z",
        "updatedAt": "2026-12-20T13:30:00Z"
      },
      "updatedAt": "2026-12-20T13:30:00Z"
    },
    {
      "collection": "expenses",
      "op": "delete",
      "id": "uuid-2",
      "data": { "_id": "uuid-2", "date": "2026-12-14", "category": "water", "amount": 5000, "deletedAt": "2026-12-14T02:00:00Z", "createdAt": "2026-12-14T01:00:00Z", "updatedAt": "2026-12-14T02:00:00Z" },
      "updatedAt": "2026-12-14T02:00:00Z"
    }
  ],
  "hasMore": false,
  "nextSince": "2026-12-20T13:30:00Z",
  "serverTime": "2026-12-20T13:31:00Z",
  "deviceId": "uuid-device"
}
```

- `op`: `create` / `update` / `delete`။ Expense delete နှင့် custom category delete က tombstone — client က local row ကို `deletedAt` သတ်မှတ် (မဖျက်)။
- Sync collection အသစ် `expenseCategories`: `{ "name": "ဂိုးဘောလုံး", "deletedAt": null, "createdAt": "..." }`; server က `_id`/`name`/`deletedAt`/timestamps ပြန်; `deletedAt` tombstone ကို pull/push နှစ်ဖက်လုံး လက်ခံ။
- Pull response မှာ `expenseCategories` changes ပါနိုင်သည် (default category ၅ မျိုးက server မသိမ်း၊ client built-in)။
- Cursor = `updatedAt`။ `hasMore` ရှိရင် `nextSince` နဲ့ ထပ်ခေါ်။
- Timestamp တူ changes တွေ page ခွဲရင် မပြတ်စေရန် server က တူတဲ့ timestamp အုပ်စုကို တစ် page ထဲ ထည့်။

---

## 8. Public (auth မလို)

Customer တွေနဲ့ owner billing info အတွက် login မလိုတဲ့ endpoint များ။
PIN/token မလို။ **အသင်းနာမည်၊ booking ဖုန်း၊ ဈေးနှုန်း/deposit/note နဲ့ report data လုံးဝ မပြန်။** Rate limit = ၁ မိနစ်လျှင် ၁၂၀ request / IP။

### GET `/public/platform`

Platform ဈေးနှုန်းနဲ့ manual transfer အချက်အလက် (secrets/timestamps မပါ)။

**Response 200**

```json
{
  "locations": [
    { "id": "yangon-hlaing", "region": "Yangon Region", "township": "Hlaing", "monthlyPrice": 30000 },
    { "id": "shan-taunggyi", "region": "Shan State", "township": "Taunggyi", "monthlyPrice": 0 }
  ],
  "adminContactPhone": "09-450516036",
  "adminTelegramUrl": "https://t.me/thant013",
  "adminContactNote": "",
  "kbzpayName": "U Aung",
  "kbzpayPhone": "09xxxxxxxxx",
  "wavepayName": "",
  "wavepayPhone": "",
  "bankName": "",
  "bankAccountName": "",
  "bankAccountNumber": "",
  "instructions": "လွှဲပြီး reference နဲ့ တင်ပါ"
}
```

- `locations`: Region/State + Township အလိုက် pricing locations များ (region/township အလိုက် sort လုပ်ထားသည်)။ Default starter locations (တိုင်းဒေသကြီး/ပြည်နယ် ၁၅ ခုမှ မြို့နယ် ၅၂ ခု) ကို ပထမဆုံးအကြိမ် seed လုပ်ပြီး `monthlyPrice: 0` (မသတ်မှတ်ရေး) ထားသည် — admin က သတ်မှတ်နိုင်သည်။ Location အားလုံးကို admin က add/edit/delete လုပ်နိုင်သည်။
- Owner တစ်ဦးချင်းရဲ့ ဈေးနှုန်းကို `/account/me` ရဲ့ `location` (live resolved) မှ ရသည်။ Owner ရဲ့ location fee `0` သို့မဟုတ် unassigned ဖြစ်ရင် payment submit ကို `409 PRICING_NOT_SET` ဖြင့် ပိတ်သည်။
- `adminContactPhone` / `adminTelegramUrl` / `adminContactNote`: owner app ရဲ့ Billing blocked notice နှင့် **Settings → Contact admin** / Admin chat screen တွင် ပြသော admin ဆက်သွယ်ရန် လမ်းကြောင်းများ။ Default — phone `09-450516036`, Telegram `https://t.me/thant013`, note empty; admin panel မှ ပြင်နိုင်သည်။

### GET `/public/schedule/:publicId?date=YYYY-MM-DD`

- `:publicId` က owner ရဲ့ unique ၁၀ လုံး hex slug; မမှန်ရင် `404 OWNER_NOT_FOUND`။
- `date` မပါရင် ဒီနေ့ (Myanmar time)။ မမှန်ရင် `400 VALIDATION_ERROR`။
- Slots က `settings.slotMinutes` အတိုင်း `06:00`–`23:00` အတွင်း ခွဲသည် (default ၆၀ မိနစ် → ၁၇ slots)။
- ထို owner ရဲ့ `booked`/`completed` booking နဲ့ ထပ်နေတဲ့ slot = `available: false`။ `cancelled` = free။
- ကုန်ဆုံးသွားပြီး slot (သို့ အတိတ်ရက်) = `past: true`, `available: false`။
- `days` = ဒီနေ့ + နောက် ၇ ရက် (`YYYY-MM-DD` ၈ ခု)။

**Response 200**

```json
{
  "fieldName": "Aung Football Field",
  "date": "2026-12-16",
  "today": "2026-12-16",
  "days": ["2026-12-16", "2026-12-17", "..."],
  "timezone": "Asia/Yangon",
  "nowTime": "07:30",
  "slotMinutes": 60,
  "openTime": "06:00",
  "closeTime": "23:00",
  "ownerPhone": "09 123 456 789",
  "slots": [
    { "startTime": "06:00", "endTime": "07:00", "available": false, "past": true, "pending": false },
    { "startTime": "07:00", "endTime": "08:00", "available": true, "past": false, "pending": false },
    { "startTime": "08:00", "endTime": "09:00", "available": false, "past": false, "pending": false }
  ]
}
```

`ownerPhone` မထည့်ရသေးရင် `null`။ `nowTime` သည် Myanmar လက်ရှိအချိန် `HH:mm` (24-hour) ဖြစ်ပြီး public page က လက်ရှိ slot highlight အတွက် သုံးသည် (page JS ကလည်း clock ကို 15s တစ်ခါ refresh လုပ်သည်)။ `pending: true` ဆိုတာ အခြား customer တစ်ဦးက ထို slot ကို online payment/review အတွက် ကိုင်ထားနေခြင်း (QR/အကောင့်အချက်အလက် လုံးဝ မပါ) — public page တွင် `ဘွတ်ကင်မရသေးပါ / Booking pending` badge ပြပြီး click မလုပ်နိုင်ပါ။

### GET `/schedule/:publicId` (Public web page)

Server က login မလိုတဲ့ mobile-friendly HTML/CSS/JS page ကို serve လုပ်သည်။
Customer တွေ owner ပေးထားတဲ့ link ကို share ရုံနဲ့ date chip (ဒီနေ့ + နောက် ၇ ရက်)၊ slot တစ်ခုစီရဲ့ အား/မအား/ကုန်ဆုံး၊ owner ဖုန်းနံပါတ် + `tel:` tap-to-call ကို ကြည့်နိုင်သည်။
Page က `publicId` ကို URL ကနေ ယူပြီး အပေါ်က public API ကိုပဲ ခေါ်သည်။ Page တွင် လက်ရှိ Myanmar အချိန် (12h AM/PM) ပြပြီး လက်ရှိအချိန်ကျရောက်နေသော slot ကို `is-now` (အပြာရောင် highlight + `Now · Free/Booked` / `ယခု · အား/မအား` badge) ဖြင့် ပြသည်; legend တွင် `Now` ပါသည်; clock ကို 15 စက္ကန့်တစ်ခါ refresh လုပ်သည်။

Owner က online booking ဖွင့်ထားပြီး subscription active ဖြစ်ရင် public page သည် **online booking + MMQR prepayment** UI ကို ပြသည် — အားနေသော slot ကို နှိပ်ပြီး အမည်/ဖုန်း ဖြည့် → ၁၀ မိနစ် hold countdown → MMQR ပုံ/အကောင့်အချက်အလက် + no-refund notice (hold ရသူကိုသာ ပြ) → ငွေလွှဲပြီး sender အမည်/ဖုန်း/transaction ref (+ slip ပုံ optional; browser မှာ ဖိသိပ်ပြီး ≤600k chars) တင် → `pending_review` → 8s poll/refresh → owner approve ရင် ticket (`bookingId`, payment ref) ပြ → client cancel လုပ်ရင် "ငွေပြန်အမ်းမည်မဟုတ်ပါ" notice ပြ။ အခြား visitor များက ကိုင်ထားခံရသော slot ကို **`ဘွတ်ကင်မရသေးပါ / Booking pending`** အဖြစ်သာ မြင်ပြီး QR/payment အချက်အလက် လုံးဝ မရ၊ click မလုပ်နိုင်ပါ; owner accept/reject လုပ်ပြီးမှ (reject ဖြစ်ရင်) slot ပြန်လွတ်ပြီး payment/booking ပြန်လုပ်နိုင်သည်။ မြန်မာ/English toggle နှင့် dark mode ပါသည်; active booking ကို `localStorage` မှာ မှတ်ထားပြီး reload ရင် `GET /online-bookings/:id` မှ payment details ပြန်ရယူပြီး ပြန်ပြ။ Assets များ `/public/schedule.css?v=5` / `/public/schedule.js?v=6` (client-side မြန်မာဖုန်း + 15–25 digit transaction ref စစ်ဆေးမှု + `IMAGE_UPLOAD_FAILED` my/en error copy ပါ)။ (Legacy `/schedule` လည်း page ကို serve သည် — ဒါပေမယ့် customer link က `/schedule/:publicId` ပဲ ဖြစ်ရမည်။)

### GET `/privacy` (Public web page)

Login မလိုဘဲ ဖွင့်နိုင်သော မြန်မာ + English privacy policy page (`public/privacy.html`, style `public/privacy.css`)။ Google Play Store ရဲ့ Privacy Policy URL အတွက် အသုံးပြုနိုင်သည်။

---

## 9. Admin (platform admin, role `admin`)

Admin token ကို `POST /admin/login` ကနေ ရသည်။ Credentials က env `ADMIN_USERNAME` (default `admin`) / `ADMIN_PASSWORD` (production ≥ ၈ လုံး မဖြစ်မနေ)။ Admin token ကို `requireAdmin` က စစ်သည်။
Web panel: `GET /admin` (`/admin-assets/*` assets)။ `/` က `/admin` သို့ redirect လုပ်သည်။ Admin UI ၏ **User management** tab တွင် Total / Active / Paid / Trial / Expired / Suspended summary cards, owner search/filter (status/access/planType/**location**), owner info (name, field, phone, public link, plan duration, expiry, location) နှင့် manage actions (assign location, suspend/activate, extend monthly/yearly/custom months, edit months/expiry, delete) ပါသည်။ **Pricing & payment info** tab တွင် Region/State + Township location pricing CRUD (monthly fee MMK, `0` = fee not set) နှင့် transfer details ရှိသည်။

### POST `/admin/login`

**Request:** `{ "username": "admin", "password": "..." }`

**Response 200:** `{ "token": "jwt...", "expiresAt": "..." }`; error `401 INVALID_CREDENTIALS`; rate limit 30/min။

### POST `/admin/logout`

Auth required။ Token revoke → `{ "ok": true }`။

### GET `/admin/stats`

Admin User Management dashboard အတွက် summary counts များ။

**Response 200**

```json
{
  "owners": { "total": 12, "active": 8, "expired": 3, "suspended": 1, "trial": 5, "paid": 7, "newLast7Days": 4 },
  "generatedAt": "2026-12-24T05:00:00.000Z"
}
```

- `active` = `status: "active"` နှင့် `planExpiresAt > now` (active access); `expired` = `status: "active"` နှင့် `planExpiresAt <= now`; `suspended` = `status: "suspended"`။
- `trial` = `plan: "trial"`; `paid` = ကျန် owner accounts; `newLast7Days` = နောက်ဆုံး ၇ ရက်အတွင်း စာရင်းသွင်းသူ။
- **Owner ရဲ့ bookings/expenses/online requests data counts မပါဝင်ပါ** — admin သည် account/subscription/billing အချက်အလက်သာ ရသည်။

### GET `/admin/owners`

**Query:** `query` (phone/ownerName/fieldName/publicId — case-insensitive), `status` (`active`/`suspended`), `access` (`active`/`expired`/`suspended` — တိကျသော access အလိုက် server-side filter; pagination/total နှင့် ကိုက်ညီသည်), `planType` (`paid`/`trial`), `locationId` (assigned pricing location filter), `page` (default 1), `limit` (default 50, max 200)။

**Response 200**

```json
{ "items": [ { "id": "...", "phone": "...", "ownerName": "...", "fieldName": "...", "publicId": "...", "status": "active", "plan": "trial", "planMonths": 0, "planExpiresAt": "...", "locationId": "yangon-hlaing", "location": { "id": "yangon-hlaing", "region": "Yangon Region", "township": "Hlaing", "monthlyPrice": 30000 }, "access": "active", "trial": true, "remainingMonths": 0, "remainingDays": 7, "remainingDaysTotal": 7 } ], "total": 1, "page": 1, "limit": 50 }
```

### GET `/admin/owners/:id`

**Response 200:** `{ "owner": publicOwner }`; မရှိရင် `404 NOT_FOUND`။

### PATCH `/admin/owners/:id`

**Request:** `{ "ownerName"?, "fieldName"?, "status"?: "active" | "suspended", "locationId"?: string | null }` (အနည်းဆုံး တစ်ခု)

- `locationId`: ရှိပြီးသား location id ကို assign လုပ်သည်; `null` ဖြင့် unassign လုပ်သည်။ မရှိသော location id ဆို `400 VALIDATION_ERROR`။
- **Response 200:** `{ "owner": publicOwner }` (`locationId` + live `location` ပါ)။ Suspend လုပ်ရင် owner ရဲ့ write အားလုံး `403 ACCOUNT_SUSPENDED`။

### DELETE `/admin/owners/:id`

အသုံးမပြုတော့သော owner account ကို အပြီးဖျက်သည် (admin token required)။

**Response 200:** `{ "ok": true, "deletedOwnerId": "<owner-id>" }`

- ဖျက်သည့်အရာ — `Owner`, tenant ၏ `Booking`, `Expense`, `ExpenseCategory`, `OnlineBooking`, `Settings` (hard delete)
- မဖျက်သည့်အရာ — `Payment` records အားလုံး audit အတွက် ဆက်ရှိသည်; admin payments response တွင် `owner: null` ဖြစ်ပြီး UI တွင် `Deleted owner` / audit note ပြသည်
- ဖျက်ပြီးနောက် ထို owner ရဲ့ login (`401 INVALID_CREDENTIALS`), ရှိပြီးသား token (`401 UNAUTHORIZED`), public schedule link (`404`) မအလုပ်လုပ်တော့ပါ
- မရှိသော id သို့ ထပ်ဖျက်ရင် `404 NOT_FOUND`
- Admin web UI တွင် owner card ၏ `Edit` modal အောက်က **Delete account…** → confirm နှစ်ဆင့် (`Keep account` / `Delete permanently`) ဖြင့်သာ ခေါ်သည်

### POST `/admin/owners/:id/extend`

**Request:** `{ "plan": "monthly" | "yearly" }` သို့မဟုတ် `{ "durationMonths": 1..120, "plan"?: "custom-2m" }` (legacy `custom-Nm` plan string ကိုလည်း လက်ခံသည်)

**Response 200:** `{ "owner": publicOwner }` — `planExpiresAt = max(now, currentExpiry) + durationDays(months)` (၁ လ = ၃၀ ရက်၊ ၁၂ လ = ၃၆၅ ရက်၊ အခြား N လ = N×၃၀ ရက်); `plan` update ဖြစ်ပြီး `planMonths` သည် **စုစုပေါင်း** (`ယခင် planMonths + durationMonths`; trial = 0) ဖြစ်သည်။ မမှန်သော plan/duration ဆို `400 VALIDATION_ERROR`။ Global plan catalog မရှိတော့ပါ။

### POST `/admin/owners/:id/plan-months`

Admin က ရွေးထားသော စုစုပေါင်းလနှင့် (လိုရင်) expiry ကို ပြန်ပြင်သည်။

**Request:** `{ "months": 4, "planExpiresAt": "2027-02-03T04:05:06.000Z" }` — `months` 1–120 int; `planExpiresAt` optional ISO datetime

**Response 200:** `{ "owner": publicOwner }`

- `planExpiresAt` ပါလာရင် expiry ကို အတိအကျ အဲဒီအချိန်သတ်မှတ် (မှားပြီး ပိုတိုးထားတဲ့ expiry ကို တိုက်ရိုက်ပြန်လျှော့နိုင်)
- `planExpiresAt` မပါရင် — Active owner: `planExpiresAt += (newMonths − oldMonths) × 30 days`; Expired owner တွင် လတိုးလျှင် `now + durationDays(months)`
- `planMonths = months`; trial/custom owner ကို `plan = custom-{months}m` သတ်မှတ်
- Response ရဲ့ `publicOwner` တွင် expiry မှ ယနေ့ (Myanmar date UTC+6:30၊ 30-day months) အထိ ကျန်လ/ရက် `remainingMonths`, `remainingDays`, `remainingDaysTotal` ပါသည် (expired ဆိုရင် ၀); admin owner card badge သည် ဒီတန်ဖိုးကို ပြသည်။ Admin Edit modal သည် လပြောင်းလျှင် expiry ကို `now + durationDays(months)` ဖြင့် auto-update လုပ်ပြီး expiry ပြောင်းလျှင် လ/badge preview ကို auto-update လုပ်ကာ Save တွင် `{months, planExpiresAt}` နှစ်ခုလုံး ပို့သည်။
- 1–120 ပြင်ပ၊ invalid ISO date သို့မဟုတ် body မမှန်ရင် `400 VALIDATION_ERROR`

### GET `/admin/payments`

**Query:** `status` (`pending`/`approved`/`rejected`) — default အားလုံး; `page`, `limit` (default 1/50, max 200)။

**Response 200**

```json
{ "items": [ { "id": "pay-uuid", "ownerId": "owner-uuid", "plan": "custom-3m", "durationMonths": 3, "amount": 90000, "method": "kbzpay", "senderPhone": "09123456789", "senderName": "U Kyaw", "reference": "REF123", "note": null, "status": "pending", "reviewNote": null, "reviewedAt": null, "deletedByOwnerAt": null, "createdAt": "...", "owner": { "...": "publicOwner" } } ], "total": 1, "page": 1, "limit": 50 }
```

### POST `/admin/payments/:id/approve`

**Request (optional):** `{ "reviewNote": "..." }` (≤ ၅၀၀ သို့ null)

**Response 200**

```json
{ "payment": { "...": "status approved", "reviewNote": "...", "reviewedAt": "..." }, "owner": { "...": "extended publicOwner" } }
```

- Owner ရဲ့ current expiry နဲ့ ယနေ့ထဲက ပိုနောက်ကျတဲ့အချိန်ကနေ payment ရဲ့ `durationMonths` အတိုင်း ဆက်တိုး (legacy payment ဆို plan monthly=1/yearly=12)။ `plan` = payment.plan; `planMonths` = ယခင် `planMonths + durationMonths` (စုစုပေါင်း)။
- `pending` မဟုတ်တော့ရင် `409 PAYMENT_ALREADY_REVIEWED`။
- Owner က history မှ ဖျက်ထားသော payment သည် admin list တွင် ဆက်ရှိပြီး `deletedByOwnerAt` (ISO timestamp) ပါလာမည်; admin audit record ကို မဖျက်ပါ။ Owner account ကို admin က delete လုပ်ထားရင်လည်း payment record ဆက်ရှိပြီး `owner: null` ဖြစ်သည်။

### POST `/admin/payments/:id/reject`

**Request (optional):** `{ "reviewNote": "..." }`

**Response 200:** `{ "payment": publicPayment }` (status = `rejected`) — owner expiry မပြောင်း။ Reviewed ဖြစ်ပြီးသားဆို `409 PAYMENT_ALREADY_REVIEWED`။

### GET `/admin/platform-settings`

**Response 200:** `publicPlatformInfo` (see `/public/platform`) — `locations` array (default starter Myanmar locations ပါ) + transfer details။ မရှိသေးရင် default locations (fee 0) + empty transfer fields ကို upsert လုပ်ပြီး ပြန်။ `locationsInitialized` flag ဖြင့် default seeding ကို တစ်ကြိမ်သာ လုပ်ပြီး admin ဖျက်ထားသော location များကို ပြန်မဖြည့်ပါ။

### PUT `/admin/platform-settings`

**Request:** `publicPlatformInfo` fields (partial) — `locations: [{ "id"?: string, "region": string (1–100), "township": string (1–100), "monthlyPrice": int 0..100000000 }]`, `adminContactPhone` (empty သို့မဟုတ် မြန်မာ mobile ဖုန်း, max 30), `adminTelegramUrl` (max 200), `adminContactNote` (max 500), KBZPay/WavePay/bank fields (phone fields များလည်း empty သို့မဟုတ် မြန်မာ mobile ဖုန်း), `instructions`။

- `locations` ကို အစားထိုး save လုပ်သည် (max 100)။ `id` မပါရင် server က UUID generate လုပ်; id ထပ် သို့မဟုတ် `region + township` (case-insensitive) ထပ်ရင် `400 VALIDATION_ERROR`။
- `monthlyPrice: 0` = fee မသတ်မှတ်သေးခြင်း (owner payment blocked); > 0 = ထို location ရဲ့ 1 month fee။ Location များကို admin က add/edit/delete လုပ်နိုင်သည်။
- Location တစ်ခုကို ဖျက်လိုက်ရင် ထို location ကို assign ထားသော owners အားလုံး၏ `locationId` ကို `null` ပြောင်းပြီး payment blocked ဖြစ်စေသည်။
- `adminContactPhone` / `adminTelegramUrl` / `adminContactNote` ကို **Pricing & payment info → Admin contact (shown to owners)** တွင် ပြင်နိုင်ပြီး public platform + owner app တွင် ချက်ချင်းထင်ဟပ်သည်။

**Response 200:** updated `publicPlatformInfo` — `/api/v1/public/platform`, `/account/me`, admin owners list တို့မှာ ချက်ချင်းထင်ဟပ်။ /admin UI ၏ **Pricing & payment info** tab တွင် Region/State အလိုက် group လုပ်ထားသော location list, `Edit` (region/township/fee), `Delete` နှင့် `+ Add location` modal ရှိပြီး Edit/Add/Remove လုပ်ရင် `PUT /admin/platform-settings` ဖြင့် ချက်ချင်း save ဖြစ်သည်။ Owner fee `monthly` = fee × 1, `yearly` = fee × 12, custom months = fee × N ဖြင့် တွက်သည်။

---

## 9b. Online booking + MMQR prepayment (Phase 1 server + Phase 3 owner app)

Static MMQR + owner approval flow. Customer never sees other bookings; only the owner-configured payment details are public while the owner subscription is active and online booking is enabled.

### Owner settings (new fields on `GET/PATCH /settings`)

`onlineBookingEnabled` (bool, default `false`), `onlineBookingPrice` (int MMK or `null`; effective price falls back to `defaultPrice` then `15000`), `effectiveOnlineBookingPrice` (response only), `paymentAccountName`, `paymentAccountPhone` (empty/null သို့မဟုတ် မြန်မာ mobile ဖုန်း), `paymentQrImage` (input: PNG/JPEG/WebP data URL up to 600,000 chars, or https URL; server-side R2 configured ဆိုရင် data URL ကို R2 တင်၍ https URL ကို သိမ်း/ပြန်; R2 မရှိသေးရင် data URL အတိုင်း; upload fail → `502 IMAGE_UPLOAD_FAILED`), `paymentInstructions`. `PATCH /settings` requires active subscription. `GET/PATCH /settings` returns these fields in `publicSettings`.

### Public endpoints (no auth, rate-limited)

- `GET /public/schedule/:publicId` — lazy auto-archive sweep (confirmed ended, terminal 24h, pending review 24h timeout) runs before building the schedule. Adds `onlineBooking: { enabled: false }` when off, or `{ enabled: true, price, noRefundNotice }` when enabled and owner active. **Payment/MMQR details (`qrImage`, account name/phone, instructions) are never included in the public schedule payload.** Slots include `pending: true` when an unexpired `awaiting_payment`/`pending_review` online hold exists (slot unavailable and not clickable; no customer/payment data exposed); cancelled/expired/rejected holds release the slot, confirmed bookings show `available: false, pending: false`. Payment details are only returned to the client that created the hold (`POST .../online-bookings`) or to `GET /public/online-bookings/:id` while that request is `awaiting_payment` and owner active (so the paying client can reload/restore their QR).
- `POST /public/schedule/:publicId/online-bookings` — body `{ teamName, phone, date, startTime }` (`phone` = မြန်မာ mobile ဖုန်း; slot must be an on-grid public slot within today + 7 days, not past). Server derives `price`, `durationMinutes`, `endTime`; creates `OnlineBooking` status `awaiting_payment` with `holdExpiresAt` = +10 minutes. Returns `201 { onlineBooking, holdMinutes: 10, payment, noRefundNotice }`. Errors: `400 VALIDATION_ERROR`, `403 ONLINE_BOOKING_DISABLED`, `409 SLOT_TAKEN`, `409 DATE_NOT_BOOKABLE`, `409 SLOT_PAST`.
- `POST /public/online-bookings/:id/payment` — body `{ senderName, senderPhone, transactionRef, slipImage? }` (slip optional image: PNG/JPEG/WebP data URL ≤600,000 chars or https URL; R2 configured ဆိုရင် server က R2 တင်၍ https URL ကို `payment.slipImage` တွင် သိမ်း; `senderPhone` = မြန်မာ mobile ဖုန်း; `transactionRef` = ဂဏန်းသာ ၁၅–၂၅ လုံး; မမှန် → `400 VALIDATION_ERROR`). Converts `awaiting_payment` → `pending_review`; returns `{ onlineBooking }`. Owner subscription expired/suspended ဖြစ်နေရင် `403 ONLINE_BOOKING_DISABLED`. Errors: `400 VALIDATION_ERROR`, `409 HOLD_EXPIRED`, `409 PAYMENT_ALREADY_SUBMITTED`, `409 ONLINE_BOOKING_NOT_PAYABLE`, `502 IMAGE_UPLOAD_FAILED` (R2 upload fail — booking က `awaiting_payment` အတိုင်း ကျန်၍ ပြန် retry နိုင်).
- `GET /public/online-bookings/:id` — client polls status/ticket; returns `{ onlineBooking }` with `status`, `bookingId`, `reviewNote`, `cancelledBy`, `noRefund`, `noRefundNotice`. Expired unpaid holds become `expired` lazily. While `status = 'awaiting_payment'` (and owner active) it also returns `payment: { accountName, accountPhone, qrImage, instructions }`; `pending_review`/confirmed/rejected/expired/cancelled responses omit `payment`.
- `POST /public/online-bookings/:id/cancel` — cancels request or confirmed booking; `cancelledBy: 'client'`. Paid cancellations (`payment != null`) return `noRefund: true` + bilingual `noRefundNotice`; confirmed booking's linked `Booking` becomes `cancelled` (retained payment). Paid request ကို owner approve မလုပ်ခင် (`pending_review`) cancel လုပ်ရင်လည်း cancelled `Booking` record တစ်ခု ဖန်တီးပြီး ထို `paidAmount` ကို retained income အဖြစ် report မှာ ဆက်တွက်သည်; slot ပြန်လွတ်သည်။ Cancellation claim ကို atomic `findOneAndUpdate` ဖြင့် လုပ်ပြီး already cancelled ဖြစ်ရင် idempotent response ပြ။

### Owner endpoints (Bearer owner token)

- `GET /online-bookings?status=&date=&page=&limit=` — tenant-scoped list (`ownerOnlineBooking` includes customer `phone`, full `payment` with `slipImage` — R2 https URL when uploaded, legacy data URL until migration — and archive fields `deletedAt`/`deletedBy`/`deleteReason`). Runs the lazy auto-archive sweep first and returns only `deletedAt: null` requests. Read-only allowed when expired/suspended.
- `GET /online-bookings/notices` — recently system auto-deleted requests (last 7 days, max 100) for in-app notices inside the requests screen. Read-only allowed when expired/suspended. Returns `{ items: ownerOnlineBooking[] }` including archive metadata.
- `DELETE /online-bookings/:id` — active subscription only; removes a request from the owner requests list via soft delete (`deletedAt`, `deletedBy: 'owner'`, `deleteReason: 'manual'`). Allowed only for `confirmed`, `rejected`, `cancelled`, `expired`; `awaiting_payment`/`pending_review` → `409 ONLINE_BOOKING_NOT_DELETABLE`. Returns `{ onlineBooking }`. **Only the `OnlineBooking` is archived** — the linked `Booking` ledger row, reports, and client ticket are untouched. Errors: `404 ONLINE_BOOKING_NOT_FOUND`, `409 ONLINE_BOOKING_NOT_DELETABLE`.
- `POST /online-bookings/:id/approve` — active subscription only; requires `pending_review`, not past, no booking/hold conflict. Atomically claims request (`confirmed`, `bookingId`) then creates `Booking` with `source: 'online'`, `paymentStatus: 'paid'`, `paidAmount: price`, `onlineBookingId`, `deposit: null`. Returns `{ onlineBooking, booking }`. Errors: `404 ONLINE_BOOKING_NOT_FOUND`, `409 PAYMENT_NOT_SUBMITTED`, `409 ONLINE_BOOKING_NOT_PENDING`, `409 SLOT_PAST`, `409 SLOT_TAKEN`.
- `POST /online-bookings/:id/reject` — body `{ reviewNote? }`; active request only → `rejected`; releases slot.

**Auto-delete policy (lazy sweep on owner list/notices, sync pull, public schedule):**

| Status | Reference timestamp | Behaviour |
| ------ | ------------------ | --------- |
| `confirmed` | scheduled `date` + `endTime` (Asia/Yangon) | Auto-hide from requests list after match end; linked `Booking`/reports unchanged |
| `pending_review` | `payment.submittedAt` | 24h timeout → status becomes `expired` + auto-hide, releasing the slot; payment data retained in archived record; no `Booking`/income |
| `rejected` | `reviewedAt` | Auto-hide 24h after review |
| `cancelled` | `cancelledAt` | Auto-hide 24h after cancellation |
| `expired` | `holdExpiresAt` | Auto-hide 24h after hold expiry |
| `awaiting_payment` | `holdExpiresAt` | 10-minute hold; expires to `expired`, then auto-hides 24h after expiry; never manually deletable |

Auto-delete sets `deletedAt`, `deletedBy: 'system'` and `deleteReason` (`confirmed_ended` | `stale_24h` | `pending_timeout`). Records remain in MongoDB and sync pull only; public/client status responses unchanged, and **no client web auto-delete notice is shown**. Owner app auto-delete notices appear only inside the Online booking screen, are dismissible, and dismissed state persists locally. Manual delete sets `deletedBy: 'owner'` and `deleteReason: 'manual'` and does not create an auto-delete notice.
- `POST /bookings/:id/cancel` (existing) — now records `cancelledBy: 'owner'`, updates linked `OnlineBooking` to `cancelled`, and appends `noRefund: true` + `noRefundNotice` for paid online bookings. Booking model gains `source`, `paymentStatus`, `paidAmount`, `cancelledBy`, `onlineBookingId` (included in sync pull data; sync push still accepts legacy fields).
- Manual booking create/patch and `/sync/push` reject slots occupied by active online holds (`409 SLOT_TAKEN`).
- Reports: cancelled paid online bookings keep `paidAmount` as retained income in daily/monthly/yearly reports (no deposit double-count).

### Owner app (Phase 3 — mobile app)

- **Settings → Online booking**: switch `acceptOnlineBookings`, custom `onlineBookingPrice` (blank = default 15,000; validated 1–100,000,000), MMQR/payment QR image pick (`image_picker` + `image` downscale/JPEG compress ≤600k chars data URL; or existing https URL), `qrAccountName`, `qrAccountPhone`, `qrInstructions`; saves locally + outbox `PATCH /settings` (merged with queued owner phone); read-only accounts disabled.
- **Online booking requests** (`/online-bookings`): reads local cache (kept fresh by `GET /online-bookings` refresh plus `GET /online-bookings/notices` and `GET /sync/pull` `onlineBookings`), status filter, detail sheet with customer phone + payment sender/ref/slip/review note, `POST /online-bookings/:id/approve` and `/reject` with optional `reviewNote`; approve triggers background sync pull so the new `Booking` appears in day/home lists.
- **Delete button**: card and detail sheet show Delete only for `confirmed`, `rejected`, `cancelled`, `expired`; always requires network (`DELETE /online-bookings/:id`), confirmation dialog, snackbar; active holds (`awaiting_payment`, `pending_review`) hide the button; read-only accounts disable it; localized `ONLINE_BOOKING_NOT_DELETABLE` error. Local cache row is removed; linked `Booking` history/reports stay.
- **Local schema v9**: new `online_booking_notices` (system auto-delete in-app notices, keyed by online booking id, `dismissedAt` persisted) and `online_booking_alerts` (dedupe log for phone notifications). Sync pull archive markers remove the cache row and record a notice for `deletedBy: 'system'`; dismissed notices stay dismissed.
- **Auto-delete notices**: dismissible banners shown only inside `OnlineBookingsScreen` (not Home/global); catch-up from `GET /online-bookings/notices`; reason-specific copy for ended match, 24h stale, and 24h pending timeout.
- **Sync push** of owner booking edits/cancellations propagates to the linked `OnlineBooking` (`title/time/price` update, or `status: cancelled`, `cancelledBy: owner`); cancelled paid bookings retain `paidAmount` income and show the bilingual no-refund notice in app + client web.
- **Notifications**: home bell badge + notification card count `pending_review` requests (refreshed every 30s, on resume, on menu refresh, and via sync pull). In addition, the app shows a **phone system notification** when a request enters `pending_review`: title is fixed to `Online booking စောင့်ဆိုင်းနေပါသည်` in both app languages, with a localized team/date/time body, via `flutter_local_notifications` 23.2.0 (Android channel `online_booking_requests`, Android 13+ `POST_NOTIFICATIONS` permission, iOS permission). Dedupe is persisted per booking id (`online_booking_alerts`) only after the notification succeeds, so each pending request alerts once and a transient failure can retry. Detection uses 30s sync polling + list refresh while the app is running (foreground or background while the OS allows the timer). True remote push when the app is closed/killed needs FCM/APNs credentials, which are not configured yet.

---

## 9d. Push notifications (FCM, Android)

Owner app သည် login/unlock ပြီးတိုင်း device ၏ FCM token ကို server တွင် register လုပ်သည်။ Server သည် Firebase Admin SDK (`firebase-admin`) ဖြင့် high-priority notification ပို့သည် — app ပိတ်/kill ထားချိန်၊ screen lock ထားချိန်တွင်လည်း Android notification ကျသည် (ဖုန်း power off သို့မဟုတ် internet မရှိချိန်တွင် မကျနိုင်ပါ)။

### Owner endpoints (Bearer owner token)

- `POST /push/register` — body `{ "token": string 10–4096, "platform"?: "android" | "ios" }` (default `android`) → `200 { "ok": true }`။ Token ကို `_id` အဖြစ် upsert လုပ်ပြီး ownerId ကို လက်ရှိ owner သို့ သတ်မှတ်သည် (device တစ်လုံးပေါ် owner အသစ် login ဝင်ရင် token ကို reassign လုပ်သည်)။
- `POST /push/unregister` — body `{ "token": string }` → `200 { "ok": true }`။ မိမိ ownerId ပိုင်ဆိုင်သော token ကိုသာ ဖျက်သည် (sign-out မတိုင်မီ app မှ ခေါ်သည်)။

Expired/suspended owner လည်း register/unregister လုပ်နိုင်သည် (renewal/payment အသိပေးချက် ရရှိရန်)။

### ပို့သော event များ

| Event | Trigger | Title |
| ----- | ------- | ----- |
| Online booking payment တင်လာချိန် (`pending_review`) | `POST /public/online-bookings/:id/payment` | `Online booking စောင့်ဆိုင်းနေပါသည်` |
| Customer က online booking ပယ်ဖျက်ချိန် | `POST /public/online-bookings/:id/cancel` | `Online booking ပယ်ဖျက်ခံရပါပြီ` |
| Admin က payment approve လုပ်ချိန် | `POST /admin/payments/:id/approve` | `ငွေပေးချေမှု အတည်ပြုပြီးပါပြီ` |
| Admin က payment reject လုပ်ချိန် | `POST /admin/payments/:id/reject` | `ငွေပေးချေမှု ပယ်ဖျက်ခံရပါပြီ` |

Push delivery သည် best-effort — Firebase မရ/ပို့မရလည်း API request ကို မမှားစေပါ။ Invalid/unregistered token များကို FCM error ပြန်လာချိန် အလိုအလျောက် ဖျက်သည်။ Server env var — `FIREBASE_SERVICE_ACCOUNT_BASE64` (သို့ `FIREBASE_SERVICE_ACCOUNT_JSON` / local `FIREBASE_SERVICE_ACCOUNT_PATH`)။

---

## 9c. Owner ↔ Admin support chat + admin contact links

Owner app မှ platform admin ကို စာပို့/ပြန်ဖတ်နိုင်သော text-only private thread။ Subscription expired/suspended ဖြစ်နေလည်း အသုံးပြုနိုင်သည် (pricing/account ပြဿနာ ဖြေရှင်းရန်)။ Message body max **1000 characters**; send rate limit = 30 messages / minute / IP; owner တစ်ဦးစီသည် မိမိ `ownerId` thread ကိုသာ မြင်ရသည်။

### Owner endpoints (Bearer owner token)

- `GET /support/messages` — owner ရဲ့ thread messages (oldest → newest, max 200) + `{ items, unread: 0 }`; admin replies အားလုံးကို `readByOwnerAt` mark လုပ်သည်။ Message object: `{ id, ownerId, sender: 'owner' | 'admin', body, createdAt }`။
- `GET /support/unread` — `{ unread }` = admin replies မဖတ်ရသေးသော အရေအတွက်။
- `POST /support/messages` — body `{ "body": string 1–1000 }` → `201 { message }` (`sender: 'owner'`, `readByAdminAt: null`)။ Validation error `400 VALIDATION_ERROR`; rate limit `429 RATE_LIMITED`။

### Admin endpoints (Bearer admin token)

- `GET /admin/support/unread` — `{ unread }` = owner messages မဖတ်ရသေးသော စုစုပေါင်း (tab badge အတွက်)။
- `GET /admin/support/threads?page=&limit=` — owner thread များ (last message အသစ်ဆုံးအလိုက်) → `{ items: [{ owner: publicOwner, ownerId, lastMessage, lastSender, lastAt, unread }], total, page, limit, unreadTotal }`။ Owner response တွင် business counts မပါ။
- `GET /admin/support/threads/:ownerId/messages` — `{ owner, items }` (oldest → newest); owner messages များကို admin-read mark လုပ်သည်။ Unknown owner → `404 OWNER_NOT_FOUND`။
- `POST /admin/support/threads/:ownerId/messages` — body `{ "body": string 1–1000 }` → `201 { message }` (`sender: 'admin'`, `readByOwnerAt: null`)။ Unknown owner → `404 OWNER_NOT_FOUND`။

Admin Web UI တွင် **Support** tab (unread badge, 30s polling, thread list, reply box) နှင့် **Pricing & payment info → Admin contact (shown to owners)** fields ရှိသည်။ Owner app သည် Settings → **Contact admin** tile (unread badge) နှင့် Billing blocked notice ရဲ့ **Telegram / Call / Chat** ခလုတ်များမှတဆင့် ချိတ်ဆက်သည်။

---

## 10. Health

### GET `/health`

```json
{ "ok": true, "db": "connected", "imageStorage": "r2", "time": "2026-12-13T10:11:00Z" }
```

`imageStorage`: `"r2"` = Cloudflare R2 env configured; `"inline"` = R2 not configured (dev/test fallback, images stored as data URLs); `"misconfigured"` = partial R2 env (normal server boot fails fast with a clear error).

---

## 11. Decisions (ဆုံးဖြတ်ပြီး)

- [x] Token = ၆ လ၊ auto refresh (sliding expiry)
- [x] Booking cancel reason ကို သီးသန့် မသိမ်း
- [x] Expense delete = soft delete (`deletedAt`)
- [x] Sync conflict = last-write-wins (`updatedAt`)
- [x] Rate limit — login endpoint မှာ သတ်မှတ် (implementation မှာ ဆုံးဖြတ်)
- [x] Auth = owner phone/password (bcrypt) + JWT role `owner`; admin env creds + JWT role `admin`
- [x] PIN/recovery/lockout = device-local သာ; server endpoints (`/auth/setup`, PIN `/auth/login`, `/auth/credentials`, `/auth/recovery`, `/auth/change-pin`, server lockout) ဖျက်ပြီး
- [x] Owner-scoped tenant data; cross-tenant id → 404; sync foreign id → `FORBIDDEN`
- [x] Expired/suspended read-only: write endpoints + `/sync/push` ကို 403; reads ဆက်
- [x] Payment amount server-derived from assigned location fee (monthly = fee, yearly = fee × 12, custom months = fee × N); one-time review only; one pending notice per owner; owner soft delete reviewed history with admin audit retained
- [x] Public schedule per owner `/schedule/:publicId` + `/api/v1/public/schedule/:publicId`; platform info `/api/v1/public/platform`
- [x] Admin web panel `/admin` static (CSP-safe, sessionStorage token; light/dark theme toggle localStorage)
- [x] Location-based pricing in `PlatformSettings.locations` (Region/State + Township + monthlyPrice, default starter locations fee 0, admin CRUD); owner `locationId` assignment; payment requires `senderName`; custom expense categories sync via `expenseCategories`
