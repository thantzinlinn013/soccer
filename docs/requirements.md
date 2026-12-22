# Requirements — ဘောလုံးကွင်း ဘွတ်ကင် & ဝင်ငွေ/ထွက်ငွေ စာရင်း

> **Status:** မူကြမ်း (Draft v0.7 — Phase 10 SaaS)
> **Last updated:** 2026-12-20

---

## 1. Scope

- ကွင်းပိုင်ရှင် **အများအပြား** သုံးနိုင်သော multi-tenant SaaS (owner တစ်ဦး = ကွင်း ၁ ကွင်း = account/data သီးသန့်)
- Owner login = ဖုန်းနံပါတ် + စကားဝှက် (register/login)။ ၆ လုံး PIN + recovery code + biometric သည် **device local lock** အဖြစ် ဆက်ရှိ (server မပို့)
- Register ပြီး **၇ ရက် free trial**; သက်တမ်းတိုးခြင်းက manual payment (KBZPay/WavePay/bank) + admin approve/reject
- Expired/suspended အကောင့် = read-only (ကြည့်ရုံသာ; add/edit/delete/sync push ပိတ်)
- Platform admin web panel (`/admin`) — owner accounts, payments, platform pricing/payment info စီမံ
- Owner တစ်ဦးစီအတွက် public schedule link သီးသန့် (`/schedule/:publicId`)
- App တစ်ခုတည်း၊ server တစ်ခုတည်း
- တစ်ပွဲ = **၁ နာရီ** (slot တွေ နာရီပြည့်မှာ စ)
- Data ကို ကိုယ်တိုင် manual ထည့်
- Mobile app (Flutter) + Node.js API + MongoDB Atlas
- Local storage = **SQLite** (encryption မသုံး)
- Offline မှာလည်း အသုံးပြုနိုင်ရမည်၊ online ရလျှင် **auto sync**
- PIN + recovery code + biometric နဲ့ device ကို ကာကွယ်ထားရမည် (local only)
- ဈေးနှုန်းနှင့် လွှဲငွေအချက်အလက်ကို admin panel မှ နောက်မှ ပြင်နိုင်ရမည်; မသတ်မှတ်သေးလျှင် payment submit ပိတ်
- UI ကို **မြန်မာ / English** ၂ ဘာသာ ရွေးနိုင်ရမည်
- Customer တွေအတွက် **register/login မလို** public schedule web page (view-only) — အား/မအား slot နဲ့ owner ဖုန်းနံပါတ် ကြည့်နိုင်ရမည်

---

## 2. User Stories

### US-01 — Booking မှတ်တမ်းတင်ခြင်း

**As an** owner, **I want to** ဘွတ်ကင် တစ်ခုကို မှတ်တမ်းတင်နိုင်ချင်တယ် **so that** ဘယ်အချိန်မှာ ဘယ်အသင်း ကန်မလဲ သိရမယ်။

**Acceptance Criteria**

- အသင်းနာမည်၊ ဖုန်းနံပါတ်၊ ရက်၊ စတင်ချိန်၊ ကြာချိန် (default 60 မိနစ်)၊ ဈေးနှုန်း ထည့်နိုင်ရမည်
- ကြိုတင်ငွေ (deposit) ကို optional အနေနဲ့ ထည့်နိုင်ရမည်
- တူညီတဲ့ ရက် + စတင်ချိန်မှာ active booking ရှိပြီးသားဆိုရင် သတိပေးရမည်
- Internet မရှိလည်း သိမ်းနိုင်ရမည် (local မှာ သိမ်း၊ နောက် auto sync)
- အနာဂတ် slot အသစ်ရဲ့ status = `booked`
- **အချိန်ကျော်သွားပြီး booking မတင်ရသေးတဲ့ past slot** ကို booking တင်လျှင် "အချိန်ကျော်သွားပါပြီ" နှင့် "ကန်ပြီးအဖြစ် မှတ်တမ်းတင်ရန် သေချာပြီလား" ကို မေးရမည်။ အတည်ပြုမှသာ အချက်အလက် ထည့်နိုင်ပြီး `completed` (ကန်ပြီး) သို့မဟုတ် `cancelled` (ဖျက်သိမ်း) နှစ်မျိုးသာ မှတ်တမ်းတင်နိုင်ရမည်

### US-02 — Booking ပြင်ဆင် / ဖျက်သိမ်း + Deposit Refund

