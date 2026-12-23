# ⚽ Soccer — ဘောလုံးကွင်း ဘွတ်ကင် & ဝင်ငွေ/ထွက်ငွေ စာရင်း

> **Status:** Release candidate v2.9 (Phase 0–10 + Requirements ၄–၁၀ + latest ၁–၃: multi-tenant SaaS, owner accounts, manual subscription billing with plan catalog, web admin panel with light/dark mode, per-owner public schedule, custom expense categories, app light/dark theme, booking default fee 15,000, payment senderName, owner custom payment months, one pending notice per transfer, owner delete reviewed payment history, report hides zero-expense categories, owner account name/phone edit, expiry-matched remaining plan months + admin edit months + editable plan catalog (months & fee), live Myanmar current-time display + current slot/booking highlight in app and public schedule, advance cancellation excluded from daily cancelled count/list with reusable slot, admin delete unused owner account (payments audit retained); production server live at `https://soccer-7do8.onrender.com`, signed APK/AAB built; real-device testing ကို direct APK ဖြင့် စမ်းနေဆဲ — Play Store upload ကို ခဏရပ်ထား; Atlas backup / legacy data decision ကျန်)
> **Last updated:** 2026-12-23 — Requirements ၄–၁၀ + latest ၁–၃ (custom expense categories, app theme System/Light/Dark, admin plan presets 1/3/6/12m + custom months, booking default 15,000 MMK, payment senderName, admin dark mode, owner custom payment months, one pending notice per transfer, owner delete reviewed payment history, report hides zero-expense categories, owner account name/phone edit, expiry-matched remaining plan months + admin edit months + editable plan catalog months/fee, current-time highlight, advance cancellation semantics, admin owner delete, new Soccer Field Ledger logo)။

**စမ်းသပ်ရန်လမ်းညွှန်:** `docs/device-testing.md` (real Android device အဆင့်ဆင့်) နှင့်
`docs/launch-operator-checklist.md` (သင် ကိုယ်တိုင်လုပ်ရမည့် Render/Atlas/legacy data အလုပ်များ)။

---

## 1. Project အကြောင်း (Overview)

ဘောလုံးကွင်း ပိုင်ရှင် **တစ်ဦးချင်းစီ** (တစ်ဦး = ကွင်း ၁ ကွင်း) အတွက် ဘွတ်ကင် စာရင်း၊ ပွဲအရေအတွက် နဲ့ ဝင်ငွေ/ထွက်ငွေကို **နေ့စဉ် / လစဉ် / နှစ်စဉ်** မှတ်တမ်းတင်ကြည့်ရှုနိုင်တဲ့ mobile application ဖြစ်ပါတယ်။ ယခု Phase 10 မှာ **multi-tenant SaaS** အဖြစ် ကွင်းပိုင်ရှင် အများအပြား အကောင့်ဖွင့်ပြီး သီးသန့် data နဲ့ သီးသန့် public schedule link သုံးနိုင်ပြီး၊ platform admin က web panel ကနေ အကောင့်/ငွေပေးချေမှု/ဈေးနှုန်း စီမံနိုင်ပါတယ်။

လက်ရှိ လုပ်နေတဲ့ နည်းလမ်းက ဘောလုံးလာကန်မယ့်သူတွေ အချိန်လာမေးတဲ့အခါ စာရင်းမှတ်ထားပြီး နေ့စဉ် ဘယ်နှပွဲကန်လဲ ရေတွက်နေရတာဖြစ်ပါတယ်။ ဒီ app က အဲဒီလုပ်ငန်းစဉ်ကို အစားထိုးပေးမှာပါ။

**အဓိက သတ်မှတ်ချက်:** တစ်ပွဲ = **၁ နာရီ** (ဥပမာ 6:00–7:00, 7:00–8:00)။

---

## 2. ရည်ရွယ်ချက် (Goals)

