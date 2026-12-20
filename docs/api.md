# API — ဘောလုံးကွင်း ဘွတ်ကင် & ဝင်ငွေ/ထွက်ငွေ စာရင်း

> **Status:** မူကြမ်း (Draft v0.6)
> **Base URL:** `https://api.<domain>/api/v1` (TBD)
> **Last updated:** 2026-12-16

---

## 1. Conventions

| အချက် | သတ်မှတ်ချက် |
| ------ | ----------- |
| Format | JSON (UTF-8) |
| Auth | `Authorization: Bearer <token>` (auth endpoints ကလွဲလို့) |
| Setup | `SETUP_TOKEN` သတ်မှတ်ထားရင် `x-setup-token: <token>` |
| Rate limit | Auth endpoints = ၁ မိနစ်လျှင် request ၃၀ (default)၊ public schedule = ၁၂၀ |
| Date | `YYYY-MM-DD` (Myanmar local date) |
| Time | `HH:mm` (24-hour) |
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
| 401 | Unauthorized (token/PIN မမှန်) |
| 404 | Not found |
| 409 | Conflict (slot ထပ် / version မကိုက်) |
| 429 | Too many attempts (rate limit) |
| 500 | Server error |

**Error codes**

| Code | HTTP | အဓိပ္ပာယ် |
| ---- | ---- | ---------- |
| `VALIDATION_ERROR` | 400 | Body/query မမှန် (details တွင် field ပါ) |
| `UNAUTHORIZED` | 401 | Token မပါ / မမှန် / သက်တမ်းကုန် |
| `TOKEN_REVOKED` | 401 | Refresh/logout လုပ်ပြီးသား token |
| `INVALID_PIN` | 401 | PIN မမှန် (`remainingAttempts` ပါ) |
| `INVALID_RECOVERY_CODE` | 401 | Recovery code မမှန် |
| `INVALID_CURRENT_PIN` | 401 | PIN ပြောင်းရာတွင် current PIN မမှန် |
| `SETUP_TOKEN_REQUIRED` | 401 | `x-setup-token` မမှန်/မပါ |
| `NOT_FOUND` | 404 | Record/route မရှိ |
| `SLOT_TAKEN` | 409 | အချိန် ထပ်နေသည် (details တွင် ရှိပြီးသား booking id) |
| `ALREADY_INITIALIZED` | 409 | Server ကို setup လုပ်ပြီးသား |
| `SETUP_REQUIRED` | 409 | Server ကို setup မလုပ်ရသေး |
| `CANCELLED_CANNOT_COMPLETE` | 409 | Cancel လုပ်ထားတဲ့ booking ကို complete မလုပ်နိုင် |
| `DELETED_CANNOT_EDIT` | 409 | Soft-delete လုပ်ထားတဲ့ expense ကို ပြင်/မရ |
| `LOCKED` | 429 | PIN ၅ ကြိမ်မှား → cooldown (`retryAfterSeconds`, `lockUntil`) |
| `RATE_LIMITED` | 429 | Auth endpoint rate limit |
| `INTERNAL_ERROR` | 500 | Server error |

---

## 2. Auth

### POST `/auth/setup`

First-run provisioning — server မှာ settings မရှိသေးမှသာ။ (App ကို offline မှာ စသုံးပြီး နောက် online ရတဲ့အခါ ခေါ်)

**Request — Option A (offline-first၊ အကြံပြု):**

App က local မှာ PIN သတ်မှတ်ပြီး Keychain/Keystore (+ SQLite mirror) ထဲက bcrypt hash ကို ပို့သည်။
Raw PIN / recovery code ကို server ဆီ မပို့။

```json
{
  "pinHash": "$2a$10$.....................................................",
  "pinSalt": "$2a$10$......................",
  "recoveryCodeHash": "$2a$10$.....................................................",
  "recoveryCodeSalt": "$2a$10$......................",
  "pinUpdatedAt": "2026-12-14T10:00:00Z",
  "recoveryCodeCreatedAt": "2026-12-14T10:00:00Z",
  "deviceId": "uuid-device"
}
```

