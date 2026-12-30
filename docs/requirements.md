# Requirements — ဘောလုံးကွင်း ဘွတ်ကင် & ဝင်ငွေ/ထွက်ငွေ စာရင်း

> **Status:** မူကြမ်း (Draft v1.4 — Phase 10 SaaS + Requirements ၄–၁၀ + latest ၁–၃ + Location-based pricing + Admin contact links + Owner ↔ Admin support chat + Android FCM push notifications)
> **Last updated:** 2026-12-24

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
- UI ကို **မြန်မာ / English** ၂ ဘာသာ ရွေးနိုင်ရမည်; app ကို **System / Light / Dark** theme ရွေးနိုင်ရမည်
- Booking form တွင် ကွင်းကြေးကို default **15,000 MMK** ဖြည့်ထားပြီး ကိုယ်တိုင်ပြင်နိုင်ရမည်
- ထွက်ငွေ အမျိုးအစားကို default ၅ မျိုးအပြင် ကိုယ်ပိုင် custom category ထပ်ထည့်/ဖျက်နိုင်ရမည်
- Admin က **location-based pricing** — တိုင်းဒေသကြီး/ပြည်နယ် + မြို့နယ် (Region/State · Township) အလိုက် monthly fee (MMK) သတ်မှတ်နိုင်ရမည်; default starter locations (တိုင်းဒေသကြီး/ပြည်နယ် ၁၅ ခုမှ မြို့နယ် ၅၂ ခု) ကို ကြိုထည့်ထားပြီး fee `0` (မသတ်မှတ်ရေး) မှ admin က သတ်မှတ်နိုင်မည်; location အားလုံးကို add/edit/delete လုပ်နိုင်မည်
- Customer တွေအတွက် **register/login မလို** public schedule web page (view-only) — အား/မအား slot နဲ့ owner ဖုန်းနံပါတ် ကြည့်နိုင်ရမည်
- Owner ကို admin က location တစ်ခု assign လုပ်မည်; owner က payment notice မတင်မီ ၁ လ (monthly) သို့မဟုတ် လိုချင်သော လအရေအတွက် (custom months ၁–၁၂၀) ကို ရွေးနိုင်ပြီး ကျသင့်ငွေကို **သက်ဆိုင်ရာ location ၏ monthly fee × months** ဖြင့် တွက်ပြမည်; location မသတ်မှတ်ရသေးခြင်း သို့မဟုတ် fee `0` ဖြစ်ခြင်းတို့ကြောင့် payment မတင်နိုင်ရင် admin ကို ဆက်သွယ်ရန် notice ပြမည်
- ငွေတစ်ခါလွှဲလျှင် payment notice တစ်စောင်သာ ပို့နိုင်မည် — pending notice ရှိနေစဉ် နောက်တစ်စောင် မပို့နိုင်; admin approve/reject ပြီးမှ ထပ်ပို့နိုင်
- Admin approve/reject ပြီးသော payment record ကို owner က app payment history မှ ဖျက်နိုင်မည် (owner list မှ ပျောက်; admin audit record ဆက်ရှိ)
- App (owner) နှင့် customer public schedule တွင် လက်ရှိ Myanmar အချိန်ကို မြင်နိုင်ပြီး လက်ရှိအချိန်ကျရောက်နေသော slot/booking ကို သီးသန့်အရောင်ဖြင့် highlight ပြမည်
- ပွဲအချိန်မရောက်မှီ cancel လုပ်သော ပွဲများကို နေ့စဉ် cancelled စာရင်း/count မှ မထည့်ဘဲ slot ပြန်လွတ်စေမည် (cancelled record ကို မဖျက်ဘဲ သိမ်းထား)
- Admin က အသုံးမပြုတော့သော owner account ကို `Edit` modal မှ delete လုပ်နိုင်မည် (owner data ဖျက်; payment audit record ဆက်ရှိ; အကောင့်ပျက်သွားပြီး token/login မအလုပ်လုပ်)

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
- Booking အချိန်မရောက်သေးဘဲ cancel လုပ်ရင် slot ကို **လွတ်နေသည် / ပြန်ဘွတ်ကင်လုပ်နိုင်သည်** အဖြစ် ပြရမည်; အဆိုပါ advance cancellation ကို နေ့စဉ် cancelled စာရင်း/count ထဲ **မထည့်ရ**
- Booking အချိန်ကျော်ပြီးမှ cancel လုပ်ရင် (cancel ချိန် ≥ ပွဲစတင်ချိန်) `cancelled` အဖြစ် နေ့စဉ် cancelled စာရင်း/count ထဲ ပြရမည်
- Cancel လုပ်ထားတဲ့ booking က ပွဲအရေအတွက်မှာ **မပါရ**; ဒါပေမယ့် **မအမ်းသော deposit** ရှိရင် ဝင်ငွေ (home/day stats + daily/monthly/yearly reports) မှာ ထည့်တွက်ရမည်။ ပြန်အမ်းသော deposit က ဝင်ငွေမပါ (advance cancellation ဖြစ်လည်း မအမ်း deposit ဆက်တွက်)
- Cancel လုပ်ထားတာ မှတ်တမ်းအနေနဲ့ ကျန်နေရမည် (record ဖျက်မပစ်)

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
  - ဖျက်သိမ်း (cancelled) စာရင်း (သီးသန့်) — ပွဲအချိန်မရောက်မှီ cancel လုပ်ထားသော advance cancellation များ မပါ
- လက်ရှိ Myanmar အချိန် (12-hour AM/PM) ကို day view/home တွင် ပြရမည်; လက်ရှိအချိန်ကျရောက်နေသော slot/booking ကို သီးသန့်အရောင်နှင့် `Now / ယခု` badge ဖြင့် highlight ပြရမည် (အချိန်ပြောင်းလဲမှုကို အလိုအလျောက် refresh ဖြစ်ရမည်)
- ဝင်ငွေက completed ပွဲတွေရဲ့ ဈေးနှုန်းနှင့် cancelled ပွဲတွေရဲ့ မအမ်း deposit တွေကနေ တွက်မည်

### US-05 — ထွက်ငွေ မှတ်တမ်းတင်ခြင်း

**As an** owner, **I want to** ကွင်းစရိတ်တွေ မှတ်တမ်းတင်နိုင်ချင်တယ် **so that** အမြတ်အစွန်း တွက်နိုင်မယ်။

**Acceptance Criteria**

- ရက်၊ အမျိုးအစား၊ ပမာဏ၊ မှတ်ချက် ထည့်နိုင်ရမည်
- default အမျိုးအစားတွေ: မီးဖိုး၊ ရေဖိုး၊ ပြုပြင်ထိန်းသိမ်း၊ ဝန်ထမ်း၊ ဘောလုံးဖိုး
- ကိုယ်ပိုင် အမျိုးအစား (custom category) ထပ်ထည့်နိုင်ရမည် (empty မရ၊ ≤ ၆၀ လုံး၊ အမည်တူ မရ); ဖျက်ရင် soft delete ဖြစ်ပြီး ရှိပြီးသား expense/report တွေမှာ အမည် ဆက်ပြရမည်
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
  - ထွက်ငွေ — အမျိုးအစားတစ်ခုချင်းစီရဲ့ ပမာဏ; ထွက်ငွေရှိသော category များကိုသာ ပြ (0 ဖြစ်သော default/custom category များ မပြ); ထွက်ငွေမရှိသေးရင် "ထွက်ငွေ မရှိသေးပါ" ပြ
  - စုစုပေါင်းထွက်ငွေ
  - အသားတင် (net) = ဝင်ငွေ − ထွက်ငွေ

### US-07 — နှစ်စဉ် Report

**As an** owner, **I want to** တစ်နှစ်တာ အနှစ်ချုပ် ကြည့်နိုင်ချင်တယ် **so that** တစ်နှစ်တာ တိုးတက်မှုကို သိရမယ်။

**Acceptance Criteria**

- နှစ် ရွေးနိုင်ရမည်
- တစ်နှစ်တာ စုစုပေါင်း (ပွဲအရေအတွက်၊ ဝင်ငွေ၊ ထွက်ငွေ၊ net) ပြရမည်
- ထွက်ငွေ category breakdown တွင် ထွက်ငွေရှိသော category များကိုသာ ပြ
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
- Settings → Appearance မှာ System / Light / Dark theme ရွေးနိုင်ရမည်; app UI အားလုံး (dialogs, forms, cards) လိုက်ပြောင်းရမည်
- ရွေးထားတဲ့ ဘာသာနှင့် theme ကို သိမ်းထားရမည် (sign out ပြီးလည်း ကျန်သည်)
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
- Page တွင် လက်ရှိ Myanmar အချိန် (12-hour AM/PM) ကို ပြရမည်; လက်ရှိအချိန်ကျရောက်နေသော slot ကို သီးသန့်အရောင်နှင့် `Now / ယခု` badge ဖြင့် highlight ပြရမည် (15 စက္ကန့်တစ်ခါ clock refresh; 60 စက္ကန့်တစ်ခါ data refresh)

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