- [x] အချိန်မေးလာသူတွေရဲ့ **ဘွတ်ကင်** ကို စနစ်တကျ မှတ်တမ်းတင်နိုင်ရန်
- [ ] **နေ့စဉ် ကန်တဲ့ပွဲအရေအတွက်** ကို ချက်ချင်း သိရှိနိုင်ရန်
- [ ] **လစဉ် / နှစ်စဉ်** ပွဲအရေအတွက်၊ ဝင်ငွေ၊ ထွက်ငွေ (အမျိုးအစားအလိုက်) နဲ့ အသားတင် (net) ကို ကြည့်နိုင်ရန်
- [ ] လက်ရေးစာရင်း / notebook အစား တစ်နေရာတည်းမှာ သိမ်းဆည်းထားနိုင်ရန်
- [ ] Internet မရှိတဲ့အခါလည်း ဆက်သုံးနိုင်ရန်

---

## 3. Target User (အသုံးပြုမည့်သူ)

| User Type | ဘာအတွက် အသုံးပြုမလဲ |
| --------- | --------------------- |
| ကွင်းပိုင်ရှင် (Owner) — တစ်ဦးချင်းစီ | အကောင့်ဖွင့် (၇ ရက် trial) → ဘွတ်ကင်၊ ပွဲအရေအတွက်၊ ဝင်ငွေ/ထွက်ငွေ စာရင်း ထည့်သွင်း/ကြည့်ရှု၊ သီးသန့် public link |
| Platform Admin | Web admin panel မှ owner အကောင့်များ စီမံ၊ ငွေပေးချေမှု အတည်ပြု/ပယ်ချ၊ ဈေးနှုန်းနှင့် လွှဲငွေအချက်အလက် ပြင်ဆင် |
| Customer | Login မလို public schedule link (`/schedule/:publicId`) မှ အား/မအား + owner phone ကြည့်ရုံ |

> Owner တစ်ဦးစီမှာ account/data သီးသန့်ဖြစ်ပြီး app တစ်ခုတည်းကို သုံးသည်။ Device lock အတွက် ၆ လုံး PIN + recovery code + biometric ကို local မှာပဲ ထားသည်။

---

## 4. Core Features (MVP)

| #   | Feature | ဖော်ပြချက် | Priority |
| --- | ------- | ---------- | -------- |
| 1   | Booking စာရင်း | အသင်းနာမည်၊ ဖုန်း၊ ရက်၊ အချိန်၊ ကြာချိန်၊ ဈေးနှုန်း၊ ကြိုတင်ငွေ (optional) | Must |
| 2   | Booking ဖျက်သိမ်း | Cancel + deposit အမ်း/မအမ်း မှတ်တမ်း (no-show လည်း cancel) | Must |
| 3   | ပွဲပြီးစီး မှတ်ချက် | ကန်ပြီးတဲ့ booking ကို `completed` သတ်မှတ် (auto + manual) | Must |
| 4   | နေ့စဉ် ပွဲအရေအတွက် | ရွေးထားတဲ့ ရက်အတွက် အချိန်ဇယား + ကန်ပြီး/ကျန် ပွဲအရေအတွက် | Must |
| 5   | ဝင်ငွေ auto တွက် | `completed` booking ဈေးနှုန်း + `cancelled` booking ရဲ့ မအမ်း deposit ကနေ အလိုအလျောက် တွက်ချက်ခြင်း | Must |
| 6   | ထွက်ငွေ မှတ်တမ်း | မီးဖိုး၊ ရေဖိုး၊ ပြုပြင်ထိန်းသိမ်း၊ ဝန်ထမ်း၊ ဘောလုံးဖိုး | Must |
| 7   | လစဉ် report | ပွဲအရေအတွက်၊ စုစုပေါင်းဝင်ငွေ၊ ထွက်ငွေ (အမျိုးအစားအလိုက်)၊ အသားတင် | Must |
| 8   | နှစ်စဉ် report | တစ်နှစ်တာ အနှစ်ချုပ် (လအလိုက် breakdown ပါ) | Must |
| 9   | PIN + recovery + biometric | PIN ဝင်ရန်၊ recovery code နဲ့ ပြန်ထုတ်နိုင်၊ biometric unlock | Must |
| 10  | Offline + auto sync | Offline မှာ သုံးနိုင်၊ online ရလာတာနဲ့ အလိုအလျောက် sync | Must |
| 11  | မြန်မာ / English UI | ဘာသာစကား ၂ မျိုး ရွေးနိုင်ခြင်း | Must |
| 12  | Public schedule page | Customer တွေ login မလိုဘဲ `/schedule/:publicId` မှာ အား/မအား + owner phone ကြည့်ရုံ (owner တစ်ဦးစီ သီးသန့် link) | Must |
| 13  | Owner account | ဖုန်းနံပါတ် + စကားဝှက်နဲ့ register/login၊ ၇ ရက် free trial | Must |
| 14  | Subscription & billing | Manual transfer (KBZPay/WavePay/bank) → admin approve/reject → activate/extend (monthly 30d / yearly 365d) | Must |
| 15  | Read-only mode | Expired/suspended အကောင့်က data ကြည့်ရုံသာ၊ add/edit/sync push ပိတ် | Must |
| 16  | Web admin panel | `/admin` — owners list/search/activate/suspend/extend၊ payments approve/reject၊ pricing & payment info edit | Must |