**As an** owner, **I want to** booking ကို ပြင်နိုင်/ဖျက်သိမ်းနိုင်ပြီး deposit ပြန်အမ်းတာ/မအမ်းတာ မှတ်နိုင်ချင်တယ် **so that** ငွေစာရင်း မှန်ကန်စေချင်တယ်။

**Acceptance Criteria**

- Booking အချက်အလက် ပြင်နိုင်ရမည်
- ဖျက်သိမ်း (cancel) လုပ်တဲ့အခါ အတည်ပြုချက် တောင်းရမည်
- မလာတဲ့ (no-show) booking ကို cancel အနေနဲ့ မှတ်နိုင်ရမည်
- Deposit ရှိတဲ့ booking ကို cancel လုပ်ရင်:
  - **အပြည့်အမ်း** သို့မဟုတ် **မအမ်း** ရွေးနိုင်ရမည်
  - တစ်စိတ်တစ်ပိုင်း ပြန်အမ်းခြင်းကို မပံ့ပိုးပါ
- Booking အချိန်မရောက်သေးဘဲ cancel လုပ်ရင် slot ကို **လွတ်နေသည် / ပြန်ဘွတ်ကင်လုပ်နိုင်သည်** အဖြစ် ပြရမည်
- Booking အချိန်ကျော်ပြီးမှ cancel လုပ်ရင် `cancelled` အဖြစ် ပြရမည်
- Cancel လုပ်ထားတဲ့ booking က ပွဲအရေအတွက်မှာ **မပါရ**; ဒါပေမယ့် **မအမ်းသော deposit** ရှိရင် ဝင်ငွေ (home/day stats + daily/monthly/yearly reports) မှာ ထည့်တွက်ရမည်။ ပြန်အမ်းသော deposit က ဝင်ငွေမပါ
- Cancel လုပ်ထားတာ မှတ်တမ်းအနေနဲ့ ကျန်နေရမည်

### US-03 — ပွဲပြီးစီး မှတ်ချက် (Complete)

**As an** owner, **I want to** ကန်ပြီးတဲ့ ပွဲကို completed သတ်မှတ်နိုင်ချင်တယ် **so that** ဝင်ငွေကို တကယ်ကန်ပြီးတဲ့ ပွဲတွေကနေပဲ တွက်နိုင်မယ်။

**Acceptance Criteria**

- Booking ရဲ့ ပွဲချိန် (endTime) ကုန်ဆုံးပြီးရင် `completed` ဖြစ်ရမည် (အလိုအလျောက်)
- လိုအပ်ရင် owner ကိုယ်တိုင် completed သတ်မှတ်နိုင် / ပြင်နိုင်ရမည်
- `completed` booking သာ ပွဲအရေအတွက် report ထဲ ပါမည်; ဝင်ငွေထဲမှာ `completed` ရဲ့ ဈေးနှုန်းအပြင် `cancelled` booking ရဲ့ မအမ်း deposit လည်း ပါမည်
- `booked` (မကန်ရသေး) booking က ဝင်ငွေထဲ မပါ

### US-04 — နေ့စဉ် ပွဲအရေအတွက် ကြည့်ခြင်း

**As an** owner, **I want to** ရွေးထားတဲ့ ရက်အတွက် ပွဲအရေအတွက်နဲ့ အချိန်ဇယား ကြည့်နိုင်ချင်တယ် **so that** နေ့စဉ် လုပ်ငန်းကို စီမံနိုင်မယ်။

**Acceptance Criteria**

- ရက် ရွေးနိုင်ရမည် (default = ဒီနေ့)
- အချိန်အလိုက် စီထားတဲ့ booking စာရင်း ပြရမည်
- ထိုရက်အတွက် ပြရမည်:
  - ကန်ပြီး (completed) ပွဲအရေအတွက်
  - ကျန်ရှိ (booked) ပွဲအရေအတွက်
  - ဖျက်သိမ်း (cancelled) စာရင်း (သီးသန့်)
- ဝင်ငွေက completed ပွဲတွေရဲ့ ဈေးနှုန်းနှင့် cancelled ပွဲတွေရဲ့ မအမ်း deposit တွေကနေ တွက်မည်

### US-05 — ထွက်ငွေ မှတ်တမ်းတင်ခြင်း