- Subscription & billing screen: current plan/status/expiry၊ owner ရဲ့ assigned **Location (Region · Township)** နှင့် ထို location ၏ **monthly fee (MMK)**၊ KBZPay/WavePay/bank အချက်အလက်၊ instructions၊ payment history
- Owner ရဲ့ location မသတ်မှတ်ရသေးခြင်း သို့မဟုတ် location fee `0` ဖြစ်ခြင်းတို့ကြောင့် pricing မသတ်မှတ်ရသေးရင် **contact platform admin** notice ပြပြီး payment form ပိတ်ထားမည်; server က `409 PRICING_NOT_SET` ပြန်မည်
- Payment notice: duration (1 month / `plan: "monthly"` **သို့မဟုတ်** custom months `plan: "custom"` + `durationMonths` ၁–၁၂၀)၊ method (`kbzpay`/`wavepay`/`bank`)၊ senderPhone၊ **senderName (ငွေလွှဲအကောင့် အမည်, required ≤ ၁၀၀)**၊ reference (optional)၊ note (optional)
- Amount နှင့် durationMonths ကို server က owner ရဲ့ assigned location monthly fee (live) နှင့် တွက်; client ပို့တဲ့ amount လက်မခံ။ `monthly` = fee × 1, `yearly` (legacy/admin) = fee × 12, custom N လ = fee × N; billing screen တွင် breakdown ပြ
- Admin က location fee ပြောင်းရင် assigned owner အားလုံး၏ billing screen/`/account/me` တွင် ချက်ချင်း live ပြောင်းမည်; တင်ပြီး/approve ပြီး payment records များ၏ amount/duration ကို မပြောင်းပါ
- Pending notice တစ်စောင်သာ ရှိနိုင်သည် — ထပ်တင်ရင် `409 PAYMENT_PENDING_EXISTS`; app က form ကို ပိတ်ပြီး pending banner ပြ
- Reviewed (approved/rejected) payment ကို owner က history မှ ဖျက်နိုင်သည် (soft delete `deletedByOwnerAt`); pending ကို မဖျက်နိုင် (`409 PAYMENT_REVIEW_PENDING`); admin audit list တွင် ဆက်ရှိ
- Plan: `trial` (၇ ရက်); ၁ လ = ရက် ၃၀၊ ၁၂ လ = ရက် ၃၆၅၊ အခြား custom N လ = N × ၃၀ ရက်
- Admin approve → current expiry နဲ့ ယနေ့ထဲက ပိုနောက်ကျတဲ့အချိန်ကနေ payment ရဲ့ durationMonths အတိုင်း ဆက်တိုး; reject → status rejected only
- My payment notices list — pending/approved/rejected + plan duration + senderName + admin note

### US-17 — Cumulative Plan Months & Admin Month Correction

**As an** admin, **I want to** owner ကို လစဉ်တိုးတိုင်း စုစုပေါင်းလ ပြည့်ပြီး ရွေးထားတဲ့လကို ပြန်ပြင်နိုင်ချင်တယ် **so that** admin panel နဲ့ owner app မှာ သတ်မှတ်ထားတဲ့လ မှန်ကန်စွာ ပြမယ်။

**Acceptance Criteria**

- Admin owner card ရဲ့ active ဘေးက months badge သည် **expiry မှ ယနေ့အထိ ကျန်လ/ရက်** ကို ပြသည် (Myanmar date UTC+6:30၊ ၁ လ = ရက် ၃၀) — ဥပမာ Dec 23, 2026 မှ May 22, 2027 ဆိုရင် `5 months` (150 ရက်); expiry နှင့် badge အမြဲကိုက်ညီသည်
- Admin က ၁ လ တိုးရင် expiry ၃၀ ရက်တိုးပြီး badge လည်း ချက်ချင်းလိုက်ပြောင်း (payment approve နှင့် manual extend နှစ်မျိုးလုံး); ကျန်ရက် ရှိရင် `X months Y days` ပြ
- Owner app Settings subscription တွင် plan `monthly` ဖြစ်သော်လည်း `planMonths > 1` ဆိုရင် `2 months / 2 လ` စသည်ဖြင့် စုစုပေါင်းလ ပြ (stored cumulative `planMonths`)
- Admin owner card တွင် active/month badge ဘေးမှာ `Edit` — dialog ထဲမှာ **Months from today (1–120)** နှင့် **Expiry date & time** ကို ပြင်နိုင်သည်; လပြောင်းလိုက်ရင် expiry ကို ယနေ့ကနေ `durationDays(months)` (12 လ = 365 ရက်၊ အခြား = months × 30 ရက်) ဖြင့် အလိုအလျောက်ချိန်ပြီး expiry ကိုပြင်ရင် လနှင့် badge preview ကို update လုပ်သည်; Save လုပ်ပြီးတာနဲ့ badge/expiry ချက်ချင်း update
- Active owner ကို လျှော့လျှင် expiry လျော့; expired owner ကို လတိုးလျှင် ယနေ့ကနေ သက်တမ်းအသစ်စ; invalid months → `400 VALIDATION_ERROR`

### US-16 — Account Name & Phone Edit

**As an** owner, **I want to** အကောင့်ဝင်ပြီးနောက် အကောင့်အမည်နှင့် ဖုန်းနံပါတ်ကို ပြင်နိုင်ချင်တယ် **so that** အချက်အလက် ပြောင်းလဲမှုကို ကိုယ်တိုင်ညှိနိုင်မယ်။

**Acceptance Criteria**