### MVP မှာ မပါဝင်သေးတာ (Non-goals)

- Customer တွေ ကိုယ်တိုင် online ဘွတ်ကင် ဖန်တီး/ပြင်/cancel လုပ်ခြင်း (public page က view-only)
- Online payment လုပ်ခြင်း
- Customer account / customer online booking
- Automatic online payment gateway (manual transfer + admin approval သာ)
- ကွင်းအများအပြား (multi-field)
- Report PDF/Excel export (app ထဲမှာ ကြည့်ရုံပဲ)
- Email/SMS OTP (နောက်ပိုင်း ထည့်နိုင်)
- Deposit တစ်စိတ်တစ်ပိုင်း ပြန်အမ်းခြင်း

---

## 5. Business Rules (အနှစ်ချုပ်)

| ID    | Rule |
| ----- | ---- |
| BR-01 | တစ်ပွဲ = ၁ နာရီ။ Slot တွေ နာရီပြည့်မှ စတယ် (6:00–7:00, 7:00–8:00 ...)။ |
| BR-02 | တူညီတဲ့ ရက်/အချိန်မှာ active booking နှစ်ခု ထပ်မဖြစ်ရဘူး။ |
| BR-03 | Booking status: `booked` → `completed` သို့မဟုတ် `cancelled`။ ပွဲချိန် ကုန်ဆုံးပြီးရင် completed ဖြစ်မည် (manual ပြင်နိုင်သည်)။ မလာတဲ့ (no-show) booking ကို cancel လုပ်မည်။ |
| BR-04 | ဝင်ငွေ = **`completed` booking** ရဲ့ ဈေးနှုန်း + **`cancelled` booking ရဲ့ မအမ်း deposit**။ မကန်ရသေးတဲ့ (`booked`) နှင့် ပြန်အမ်း deposit တွေ မပါ။ |
| BR-05 | ဖျက်သိမ်း (`cancelled`) booking က ပွဲအရေအတွက်မှာ မပါ; မအမ်း deposit ရှိရင် ဝင်ငွေထဲ ပါသည်။ |
| BR-06 | ကြိုတင်ငွေ (deposit) က optional ဖြစ်ပြီး ဈေးနှုန်းထဲက တစ်စိတ်တစ်ပိုင်းသာ ဖြစ်တယ် (အပိုဝင်ငွေ မဟုတ်)။ |
| BR-07 | Cancel လုပ်ရင် deposit ကို အမ်း/မအမ်း မှတ်တမ်းတင်မည်။ |
| BR-08 | Deposit ပြန်အမ်းရင် ဝင်ငွေမထည့်; မအမ်းရင် ဝင်ငွေထည့်သည်။ ပြန်အမ်းတာကို expense အဖြစ် သီးသန့် မမှတ်ပါ။ |
| BR-09 | Deposit က ဈေးနှုန်းထက် မကျော်ရ။ ပြန်အမ်းတဲ့အခါ **အပြည့်အမ်း သို့မဟုတ် မအမ်း** ၂ မျိုးပဲ (တစ်စိတ်တစ်ပိုင်း မပံ့ပိုး)။ |
| BR-10 | ငွေကြေးက ကျပ် (MMK) ပဲ။ ပမာဏအားလုံး ကိန်းပြည့် (integer)။ |
| BR-11 | Report က Myanmar time (UTC+6:30) အတိုင်း နေ့/လ/နှစ် ခွဲမယ်။ |
| BR-12 | ထွက်ငွေ အမျိုးအစား: မီးဖိုး၊ ရေဖိုး၊ ပြုပြင်ထိန်းသိမ်း၊ ဝန်ထမ်း၊ ဘောလုံးဖိုး။ |
| BR-13 | အသားတင် (net) = စုစုပေါင်းဝင်ငွေ − စုစုပေါင်းထွက်ငွေ။ |
| BR-14 | Booking ဖျက်တာ = status ကို cancelled ပြောင်း (မှတ်တမ်း မဖျက်)။ |
| BR-15 | PIN နဲ့ recovery code ကို bcrypt hash လုပ်ပြီး **device မှာပဲ** သိမ်း (server မပို့)။ အကောင့် login က ဖုန်းနံပါတ် + စကားဝှက် (bcrypt) ဖြစ်သည်။ |
| BR-16 | Recovery code နဲ့ PIN ပြန်ထုတ်နိုင်၊ biometric (fingerprint/face) unlock ပံ့ပိုး။ Lockout ၅ ကြိမ် → 30s (device local)။ |
| BR-17 | Online ရလာတာနဲ့ auto sync လုပ်။ |
| BR-18 | UI ကို မြန်မာ/English ၂ ဘာသာ ရွေးနိုင်။ |
| BR-19 | Owner တစ်ဦး = data သီးသန့် (`ownerId`)။ တစ်ဦးရဲ့ booking/expense/settings/payment ကို အခြားသူ မမြင်ရ၊ မပြင်ရ။ |
| BR-20 | Register ပြီး ၇ ရက် free trial။ Plan = `trial` / `monthly` (30d) / `yearly` (365d)။ Admin approve/extend လုပ်ရင် လက်ရှိသက်တမ်းထက် ပိုသေးရင် ယနေ့ကနေ၊ မကုန်သေးရင် ကုန်မည့်ရက်ကနေ ဆက်တိုး။ |
| BR-27 | ပွဲအချိန်မရောက်သေးဘဲ cancel ရင် slot ကို free/ပြန်ဘွတ်ကင်လုပ်နိုင်အောင် ပြ; advance cancellation (cancel timestamp < start) ကို နေ့စဉ် cancelled စာရင်း/count မှ ဖယ်သည်; အချိန်ကျော်ပြီးမှ cancel (cancel timestamp ≥ start) ရင် cancelled tile + count/list ပြသည်။ Record ကို မဖျက်ပါ။ |
| BR-28 | Past slot အသစ်မှတ်တမ်းတင်ရင် "အချိန်ကျော်သွားပါပြီ" confirm ပြီးမှ `completed`/`cancelled` ၂ မျိုးသာ ခွင့်ပြုသည်။ |
| BR-21 | Expired/suspended = read-only (GET/read/sync pull ရ၊ POST/PATCH/DELETE/sync push ပိတ် → 403 `SUBSCRIPTION_EXPIRED`/`ACCOUNT_SUSPENDED`)။ |
| BR-22 | Payment amount ကို `PlatformSettings` ကနေ derive လုပ်၊ client ပို့တဲ့ amount ကို လက်မခံ။ Pricing မသတ်မှတ်သေးရင် `PRICING_NOT_SET`။ |
| BR-23 | Admin က payment approve/reject တစ်ခါပဲ လုပ်နိုင် (ထပ်လုပ်ရင် `PAYMENT_ALREADY_REVIEWED`)။ Reject က သက်တမ်း မပြောင်း။ |
| BR-24 | Owner က custom months (၁–၁၂၀) ရွေးနိုင်သည်; ကျသင့်ငွေ = 1-month plan price × months (server တွက်; app တွင် breakdown ပြ)။ Pending payment notice တစ်စောင်သာ ရှိနိုင်သည် (`PAYMENT_PENDING_EXISTS`)။ Reviewed payment ကို owner က history မှ ဖျက်နိုင်သည် (`deletedByOwnerAt`; admin audit ဆက်ရှိ)။ |
| BR-25 | Report လစဉ်/နှစ်စဉ်တွင် ထွက်ငွေရှိသော category များကိုသာ ပြသည်။ Owner က Settings → Account မှ name နှင့် login phone ကို `PATCH /account/me` ဖြင့် ပြင်နိုင်သည် (phone unique; `PHONE_TAKEN` 409)။ |
| BR-41 | App (Day view/Home) နှင့် public schedule တွင် လက်ရှိ Myanmar အချိန် (12h AM/PM) ပြပြီး လက်ရှိအချိန်ကျရောက်နေသော slot/booking ကို သီးသန့်အရောင်နှင့် `Now / ယခု` badge ဖြင့် highlight ပြသည် (app ticker 10s, public clock 15s; data 60s)။ Storage/API က 24h `HH:mm`။ |
| BR-42 | Admin က `Edit` modal မှ owner account ကို confirm နှစ်ဆင့်ဖြင့် delete လုပ်နိုင်သည် — owner + bookings/expenses/expenseCategories/settings hard delete; payments audit ဆက်ရှိ (`Deleted owner`); old token `401 UNAUTHORIZED`; login/public link မအလုပ်လုပ်။ |
| BR-26 | Admin owner card ရဲ့ active ဘေးက months badge သည် expiry မှ ယနေ့ (Myanmar date UTC+6:30၊ ၁ လ = ၃၀ ရက်) အထိ ကျန်လ/ရက် (`remainingMonths`, `remainingDays`, `remainingDaysTotal`) ကို ပြပြီး expiry နှင့် အမြဲကိုက်ညီသည် (Dec 23, 2026 → May 22, 2027 = `5 months`)။ `Edit` modal တွင် လပြောင်းရင် expiry ကို ယနေ့ကနေ auto-update လုပ်ပြီး expiry ပြောင်းရင် လ/badge preview auto-update ဖြစ်သည်။ Plan catalog တွင် ရှိပြီးသား plan ရဲ့ လနှင့် ကျသင့်ငွေကို `Edit` ဖြင့် ပြန်ပြင်နိုင်ပြီး ချက်ချင်း save ဖြစ်သည်။ |