**Request — Option B (online-first):**

```json
{ "pin": "123456", "recoveryCode": "ABCDEFGHIJKL", "deviceId": "uuid-device" }
```

**Response 201**

```json
{ "token": "jwt...", "expiresAt": "2027-06-13T10:00:00Z" }
```

> Server မှာ settings ရှိပြီးသားဆိုရင် `409 ALREADY_INITIALIZED`။
> `SETUP_TOKEN` သတ်မှတ်ထားရင် `x-setup-token` header မပါ/မမှန်ရင် `401 SETUP_TOKEN_REQUIRED`။
> Option A မှာ hash တွေကို server က တိုက်ရိုက် သိမ်း; Option B မှာ server က bcrypt hash လုပ်ပြီးမှ သိမ်း — plain text မသိမ်း။

### POST `/auth/login`

PIN နဲ့ ဝင်ရန်။ (App က local verify လုပ်ပြီး server sync အတွက် token ယူ)

**Request**

```json
{ "pin": "123456", "deviceId": "uuid-device" }
```

**Response 200**

```json
{
  "token": "jwt...",
  "expiresAt": "2027-06-13T10:00:00Z",
  "settings": {
    "currency": "MMK",
    "slotMinutes": 60,
    "defaultPrice": 30000,
    "language": "my",
    "biometricEnabled": false,
    "schemaVersion": 1
  }
}
```

> Token သက်တမ်း = **၆ လ**။ ကုန်ခါနီး (၇ ရက်အလို) app က auto refresh လုပ်။
> PIN မှားရင် `401 INVALID_PIN`; ၅ ကြိမ်မြောက်မှာ `429 LOCKED` (30s cooldown၊ ထပ်မှားရင် ကြာလာ)။
> Lockout က server settings row မှာ persist ဖြစ်တာမို့ app restart လုပ်လည်း ဆက်ရှိ။

### POST `/auth/refresh`

Token သက်တမ်း ထပ်တိုးရန် (auth required)။ Token အဟောင်းကို revoke လုပ်ပြီး အသစ် ထုတ်။

**Response 200**

```json
{ "token": "jwt...", "expiresAt": "2027-12-13T10:00:00Z" }
```

### POST `/auth/recovery`

Recovery code (၁၂ လုံး) နဲ့ PIN အသစ် သတ်မှတ်။

**Request**

```json
{ "recoveryCode": "ABCDEFGHIJKL", "newPin": "654321", "deviceId": "uuid-device" }
```

**Response 200**

```json
{ "token": "jwt...", "expiresAt": "2027-06-13T10:00:00Z", "newRecoveryCode": "MNOPQRSTUVWX" }
```

### POST `/auth/change-pin`

**Request** (auth required)

```json
{ "currentPin": "654321", "newPin": "111222" }
```

**Response 200**

```json
{ "ok": true, "newRecoveryCode": "YZABCDEFGHIJ", "token": "jwt...", "expiresAt": "2027-06-13T10:00:00Z" }
```

> PIN ပြောင်းတိုင်း recovery code အသစ် rotate ဖြစ်ပြီး token အဟောင်း revoke ဖြစ်သည်။

### POST `/auth/credentials`

App က offline မှာ PIN/recovery code ပြောင်းထားတဲ့ bcrypt hashes တွေကို server copy ဆီ mirror လုပ်ရန်။ (auth required)

**Request**

```json
{
  "pinHash": "$2a$10$...",
  "pinSalt": "salt",
  "recoveryCodeHash": "$2a$10$...",
  "recoveryCodeSalt": "salt",
  "pinUpdatedAt": "2026-12-14T03:00:00Z",
  "recoveryCodeCreatedAt": "2026-12-14T03:00:00Z"
}
```

**Response 200**

```json
{ "ok": true, "applied": true, "pinUpdatedAt": "2026-12-14T03:00:00Z" }
```

