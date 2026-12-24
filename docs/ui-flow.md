# UI Flow — ဘောလုံးကွင်း ဘွတ်ကင် & ဝင်ငွေ/ထွက်ငွေ စာရင်း

> **Status:** မူကြမ်း (Draft v0.7 — Phase 10 SaaS flows + online booking archive/notice/phone notification + admin contact/support chat + Android FCM push notifications)
> **Platform:** Flutter (Android / iOS) + Public web page + Admin web panel
> **Language:** မြန်မာ / English (admin panel = English)
> **Last updated:** 2026-12-24

---

## 1. Navigation Map

```
Bottom Navigation (၅ ခု)
├── 🏠 ပင်မ (Home)
├── 📅 ဘွတ်ကင် (Bookings)
├── 💸 စရိတ် (Expenses)
├── 📊 Report
└── ⚙️ Settings
```

Global:
- Offline banner (Internet မရှိရင်)
- Sync indicator (pending / syncing / synced / restricted / error)
- Read-only banner (expired / suspended — Home/Bookings/Expenses/Settings အပေါ်)
- Language toggle (Settings မှာ)

Auth Gate (bottom nav အရင်):
- Account Screen (Welcome) — Create account (register) / Sign in (login)
- New account device → PIN Setup → Recovery Code Display → Home
- ရှိပြီးသား device → PIN Unlock → Home
- Sign out → Account Screen (local data/PIN/token ဖျက်)

Public (auth မလို, browser ပဲ):
- `/schedule/:publicId` — customer တွေ ကြည့်ရုံသာ schedule + owner phone (owner တစ်ဦးစီ သီးသန့်)

Admin (browser, `/admin`, admin login):
- Owners / Payments / Pricing & payment info

---

## 2. Screen List

| # | Screen | ရည်ရွယ်ချက် |
| - | ------ | ----------- |
| 1 | Splash | App ဖွင့်၊ account/PIN state စစ် |
| 2 | Account (Welcome) | Register (ownerName, fieldName, phone, password) / Login (phone, password) |
| 3 | PIN Setup (device lock) | ၆ လုံး PIN သတ်မှတ် (account ချိတ်ပြီးမှ) |
| 4 | Recovery Code Display | ၁၂ လုံး code ပြ + သိမ်းခိုင်း (local only) |
| 5 | PIN Unlock | PIN ဝင် / biometric / Forgot PIN |
| 6 | Home Dashboard | ဒီနေ့ + ဒီလ summary၊ quick actions၊ read-only banner (သက်ဆိုင်ရာရင်) |
| 7 | Booking Day View | ရက်အလိုက် အချိန်ဇယား |
| 8 | Booking Form | Booking အသစ် / ပြင် (ကွင်းကြေး default 15,000 prefill; read-only ဆို disable) |
| 9 | Booking Detail | အချက်အလက် + complete/cancel |
| 10 | Cancel Dialog | Deposit refund ရွေး |
| 11 | Expense List | လအလိုက် စရိတ်စာရင်း + soft delete |
| 12 | Expense Form | စရိတ် အသစ် / ပြင် (custom category ထည့်နိုင်; read-only ဆို disable) |
| 13 | Report | လစဉ် / နှစ်စဉ် |
| 14 | Settings | Appearance (System/Light/Dark)၊ Expense categories (custom add/delete)၊ Account (name/phone edit)၊ Subscription၊ Public page/phone၊ PIN၊ biometric၊ sync၊ sign out |
| 15 | Forgot PIN | Recovery code ထည့် (device verify) |
| 16 | Change PIN | PIN အသစ် သတ်မှတ် |
| 17 | Billing (`/billing`) | Subscription plan/expiry၊ assigned Location (Region · Township) + monthly fee၊ လွှဲငွေအချက်အလက်၊ 1 month / Custom months payment notice form၊ history |
| 18 | Public Schedule (web, `/schedule/:publicId`) | Customer တွေ အား/မအား + owner phone ကြည့်ရုံ |
| 19 | Admin Web Panel (`/admin`) | Platform admin — owners, payments, pricing/payment info |

---

## 3. Key Flows

### 3.1 First Launch (Account + Device Lock)

```
Splash
  ▼
Account Screen (needsAccount)
  ├── Create account tab → ownerName, fieldName, phone, password (≥ ၆ လုံး) → POST /auth/register (၇ ရက် trial)
  └── Sign in tab → phone, password → POST /auth/login
  ▼
Account အောင်မြင် → token/secure storage + Settings → account profile
  ▼
Language Select / default my (Settings မှာ ပြောင်းနိုင်)
  ▼
PIN Setup (၆ လုံး — device lock, server မပို့) → recovery code (၁၂ လုံး) ပြ (တစ်ခါပဲ)
  ▼
"သိမ်းထားပြီးပြီ" အတည်ပြု
  ▼
Home (ပထမ sync — active trial)
```