---

## 6. Platform & Tech Stack

| အပိုင်း     | ရွေးချယ်မှု |
| ---------- | ----------- |
| Platform   | Mobile (Android / iOS) |
| Frontend   | Flutter |
| Backend    | Node.js |
| Database   | MongoDB Atlas |
| Local DB   | SQLite (offline storage) |
| Data entry | ကိုယ်တိုင် manual ထည့်သွင်း |
| UI Language | မြန်မာ + English (i18n) |

---

## 7. Architecture (အကြမ်း)

```
Flutter App (Mobile, owner တစ်ဦးချင်း)
 ├── SQLite (local)  ← offline မှာ ဒီမှာ ထည့်/ကြည့် (account profile + subscription cache ပါ)
 ├── Connectivity watcher → online ရလျှင် auto sync
 ├── Account (phone + password) → JWT ၆ လ + refresh
 ├── Device lock: PIN ၆ လုံး + recovery code + Biometric (local only)
 └── i18n (my / en)
        │  Authorization: Bearer <owner token>
        ▼
Node.js REST API (/api/v1)
 ├── /auth, /account, /settings, /bookings, /expenses, /reports, /sync  (owner-scoped)
 ├── /admin  (web panel + admin API, separate admin JWT role)
 └── /public (pricing info + per-owner schedule, no auth)
        │
        ▼
MongoDB Atlas (Cloud) — owners, settings, bookings, expenses, payments, platformSettings, revokedtokens
```