- `pinUpdatedAt` LWW — server copy က ပိုသစ်ရင် `applied: false` ပြန်ပြီး ဘာမှ မပြောင်း။
- ဒီ endpoint က token ကို **revoke မလုပ်**၊ မလှည့် — retry လုပ်လို့ရ။
- Raw PIN/recovery code ကို ဘယ်တော့မှ မပို့၊ hash ပဲ ပို့။

### POST `/auth/logout`

Token ကို revoke။ (auth required)

**Response 200**

```json
{ "ok": true }
```

> Biometric unlock က device-local ဖြစ်တာမို့ API မလို။ Biometric အောင်ရင် device မှာ သိမ်းထားတဲ့ token ကို ပြန်သုံး။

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
  "biometricEnabled": false,
  "schemaVersion": 1
}
```

### PATCH `/settings`

`language`, `defaultPrice`, `slotMinutes`, `currency`, `ownerPhone` ကို partial update။
(`biometricEnabled` က device-specific ဖြစ်တာမို့ server မှာ ပြင်လို့ မရ။)

- `ownerPhone`: string/null၊ အများဆုံး ၃၀ လုံး၊ ဖုန်းနံပါတ်ပုံစံ (`0-9 + - space ( )`)။ ဖျက်ရင် `null` ပို့။ Public page မှာ ပြမည်။

**Request**

```json
{ "language": "en", "defaultPrice": 35000, "ownerPhone": "09 123 456 789" }
```

---

## 4. Bookings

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

Partial update (teamName, phone, date, startTime, durationMinutes, price, deposit, note)။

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

> `depositRefunded` မပါရင် `false` (မအမ်း)။ Deposit မရှိရင် ထည့်စရာ မလို။

**Response 200:** booking object (status = `cancelled`)

### DELETE `/bookings/{id}`

> မ‌ထောက်ပံ့ပါ။ Cancel ကိုပဲ သုံး (မှတ်တမ်း ထိန်း)။

---

## 5. Expenses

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
    "football": 20000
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

> Report အားလုံး `completed` booking နဲ့ပဲ တွက်။ `booked`/`cancelled` မပါ။
> Soft delete လုပ်ထားတဲ့ expense (`deletedAt ≠ null`) က report မှာ မပါ။
> Yearly response ရဲ့ `months` က လ ၁၂ လစလုံး ပါသည် (data မရှိရင် 0)။

---

## 7. Sync

> **Phase 6 ✅ implemented** — server (`/api/v1/sync`) နဲ့ Flutter client (outbox + pull) နှစ်ဖက်လုံး။
> Sync အားလုံး auth required။ Offline မှာ local SQLite ကို ဆက်သုံးပြီး online ရချိန် outbox ကို တင်သည်။

**Client flow (Flutter)**

1. Unlock/setup ချိန် PIN ရှိစဉ် token ရယူ (`/auth/setup` → မရရင် `/auth/login`)။
2. Credential outbox ရှိရင် `/auth/credentials` ကို အရင် mirror လုပ်။
3. Outbox ကို entity အလိုက် နောက်ဆုံး change တစ်ခုအဖြစ် ပေါင်းပြီး batch (အများဆုံး 100) push။
4. `since` (နောက်ဆုံး applied `updatedAt`) ကနေ pull; `hasMore` ရှိရင် ဆက်ဆွဲ။
5. Pending count နဲ့ status ကို home banner/settings မှာ ပြ။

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
| `VALIDATION_ERROR` | Payload မမှန် (သို့) booking delete ကြိုးစားမှု |

- UUID နဲ့ idempotent။ `updatedAt` တူရင် server က ထပ် မရေးဘဲ `ok: true` ပြန်။
- LWW: server `updatedAt` က ပိုသစ်ရင် conflict။ Client က conflict `data` ကို apply ပြီး outbox row ကို ဖျက်။
- `SLOT_TAKEN` ဖြစ်ရင် outbox ကို မဖျက် — user က local row ကို ပြင်ပြီး retry လုပ်နိုင်။

### GET `/sync/pull?deviceId=...&since=ISO&limit=500`

- `since` မပါရင် အစကနေ အားလုံး။ `limit` default 500 (max 1000)။
- မဖတ်ခင် expired `booked` bookings ကို auto-`completed` လုပ်သည်။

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

- `op`: `create` / `update` / `delete`။ Expense delete က tombstone — client က local row ကို `deletedAt` သတ်မှတ် (မဖျက်)။
- Cursor = `updatedAt`။ `hasMore` ရှိရင် `nextSince` နဲ့ ထပ်ခေါ်။
- Timestamp တူ changes တွေ page ခွဲရင် မပြတ်စေရန် server က တူတဲ့ timestamp အုပ်စုကို တစ် page ထဲ ထည့်။

---

## 8. Public (auth မလို)

Customer တွေ register/login မလုပ်ဘဲ ကြည့်ရုံသာ ကြည့်နိုင်တဲ့ endpoint များ။
PIN/token မလို။ **အသင်းနာမည်၊ booking ဖုန်း၊ ဈေးနှုန်း၊ deposit၊ note နဲ့ report data လုံးဝ မပြန်။**

### GET `/public/schedule?date=YYYY-MM-DD`

- `date` မပါရင် ဒီနေ့ (Myanmar time)။ မမှန်ရင် `400 VALIDATION_ERROR`။
- Slots က `settings.slotMinutes` အတိုင်း `06:00`–`23:00` အတွင်း ခွဲသည် (default ၆၀ မိနစ် → ၁၇ slots)။
- `booked` / `completed` booking နဲ့ ထပ်နေတဲ့ slot = `available: false` (busy)။ `cancelled` = free။
- ကုန်ဆုံးသွားပြီး slot (သို့ အတိတ်ရက်) = `past: true`, `available: false`။
- `days` = ဒီနေ့ + နောက် ၇ ရက် (`YYYY-MM-DD` ၈ ခု)။
- Rate limit = ၁ မိနစ်လျှင် ၁၂၀ request / IP။

**Response 200**

```json
{
  "date": "2026-12-16",
  "today": "2026-12-16",
  "days": ["2026-12-16", "2026-12-17", "..."],
  "timezone": "Asia/Yangon",
  "slotMinutes": 60,
  "openTime": "06:00",
  "closeTime": "23:00",
  "ownerPhone": "09 123 456 789",
  "slots": [
    { "startTime": "06:00", "endTime": "07:00", "available": false, "past": true },
    { "startTime": "07:00", "endTime": "08:00", "available": true, "past": false },
    { "startTime": "08:00", "endTime": "09:00", "available": false, "past": false }
  ]
}
```

`ownerPhone` မထည့်ရသေးရင် `null`။

### GET `/schedule` (Public web page)

Server က login မလိုတဲ့ mobile-friendly HTML/CSS/JS page ကို serve လုပ်သည်။
Customer တွေ link ကို share ရုံနဲ့ date chip (ဒီနေ့ + နောက် ၇ ရက်)၊ slot တစ်ခုစီရဲ့ အား/မအား/ကုန်ဆုံး၊ owner ဖုန်းနံပါတ် + `tel:` tap-to-call ကို ကြည့်နိုင်သည်။
Page က အပေါ်က public API ကိုပဲ ခေါ်သည်။ Assets များ `/public/*` အောက်မှာ။

---

## 9. Health

### GET `/health`

```json
{ "ok": true, "db": "connected", "time": "2026-12-13T10:11:00Z" }
```

---

## 10. Decisions (ဆုံးဖြတ်ပြီး)

- [x] Token = ၆ လ၊ auto refresh (sliding expiry)
- [x] Booking cancel reason ကို သီးသန့် မသိမ်း
- [x] Expense delete = soft delete (`deletedAt`)
- [x] Sync conflict = last-write-wins (`updatedAt`)
- [x] Rate limit — login endpoint မှာ သတ်မှတ် (implementation မှာ ဆုံးဖြတ်)