**As an** owner, **I want to** ကွင်းစရိတ်တွေ မှတ်တမ်းတင်နိုင်ချင်တယ် **so that** အမြတ်အစွန်း တွက်နိုင်မယ်။

**Acceptance Criteria**

- ရက်၊ အမျိုးအစား၊ ပမာဏ၊ မှတ်ချက် ထည့်နိုင်ရမည်
- အမျိုးအစားတွေ: မီးဖိုး၊ ရေဖိုး၊ ပြုပြင်ထိန်းသိမ်း၊ ဝန်ထမ်း၊ ဘောလုံးဖိုး
- ပမာဏက ၀ ထက် ကြီးရမည်
- Internet မရှိလည်း သိမ်းနိုင်ရမည်
- ဖျက်တဲ့အခါ soft delete (မှတ်တမ်း ကျန်၊ report မှာ မပါ)

### US-06 — လစဉ် Report

**As an** owner, **I want to** တစ်လအတွင်း ပွဲအရေအတွက်နဲ့ ငွေစာရင်း ကြည့်နိုင်ချင်တယ် **so that** လစဉ် အခြေအနေ သိရမယ်။

**Acceptance Criteria**

- လ ရွေးနိုင်ရမည်
- ပြရမည်:
  - ပွဲအရေအတွက် (completed only)
  - စုစုပေါင်းဝင်ငွေ
  - ထွက်ငွေ — အမျိုးအစားတစ်ခုချင်းစီရဲ့ ပမာဏ (၅ မျိုးစလုံး၊ 0 ဖြစ်လည်း ပြ)
  - စုစုပေါင်းထွက်ငွေ
  - အသားတင် (net) = ဝင်ငွေ − ထွက်ငွေ

### US-07 — နှစ်စဉ် Report

**As an** owner, **I want to** တစ်နှစ်တာ အနှစ်ချုပ် ကြည့်နိုင်ချင်တယ် **so that** တစ်နှစ်တာ တိုးတက်မှုကို သိရမယ်။

**Acceptance Criteria**

- နှစ် ရွေးနိုင်ရမည်
- တစ်နှစ်တာ စုစုပေါင်း (ပွဲအရေအတွက်၊ ဝင်ငွေ၊ ထွက်ငွေ၊ net) ပြရမည်
- လ ၁၂ လအတွက် breakdown ပြရမည်

### US-08 — PIN + Recovery + Biometric

**As an** owner, **I want to** app ကို PIN နဲ့ ကာကွယ်ထားပြီး မေ့သွားရင် ပြန်ထုတ်နိုင်ချင်တယ် **so that** စာရင်းတွေ မပျောက်စေရ။

**Acceptance Criteria**

- ပထမဆုံး အသုံးပြုတဲ့အခါ PIN သတ်မှတ်ရမည်
- PIN ကို device (Keychain/Keystore + SQLite mirror) မှာပဲ bcrypt hash လုပ်ပြီး သိမ်းရမည် — server ကို PIN/recovery code/hash လုံးဝ မပို့ရ
- အကောင့်ဝင်ပြီး device PIN သတ်မှတ်ထားရင် app ဖွင့်တိုင်း PIN/biometric တောင်းရမည်
- PIN မှားရင် ထပ်ကြိုးစားနိုင်ရမည် (ကန့်သတ်ချက် ရှိရမည်)
- Recovery code (၁၂ လုံး) နဲ့ PIN အသစ် သတ်မှတ်နိုင်ရမည်
- Recovery code ကို setup မှာ တစ်ခါပဲ ပြပြီး သုံးစွဲသူက သိမ်းထားရမည်
- Device မှာ biometric ရှိရင် fingerprint/face နဲ့ unlock လုပ်နိုင်ရမည်

### US-09 — Offline + Auto Sync

**As an** owner, **I want to** Internet မရှိလည်း သုံးနိုင်ပြီး ရလာတာနဲ့ အလိုအလျောက် sync ဖြစ်ချင်တယ် **so that** ကွင်းမှာ signal မကောင်းလည်း အလုပ်မရပ်စေရ။

**Acceptance Criteria**

- Booking/expense ထည့်၊ ပြင်၊ ကြည့် — အားလုံး offline လုပ်နိုင်ရမည်
- Online ရလာတာနဲ့ auto sync ဖြစ်ရမည်
- Sync status (pending / synced / error) ကို ပြရမည်
- Sync မအောင်မြင်ရင် ထပ်ကြိုးစားရမည်၊ data မပျောက်ရ