- Code ကို copy / share / screenshot လုပ်နိုင်တဲ့ option ထည့်
- "Code ပျောက်ရင် data ပြန်မရနိုင်ပါ" သတိပေးချက်
- Legacy install (PIN/local data ရှိပြီး account မရှိ) → Account Screen အရင်၊ login/register ပြီးရင် ရှိပြီးသား PIN နဲ့ unlock → local data ကို sync တင်

### 3.2 App Open (ပုံမှန်)

```
App ဖွင့်
  ▼
Account မရှိ / token မရှိ → Account Screen (Sign in)
  ▼
PIN Setup မရှိသေးရင် → PIN Setup + Recovery Code → Home
  ▼
PIN Unlock (biometric ရှိရင် အရင်ပြ)
  ├── Biometric အောင် → Home
  └── မအောင် / မသုံး → PIN ထည့်
        ├── မှန် → Home
        └── မှား → ထပ် / "PIN မေ့ပါသလား?"
```

### 3.3 Booking အသစ် ဖန်တီး

```
Bookings tab → "+" (သို့) Home → "Booking အသစ်"
  ▼
Booking Form
  ├── အသင်းနာမည် (required)
  ├── ဖုန်းနံပါတ်
  ├── ရက် (date picker, default ဒီနေ့)
  ├── စတင်ချိန် (slot picker — ယူထားတဲ့ slot ကို disable + "မအားပါ/Taken" label)
  ├── ကြာချိန် (default 60 မိနစ်)
  ├── ဈေးနှုန်း (defaultPrice ရှိရင် auto ဖြည့်)
  ├── Deposit (optional)
  └── မှတ်ချက်
  ▼
Save
  ├── Slot မလွတ် → "ဒီအချိန် ယူထားပြီး" error
  ├── Offline → local သိမ်း + "sync စောင့်ဆိုင်း" badge
  └── အောင်မြင် → Booking Detail / Day View
```

### 3.4 Booking Cancel (Deposit Refund)

```
Booking Detail → "ဖျက်သိမ်း"
  ▼
Confirm dialog
  ├── Deposit မရှိ → "ဖျက်သိမ်းမှာ သေချာလား?"
  └── Deposit ရှိ → ရွေး
        ├── အပြည့်အမ်း (deposit)
        └── မအမ်း (0)
  (တစ်စိတ်တစ်ပိုင်း ပြန်အမ်းခြင်း မပံ့ပိုး)
  ▼
Cancel အတည်ပြု
  ▼
status = cancelled (မှတ်တမ်း မဖျက်; cancelledAt = true UTC instant)
  ├── ပွဲအချိန် မရောက်သေးမှီ cancel (advance cancellation) ရင် day view slot = free (ပြန်ဘွတ်ကင်လုပ်နိုင်)
  │     └── နေ့စဉ် cancelled စာရင်း/count ထဲ မထည့် (record DB ထဲ ကျန်)
  ├── ပွဲအချိန် ကျော်ပြီးမှ cancel (cancel ချိန် ≥ start) ရင် cancelled tile + count/list ထဲ ပါ
  └── deposit မအမ်းရင် ဝင်ငွေထဲ ထည့်တွက် (advance ဖြစ်လည်း ဆက်တွက်); ပြန်အမ်းရင် မပါ
```

> No-show လည်း ဒီ flow အတိုင်း cancel လုပ်။
>
> **Past slot အသစ်:** day view မှာ အတိတ် free slot ကို နှိပ်ရင် "အချိန်ကျော်သွားပါပြီ / ကန်ပြီးအဖြစ် မှတ်တမ်းတင်ရန် သေချာပြီလား" confirm →
> အချက်အလက်ဖြည့်ပြီး **ကန်ပြီး မှတ်တမ်းတင်မည်** သို့မဟုတ် **ဖျက်သိမ်း မှတ်တမ်းတင်မည်** (deposit refund toggle ပါ) ကိုပဲ ရွေးနိုင်သည်။

### 3.5 ပွဲပြီးစီး (Complete)

```
Booking ရဲ့ endTime ကုန်
  ▼
App ဖွင့် / sync ချိန် → status အလိုအလျောက် completed
  ▼
Report မှာ ဝင်ငွေ စတင် ပါ
```