- **Offline-first:** အားလုံး local SQLite မှာ အရင်သိမ်း၊ နောက်မှ cloud ကို auto sync။
- **Multi-tenant:** Query/mutation အားလုံးကို JWT ထဲက `ownerId` နဲ့ ကန့်သတ်ထားသည်။ Cross-tenant id ခေါ်ရင် 404 / sync မှာ `FORBIDDEN`။
- **Subscription gate:** Sync push မလုပ်မီ `/account/me` ကနေ subscription state စစ်။ Expired/suspended ဆို read-only။
- **Admin panel:** `server/admin/` static assets (`/admin`), token ကို `sessionStorage` မှာ သိမ်း၊ CDN မသုံး (CSP-safe)။

---

## 8. Project Structure

```
soccer/
├── README.md
├── docs/
│   ├── requirements.md
│   ├── data-model.md
│   ├── security.md
│   ├── api.md
│   ├── ui-flow.md
│   └── implementation-plan.md
├── app/                     # Flutter (offline-first)
│   ├── lib/
│   │   ├── core/            # config, theme, router, l10n, utils
│   │   ├── data/            # drift SQLite, repositories
│   │   ├── domain/          # models, validators, rules
│   │   └── features/        # home, bookings
│   └── test/
└── server/                  # Node.js + TypeScript API
    ├── src/                 # config, db, models, routes, services, middleware
    ├── public/              # public schedule page assets (/schedule/:publicId)
    ├── admin/               # platform admin web panel assets (/admin)
    └── test/                # Jest + Supertest + in-memory Mongo
```