### US-10 — ဘာသာစကား ရွေးချယ်ခြင်း

**As an** owner, **I want to** app ကို မြန်မာ သို့မဟုတ် English ရွေးသုံးနိုင်ချင်တယ် **so that** ကိုယ်အဆင်ပြေတဲ့ ဘာသာနဲ့ သုံးနိုင်မယ်။

**Acceptance Criteria**

- Settings မှာ မြန်မာ / English ရွေးနိုင်ရမည်
- ရွေးထားတဲ့ ဘာသာကို သိမ်းထားရမည်
- ငွေပမာဏက MMK format (thousands separator) ဖြစ်ရမည်

### US-11 — Customer Public Schedule (view-only)

**As a** customer, **I want to** register/login မလုပ်ဘဲ ကွင်းရဲ့ အား/မအား အချိန်ဇယားနဲ့ ကွင်းပိုင်ရှင် ဖုန်းနံပါတ်ကို ကြည့်ချင်တယ် **so that** ဖုန်းဆက်ပြီး ပွဲအချိန် ယူနိုင်မယ်။

**Acceptance Criteria**

- Register/login/PIN မလိုဘဲ owner ရဲ့ သီးသန့် public web link (`/schedule/:publicId`) ကို browser မှာ ဖွင့်နိုင်ရမည်
- ဒီနေ့ + နောက် ၇ ရက်အတွက် slot တစ်ခုစီရဲ့ အား / မအား (ကုန်ဆုံးပြီး slot ပါ) ကို ကြည့်နိုင်ရမည်
- `booked`/`completed` = မအား၊ `cancelled` = အား
- Owner က Settings မှာ ထည့်ထားတဲ့ ဖုန်းနံပါတ်ကို ပြပြီး `tel:` နဲ့ တိုက်ရိုက် ဖုန်းဆက်နိုင်ရမည်
- Customer က booking create/edit/cancel လုပ်လို့ မရရမည်
- အသင်းနာမည်၊ booking ဖုန်း၊ ဈေးနှုန်း၊ deposit၊ note နဲ့ report data လုံးဝ မပြရ
- Page UI က မြန်မာ / English ရွေးနိုင်ရမည်

### US-12 — Owner Account (Register / Login / Sign out)

**As an** owner, **I want to** ဖုန်းနံပါတ်နဲ့ စကားဝှက်သုံးပြီး အကောင့်ဖွင့်/ဝင်နိုင်ချင်တယ် **so that** ငါ့ရဲ့ data ကို သီးသန့်ထားပြီး device တွေအကြား ပြန်ရနိုင်မယ်။

**Acceptance Criteria**

- Register: ownerName၊ fieldName၊ phone၊ password (≥ ၆ လုံး) → ၇ ရက် free trial စတင်၊ unique `publicId` ၁၀ လုံး hex ရ
- Login: phone + password မှန် → JWT ၆ လ + owner profile ရ
- Cabinet/phone တူပြီးသား ရှိရင် `PHONE_TAKEN`; မှားရင် `INVALID_CREDENTIALS`
- အကောင့်ချိတ်ပြီးမှ device PIN (၆ လုံး) + recovery code (၁၂ လုံး) သတ်မှတ်; PIN ရှိပြီးသား device ဆို unlock လုပ်ရုံ
- Sign out → local bookings/expenses/outbox/sync state/account profile/PIN/recovery ဖျက်၊ ဘာသာစကား ကျန်
- Legacy install (local data + PIN ရှိပြီး အကောင့်မရှိ) → account gate အရင်၊ အကောင့်ချိတ်ပြီး local data ကို sync တင်မည်

### US-13 — Subscription, Trial & Manual Payment

**As an** owner, **I want to** ဈေးနှုန်းနှင့် လွှဲငွေအချက်အလက် ကြည့်ပြီး ငွေပေးချေမှု အကြောင်းကြားနိုင်ချင်တယ် **so that** admin approve လုပ်ပြီး သက်တမ်းတိုးနိုင်မယ်။

**Acceptance Criteria**