- Booking Detail မှာ "ကန်ပြီးပြီ" manual button ရှိ
- မှားရင် ပြန်ပြင် (completed → booked) နိုင် (admin only = owner)

### 3.6 နေ့စဉ် ကြည့်ရှု

```
Bookings tab
  ▼
Date picker (default ဒီနေ့)
  ├── လက်ရှိ Myanmar အချိန် chip (`ယခု 7:30 AM` / `Now 7:30 AM`, 10s တစ်ခါ auto refresh)
  ▼
အချိန်ဇယား (slot အလိုက်)
  ├── completed — အစိမ်း
  ├── booked — အပြာ
  ├── cancelled — မီးခိုး (သီးသန့် section; advance-cancelled မပါ)
  ├── လက်ရှိအချိန်ကျရောက်နေသော booking/free slot — သီးသန့် highlight + `Now / ယခု` badge
  │     (ဥပမာ 7:30 AM ဆိုရင် 7:00 AM–8:00 AM slot/card)
  └── advance-cancelled slot — free slot အဖြစ်ပြ၊ tap → ပြန်ဘွတ်ကင်တင်နိုင်
  ▼
Header summary: ကန်ပြီး X ပွဲ / ကျန် Y ပွဲ / ဝင်ငွေ Z ကျပ်
```

> Home screen တွင်လည်း ဒီနေ့ ရက်စွဲဘေးမှာ လက်ရှိအချိန်ကို ပြပြီး လက်ရှိကန်နေသော booking card ကို highlight သည်။

### 3.7 လစဉ် / နှစ်စဉ် Report

```
Report tab
  ├── Tab: လစဉ် | နှစ်စဉ်
  ▼
Month/Year picker
  ▼
Summary cards
  ├── ပွဲအရေအတွက်
  ├── စုစုပေါင်းဝင်ငွေ
  ├── စုစုပေါင်းထွက်ငွေ
  └── အသားတင် (net)
  ▼
ထွက်ငွေ breakdown table — ထွက်ငွေရှိသော category များသာ (0 ဖြစ်သော category များ မပြ; မရှိရင် "ထွက်ငွေ မရှိသေးပါ")
  └── (နှစ်စဉ်) လ ၁၂ လ breakdown list
```

> Export မပါ။ app ထဲမှာ ကြည့်ရုံပဲ။

### 3.8 စရိတ် ထည့်

```
Expenses tab → "+"
  ▼
Expense Form
  ├── ရက်
  ├── အမျိုးအစား (မီးဖိုး / ရေဖိုး / ပြုပြင်ထိန်းသိမ်း / ဝန်ထမ်း / ဘောလုံးဖိုး)
  ├── ပမာဏ (MMK)
  └── မှတ်ချက်
  ▼
Save → list မှာ ပြ
```

- Expense ကို ဖျက်ရင် confirm ပြီး **soft delete** (list/report မှာ မပြ၊ မှတ်တမ်း ကျန်)

### 3.9 PIN မေ့ခြင်း (Forgot PIN)

```
PIN Unlock → "PIN မေ့ပါသလား?"
  ▼
Recovery Code ထည့် (device-local verify — server မလို)
  ├── မှန် → PIN အသစ် သတ်မှတ်
  │        ▼
  │     Recovery code အသစ် ပြ + သိမ်းခိုင်း
  │        ▼
  │     Home
  └── မှား → error + attempt limit (၅ ကြိမ် → 30s cooldown)
```

> Account password မေ့ရင် app sign out ပြီး admin/support ကို ဆက်သွယ်ရမည် (password reset flow မရှိသေး)။

### 3.10 Settings

| Item | လုပ်ဆောင်ချက် |
| ---- | ------------- |
| Account | Owner name၊ field name၊ phone၊ publicId (copy); edit icon → name + login phone edit dialog (`PATCH /account/me`; phone conflict → PHONE_TAKEN) |
| Subscription | Plan label (trial / 1 month / N months)၊ status (active/expired/suspended)၊ expiry date; **Billing** tile → `/billing` |
| ဘာသာစကား | မြန်မာ / English |
| Appearance | System / Light / Dark SegmentedButton (`themeSelector`); ချက်ချင်း theme ပြောင်း၊ local မှတ်ထား |
| Expense categories | ကိုယ်ပိုင် category list (delete = soft delete confirm); "အမျိုးအစား ထည့်" dialog (empty/≤၆၀/duplicate validation); read-only ဆို disable |
| Public page | Owner ဖုန်းနံပါတ် သိမ်း → server sync → public page မှာ ပြ၊ ကိုယ်ပိုင် link `/schedule/:publicId` copy (read-only ဆို save disable) |
| PIN ပြောင်း | current PIN → new PIN → recovery code အသစ် |
| Biometric | on/off (device support ရှိမှ) |
| Sync ယခု | manual trigger + last sync time + status (synced/pending/offline/restricted/error) |
| Sign out | Confirm dialog → local data/PIN/token ဖျက် → Account Screen |
| App အကြောင်း | version, data policy |