---

## 9. Documentation Plan

| Doc | အကြောင်းအရာ | Status |
| --- | ------------ | ------ |
| `README.md` | Project overview | ✅ ပြီး (v2.0) |
| `docs/requirements.md` | Feature & user stories (SaaS ပါ) | ✅ မူကြမ်း |
| `docs/data-model.md` | Database schema | ✅ မူကြမ်း |
| `docs/security.md` | Account auth, tenant isolation, device PIN/recovery, admin & public security | ✅ အတည်ပြုပြီး |
| `docs/api.md` | API endpoints | ✅ မူကြမ်း |
| `docs/ui-flow.md` | Screen & flow | ✅ မူကြမ်း |
| `docs/implementation-plan.md` | Build phases & estimates | ✅ မူကြမ်း |
| `docs/release.md` | Signing, deploy, monitoring, release notes | ✅ မူကြမ်း |

---

## 10. Roadmap (Milestones)

| Phase | ရည်မှန်းချက် | ကာလ |
| ----- | ------------ | ---- |
| Phase 0 | Foundation, Flutter + Node scaffold, CI | ✅ ပြီး (Atlas/CI run ကျန်) |
| Phase 1 | SQLite + bookings + day view + today dashboard | ✅ ပြီး |
| Phase 2 | ထွက်ငွေ စာရင်း/form + soft delete | ✅ ပြီး |
| Phase 3 | နေ့/လ/နှစ် report + net | ✅ ပြီး |
| Phase 4 | PIN + recovery + biometric + my/en i18n | ✅ code + tests (device run ကျန်) |
| Phase 5 | Backend API + auth (JWT, reports, soft delete) | ✅ code + tests (Atlas deploy ကျန်) |
| Phase 6 | Sync engine (outbox, push/pull, credential mirror, status UI) | ✅ code + tests |
| Phase 7 | Polish & QA (error/empty states, slot picker, i18n, edge cases) | ✅ code + tests (device QA ကျန်) |
| Phase 8 | Release prep (package id, signing, Docker, CI build, runbook) | 🟡 config + emulator QA ပြီး (real device/store/backup ကျန်) |
| Phase 9 | Public customer schedule (view-only, owner phone) | ✅ code + tests (public HTTPS deploy ကျန်) |
| Phase 10 | Multi-tenant SaaS: owner accounts, trial/subscription, manual payment + admin panel, read-only mode, per-owner schedule | ✅ code + tests (server 67 / app 161) |
| MVP   | Booking + completed/income + နေ့/လ/နှစ် report + ထွက်ငွေ + PIN recovery + biometric + offline auto sync + i18n | TBD |