- Subscription & billing screen: current plan/status/expiry၊ monthly/yearly ဈေးနှုန်း၊ KBZPay/WavePay/bank အချက်အလက်၊ instructions၊ payment history
- Pricing မသတ်မှတ်ရသေးရင် (`monthlyPrice = yearlyPrice = 0`) message ပြ + submit ပိတ် (`PRICING_NOT_SET`)
- Payment notice: plan (`monthly`/`yearly`)၊ method (`kbzpay`/`wavepay`/`bank`)၊ senderPhone၊ reference (optional)၊ note (optional)
- Amount ကို server က platform pricing ကနေ derive လုပ်; client ပို့တဲ့ amount လက်မခံ
- Plan: `trial` (၇ ရက်)၊ `monthly` (၃၀ ရက်)၊ `yearly` (၃၆၅ ရက်)
- Admin approve → current expiry နဲ့ ယနေ့ထဲက ပိုနောက်ကျတဲ့အချိန်ကနေ ဆက်တိုး; reject → status rejected only
- My payment notices list — pending/approved/rejected + admin note

### US-14 — Read-only (Expired / Suspended)

**As the** platform, **I want** သက်တမ်းကုန်/ပိတ်ထားတဲ့ အကောင့်ကို view-only လုပ်ထားချင်တယ် **so that** service ကို မလွတ်ကင်းသုံးနိုင်ရ။

**Acceptance Criteria**

- Expired/suspended ဖြစ်ရင် app မှာ read-only banner ပြ (expired vs suspended စာသားကွဲ)
- Data ကြည့်/ရှာနိုင်ရမည် (bookings, expenses, reports, settings, payment history) — local/server data
- Add/edit/complete/cancel booking၊ add/edit/delete expense၊ owner phone save၊ sync push ပိတ်/disable
- Server writes အားလုံး 403 `SUBSCRIPTION_EXPIRED`/`ACCOUNT_SUSPENDED` (`{access, planExpiresAt}` ပါ)
- Renew/activate ပြီး sync ရင် ပြန်သုံးနိုင်သည် (pending outbox ကို ဆက်တင်)

### US-15 — Platform Admin Web Panel

**As a** platform admin, **I want** browser ကနေ owner အကောင့်၊ payment နဲ့ ဈေးနှုန်း စီမံချင်တယ် **so that** manual billing ကို လွယ်ကူစွာ လုပ်နိုင်မယ်။

**Acceptance Criteria**

- `/admin` login (username/password — env `ADMIN_USERNAME`/`ADMIN_PASSWORD`); token ကို `sessionStorage` မှာ သိမ်း; sign out
- Owners list + search (phone/owner/field/publicId) + filter status/access + paging; card မှာ plan/expiry/access/public link
- Owner card: activate/suspend၊ extend 30 days (monthly) / 365 days (yearly)
- Payments list (status filter + paging): approve (သက်တမ်းတိုး) / reject — review note ထည့်နိုင်; reviewed ကို repeat ရင် 409
- Pricing & payment info edit: monthlyPrice, yearlyPrice, KBZPay/WavePay/bank အချက်အလက်, instructions — /public/platform မှာ ချက်ချင်းထင်ဟပ်
- CDN မသုံး၊ responsive၊ CSP-safe (external JS/CSS self-hosted)

---

## 3. Functional Requirements

| ID     | Requirement | Priority |
| ------ | ----------- | -------- |
| FR-01  | Booking create / edit | Must |
| FR-02  | Booking cancel + deposit အမ်း/မအမ်း မှတ်တမ်း | Must |
| FR-03  | Booking overlap ကာကွယ်ခြင်း | Must |
| FR-04  | Booking auto/manual complete | Must |
| FR-05  | No-show ကို cancel အနေနဲ့ မှတ်ခြင်း | Must |
| FR-06  | နေ့စဉ် booking list + ပွဲအရေအတွက် (completed / booked / cancelled) | Must |
| FR-07  | Expense create / edit / soft delete | Must |
| FR-08  | လစဉ် report (အမျိုးအစားအလိုက် ထွက်ငွေပါ) | Must |
| FR-09  | နှစ်စဉ် report (လအလိုက် breakdown) | Must |
| FR-10  | ဝင်ငွေ = completed booking ကနေ auto တွက် | Must |
| FR-11  | Deposit optional ထည့်နိုင်ခြင်း | Must |
| FR-12  | PIN set / verify (device local only) + owner account (phone/password) | Must |
| FR-13  | PIN recovery (၁၂ လုံး recovery code) | Must |
| FR-14  | Biometric unlock | Must |
| FR-15  | Offline storage (SQLite) + auto sync | Must |
| FR-16  | မြန်မာ / English i18n | Must |
| FR-17  | MMK ငွေကြေး format | Must |
| FR-18  | Sync status indicator + retry | Must |
| FR-19  | Report PDF/Excel export | Out of scope |
| FR-20  | Booking reminder notification | Out of scope |
| FR-21  | Public schedule web page — login မလို view-only (free/busy + past) | Must |
| FR-22  | Public page မှာ owner phone ပြ + tap-to-call (per-owner `publicId`) | Must |
| FR-23  | Owner account register/login/refresh/logout; JWT ၆ လ | Must |
| FR-24  | ၇ ရက် trial၊ plan monthly ၃၀ ရက်/yearly ၃၆၅ ရက်; expiry | Must |
| FR-25  | Manual payment notice + history; admin approve/reject; amount derived server-side | Must |
| FR-26  | Expired/suspended read-only (app + server write guard) | Must |
| FR-27  | Multi-tenant isolation (`ownerId`, cross-tenant 404/`FORBIDDEN`) | Must |
| FR-28  | Web admin panel (owners, payments, platform pricing/payment info) | Must |
| FR-29  | Platform pricing/payment info configurable; `PRICING_NOT_SET` ကာကွယ် | Must |