> Expired/suspended ဆိုရင် Settings အပေါ် ReadOnlyBanner ပြ၊ account phone save disable။

### 3.11 Offline / Sync States

| State | UI |
| ----- | -- |
| Online, synced | 🟢 Synced (last time) |
| Offline | 🟠 Offline banner + "local မှာ သိမ်းထားမည်" |
| Pending | 🔵 "Sync စောင့်ဆိုင်း (N)" badge |
| Syncing | 🔄 Progress |
| Restricted (expired/suspended) | ⛔ Read-only banner — "သက်တမ်းကုန်ပါပြီ / အကောင့်ပိတ်ထားပါသည် — ကြည့်ရုံသာ"; sync push/pull ရပ် |
| Error | 🔴 "Sync မအောင်မြင်ပါ — ထပ်ကြိုးစား" button |

### 3.12 Public Schedule (Customer Web, auth မလို)

```
Customer က owner ပေးထားတဲ့ link ကို browser မှာ ဖွင့် (/schedule/:publicId)
  ▼
ဒီနေ့ရဲ့ slot ၁၇ ခု (06:00–23:00) — အား / မအား / ကုန်ဆုံး
  ▼
Date chip (ဒီနေ့ + နောက် ၇ ရက်) နှိပ် → အဲဒီရက်ရဲ့ schedule
  ▼
Owner ဖုန်းနံပါတ် + "ဖုန်းဆက်မည်" (tel:) → ဖုန်းဆက်ပြီး ပွဲအချိန် ယူ
```

| အချက် | သတ်မှတ်ချက် |
| ----- | ----------- |
| Auth | မလို — register/login/PIN မရှိ |
| ပြသည် | date, slot start/end, အား/မအား/ကုန်ဆုံး, owner phone, လက်ရှိ Myanmar အချိန် (12h AM/PM) |
| Now highlight | လက်ရှိအချိန် slot `[startTime, endTime)` အတွင်းရှိလျှင် အပြာရောင် border/background + `Now · Free/Booked` (`ယခု · အား/မအား`) badge; legend တွင် `Now / ယခု` dot; clock 15s တစ်ခါ refresh |
| မပြပါ | အသင်းနာမည်, booking ဖုန်း, ဈေးနှုန်း, deposit, note, report |
| ရက် | ဒီနေ့ + နောက် ၇ ရက် (၈ ရက်) |
| အား/မအား | `booked`/`completed` = မအား၊ `cancelled` = အား၊ အချိန်ကုန်/အတိတ်ရက် = ကုန်ဆုံး |
| ဘာသာ | my / en toggle (default my) |
| Refresh | ၆၀ စက္ကန့်တစ်ခါ auto ပြန် fetch |
| Owner phone | App Settings → Public page မှာ ထည့်၊ မထည့်ရင် "ဖုန်းနံပါတ် မထည့်ရသေးပါ" |

| Link | Owner တစ်ဦးစီရဲ့ `publicId` (၁၀ လုံး hex) — `/schedule/:publicId`; link မမှန်ရင် "Schedule link is not valid" |
| Title | Owner ရဲ့ `fieldName` ကို ခေါင်းစဉ်အဖြစ် ပြ |

### 3.13 Billing & Manual Payment (`/billing`)