---

## 11. Glossary (ဝေါဟာရ)

| Term | အဓိပ္ပာယ် |
| ---- | ---------- |
| Booking | ဘောလုံးကွင်း အချိန် ကြိုတင်မှာယူမှု (၁ နာရီ = ၁ ပွဲ) |
| Match | ကန်တဲ့ ဘောလုံးပွဲ တစ်ပွဲ |
| Slot | ၁ နာရီ အချိန်အပိုင်းအခြား |
| Booked | ဘွတ်ကင်ထားပြီး မကန်ရသေး |
| Completed | ကန်ပြီးစီး (ဝင်ငွေ တွက်ချက်မည်) |
| Cancelled | ဖျက်သိမ်းထား (report မပါ) |
| No-show | ဘွတ်ကင်ထားပေမယ့် မလာကန်တာ → cancel လုပ် |
| Deposit | ကြိုတင်ငွေ (optional) |
| Recovery code | PIN မေ့သောအခါ ပြန်ထုတ်ရန် ၁၂ လုံး ကုဒ် |
| Biometric | Fingerprint / Face unlock |
| Income | ကွင်းငှားရမ်းခ ဝင်ငွေ |
| Expense | ကွင်း လည်ပတ်စရိတ် / ထွက်ငွေ |
| Net | အသားတင် (Income − Expense) |
| Owner | ကွင်းပိုင်ရှင် account (ဖုန်း + စကားဝှက်) — တစ်ဦး = ကွင်း ၁ ကွင်း |
| PublicId | Owner တစ်ဦးစီရဲ့ ၁၀ လုံး hex slug — `/schedule/:publicId` |
| Subscription | Trial (၇ ရက်) / Monthly (၃၀ ရက်) / Yearly (၃၆၅ ရက်) |
| Manual payment | Owner ငွေလွှဲပြီး notice တင် → admin approve/reject |
| Read-only | Expired/suspended အကောင့် — data ကြည့်ရုံသာ၊ writes ပိတ် |
| Platform admin | `/admin` web panel ကိုင်တွယ်သူ |

---

## 12. Decisions (ဆုံးဖြတ်ပြီး)

- [x] No-show → cancel
- [x] Recovery code (၁၂ လုံး) + Biometric
- [x] Deposit — အပြည့်အမ်း/မအမ်း (တစ်စိတ်တစ်ပိုင်း မပံ့ပိုး)
- [x] Local DB — SQLite (encryption မသုံး)
- [x] API token — ၆ လ + auto refresh
- [x] Multi-tenant SaaS — owner account, ၇ ရက် trial, manual payment + admin approval, read-only expired/suspended, web admin panel, per-owner public link
- [x] Expense delete — soft delete (`deletedAt`)
- [x] Report export — မလို (app ထဲကြည့်ရုံ)
- [x] Cancel reason / chart / reminder — မလို

> ဆုံးဖြတ်ချက်အားလုံး ပြီးပါပြီ။ Implementation plan: `docs/implementation-plan.md`။

---

## 13. Development Setup (Phase 0)

### Prerequisites

- Flutter 3.50+ (installed)
- Node.js 20+ — this machine: v26.15.0, installed at `~/.local`
- MongoDB Atlas account

### Node PATH (this machine)

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Shell profile မှာ အမြဲထည့်ချင်ရင် `~/.zshrc` ကို ပြင်နိုင်သည်။

### Server

```bash
cd server
cp .env.example .env
# .env ထဲမှာ MONGODB_URI / JWT_SECRET / ADMIN_USERNAME / ADMIN_PASSWORD ဖြည့်ပါ
npm install
npm run dev
```