- Settings → Account တွင် edit icon; dialog ဖြင့် owner name နှင့် login phone ပြင်နိုင်
- ဖုန်းနံပါတ်ကို normalize လုပ်ပြီး အခြား owner နဲ့ ထပ်နေရင် `409 PHONE_TAKEN`
- ပြင်ပြီးနောက် လက်ရှိ session ဆက်သုံးနိုင်ပြီး sign out/login ပြန်လုပ်ရင် ဖုန်းအသစ်ဖြင့် ဝင်ရမည်; local profile ချက်ချင်း update
- Read-only (expired/suspended) ဖြစ်နေလည်း account name/phone edit ကို ခွင့်ပြု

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
- Owners list + search (phone/owner/field/publicId) + filter status/access/plan type/**location** + paging; card မှာ plan/expiry/access/public link/location (fee သို့မဟုတ် `Not set`) နှင့် data counts မပြ
- Owner card: **Location…** (assign/unassign location; fee preview)၊ activate/suspend၊ **+1 month / +12 months / Custom months…** extend၊ `Edit months…` ဖြင့် စုစုပေါင်းလ ပြန်ပြင်
- Owner `Edit` modal အောက်တွင် **Delete account** — confirm နှစ်ဆင့်ပြီး `DELETE /admin/owners/:id`; owner + bookings/expenses/expense categories/online booking requests/settings ဖျက်; payment audit record များ ဆက်ရှိ (owner မရှိတော့သော record ကို `Deleted owner` + audit note ဖြင့်ပြ); ဖျက်ပြီးသား owner ရဲ့ login/old token/public link မအလုပ်လုပ်
- Payments list (status filter + paging): approve (သက်တမ်းတိုး) / reject — review note ထည့်နိုင်; reviewed ကို repeat ရင် 409; card မှာ senderName (Transfer account name) နှင့် durationMonths ပြ; owner ဖျက်ထားသော record ကို audit အဖြစ် ဆက်ပြ (Deleted by owner marker)
- Pricing & payment info edit: **Locations & monthly fees (MMK)** — Region/State အလိုက် group လုပ်ထားသော location list; `+ Add location` (Region/State, Township, Monthly fee)၊ `Edit` နှင့် `Delete` (delete confirm တွင် affected owners unassign ဖြစ်မည်ဟု သတိပေး); default starter locations ၅၂ ခု (fee `0`) ကို ကြိုထည့်ထား; location အားလုံး add/edit/delete လုပ်နိုင်သည်; KBZPay/WavePay/bank အချက်အလက်, instructions — /public/platform, `/account/me`, admin owners list တွင် ချက်ချင်းထင်ဟပ်
- Web panel light & dark mode toggle (login နှင့် app topbar); localStorage မှတ်ထား; first load တွင် system preference လိုက်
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
| FR-29  | Location-based pricing + payment info configurable; unassigned location သို့မဟုတ် fee ≤ 0 ဆို `PRICING_NOT_SET` ကာကွယ် | Must |
| FR-30  | Custom expense categories (add / soft delete / sync / report) | Must |
| FR-31  | App theme System / Light / Dark (Settings) | Must |
| FR-32  | Admin location catalog: Region/State + Township + monthly fee (MMK); default starter locations fee 0; all locations add/edit/delete-able; deleting a location unassigns its owners and blocks payments | Must |
| FR-33  | Booking form default field fee 15,000 MMK (editable) | Must |
| FR-34  | Payment notice `senderName` required; admin web dark mode | Must |
| FR-35  | Owner custom payment months (1–120); amount = assigned location monthly fee × months; breakdown shown; fee/monthly/yearly live update for assigned owners while submitted/approved payment records keep original amount | Must |
| FR-36  | One pending payment notice per owner at a time (server + app guard) | Must |
| FR-37  | Owner can delete reviewed payment history record; admin audit retained | Must |
| FR-38  | Monthly/yearly report shows only expense categories with expenses (hide zero categories) | Must |
| FR-39  | Owner can edit account name and login phone after signing in | Must |
| FR-40  | Admin owner card badge shows remaining months/days computed from expiry to today (Myanmar date, 30-day months); admin can edit months + expiry beside the badge and both stay in sync | Must |
| FR-41  | App နှင့် public schedule တွင် လက်ရှိ Myanmar အချိန် (AM/PM) ပြပြီး လက်ရှိ slot/booking ကို highlight ပြ | Must |
| FR-42  | ပွဲမစမီ cancel လုပ်သော ပွဲများကို နေ့စဉ် cancelled စာရင်း/count မှ မထည့်; slot ပြန်လွတ်/ပြန်ဘွတ်ကင်ရ; record မဖျက် | Must |
| FR-43  | Admin က အသုံးမပြုတော့သော owner account ကို Edit modal မှ delete လုပ်နိုင် (data ဖျက်; payment audit ကျန်) | Must |
| FR-44  | Admin User Management — Total / Active (active access) / Paid / Trial / Expired / Suspended counts, new users (7 days), owner info + subscription/payment status, accurate server-side access/planType/locationId filter + pagination (owner business data counts မပြ) | Must |
| FR-45  | Owner location assignment (single location, nullable) + location filter in admin; payment uses assigned location fee live; missing/unpriced location → `PRICING_NOT_SET` with contact-admin notice (app + server) | Must |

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
| BR-12 | ထွက်ငွေ default အမျိုးအစား ၅ မျိုး: မီးဖိုး၊ ရေဖိုး၊ ပြုပြင်ထိန်းသိမ်း၊ ဝန်ထမ်း၊ ဘောလုံးဖိုး။ ကိုယ်ပိုင် custom category ထပ်ထည့်နိုင်ပြီး ဖျက်ရင် soft delete (`deletedAt`) — historical expense/report မှာ အမည် ဆက်ပြ။ |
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
| BR-23 | Register = ၇ ရက် trial; ၁ လ = ၃၀ ရက်၊ ၁၂ လ = ၃၆၅ ရက်၊ အခြား custom N လ = N×၃၀ ရက်။ Extend/approve က `max(now, currentExpiry)` ကနေ တွက်။ |
| BR-24 | Expired/suspended အကောင့် = read-only; write endpoints အားလုံး 403 (`SUBSCRIPTION_EXPIRED`/`ACCOUNT_SUSPENDED`)။ |
| BR-25 | Payment amount/duration ကို owner ရဲ့ assigned location monthly fee (live) မှ derive; `monthly` = fee × 1, `yearly` = fee × 12, custom months (၁–၁၂၀) ဆို `plan='custom'` + `durationMonths` ပို့ပြီး server က fee × months ဖြင့် တွက် (`plan='custom-{N}m'`); owner တွင် location မရှိ သို့မဟုတ် fee ≤ 0 ဖြစ်ရင် `409 PRICING_NOT_SET` (contact admin message)။ Fee ပြောင်းလဲမှုက assigned owners အားလုံးအတွက် live ဖြစ်ပြီး တင်ပြီး/approve ပြီး payment records ရဲ့ amount ကို မပြောင်းပါ။ Payment တစ်ခုကို တစ်ခါပဲ approve/reject လုပ်နိုင် (`PAYMENT_ALREADY_REVIEWED` 409)။ `senderName` (ငွေလွှဲအကောင့် အမည်) မဖြစ်မနေ ထည့်ရမည်။ |
| BR-32 | Owner တစ်ဦးတွင် `pending` payment notice တစ်စောင်သာ ရှိနိုင်သည် (partial unique index); ထပ်တင်ရင် `409 PAYMENT_PENDING_EXISTS`; approve/reject ပြီးမှ ထပ်တင်နိုင်သည်။ |
| BR-33 | Owner က reviewed (approved/rejected) payment ကို history မှ ဖျက်နိုင်သည် — soft delete `deletedByOwnerAt`; owner GET list မှ မပြ၊ admin audit list တွင် ဆက်ရှိ။ pending ကို ဖျက်ရင် `409 PAYMENT_REVIEW_PENDING`။ |
| BR-34 | Report UI သည် လစဉ်/နှစ်စဉ် expense breakdown တွင် ထွက်ငွေ > 0 ရှိသော category များကိုသာ ပြသည် (0 category များ ဖြင်; လုံးဝမရှိရင် "ထွက်ငွေ မရှိသေးပါ")။ |
| BR-35 | Owner account name/phone ကို `PATCH /account/me` ဖြင့် ပြင်နိုင်သည်; phone ကို normalize လုပ်ပြီး unique စစ် (`PHONE_TAKEN` 409); token `sub` မပြောင်းလို့ current session ဆက်ရ။ |
| BR-36 | `planMonths` သည် သိမ်းထားသော စုစုပေါင်းခွင့်ပြုလ (cumulative); extend/approve တစ်ခါတိုင်း `planMonths = ယခင် planMonths + durationMonths`။ `publicOwner` တွင် expiry မှ ယနေ့ (Myanmar date UTC+6:30) အထိ ကျန်လ/ရက် `remainingMonths` / `remainingDays` / `remainingDaysTotal` ကို ၁ လ = ၃၀ ရက်ဖြင့် တွက်ပြီး ပြန်ပေးသည် (expired ဆိုရင် ၀)။ Admin badge သည် remaining ကို ပြပြီး expiry နှင့် အမြဲကိုက်ညီသည်; Admin `POST /admin/owners/:id/plan-months` ဖြင့် လ (1–120) နှင့် optional `planExpiresAt` ကို ပြန်ပြင်နိုင်သည်; admin UI တွင် လပြောင်းရင် expiry ကို ယနေ့ကနေ `durationDays(months)` ဖြင့် auto-sync၊ expiry ပြောင်းရင် လ/badge preview auto-sync; `planExpiresAt` မပါရင် server က expiry ကို `(new − old) × 30 ရက်` ချိန်ညှိ (expired owner ကို တိုးလျှင် ယနေ့ကနေ `durationDays(months)`); trial/custom ကို `custom-Nm`။ |
| BR-37 | Location catalog (`PlatformSettings.locations`) တွင် `region`/`township` 1–100 စာလုံး နှင့် `monthlyPrice` int `0..100000000` (`0` = fee not set); `id` ထပ် သို့မဟုတ် `region + township` (case-insensitive) ထပ်ရင် `400 VALIDATION_ERROR`။ Default starter locations ၅၂ ခုကို `locationsInitialized` flag ဖြင့် တစ်ကြိမ်သာ seed လုပ်ပြီး admin ဖျက်ထားသော location များကို ပြန်မဖြည့်ပါ။ Admin က location အားလုံးကို `PUT /admin/platform-settings` ဖြင့် ချက်ချင်း save/add/edit/delete လုပ်နိုင်သည်။ Location ဖျက်လျှင် ထို location ရှိသော owners အားလုံး၏ `locationId` ကို `null` ပြောင်းပြီး payment blocked ဖြစ်စေသည်။ Global plan catalog (1/3/6/12 presets) ကို ဖယ်ရှားထားသည်။ |
| BR-38 | Current-time highlight — `now` သည် Myanmar wall clock (UTC+6:30) ဖြင့် slot `[startTime, endTime)` အတွင်းရှိလျှင် အဲဒီ slot/booking ကို highlight ပြသည်; app ticker 10s, public page clock 15s (data 60s refresh); storage/API က `HH:mm` 24h, UI က 12h AM/PM။ |
| BR-39 | Advance cancellation — `cancelledAt` (true UTC) သည် ပွဲ `date + startTime` (Myanmar wall clock) မတိုင်မီဖြစ်လျှင် slot release သာ; နေ့စဉ် cancelled count/list နှင့် day view cancelled tile မှ ဖယ်ပြီး slot ပြန်လွတ်စေသည်။ Late cancellation (cancel ချိန် ≥ start) က cancelled စာရင်း/count ထဲ ပါသည်။ Record ကို ဘယ်တော့မှ မဖျက်ပါ; မအမ်း deposit ဝင်ငွေ ဆက်တွက်သည်။ |
| BR-40 | Admin owner delete — `DELETE /admin/owners/:id` သည် owner + tenant data (bookings, expenses, expense categories, online booking requests, settings) ကို hard delete လုပ်ပြီး payments ကို audit အတွက် ချန်ထားသည်; owner auth middleware က owner မရှိတော့လျှင် `401 UNAUTHORIZED` ပြန်; Edit modal မှ confirm နှစ်ဆင့်ဖြင့်သာ ဖျက်နိုင်သည်။ |
| BR-26 | Public schedule link က owner ရဲ့ unique `publicId` (၁၀ လုံး hex) နဲ့ `/schedule/:publicId`; JSON `/api/v1/public/schedule/:publicId`။ |
| BR-27 | Booking အချိန်မရောက်သေးဘဲ cancel လုပ်ထားတဲ့ record ကို day view မှာ free slot အဖြစ်ပြ (ပြန်ဘွတ်ကင်လုပ်နိုင်); အချိန်ကျော်သွားပြီးမှ cancel လုပ်ထားတာကို cancelled အဖြစ်ပြ။ Record ကို မဖျက်ဘဲ သိမ်းထား။ |
| BR-28 | Past slot ကို အသစ်မှတ်တမ်းတင်ရင် "အချိန်ကျော်သွားပါပြီ" confirm ပြီးမှ `completed` / `cancelled` ၂ မျိုးသာ ခွင့်ပြု။ |
| BR-29 | Booking အသစ်ဖောင်းတွင် ကွင်းကြေး default `15000` MMK prefill; owner က ကိုယ်တိုင်ပြင်နိုင်သည်; edit တွင် မူလဈေးနှုန်း ပြ။ |
| BR-30 | Booking form, reports, home, admin အားလုံး 12-hour AM/PM (`7:00 PM`) ဖြင့် ပြ; storage/API က `HH:mm` 24-hour ဆက်ထား။ |
| BR-31 | App theme (`system`/`light`/`dark`) နှင့် admin web theme (`light`/`dark`) ကို local preference အဖြစ် သိမ်း; sign out ပြီး theme/language ကျန်။ |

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


---

## 7. Requirement အသစ်များ (၄–၇) — 2026-12-23

| # | Requirement | အကောင်အထည်ဖော်မှု |
| - | ----------- | ------------------- |
| ၄ | **Custom expense categories** — default ၅ မျိုးအပြင် ကိုယ်ပိုင် အမျိုးအစား ထပ်ထည့်နိုင်ရန် | Expense form တွင် add-category button/dialog; Settings → Expense categories တွင် add/delete; server `expenseCategories` collection + sync + report map; soft delete ဖြစ်လို့ historical data မပျက် |
| ၅ | **App light & dark mode** — Settings မှာ ရွေးနိုင်ရန် | Settings → Appearance → System / Light / Dark; `settings.themeMode`; `AppTheme.dark`; MaterialApp `themeMode` |
| ၅b | **Admin plan presets + custom duration** — လစဉ်/နှစ်စဉ်ကြေးကို ၁လ/၃လ/၆လ/၁နှစ်/ကိုယ်တိုင်သတ်မှတ် duration ဖြင့် သတ်မှတ်နိုင်ရန် (**location-based pricing ဖြင့် အစားထိုးပြီး — §14 ကိုကြည့်**) | `PlatformSettings.plans` catalog ကို ဖယ်ရှားပြီး `PlatformSettings.locations` (Region/State + Township + monthlyPrice) ဖြင့် အစားထိုးသည်; payment approve က payment durationMonths အတိုင်း ဆက်တိုး |
| ၆ | **Booking default fee** — ဘွတ်ကင်တင်လျှင် ကွင်းကြေး default `15000` ဖြည့်ထားပြီး ကိုယ်တိုင်ပြင်နိုင်ရမည် | Booking form အသစ်တွင် `15000` prefill; edit တွင် မူလ price; validation အတိုင်း ပြင်နိုင်သည် |
| ၇ | **Payment senderName + admin dark mode** — ငွေလွှဲအကြောင်းကြားရာတွင် ဖုန်းနံပါတ်အပြင် ငွေလွှဲအကောင့် အမည် ထည့်ရန်; Admin web မှာ light & dark mode ပါ ထည့်ရန် | Payment model/API/UI တွင် `senderName` required (1–100); admin payment card တွင် Transfer account name ပြ; admin panel light/dark toggle + CSS variables + localStorage + flash-free head script |

---

## 8. Requirement အသစ်များ (၈) — Payment custom months, one pending notice, owner delete history

| # | Requirement | အကောင်အထည်ဖော်မှု |
| - | ----------- | ------------------- |
| ၈a | **Owner custom payment months** — owner က ပေးချင်သော လအရေအတွက်ကို ရွေးနိုင်ရန်; ကျသင့်ငွေ = assigned location monthly fee × months (§14 location pricing) | Billing တွင် 1 month + Custom months chip; `customMonthsField` (၁–၁၂၀); `customMonthsBreakdown` ဖြင့် `months × location monthly fee = total` ပြ; `POST /account/payments` က `plan: 'custom'` + `durationMonths` လက်ခံပြီး server က `custom-{N}m` + amount တွက် |
| ၈b | **One notice per transfer** — pending notice ရှိနေစဉ် နောက်တစ်စောင် မပို့နိုင် | Server check + partial unique index `{ownerId}` where `status='pending'`; ထပ်တင်ရင် `409 PAYMENT_PENDING_EXISTS`; app က pending notice banner ပြပြီး form ပိတ်; admin approve/reject ပြီးနောက် refresh လုပ်မှ ထပ်ပို့နိုင် |
| ၈c | **Owner deletes reviewed payment history** — admin စစ်ပြီးသား record ကို app history မှ ဖျက်နိုင်ရန်; admin audit မပျောက်ရ | `DELETE /account/payments/:id` (reviewed only; pending → `409 PAYMENT_REVIEW_PENDING`); `deletedByOwnerAt` soft delete; owner list/filter တွင် မပြ; admin payment card တွင် "Deleted by owner" marker ဖြင့် ဆက်ပြ |


---

## 9. Requirement အသစ်များ (1–3) — 2026-12-23

| # | Requirement | အကောင်အထည်ဖော်မှု |
| - | ----------- | ------------------- |
| 1 | **Current-time display + ongoing highlight** — App နှင့် public schedule တွင် လက်ရှိ Myanmar အချိန်ကို ပြပြီး လက်ရှိအချိန်ကျရောက်နေသော booking/slot ကို အရောင်တစ်မျိုးဖြင့် ပြ | App: `DayViewScreen`/`HomeScreen` တွင် 10s ticker + `Now 7:30 AM` chip; `BookingTile`/free slot highlight + `Now` badge; `slot_schedule.dart` တွင် `isOngoingAt`/`isOngoingBooking`; ARB `now`/`currentTime` (my/en). Public: `index.html` clock, `schedule.css` `.is-now` + legend, `schedule.js` 15s clock + current slot highlight (my/en); `GET /public/schedule/:publicId` returns `nowTime`. |
| 2 | **Advance cancellation not counted/listed** — လက်ရှိအချိန်မရောက်သေးခင် cancel သွားတဲ့ ပွဲများကို နေ့စဉ် cancelled စာရင်း/count ထဲ မပေါင်းရန်၊ ဘွတ်ကင်ပြန်တင်လို့ရအောင် လွတ်စေရန် | Server `isReleasedCancellation` (`cancelledAt` < scheduled start, Myanmar wall clock); `GET /reports/daily` filters `bookings` array + `cancelledCount` (income still includes retained deposit). App `DayStats.fromBookings(now:)`, `bookingAtSlot` hides released cancellations + slot rebookable; cancelled record retained (no delete). |
| 3 | **Admin delete unused owner account** — Admin မှ `Edit` button/modal ကနေ delete လုပ်လို့ရအောင် | `DELETE /admin/owners/:id` hard-cascades bookings/expenses/expenseCategories/settings + owner; payments retained for audit (`owner: null`, admin card shows `Deleted owner` + audit note); owner auth rejects deleted owner (`401`); admin Edit modal danger zone with two-step confirm; assets `?v=14`; new logo across app/admin/public. |

---

## 10. Requirement အသစ် (UI/UX) — Production-level modern blue/white design

| အပိုင်း | အကောင်အထည်ဖော်မှု |
| ------- | ------------------- |
| Color | အပြာနှင့် အဖြူ တွဲစပ်ထားသော palette — primary `#2563EB`, deep `#1D4ED8`, dark `#1E40AF`, soft `#EFF6FF`, container `#DBEAFE`, sky tertiary `#0EA5E9`, ink `#0F172A`, muted `#64748B`, line `#E2E8F0`, page `#F5F8FF`; dark mode navy `#070D1A`/`#0F172A`/primary `#60A5FA`။ |
| App | `AppTheme` အသစ် + shared `design_system.dart` widgets; Home gradient income hero + quick actions; modern Day view/slots/stats pills/Now badge; booking/expense tiles; expense hero; report summary + net card; billing subscription hero + payment cards; grouped settings; gradient auth hero/splash; logo PIN unlock card။ |
| Web | Admin `admin.css?v=15`; public schedule `schedule.css?v=4`; privacy `privacy.css?v=3`; `theme-color=#2563eb`; modern cards/buttons/tabs/badges/modals/call bar; light + dark mode။ |
| Compatibility | လက်ရှိ function/keys/text/labels/i18n (my/en), 12h AM/PM, current-time highlight, offline/sync, read-only rules အားလုံး မပြောင်းဘဲ ထိန်းသိမ်းထားသည်။ |

---

## 11. Requirement အသစ် — Client online booking + MMQR prepayment (Phase 1 server)

| အပိုင်း | အကောင်အထည်ဖော်မှု |
| ------- | ------------------- |
| Owner config | `Settings` တွင် `onlineBookingEnabled`, `onlineBookingPrice`, `paymentAccountName`, `paymentAccountPhone`, `paymentQrImage` (data URL/https, ≤600k chars), `paymentInstructions`; `PATCH /settings` validation + active subscription guard |
| Public flow | `POST /public/schedule/:publicId/online-bookings` (10-min hold) → `POST /public/online-bookings/:id/payment` (`senderName`, `senderPhone`, `transactionRef`, optional slip) → owner approve/reject → `GET /public/online-bookings/:id` status/ticket |
| Conflict safety | Active holds block schedule slots, manual bookings and sync push (`SLOT_TAKEN`); unique partial index on active holds; expired unpaid holds auto-release |
| Paid cancellation | Client/owner cancel → `cancelledBy`, `noRefund: true`, bilingual `noRefundNotice`; linked `Booking` retained as cancelled; pending_review paid cancel အတွက်လည်း cancelled `Booking` record ဖန်တီးပြီး retained `paidAmount` ကို report မှာ တွက်; slot freed; payment လုပ်ချိန်တွင် owner expired/suspended ဆိုရင် `403 ONLINE_BOOKING_DISABLED` |
| Booking fields | `source: manual/online`, `paymentStatus: unpaid/paid`, `paidAmount`, `cancelledBy`, `onlineBookingId`; sync pull includes them |
| Tests | `server/test/online.test.ts` — 20 tests (custom price + sync pull + paid cancel + Delete/auto-archive/10-minute hold); total server 87 tests / 10 suites |

### Phase 2 — Client public web booking/payment UI (ပြီး)

| အပိုင်း | အကောင်အထည်ဖော်မှု |
| ------- | ------------------- |
| Slot booking | `/schedule/:publicId` (`schedule.js?v=6`, `schedule.css?v=5`) — online booking ဖွင့်ထားရင် အားနေသော slot များ `is-bookable`; နှိပ်လျှင် modal form (အသင်းအမည်/ဖုန်း) → `POST /online-bookings` ၁၀ မိနစ် hold |
| MMQR payment step | Hold countdown (live 1s), MMQR ပုံ/အကောင့်အမည်/ဖုန်း/ညွှန်ကြားချက်, no-refund warning; senderName/senderPhone/transactionRef + slip ပုံ (canvas ဖိသိပ် ≤600k chars, optional) → `POST /payment`; error ဖြစ်လည်း form draft မပျောက် |
| Status & ticket | Pending step (manual refresh + 8s auto poll), confirmed ticket (`bookingId`, payment ref), rejected/expired/cancelled terminal screens; owner cancel/ client cancel no-refund notice ပြ; active booking `localStorage` restore + "ကျွန်ုပ်၏ ဘွတ်ကင်" banner |
| i18n/theme/UX | မြန်မာ/English toggle အပြည့်အစုံ (status, error, confirm copy), blue/white modern card/bottom-sheet modal, light + dark mode; `[hidden]` safe modal/backdrop; current-time slot highlight ဆက်ထိန်း |
| Payment lock & QR privacy (requirement အသစ်) | Public schedule API တွင် QR/အကောင့်ဖုန်း/ညွှန်ကြားချက် **လုံးဝ မပါ**; hold ဖန်တီးသူ (`POST /online-bookings` response) နှင့် ကိုယ်ပိုင် `awaiting_payment` request status (`GET /online-bookings/:id`) တွင်သာ payment details ပြန်; အခြား client များက ကိုင်ထားသော slot ကို `pending: true` + `ဘွတ်ကင်မရသေးပါ / Booking pending` badge ဖြင့်သာ ပြ၊ click မရ; payment တင်ထားပြီး `pending_review` ဖြစ်နေချိန် slot ဆက်ပိတ်၊ owner **accept/reject** လုပ်ပြီးမှ reject ဖြစ်ရင် slot ပြန်လွတ်ပြီး အခြား/မူလ client က payment + booking ပြန်လုပ်နိုင်သည်; approve ဖြစ်ရင် confirmed booking အဖြစ် ဆက်ပိတ် |
| Browser smoke | Local memory DB ဖြင့် browser တွင် slot select → form → hold → payment submit → owner approve → ticket → cancel no-refund notice အထိ စမ်းပြီး; အခြား tab တွင် QR မပေါ်/`ဘွတ်ကင်မရသေးပါ` badge နှင့် reload ရင် ကိုယ်ပိုင် hold payment details ပြန်ရကြောင်း စမ်းပြီး; console error မရှိ |

### Phase 3 — Owner app online booking + MMQR settings (ပြီး)

| အပိုင်း | အကောင်အထည်ဖော်မှု |
| ------- | ------------------- |
| Online booking settings | Settings screen တွင် on/off switch, **စိတ်ကြိုက် online booking ဈေးနှုန်း** (blank = default `15,000`; 1–100,000,000 MMK; effective price live preview), MMQR/payment QR ပုံ picker (`image_picker` + `image` compression → data URL ≤600k chars; preview/remove), payment account name/phone/instructions; save → local settings + sync outbox (`PATCH /settings`); read-only expired/suspended တွင် disable; offline ဆို queued ပြီး retry |
| Booking model/sync | Drift schema v7/v8/v9: bookings တွင် `source`, `paymentStatus`, `paidAmount`, `cancelledBy`, `onlineBookingId`; online_bookings cache table; v9 တွင် `online_booking_notices` + `online_booking_alerts`; `GET /sync/pull` တွင် `onlineBookings` collection ပါလာ; settings `GET /settings` pull (pending settings မရှိမှ) + queued owner phone/settings merge push |
| Online booking requests | `/online-bookings` screen: cached list (offline ကြည့်နိုင်; pull-to-refresh/APP refresh), status filter chips (all/pending review/awaiting payment/confirmed/rejected/cancelled/expired), detail bottom sheet တွင် customer phone, sender name/phone/transaction ref/အချိန်, slip preview, review note; **Approve / Reject** (optional review note) → server update → cache update → background sync; error codes (SLOT_TAKEN, SLOT_PAST, PAYMENT_NOT_SUBMITTED, ...) localized |
| Paid cancellation no-refund | Owner app မှ prepaid online booking cancel လုပ်ရင် confirm dialog တွင် no-refund notice ပြ + cancel ပြီးနောက် `Booking` detail/tile တွင် "prepayment retained (no refund)" ပြ; sync push က linked `OnlineBooking` ကို `cancelled/cancelledBy: owner` သို့ အပ်ဒိတ်လုပ် (client web တွင်လည်း no-refund notice မြင်ရ) |
| In-app notifications | Home app bar bell + pending-review count badge; pending review ရှိရင် home notification card (`{team} submitted an online payment` + View); 30s refresh + app resume/pull-to-refresh + sync pull; review screen approve/reject ပြီးရင် badge/card update |
| Retained income | Cancelled paid online bookings ကို `paidAmount` အတိုင်း daily/monthly/yearly report income မှာ တွက် (manual deposit logic နှင့် မရောနှော) |
| Platform | `image_picker` + `image` dependency; iOS `NSPhotoLibraryUsageDescription`; Android debug APK build verified |
| Tests | Flutter **186 tests** pass; `flutter analyze` clean; server **87 tests / 10 suites** pass |

---

## 12. Requirement အသစ် — Owner online booking Delete + auto-delete + 10-minute hold + notices + phone notification (ပြီး)

| အပိုင်း | အကောင်အထည်ဖော်မှု |
| ------- | ------------------- |
| 10-minute payment hold | `awaiting_payment` hold duration ကို **၁၀ မိနစ်** သတ်မှတ်သည် (`PAYMENT_HOLD_MINUTES = 10`; API `holdMinutes: 10`, public web countdown 10 မိနစ်)။ ကုန်ဆုံးရင် `expired` ဖြစ်ပြီး slot ပြန်လွတ်သည်။ |
| Owner Delete button | Online booking requests screen ရဲ့ card နှင့် detail sheet တွင် **Delete** ခလုတ်ပြသည် — `confirmed`, `rejected`, `cancelled`, `expired` တို့အတွက်သာ။ `awaiting_payment` နှင့် `pending_review` တွင် လုံးဝ မပြ/မဖျက်နိုင်ပါ။ Confirm dialog ပြီးမှ `DELETE /online-bookings/:id` (network + active subscription လိုအပ်) ခေါ်သည်; read-only account တွင် disable; server refusal `ONLINE_BOOKING_NOT_DELETABLE` ကို localized error ပြသည်။ |
| Delete scope | Delete သည် **Online booking requests list မှသာ** soft-delete/archive လုပ်သည် (`deletedAt`, `deletedBy: 'owner'`, `deleteReason: 'manual'`)။ ချိတ်ထားသော `Booking` ledger/history, reports နှင့် client ticket ကို မထိပါ။ |
| Auto-delete (system archive) | Lazy sweep (`autoArchiveStaleOnlineBookings`) ကို owner list/notices, sync pull နှင့် public schedule တွင် run သည် (cron မလို)။ `confirmed` → ပွဲ၏ `date` + `endTime` (Asia/Yangon) ကုန်ဆုံးပြီးနောက်; `rejected` → `reviewedAt + 24h`; `cancelled` → `cancelledAt + 24h`; `expired` → `holdExpiresAt + 24h`; `pending_review` → `payment.submittedAt + 24h` ဆိုရင် `status: expired` ပြောင်းပြီး archive (slot ပြန်လွတ်, payment data archive record တွင် ကျန်, `Booking`/income မဖန်တီး)။ `awaiting_payment` သည် ၁၀ မိနစ် hold ကုန်ပြီး ၂၄ နာရီအကြာ auto-archive ဖြစ်သည်; manual delete မလုပ်နိုင်ပါ။ |
| Auto-delete fields | `deletedAt`, `deletedBy: 'system'`, `deleteReason`: `confirmed_ended` \| `stale_24h` \| `pending_timeout`။ Record များကို MongoDB မှ မဖျက်ဘဲ သိမ်းထားသည်; sync pull တွင် `op: 'delete'` + archive metadata အဖြစ် ပို့သည်။ |
| Auto-delete in-app notice | `GET /online-bookings/notices` က နောက်ဆုံး ၇ ရက်အတွင်း system auto-deleted requests များကို ပြန်ပေးသည်။ App တွင် **Online booking screen အတွင်းသာ** dismissible banner ပြသည် (Home/global မပြ)၊ `dismissedAt` ကို SQLite တွင် သိမ်းသဖြင့် refresh ပြန်လုပ်လည်း ပြန်မပေါ်ပါ။ Client web တွင် auto-delete notice လုံးဝ မပြပါ။ |
| Pending-review phone notification | Client payment တင်ပြီး request က `pending_review` ရောက်ရင် owner ဖုန်းသို့ **system notification** ပြသည်။ Title ကို ဘာသာစကားမရွေး **`Online booking စောင့်ဆိုင်းနေပါသည်`** ဟု ပုံသေသတ်မှတ်ပြီး body တွင် team/date/time (12h AM/PM) ပြသည်။ `flutter_local_notifications 23.2.0` သုံးသည် (Android channel `online_booking_requests`, Android 13+ `POST_NOTIFICATIONS` permission, iOS permission); booking id တစ်ခုလျှင် တစ်ကြိမ်သာ alert ဖြစ်အောက် `online_booking_alerts` တွင် dedupe မှတ်သည် (notification အောင်မြင်မှသာ မှတ်သည်)။ |
| Detection & limitation | App ဖွင့်ထားချိန် (foreground/OS ခွင့်ပြုသလောက် background) တွင် 30s periodic sync + list refresh ဖြင့် `pending_review` အသစ်ကို ရှာပြီး notification ပြသည်။ **App ကို လုံးဝပိတ်/killed ထားချိန် remote push ရရန် FCM/APNs credentials လိုအပ်ပြီး လက်ရှိတွင် မရှိသေးပါ** — ထိုအခြေအနေတွင် app ပြန်ဖွင့်/sync လုပ်ချိန်မှ ဖုန်း notification နှင့် Home in-app card/bell ပေါ်လာမည်။ |
| Server API | `DELETE /online-bookings/:id`; `GET /online-bookings/notices`; `GET /online-bookings` က `deletedAt: null` သာ ပြ; approve/reject က archived record ကို မကိုင်ပါ; `GET /sync/pull` က archived record များကို delete marker အဖြစ် ပို့သည်။ |
| Local schema v9 | Drift schema **v9** — `online_booking_notices` (auto-delete in-app notice, `dismissedAt`) နှင့် `online_booking_alerts` (`bookingId` dedupe) table နှစ်ခုထည့်သည်; sign-out cleanup တွင် ဖျက်သည်။ |
| Platform build | Android `compileSdk = 37` (plugin requirement), core library desugaring `desugar_jdk_libs:2.1.4`, `multiDexEnabled = true`, `POST_NOTIFICATIONS` + `VIBRATE`, custom monochrome notification icon; iOS AppDelegate `UNUserNotificationCenter` delegate။ |
| Tests | Server **87 tests / 10 suites** pass (`online.test.ts` 20 tests — Delete gating, subscription gate, confirmed/terminal/pending-timeout auto-archive, 24h logic, ledger preservation, 10-minute hold); Flutter **186 tests** pass (repository/alert/notice/sync/model + widget Delete dialog/success/error/read-only/notice banner/phone notification); `flutter analyze` clean; server lint/typecheck/build clean; Android debug APK build verified |

---

## 13. Requirement အသစ် — Admin User Management (stats + owner data summary) (ပြီး)

| အပိုင်း | အကောင်အထည်ဖော်မှု |
| ------- | ------------------- |
| Summary stats API | `GET /api/v1/admin/stats` — `owners: { total, active, paid, trial, expired, suspended, newLast7Days }` သာ ပြန်သည် (**bookings/expenses/online requests counts မပါ**)။ **Active user** = `status: "active"` နှင့် `planExpiresAt > now` (active access); expired/suspended ကို သီးသန့်ရေတွက်သည်; `paid` = trial မဟုတ်သော owner accounts။ |
| Data minimization | Admin သည် owner ရဲ့ bookings/expenses/online requests အရေအတွက်များကို မသိရန် UI/API မှ ဖယ်ထားသည် (payment/account/subscription အချက်အလက်သာ); owner delete cascade မှာတော့ online booking records ပါ ဆက်ဖျက်သည်။ |
| Access/plan filter fix | `GET /admin/owners?access=active|expired|suspended&planType=paid|trial` ကို server-side Mongo query ဖြင့် စစ်ပြီး `total`/pagination နှင့် ကိုက်ညီစေသည်။ |
| Admin UI | **User management** tab — Total users / Active users / Paid owners / Trial owners / Expired / Suspended summary cards; owner search + status/access/plan type/location filter; owner card (name, field, phone, public link, plan, expiry, access, location + fee) နှင့် manage actions (Location…, suspend/activate, +1 month/+12 months/Custom months…, edit plan months/expiry, delete); Payments tab တွင် payment history ဆက်ရှိ။ Assets `admin.css?v=19`, `admin.js?v=18` (location pricing + support chat + admin contact; push notification အတွက် admin asset မပြောင်း)။ |
| Delete cascade | Owner delete တွင် `OnlineBooking` records ပါ ဖျက်သည်; payment audit records ဆက်ရှိသည်။ |
| Tests | `server/test/admin.test.ts` — stats/filter/counts/delete cascade tests အသစ်; server lint/typecheck/test/build pass။ |

---

## 14. Requirement အသစ် — Location-based Pricing (Region/State · Township) (ပြီး)

| အပိုင်း | အကောင်အထည်ဖော်မှု |
| ------- | ------------------- |
| Location model | `PlatformSettings.locations = [{ id, region, township, monthlyPrice }]`; `monthlyPrice` int `0..100000000` MMK (`0` = fee not set); `locationsInitialized` flag ဖြင့် default starter locations ၅၂ ခု (တိုင်းဒေသကြီး/ပြည်နယ် ၁၅ ခု — Naypyitaw အပါအဝင် — မှ မြို့နယ် ၅၂ ခု) ကို တစ်ကြိမ်သာ seed; default အားလုံး admin add/edit/delete လုပ်နိုင်သည်။ Global plan catalog (`plans`, `monthlyPrice`, `yearlyPrice`) ကို ဖယ်ရှားသည်။ |
| Owner assignment | `Owner.locationId` (nullable); `publicOwner` တွင် `locationId` + `location` (PlatformSettings မှ live resolve) ပါသည်; `GET /admin/owners?locationId=` filter; `PATCH /admin/owners/:id` က `locationId` (nullable) လက်ခံသည်။ Location တစ်ခုဖျက်လျှင် affected owners အားလုံး၏ `locationId` ကို `null` ပြောင်းသည်။ |
| Payment calculation | `POST /account/payments`: `monthly` = fee × 1, `yearly` = fee × 12, `custom` + `durationMonths` (1–120) = fee × N; amount ကို server က live location fee မှ derive; fee ပြောင်းလဲမှုက assigned owners အားလုံးအတွက် ချက်ချင်း live; တင်ပြီး/approve ပြီး payment records ရဲ့ amount/duration မပြောင်း; location မရှိ သို့မဟုတ် fee ≤ 0 ဆို `409 PRICING_NOT_SET` ("Subscription pricing is not configured for your location. Please contact admin.")။ |
| Owner app | Billing screen တွင် `Location: Region · Township` card နှင့် monthly fee (သို့မဟုတ် `Not set`); **1 month** နှင့် **Custom months** (months × location fee breakdown) chips; location မသတ်မှတ်ရသေးခြင်း/fee 0 ဆို contact-admin notice ပြပြီး payment form ပိတ်သည်; payment submit မတိုင်မီ `/public/platform` + `/account/me` ကို refresh လုပ်သည်; l10n keys အသစ်များ (my/en)။ |
| Admin web | **Pricing & payment info** tab တွင် **Locations & monthly fees (MMK)** — Region/State အလိုက် group လုပ်ထားသော list; `+ Add location` / `Edit location` modal (Region/State datalist ၁၅ ခု, Township, Monthly fee min 0); delete confirm တွင် owners unassign ဖြစ်မည်ဟု သတိပေး; ချက်ချင်း `PUT /admin/platform-settings` save; Owner card တွင် `Location…` modal (live fee/unset preview) နှင့် Location filter; extend buttons `+1 month` / `+12 months` / `Custom months…`; assets `admin.css?v=19`, `admin.js?v=18`။ |
| Duplicate/validation | `id` ထပ် သို့မဟုတ် `region + township` (case-insensitive) ထပ် → `400 VALIDATION_ERROR`; location အရေအတွက် max 100။ |
| Tests | Location pricing phase: Server **88/88** (location defaults/CRUD/duplicate/assignment/delete-unassign/`PRICING_NOT_SET`/live fee) + Flutter **189/189**; support chat ထည့်ပြီးနောက် စုစုပေါင်း server **92/92** / Flutter **196/196** (§15)။ |

---

## 15. Requirement အသစ် — Admin contact links + Owner ↔ Admin support chat (ပြီး)

| အပိုင်း | အကောင်အထည်ဖော်မှု |
| ------- | ------------------- |
| Admin contact links | `PlatformSettings` တွင် `adminContactPhone` (`09-450516036`), `adminTelegramUrl` (`https://t.me/thant013`), `adminContactNote` (default empty) ထည့်သည်; `/public/platform` မှတဆင့် owner app သို့ ရောက်သည်; admin panel **Pricing & payment info → Admin contact (shown to owners)** မှ ပြင်နိုင်သည်။ App က Telegram link (`@username`/bare handle/full URL လက်ခံ) နှင့် `tel:` link ကို `url_launcher` ဖြင့် ဖွင့်သည်။ |
| Support message model | `SupportMessage` collection — `{ _id, ownerId, sender: 'owner' | 'admin', body (1–1000 chars), readByOwnerAt, readByAdminAt, createdAt, updatedAt }`; indexes `{ownerId, createdAt}` နှင့် `{sender, readByAdminAt}`; text-only MVP။ |
| Owner API | `GET /support/messages` (thread + admin replies mark read), `GET /support/unread`, `POST /support/messages` (rate limit 30/min/IP)။ Expired/suspended account ဖြစ်နေလည်း အသုံးပြုနိုင်သည်; owner-scoped isolation (အခြား owner thread မမြင်ရ)။ |
| Admin API + Web | `GET /admin/support/unread`, `GET /admin/support/threads` (owner info + last message + unread), `GET /admin/support/threads/:ownerId/messages` (mark owner messages read), `POST /admin/support/threads/:ownerId/messages` reply။ Admin **Support** tab — unread badge (30s poll), thread list, chat view, reply box; threads list owner summary တွင်သာ business data counts မပါ။ |
| Owner app | **Settings → Contact admin** tile (server unread badge) → `/support` **Admin chat** screen — message bubbles (owner/admin, timestamp), send, refresh, 30s polling, offline banner + retry, inline send error; chat header တွင် admin note + Telegram/Call buttons။ Billing blocked card (`PRICING_NOT_SET` / unassigned / fee 0) တွင် **Contact admin** card — Telegram, Call, Chat ခလုတ်များ; my/en l10n keys အသစ်; route `/support`; `url_launcher` dependency + Android manifest queries (`https`, `tel`)။ |
| Tests | Server **92/92** (11 suites; support chat + contact fields + isolation + suspended-owner access + admin contact update tests အသစ်) + lint/typecheck/build clean; Flutter **196/196** (support screen load/send/error/retry + billing contact actions + settings unread badge + API support/contact tests) + `flutter analyze` clean; admin `node --check` clean။ |
| သိထားရမည် | Admin reply ကို owner app သည် 30s polling / refresh / screen reopen ဖြင့် လက်ခံသည်; support reply အတွက် killed-app remote push မပါသေး (booking/payment push အောက်တွင် ပါသည်)။ |

---

## 16. Requirement အသစ် — Android FCM push notifications (app ပိတ်/kill ထားချိန်) (ပြီး)

| အပိုင်း | အကောင်အထည်ဖော်မှု |
| ------- | ------------------- |
| Server token API | `PushToken` collection + `POST /push/register` / `POST /push/unregister` (Bearer owner; expired/suspended လည်း သုံးနိုင်); device တစ်ခုပေါ် owner အသစ် login ဝင်ရင် token reassign; sign-out တွင် မိမိ token ဖျက်။ |
| FCM sender | `firebase-admin` + `services/push.ts`; `FIREBASE_SERVICE_ACCOUNT_BASE64` (သို့ JSON/path) မှ init; high-priority Android notification channel `soccer_updates`; best-effort (push fail ဖြစ်လည်း API မမှား); invalid token cleanup။ |
| Events | Online booking payment တင် (`pending_review`) → owner; customer cancel → owner; admin payment approve/reject → owner။ Messages/title များကို Burmese-first သတ်မှတ်ထား။ |
| Owner app | `firebase_core` + `firebase_messaging`; manual Firebase options (Gradle Google Services plugin မလို); unlock/sign-in ပြီး permission တောင်း + token register; sign-out မတိုင်မီ unregister; `onTokenRefresh`; foreground message ကို local notification (`showPush`) ဖြင့်ပြ; background/terminated notification ကို Android က auto ပြ; manifest default channel/icon meta-data။ |
| Tests | Server **95/95** (12 suites; push token register/reassign/unregister + booking/payment trigger tests) + lint/typecheck/build clean; Flutter **197/197** (API push register/unregister test အသစ်) + `flutter analyze` clean။ |
| သိထားရမည် | ဖုန်း power off သို့မဟုတ် internet မရှိချိန်တွင် notification မကျနိုင်ပါ (ပြန်ဖွင့်/online ရမှ FCM deliver လုပ်နိုင်သည် — guaranteed မဟုတ်)။ Google Play Services မပါသော device များတွင် FCM အလုပ်မလုပ်ပါ။ iOS အတွက် Apple Developer + APNs နောက်မှ လိုအပ်မည်။ |

---

## 17. Requirement အသစ် — မြန်မာ ဖုန်းနံပါတ်နှင့် Transaction Reference တင်းကြပ်စွာ စစ်ဆေးခြင်း (2026-12-24 အသစ်)

| အပိုင်း | အကောင်အထည်ဖော်မှု |
| ------- | ------------------- |
| Phone rule | ဖုန်းနံပါတ်အားလုံးကို တူညီသော မြန်မာ mobile format ဖြင့် စစ်သည် — နေရာလွတ်/`-`/`()` ဖယ်ပြီးနောက် `09xxxxxxxxx` / `959xxxxxxxxx` / `+959xxxxxxxxx` (prefix + ဂဏန်း ၉ လုံး) သာ လက်ခံသည်။ `123456`, `091234`, `0998765432a`, `+95998765432`, `08123456789` စသည် ငြင်းပယ်သည်; landline/နိုင်ငံခြားနံပါတ် မရ။ ဖုန်းနံပါတ် တကယ်ရှိမရှိ/မှန်ကန်မှုကို OTP/SMS/KBZPay API မပါဘဲ မစစ်နိုင်သေးပါ — format/length သာ စစ်သည်။ |
| Transaction ref rule | Online booking payment `transactionRef` သည် ဂဏန်းသာ ၁၅–၂၅ လုံး (`^\d{15,25}$`); စာလုံး/အကွာအဝေး/တို/ရှည် ငြင်းပယ်သည်။ Subscription billing `reference` သည် ယခင်အတိုင်း optional, max 100 (မပြောင်း)။ Duplicate transaction ref တားဆီးမှုကို မထည့်ထားပါ (အတည်ပြုမထားသောကြောင့်)။ |
| Server | Shared helpers `server/src/utils/phone.ts` (`compactPhone`, `isValidMyanmarPhone`) နှင့် `server/src/utils/paymentRef.ts` (`TRANSACTION_REF_PATTERN`, `isValidTransactionRef`); auth register/login, account `PATCH /me` + payment `senderPhone`, settings `ownerPhone`/`paymentAccountPhone`, booking create/update phone, sync push booking phone, public online booking customer phone/senderPhone/transactionRef, admin platform phone fields အားလုံးတွင် အသုံးပြုသည်။ Error message များ: `Use a valid Myanmar phone number (e.g. 09xxxxxxxxx)` / `Use a 15-25 digit transaction reference (numbers only)`. |
| Owner app | `lib/domain/validators/myanmar_phone.dart` (`compactMyanmarPhone`, `isValidMyanmarPhone`); `BookingValidator`, booking form, auth login/register, account edit dialog, Settings owner phone, Billing sender phone, Online booking payment account phone တို့တွင် အသုံးပြုပြီး my/en field error/inline error ပြသည်။ l10n `invalidPhone` / `ownerPhoneInvalid` / `phoneFormat` copy အသစ်; generated localizations update။ |
| Public web | `server/public/schedule.js` တွင် `isValidMyanmarPhone` + `isValidTransactionRef`; booking modal phone, payment senderPhone, transactionRef client-side စစ်ပြီး server ကလည်း ထပ်စစ်သည်; my/en error copy (`invalidPhone`, `invalidTransactionRef`) + placeholder; `index.html` cache-bust `schedule.js?v=6` (R2 upload error copy အပါ)။ |
| မပြောင်းလဲသောအရာ | Income/report logic (completed booking + paid cancelled online booking `paidAmount` သာ ဝင်ငွေ; approved online booking ကို completed မဖြစ်မချင်း မရေတွက်; rejected မှာ Booking/income မဖန်တီး) ကို user ညွှန်ကြားချက်အရ မထိပါ။ FCM killed/lock-screen notification issue ကို user က ခဏကျော်ထားသည်။ |
| Tests | Server **96/96** (12 suites; invalid phone/ref cases — register/login/account/settings/bookings/sync/public online booking + sender phone + transactionRef/admin platform phone/billing senderPhone) + lint/typecheck/build clean; Flutter **202/202** (shared phone validator + BookingValidator + account/settings/billing/online-booking settings widget invalid phone tests) + `flutter analyze` clean; `node --check server/public/schedule.js` clean။ |

---

## 18. Requirement အသစ် — Cloudflare R2 image storage (QR/slip) (2026-12-30 အသစ်)

| အပိုင်း | အကောင်အထည်ဖော်မှု |
| ------- | ------------------- |
| ရည်ရွယ်ချက် | Slip/QR image များကို MongoDB ထဲ base64 အဖြစ် မသိမ်းဘဲ Cloudflare R2 (S3-compatible) တွင် သိမ်း၍ https URL ကိုသာ DB ထဲ ထားသည်။ Owner အရေအတွက်/နှစ်များစွာ တိုးလာလည်း DB storage (M0 512MB) မြန်မပြည့်စေရန်။ |
| Server service | `server/src/services/imageStorage.ts`: `@aws-sdk/client-s3` (`region: auto`, `forcePathStyle`, checksum `WHEN_REQUIRED`); data URL PNG/JPEG/WebP (≤450KB bytes) → R2 `soccer/qr/<ownerId>/<uuid>.<ext>` / `soccer/slips/<ownerId>/<uuid>.<ext>`; https URL ကို အတိုင်းထား; R2 မသတ်မှတ်ရင် data URL fallback (dev/test); partial config → boot error; upload fail → `502 IMAGE_UPLOAD_FAILED` + DB မပြောင်း။ |
| Routes | `PATCH /settings` (`paymentQrImage`) နှင့် `POST /public/online-bookings/:id/payment` (`slipImage`) တွင် R2 upload ဖြင့် URL သိမ်း; `GET /health` တွင် `imageStorage: r2/inline/misconfigured`။ App/public page သည် URL ကို ပြီးသား support လုပ်ထားသဖြင့် app UI မပြောင်း၊ APK rebuild မလို။ |
| Public web | `schedule.js` တွင် `IMAGE_UPLOAD_FAILED` my/en copy; `index.html` `schedule.js?v=6`။ |
| Migration | `server/scripts/migrate-images-to-r2.ts` + `npm run db:migrate-images` — default dry-run; `--apply` မှသာ upload; `settings.paymentQrImage` နှင့် `onlinebookings.payment.slipImage` data URL များကိုသာ ရွှေ့; idempotent; backup + user အတည်ပြုချက်ပြီးမှ run ရန်။ |
| Env / setup | `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `R2_BUCKET_NAME`, `R2_PUBLIC_BASE_URL` (ငါးခုအတူတကွ); optional `R2_KEY_PREFIX`, `R2_ENDPOINT`။ လမ်းညွှန် — `release.md` §4.2.1, `launch-operator-checklist.md` §4.4, `device-testing.md` §17။ |
| Tests | Server **109/109** (13 suites; `test/imageStorage.test.ts` ၆ ခု — fake S3 HTTP server ဖြင့် QR/slip upload, fail 502, fallback, partial config, migration dry-run/apply/re-run) + lint/typecheck/build clean; Flutter **202/202** (မပြောင်း)။ |
| မပြောင်းလဲသောအရာ | Income/report logic, transaction ref duplicate blocking မထည့်ခြင်း, `senderName` English-only မဆွေးနွေးရသေးခြင်း အားလုံး ယခင်အတိုင်း။ |