```
Settings → Subscription & billing (သို့) ReadOnlyBanner → Renew
  ▼
Billing Screen (loads /public/platform + /account/me; profile saved locally)
  ├── Subscription summary: plan / access / expiry
  ├── Location card (`billingLocationCard`): Location = "Region · Township" (e.g. "Yangon Region · Hlaing") + Monthly fee: 30,000 MMK/month (or "Fee not set")
  ├── Pricing not configured card (`pricingNotConfiguredCard`) — owner location unassigned OR monthly fee 0:
  │     "Location not assigned — contact platform admin" / "Pricing is not set for your location — contact platform admin"
  │     (payment form hidden; server also returns 409 PRICING_NOT_SET)
  ├── Duration chips: 1 month (monthlyPlanChip) + Custom months (customPlanChip)
  ├── Transfer info: KBZPay (name/phone), WavePay (name/phone), Bank (name/account name/account number)
  ├── Instructions
  ▼
Payment notice form (location configured ဖြစ်မှသာ ပြ)
  ├── Duration: monthly / custom ဆို months field (၁–၁၂၀) + breakdown "months × {location monthly fee} = total"
  ├── Method: KBZPay / WavePay / Bank
  ├── Transfer account name / senderName (required, ≤ 100)
  ├── Sender phone (required)
  ├── Reference (optional)
  └── Note (optional)
  ▼
Submit → POST /account/payments → "စောင့်ဆိုင်းနေသည်" payment history မှာ ပြ
  ├── Pending notice ရှိနေစဉ် form အစား pending banner ပြ; ထပ်တင်ရင် server 409 PAYMENT_PENDING_EXISTS
  ▼
Admin approve → subscription expiry တိုး → app refresh/sync → active (read-only ဖြစ်ခဲ့ရင် ပြန်သုံးနိုင်)
Admin reject → history မှာ rejected + reviewNote ပြ
  ▼
Reviewed (approved/rejected) history card → delete icon → confirm → DELETE /account/payments/:id
  → owner list မှ ပျောက်; admin audit တွင် "Deleted by owner" ဖြင့် ဆက်ရှိ
```

| အချက် | မှတ်ချက် |
| ----- | -------- |
| Amount | Server က owner ရဲ့ assigned location monthly fee (live) မှ derive — monthly = fee × 1, custom months = fee × N; form မှာ amount မထည့်; location fee ပြောင်းလဲမှုကို refresh/reopen တွင် ချက်ချင်းတွေ့ရ; တင်ပြီး/approve ပြီး payment records ရဲ့ amount မပြောင်း |
| Location | Owner တစ်ဦးကို admin က location တစ်ခုသာ assign လုပ်သည်; unassigned/fee 0 ဆို payment form မပြ၊ admin ကို ဆက်သွယ်ရန် notice ပြ (server `409 PRICING_NOT_SET`) |
| History | နောက်ဆုံး payment notices ၅၀ (plan duration, amount, senderName, phone, pending/approved/rejected, reviewNote, createdAt); owner ဖျက်ထားသော record မပါ |
| One pending notice | Pending notice ရှိနေစဉ် submit form ပိတ်; admin approve/reject ပြီး refresh လုပ်မှ ထပ်ပို့နိုင် |
| Delete history | Reviewed record ကိုသာ ဖျက်နိုင် (confirm dialog); pending ကို မဖျက်နိုင် |
| Expired/suspended | Billing screen ကို ဝင်နိုင်သည် (payment submit ကို ခွင့်ပြု) |

### 3.14 Read-only Mode (Expired / Suspended)

```
App open/sync → /account/me → access = expired | suspended
  ▼
ReadOnlyBanner (Home/Bookings/Expenses/Settings အပေါ်)
  ▼
ကြည့်ရှုခြင်း — bookings, expenses, reports, settings, billing, payment history (local + server)
  ▼
Disabled/hidden — Booking FAB, edit/complete/cancel, expense add/edit/delete, ownerPhone save
  ├── Day view free-slot tap → disabled
  └── Forms → disabled
  ▼
Server writes → 403 SUBSCRIPTION_EXPIRED / ACCOUNT_SUSPENDED (app restricted status)
  ▼
Renew (Billing) → admin approve → sync → active → pending outbox ကို ဆက်တင်
```

- Expired နဲ့ Suspended စာသား ကွဲသည်။
- Suspended ဆိုရင် payment submit လုပ်နိုင်သော်လည်း admin activate လုပ်မှ ပြန်သုံးနိုင်မည်။

### 3.15 Sign out

```
Settings → Sign out
  ▼
Confirm dialog ("ထွက်မည် / Cancel")
  ▼
Yes → dispose sync/login → local bookings/expenses/outbox/syncState/account profile
      → PIN/recovery/biometric reset → token clear → Account Screen
```

- Language preference နှင့် theme preference သာ ကျန်သည်။

### 3.16 Admin Web Panel (`/admin`, English)