Web admin panel: `http://localhost:3000/admin` (dev default `admin` / `admin-dev-password`; production တွင် `ADMIN_PASSWORD` ≥ ၈ လုံး မဖြစ်မနေ)။

Health check:

```bash
curl http://localhost:3000/api/v1/health
```

### App

```bash
cd app
flutter pub get
flutter run
```

API base URL ပြောင်းရန်:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

Public schedule link (`AppConfig.publicScheduleUrlFor(publicId)`) က `API_BASE_URL` ရဲ့ origin ကို default သုံးပြီး owner ရဲ့ `publicId` ကို `/schedule/:publicId` အဖြစ် ထည့်သည်။ ကွဲချင်ရင်:

```bash
flutter run --dart-define=API_BASE_URL=https://api.example.com/api/v1 \
  --dart-define=PUBLIC_BASE_URL=https://example.com
```

### Public customer schedule

- Browser: `http://localhost:3000/schedule/<publicId>` (login/PIN မလို) — owner တစ်ဦးစီအတွက် သီးသန့် link; app Settings → Public page မှာ copy လုပ်နိုင်သည်
- JSON: `GET /api/v1/public/schedule/<publicId>?date=YYYY-MM-DD` — free/busy slots + `ownerPhone` + `fieldName`
- Platform pricing/payment info: `GET /api/v1/public/platform`
- Owner ဖုန်းနံပါတ်ကို app → Settings → **Public page** မှာ ထည့်ပြီး Save လုပ်ပါ (online ရင် server ကို auto sync; expired/suspended ဖြစ်ရင် read-only)
- Customer တွေ ရောက်နိုင်ဖို့ server ကို public HTTPS URL ပေါ် deploy လုပ်ရမည် (`docs/release.md`)

### SaaS account & billing flow (အနှစ်ချုပ်)

1. App ဖွင့်ရင် Welcome screen — **Create account** (သင့်နာမည်၊ ကွင်းအမည်၊ ဖုန်း၊ စကားဝှက် ≥ ၆ လုံး) သို့မဟုတ် **Sign in** လုပ်ပါ။ Register ပြီး ၇ ရက် free trial။
2. အကောင့်ချိတ်ပြီးရင် device PIN ၆ လုံး + recovery code (local only) သတ်မှတ်ပါ (ရှိပြီးသား device ဆို PIN unlock)။
3. Settings → **Subscription & billing** မှာ ဈေးနှုန်း၊ KBZPay/WavePay/ဘဏ် အချက်အလက် ကြည့်ပြီး လွှဲပြီးနောက် payment notice ပို့ပါ။
4. Admin က `/admin` → Payments မှာ စစ်ဆေးပြီး approve/reject လုပ်ပါ (approve = သက်တမ်းတိုး)။
5. သက်တမ်းကုန်/ပိတ်ထားရင် app က read-only — data ကြည့်ရုံသာ; renew/activate ရင် ပြန်သုံးနိုင်သည်။

### Checks

```bash
cd server
npm run lint
npm run typecheck
npm test
npm run build

cd ../app
flutter analyze
flutter test
```

### MongoDB Atlas

1. Free cluster တစ်ခု ဖန်တီး
2. Database Access → user ဖန်တီး
3. Network Access → ကိုယ့် IP ထည့်
4. Connect → Drivers → connection string ကို copy
5. `server/.env` ထဲ `MONGODB_URI` အနေနဲ့ ထည့်

> App package id က `com.soccerfieldledger.app` ဖြစ်ပြီး release signing အတွက် `app/android/key.properties` လိုအပ်သည် — `docs/release.md` ကြည့်ပါ။

> **UI/UX (blue/white):** App, admin panel, public schedule နှင့် privacy page များကို production-level modern blue/white design (primary `#2563EB`, light/dark mode) ဖြင့် ပြန်လုပ်ထားသည်။ Admin assets `?v=15`, schedule CSS `?v=4`, privacy CSS `?v=3`။