---

## 4. Business Rules

| ID    | Rule |
| ----- | ---- |
| BR-01 | တစ်ပွဲ = ၁ နာရီ။ Slot တွေ နာရီပြည့်မှ စတယ်။ |
| BR-02 | တူညီရက် + တူညီစတင်ချိန်မှာ `booked`/`completed` booking ၂ ခု မရှိရ။ |
| BR-03 | Status lifecycle: `booked` → `completed` (ပွဲချိန်ကုန်) သို့မဟုတ် `cancelled`။ No-show ကို `cancelled` သတ်မှတ်။ |
| BR-04 | ဝင်ငွေ = `completed` booking ရဲ့ `price` + `cancelled` booking ရဲ့ မအမ်း deposit (`deposit > 0` နှင့် `depositRefunded ≠ true`)။ `booked` နှင့် ပြန်အမ်း deposit မပါ။ |
| BR-05 | `cancelled` booking က ပွဲအရေအတွက်မှာ မပါ; မအမ်း deposit ရှိရင် ဝင်ငွေထဲ ပါသည်။ |
| BR-06 | Deposit က optional၊ ဈေးနှုန်းထဲက တစ်စိတ်တစ်ပိုင်း (အပိုဝင်ငွေ မဟုတ်)။ |
| BR-07 | Cancel လုပ်ရင် deposit ကို အမ်း/မအမ်း မှတ်ရမည်။ |
| BR-08 | Deposit ပြန်အမ်းရင် ဝင်ငွေမထည့်; မအမ်းရင် ဝင်ငွေထည့်သည်။ ပြန်အမ်းတာကို expense အဖြစ် သီးသန့် မမှတ်ပါ။ |
| BR-09 | Deposit က ဈေးနှုန်းထက် မကျော်ရ။ ပြန်အမ်းတဲ့အခါ အပြည့်အမ်း / မအမ်း ၂ မျိုးပဲ။ |
| BR-10 | ငွေပမာဏအားလုံး MMK၊ ကိန်းပြည့်။ အနုတ်မရ။ |
| BR-11 | Report က Myanmar time (UTC+6:30) အလိုက် နေ့/လ/နှစ် ခွဲ။ |
| BR-12 | ထွက်ငွေ အမျိုးအစား ၅ မျိုး ပုံသေ: မီးဖိုး၊ ရေဖိုး၊ ပြုပြင်ထိန်းသိမ်း၊ ဝန်ထမ်း၊ ဘောလုံးဖိုး။ |
| BR-13 | Net = Total Income − Total Expense။ |
| BR-14 | Booking ဖျက်တာ = status ကို `cancelled` ပြောင်း (မှတ်တမ်း မဖျက်)။ |
| BR-15 | PIN/recovery code ကို bcrypt hash လုပ်ပြီး device local မှာပဲ သိမ်း (Keychain/Keystore + SQLite mirror)။ Server မပို့။ |
| BR-16 | Recovery code (၁၂ လုံး) နဲ့ PIN ပြန်ထုတ်နိုင်၊ biometric unlock ပံ့ပိုးရမည်။ |
| BR-17 | Online ရလာတာနဲ့ auto sync။ Sync မအောင်ရင် ထပ်ကြိုးစား၊ data မပျောက်ရ။ |
| BR-18 | UI က မြန်မာ/English ၂ ဘာသာ ပံ့ပိုးရမည်။ |
| BR-19 | Expense ဖျက်တာ = soft delete (`deletedAt` သတ်မှတ်)။ Report/query တွေမှာ ဖျက်ထားတာ မပါ။ |
| BR-20 | Public schedule က view-only ဖြစ်ပြီး auth မလို။ `booked`/`completed` = မအား၊ `cancelled` = အား၊ အချိန်ကုန်ပြီး/အတိတ်ရက် = ကုန်ဆုံး။ Booking အသေးစိတ်နဲ့ ငွေရေးကြေးရေး လုံးဝ မပြ။ |
| BR-21 | Owner phone ကို app Settings မှာ သိမ်း၊ sync လုပ်ပြီး public page မှာ ပြ။ မထည့်ထားရင် ဖုန်းနံပါတ် မပြဘဲ မထည့်ရသေးကြောင်း ပြ။ |
| BR-22 | Owner တစ်ဦးစီမှာ `ownerId` သီးသန့်; booking/expense/settings/payment query အားလုံး owner-scoped။ Cross-tenant id → 404 (sync push → `FORBIDDEN`)။ |
| BR-23 | Register = ၇ ရက် trial; monthly = ၃၀ ရက်၊ yearly = ၃၆၅ ရက်။ Extend/approve က `max(now, currentExpiry)` ကနေ တွက်။ |
| BR-24 | Expired/suspended အကောင့် = read-only; write endpoints အားလုံး 403 (`SUBSCRIPTION_EXPIRED`/`ACCOUNT_SUSPENDED`)။ |
| BR-25 | Payment amount ကို platform settings ကနေ derive; pricing ၀ ဖြစ်ရင် `PRICING_NOT_SET` (409)။ Payment တစ်ခုကို တစ်ခါပဲ approve/reject လုပ်နိုင် (`PAYMENT_ALREADY_REVIEWED` 409)။ |
| BR-26 | Public schedule link က owner ရဲ့ unique `publicId` (၁၀ လုံး hex) နဲ့ `/schedule/:publicId`; JSON `/api/v1/public/schedule/:publicId`။ |
| BR-27 | Booking အချိန်မရောက်သေးဘဲ cancel လုပ်ထားတဲ့ record ကို day view မှာ free slot အဖြစ်ပြ (ပြန်ဘွတ်ကင်လုပ်နိုင်); အချိန်ကျော်သွားပြီးမှ cancel လုပ်ထားတာကို cancelled အဖြစ်ပြ။ Record ကို မဖျက်ဘဲ သိမ်းထား။ |
| BR-28 | Past slot ကို အသစ်မှတ်တမ်းတင်ရင် "အချိန်ကျော်သွားပါပြီ" confirm ပြီးမှ `completed` / `cancelled` ၂ မျိုးသာ ခွင့်ပြု။ |