```
Browser → http://<host>/admin
  ▼
Login (ADMIN_USERNAME / ADMIN_PASSWORD) → token in sessionStorage
  ▼
Tabs:
  ├── User management
  │     summary cards: Total users (+ new in 7 days), Active users (active access / subscription), Paid owners, Trial owners, Expired, Suspended
  │     search (phone/owner/field/publicId) + status + access + plan type (Paid/Trial) + location filter (accurate server-side) + paging
  │     card: owner/field/phone/plan duration/expiry/access/public link/location + monthly fee (or "Not set") (owner business data counts မပြ)
  │     badge: remaining months/days from today to expiry (Myanmar date, 30-day months; e.g. Dec 23, 2026 → May 22, 2027 = 5 months; leftover days show as `X months Y days`); extend response updates badge + expiry immediately
  │     `Edit` beside month badge → modal (Months from today 1–120 + expiry datetime; changing months auto-sets expiry = today + durationDays(months); editing expiry auto-updates months + live badge preview; `Recalculate expiry from today` button; Save sends both and updates card immediately)
  │     modal အောက်က Danger zone: `Delete account…` → confirm နှစ်ဆင့် (`Keep account` / `Delete permanently`) → DELETE /admin/owners/:id → owner + bookings/expenses/categories/online booking requests/settings ဖျက်; payments audit ကျန်; card/list refresh
  │     actions: Location… (Assign owner location modal: select Region · Township + live fee/unset preview; Save → PATCH /admin/owners/:id locationId), Suspend / Activate, extend buttons (+1 month / +12 months / Custom months…), Edit months…, Delete account…
  ├── Payments
  │     filter (pending default / all / approved / rejected) + paging
  │     card: owner (ဖျက်ထားသော owner ဆို `Deleted owner`), plan duration, amount, method, Transfer account name (senderName), sender phone, reference, note, createdAt
  │     actions: Approve (extends by payment duration) / Reject — optional reviewNote
  └── Pricing & payment info
        Locations & monthly fees (MMK) — grouped by Region/State; default 52 starter locations (fee 0) seeded once; all locations add/edit/delete-able
        rows: Township + monthly fee (or "Fee not set") + Edit + Delete; `+ Add location`
        Edit / Add modal: Region/State (datalist of 15 regions/states incl. Naypyitaw) + Township + Monthly fee (MMK, min 0)
          → Save persists immediately (PUT /admin/platform-settings); duplicate id or region+township (case-insensitive) rejected (400)
        Delete confirm warns: assigned owners will be unassigned and blocked from payment until reassigned
        KBZPay/WavePay/Bank fields; instructions
        Save → PUT /admin/platform-settings → app/billing/public platform/owner profile မှာ ချက်ချင်းထင်ဟပ်
  ▼
Topbar / Login: Light mode ⇄ Dark mode toggle (localStorage `sfl.admin.theme`; first load system preference; CSP-safe `/admin-assets/theme.js` in head for flash-free load)
  ▼
Sign out → POST /admin/logout → token revoke + sessionStorage clear
```

- CDN မသုံး — `/admin-assets/admin.css` + `/admin-assets/admin.js` (CSP-safe)။
- Dark mode က CSS variables (`[data-theme="dark"]`) + `color-scheme` ဖြင့် login, cards, forms, badges, toast အားလုံး လိုက်ပြောင်း; accent button text contrast ကို dark အတွက် သီးသန့် သတ်မှတ်။
- Reviewed payment ကို ထပ် approve/reject လုပ်ရင် "already reviewed" error ပြ။
- Owner account ဖျက်ထားသော payment ကို approve/reject မပြတော့ဘဲ "Owner account was deleted; this payment record is kept for audit." note ပြသည်။
- Admin assets cache version: `admin.css?v=19`, `admin.js?v=18` (location-based pricing CRUD + owner location assign/filter + Support chat tab/badge + admin contact fields; User management stats + paid/trial filter; no owner business data counts); public schedule CSS `?v=4` / JS `?v=3`; privacy CSS `?v=3`; logo `?v=2`။
- **Blue/White Design System (production UI/UX)** — App, admin, public schedule နှင့် privacy အားလုံးတွင် primary blue `#2563EB` / deep `#1D4ED8` / dark `#1E40AF`, soft `#EFF6FF`, container `#DBEAFE`, sky tertiary `#0EA5E9`, ink `#0F172A`, muted `#64748B`, line `#E2E8F0`, page `#F5F8FF`; dark mode navy `#070D1A`/`#0F172A`/primary `#60A5FA`။ Rounded 14–24 cards/inputs/buttons/dialogs, gradient hero cards, modern tabs/chips/segmented controls, elevated blue FAB။ Theme colors ကို app `AppTheme` နှင့် web CSS variables များမှ ဗဟိုချုပ်ထိန်းသည်။

### 3.17 Online Booking Requests — Delete, auto-delete notice, phone notification (2026-12-24)