---

## 5. Non-functional Requirements

| အပိုင်း | လိုအပ်ချက် |
| ------- | ---------- |
| Offline | Read/write အားလုံး offline လုပ်နိုင်ရမည် (SQLite) |
| Sync | Auto sync on connectivity + retry + status ပြ |
| Security | Account password bcrypt + JWT ၆ လ; PIN/recovery hash device local only + biometric + device lockout; tenant isolation; admin env creds; expired/suspended write guard |
| Performance | List/report ကို ၁ စက္ကန့်အတွင်း ပြနိုင်ရမည် |
| i18n | မြန်မာ / English |
| Currency | MMK, thousands separator |
| Data integrity | Overlap မရှိ၊ ပမာဏ မှန်ကန်၊ sync ပြီးနောက် မကွဲလွဲ |

---

## 6. Out of Scope (MVP)

- Customer account / customer online booking (create/edit/cancel) — public view-only သာ ရှိမည်
- Automatic payment gateway (manual transfer + admin approval သာ)
- ကွင်းအများအပြား per owner
- Admin role အများအပြား / granular permissions
- PDF/Excel export
- Email/SMS OTP (နောက်ပိုင်း)
- Deposit တစ်စိတ်တစ်ပိုင်း ပြန်အမ်းခြင်း
- အခြား device များနဲ့ တစ်ပြိုင်နက် အသုံးပြုခြင်း