```
Owner app → Settings → Online booking → Online booking requests (/online-bookings)
  ▼
refresh(): GET /online-bookings + GET /online-bookings/notices → cache + notices
  ├── system paused sweep: confirmed ended / pending_review +24h / rejected/cancelled/expired +24h
  ├── awaiting_payment: 10-minute hold → expired → archive 24h after expiry
  └── auto-delete notice banners (screen-local only, dismissible → dismissedAt persists)
  ▼
request card / detail bottom sheet:
  ├── awaiting_payment | pending_review → Approve/Reject (active); NO Delete
  └── confirmed | rejected | cancelled | expired → Delete visible
        ▼
      confirm dialog (list-only; history/report unchanged)
        ▼
      DELETE /online-bookings/:id (needs network + active subscription)
        ├── 200 → remove cache row → snackbar "Removed from online booking list"
        ├── 409 ONLINE_BOOKING_NOT_DELETABLE → localized error
        ├── read-only account → Delete disabled
        └── linked Booking ledger/history/report/client ticket untouched
  ▼
pending_review detection (30s periodic sync + list refresh + sync pull):
  └── online_booking_alerts dedupe (after successful show)
        ▼
  phone system notification: title "Online booking စောင့်ဆိုင်းနေပါသည်"
  body: team · date · time (12h AM/PM, localized)
  (app running/foreground/background-permitted only; killed-app remote push needs FCM/APNs)
```

- Delete သည် **Online booking requests list** မှသာ ဖျောက်သည်; Home/Day booking list, report ဝင်ငွေ နှင့် client web ticket ကို မပြောင်းပါ။
- Auto-delete notice ကို Online booking screen အတွင်းသာ ပြသည် (Home/global မပြ); client web တွင် auto-delete notice မပြပါ။
- `GET /online-bookings/notices` က နောက်ဆုံး ၇ ရက်အတွင်း system auto-deleted requests များကို ပြန်ပေးသည်; dismissal ကို local SQLite တွင် သိမ်းသည်။
- Phone notification title သည် app language မရွေး မြန်မာစာသား ပုံသေဖြစ်ပြီး body သာ my/en ပြောင်းသည်။

### 3.19 Android FCM push notifications (2026-12-24)

```
Owner app unlock/sign-in
  └── Firebase.initializeApp(options) → FCM permission → getToken()
        └── POST /push/register {token, platform: android} → PushToken (ownerId)

Server event (booking pending/cancel, payment approved/rejected)
  └── firebase-admin sendEachForMulticast (high priority, channel soccer_updates)
        ├── App foreground → onMessage → local notification (showPush)
        └── App background/killed → Android system notification (tap opens app)

Owner app sign-out
  └── POST /push/unregister {token} (before auth token clear) → logout
```

- App ပိတ်ထားချိန်/screen lock ထားချိန်တွင် notification ကျသည်; ဖုန်း power off/internet မရှိလျှင် မကျနိုင်ပါ။
- Notification tap သည် app ကို ဖွင့်ပေးသည် (deep-link screen routing မရှိသေး — app ဖွင့်ပြီး home/lock screen ရောက်သည်)။
- Admin Web UI ပြောင်းလဲမှု မရှိပါ။

---

### 3.18 Admin contact links + Owner ↔ Admin support chat (2026-12-24)

```
Admin → Pricing & payment info → Admin contact (shown to owners)
  ├── Phone number (default 09-450516036), Telegram link (default https://t.me/thant013), Note
  ▼
  PUT /admin/platform-settings → GET /public/platform → Owner app

Owner → Billing blocked card (unassigned / fee 0 / PRICING_NOT_SET)
  ├── Location card + blocked notice
  └── Contact admin card: [Telegram] [Call] [Chat]
        ├── Telegram → url_launcher external https://t.me/...
        ├── Call → tel: phone
        └── Chat → /support (Admin chat screen)

Owner → Settings → Contact admin tile (server unread badge)
  ▼
Admin chat screen (/support)
  ├── header: admin note + Telegram/Call shortcuts (from /public/platform)
  ├── GET /support/messages (loads thread, marks admin replies read)
  ├── message bubbles: owner (right, You) / admin (left, Admin) + time
  ├── composer: text 1–1000 chars → POST /support/messages
  ├── 30s polling while open; refresh button; offline banner / retry
  └── send errors inline; message kept for retry

Admin → Support tab (unread badge, 30s poll)
  ├── GET /admin/support/threads (owner name/field/phone/location + last message + unread)
  ├── open thread → GET /admin/support/threads/:ownerId/messages (marks owner messages read)
  └── reply box → POST /admin/support/threads/:ownerId/messages → owner sees on next poll/refresh
```

- Support chat သည် expired/suspended account နှင့်လည်း အလုပ်လုပ်သည် (admin ကို ဆက်သွယ်နိုင်ရန်)။
- Text-only MVP (ပုံပို့ခြင်း မပါ); admin reply ကို owner app က 30s polling / refresh / reopen ဖြင့် လက်ခံသည်။
- Admin Support thread list တွင် owner ရဲ့ bookings/expenses/online requests counts မပြပါ။

---

## 4. UI States & Edge Cases

| Case | လုပ်ဆောင်ချက် |
| ---- | ------------- |
| Slot ယူထားပြီး | Slot picker မှာ disable + tooltip |
| Booking မရှိတဲ့ ရက် | Empty state + "Booking အသစ်" CTA |
| Data load မအောင်မြင် | Error card + "ထပ်စမ်း/Try again" (home, day, expense, report) |
| Expense မရှိ | Empty state |
| Report data မရှိ | 0 ပြ (blank မဟုတ်) |
| PIN မှား ၅ ကြိမ် | Cooldown timer ပြ (device local) |
| Phone ရှိပြီးသား (register) | "ဒီဖုန်းနံပါတ် သုံးပြီးသား" error (`PHONE_TAKEN`) |
| Phone/password မှား | "ဖုန်း သို့ စကားဝှက် မမှန်" (`INVALID_CREDENTIALS`) |
| Expired/suspended | Read-only banner + write buttons disable; server 403 |
| Pricing မသတ်မှတ်သေး | Owner location unassigned သို့မဟုတ် location fee 0 → Billing form ပိတ် + contact admin notice + Telegram/Call/Chat ခလုတ်များ (`PRICING_NOT_SET`) |
| Support chat offline | Loaded messages ဆက်ပြသည်; offline banner ပြ; send မအောင်မြင်ရင် inline error ပြပြီး စာသားကို မဖျက်ပါ |
| Sync error | Data မဖျက်၊ retry button |
| Offline မှာ complete | Local မှာ complete၊ နောက် sync |
| Deposit > price | Error ပြ |
| Cancel ပြီး report | ချက်ချင်း update |
| Advance cancellation | ပွဲမစမီ cancel ရင် slot free/ပြန်ဘွတ်ကင်; cancelled list/count မပါ; record ကျန် |
| Current time | App/public clock ticker; လက်ရှိ slot/booking highlight (`Now / ယခု`) |
| Deleted owner payment | Admin payments တွင် `Deleted owner` + audit note; payment record မပျက် |

---

## 5. i18n Notes

- Flutter `flutter_localizations` + ARB files (`app_my.arb`, `app_en.arb`)
- ဘာသာစကား ရွေးတာကို `settings.language` မှာ သိမ်း
- ငွေပမာဏ: `NumberFormat.currency(locale: 'my_MM', symbol: 'Ks')` စသဖြင့်
- ရက်စွဲ: Myanmar timezone (UTC+6:30) နဲ့ ပြ
- အချိန်: storage/API မှာ 24-hour `HH:mm` ထားပြီး app, public schedule နှင့် admin UI တွင် 12-hour AM/PM (`7:00 PM`) ဖြင့် ပြ
- မြန်မာစာ font (Padauk / Noto Sans Myanmar) ထည့်

---

## 6. Decisions (ဆုံးဖြတ်ပြီး)

- [x] Chart မလို — table/summary ပဲ
- [x] Booking reminder notification မလို
- [x] Biometric — app ဖွင့်တိုင်း ပြ (resume မှာ PIN)
- [x] Phone portrait layout ပဲ
- [x] Expense delete — soft delete
- [x] Customer public view = login မလိုတဲ့ web page (`/schedule/:publicId`), view-only; booking create/edit/cancel မရ
- [x] Account gate (Welcome register/login) before device PIN; PIN/recovery/biometric local only
- [x] Expired/suspended = read-only + renewal via manual payment notice; admin approves/rejects in web panel
- [x] Sign out clears local data + device lock; language + theme stay
- [x] Admin panel = separate web app at `/admin`, English, sessionStorage token
- [x] Admin User management = Total / Active (active access) / Paid / Trial / Expired / Suspended stats + owner info only; no owner business data counts; access/planType filter accurate server-side; owner delete cascade includes online bookings
- [x] Online booking owner Delete = list-only soft delete; active holds cannot be deleted; auto-delete notices only in Online booking screen; pending-review phone notification title fixed Myanmar title (local polling; FCM/APNs not yet configured)
