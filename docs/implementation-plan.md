# Implementation Plan — ဘောလုံးကွင်း ဘွတ်ကင် & ဝင်ငွေ/ထွက်ငွေ စာရင်း

> **Status:** မူကြမ်း (Draft v0.7 — Phase 10 SaaS)
> **Last updated:** 2026-12-23
> **အခြေခံ docs:** `README.md`, `docs/requirements.md`, `docs/data-model.md`, `docs/security.md`, `docs/api.md`, `docs/ui-flow.md`
> **မှတ်ချက်:** ဒီ doc က အစီအစဉ်ပဲ ဖြစ်တယ်။ Code ကို သုံးစွဲသူ ခွင့်ပြုမှသာ ရေးမည်။

---

## 0. Progress

| Phase | Status |
| ----- | ------ |
| Phase 0 — Foundation | 🟡 Scaffold ပြီး၊ Atlas + CI run ကျန် |
| Phase 1 — Local core | ✅ drift SQLite + booking flow + day view |
| Phase 2 — Expenses | ✅ expense list/form + soft delete |
| Phase 3 — Reports | ✅ နေ့/လ/နှစ် report + tests (49 pass) |
| Phase 4 — PIN + i18n | ✅ PIN/setup/unlock/recovery/biometric + ARB `my`/`en` (71 tests) |
| Phase 5 — Backend API | ✅ auth/settings/bookings/expenses/reports + 32 tests |
| Phase 6 — Sync | ✅ outbox + push/pull (credential mirror ကို Phase 10 မှာ ဖယ်) |
| Phase 7 — Polish & QA | ✅ error/empty states, slot picker, i18n+edge tests (app 110 tests) |
| Phase 8 — Release | 🟡 package id/signing/Docker/CI + emulator sync QA ပြီး (real device/store/backup ကျန်) |
| Phase 9 — Public schedule | ✅ auth မလို `/schedule` web page + public API + owner phone sync |
| Phase 10 — Multi-tenant SaaS | ✅ owner accounts/trial, manual payment + admin panel, read-only mode, per-owner `/schedule/:publicId`, Requirements ၄–၁၀ + latest ၁–၃ (server 67 / app 161 tests) |

---

## 1. လုပ်ဆောင်မှု မူဝါဒ (Principles)

1. **Offline-first** — App ရဲ့ အဓိက data source က local SQLite။ Internet မရှိလည်း feature အားလုံး အလုပ်လုပ်ရမည်။
2. **Vertical slice** — တစ် phase ပြီးတိုင်း အသုံးပြုလို့ရတဲ့ အပိုင်းတစ်ခု ရရမည်။
3. **Docs က source of truth** — ကွဲလွဲရင် doc ကို အရင် update လုပ်၊ ပြီးမှ code။
4. **Test နဲ့အတူ** — phase တစ်ခုချင်းစီမှာ unit/integration test ပါရမည်။
5. **Tenant-scoped simplicity** — owner တစ်ဦးစီ data သီးသန့် (`ownerId`); roles ၂ မျိုးသာ (owner/admin)။

---

## 2. Tech Decisions (အကြံပြု ရွေးချယ်မှုများ)

> Phase 0 မစခင် အတည်ပြုနိုင်သည်။ ပြောင်းလည်း ရသည်။

| အပိုင်း | ရွေးချယ်မှု | အကြောင်းရင်း |
| ------- | ---------- | ------------- |
| Flutter state | Riverpod | Test လွယ်၊ async state ကို ကိုင်တွယ်လွယ် |
| Routing | go_router | Named route + deep link |
| Local DB | SQLite + **drift** | Type-safe query၊ migration လွယ် |
| HTTP | package:http + custom retry/refresh wrapper | ရိုးရှင်း၊ token refresh ကို ကိုယ်တိုင်ထိန်း |
| Secure storage | flutter_secure_storage | PIN hash/token သိမ်း |
| Biometric | local_auth | Fingerprint/Face |
| i18n | flutter_localizations + intl (ARB) | my/en |
| Backend | Node.js + TypeScript + Express | ရိုးရှင်း၊ ecosystem ကြီး |
| ODM | Mongoose | MongoDB schema |
| Validation | Zod | Request validation |
| Auth | JWT (၆ လ) + bcrypt/argon2 | PIN hash + token |
| Server test | Jest + Supertest + mongodb-memory-server | API integration |
| Flutter test | flutter_test + integration_test | Widget/flow |
| CI | GitHub Actions | Lint + test |
| Hosting | Render / Railway / Fly.io / VPS | Node API |
| DB | MongoDB Atlas (M0 စ) | Managed, backup |

> မှတ်ချက်: local DB ကို drift မသုံးချင်ရင် `sqflite` နဲ့ အစားထိုးနိုင်။

---

## 3. Repository Layout (ရည်မှန်း)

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
├── app/                     # Flutter
│   ├── lib/
│   │   ├── core/            # config, theme, i18n, utils
│   │   ├── data/            # SQLite, API client, sync
│   │   ├── domain/          # models, validators, report logic
│   │   └── features/        # auth, bookings, expenses, reports, settings
│   ├── test/
│   └── integration_test/
├── server/                  # Node.js + TypeScript
│   ├── src/
│   │   ├── config/
│   │   ├── middleware/      # auth, error, rate limit
│   │   ├── modules/         # auth, settings, bookings, expenses, reports, sync
│   │   ├── db/
│   │   └── utils/
│   └── test/
└── .github/workflows/       # CI (optional)
```

---

## 4. Build Order (ဘာကြောင့် ဒီအစီအစဉ်)

1. **Local core အရင်** — app ကို offline မှာ ချက်ချင်း အသုံးပြုနိုင်ရန်။ Backend နောက်မှ ဆောက်လည်း app မရပ်ဘူး။
2. **Reports ကို local မှာ တွက်** — offline မှာ လည်း မှန်ကန်ရမည်။
3. **PIN local အရင်၊ server auth နောက်မှ** — ပထမဆုံး ဖွင့်တဲ့အခါ offline ဖြစ်လည်း သုံးနိုင်ရမည်။
4. **Sync ကို နောက်ဆုံး** — local data model နဲ့ UI တည်ငြိမ်ပြီးမှ sync ချိတ်။

---

## 5. Phases & Tasks

### Phase 0 — Foundation (ခန့်မှန်း ၂–၃ ရက်)

**ရည်မှန်းချက်:** Project အခြေခံ၊ environment၊ CI အဆင်သင့်။

- [x] Git repo + `.gitignore` (env, build artifacts)
- [x] `app/` Flutter scaffold + API base URL config (native flavors နောက်မှ)
- [x] `server/` Node + TypeScript scaffold (lint, format)
- [ ] MongoDB Atlas cluster + DB user + network access — သင့် Atlas account လိုအပ်
- [x] Env config: server `.env.example`, app API base URL (dart-define)
- [x] CI workflow ရေးပြီး (GitHub push မှ run မည်)
- [x] README run instructions

**Done (local):** App blank screen run နိုင်၊ `/health` ပြနိုင်၊ server lint/typecheck/test/build pass၊ Flutter analyze/test pass။
**ကျန်:** Atlas cluster ဖန်တီးပြီး `MONGODB_URI` ထည့်ခြင်း + GitHub push ပြီး CI pass စစ်ခြင်း။

---

### Phase 1 — Local Core: SQLite + Bookings (ခန့်မှန်း ၆–၈ ရက်)

**ရည်မှန်းချက်:** Offline မှာ booking အပြည့်အစုံ သုံးနိုင်။

- [x] SQLite schema: `bookings`, `expenses`, `settings`, `sync_outbox` (drift)
- [x] Migration setup (version 1) + active-slot partial unique index
- [x] UUID generation + `syncStatus` local fields
- [x] Booking DAO: create / update / list by date / get by id
- [x] Overlap check (date + time range, status booked/completed)
- [x] Status lifecycle: booked → completed / cancelled
- [x] Auto-complete logic: endTime ကုန်ရင် completed (app open/sync ချိန်)
- [x] Booking form (validation: teamName, phone, date, time, price, deposit)
- [x] Day view + date picker + hourly slot list
- [x] Today dashboard (completed/booked/cancelled counts, income)
- [x] Outbox write (create/update) ကို transaction ထဲမှာ အတူရေး
- [x] Unit tests: overlap, validation, auto-complete, cancel/deposit, outbox

**Done:** Internet မလိုဘဲ booking ထည့်/ပြင်/cancel/complete လုပ်နိုင်၊ overlap မဖြစ်။
**မှတ်ချက်:** UI က လက်ရှိ ၁ နာရီ slot ပုံသေ (business rule)။ Report နဲ့ expense က Phase 2–3။
**စစ်ဆေးပြီး:** `flutter analyze` clean၊ `flutter test` 40 pass။ Real device run မလုပ်ရသေး။

---

### Phase 2 — Expenses + Soft Delete (ခန့်မှန်း ၃–၄ ရက်)

- [x] Expense DAO: create / update / soft delete
- [x] Category enum (၅ မျိုး)
- [x] `deletedAt` filter ကို query အားလုံးမှာ ထည့်
- [x] Expense list (month filter) + form
- [x] Delete confirm + soft delete
- [x] Validation: amount > 0
- [x] Tests: soft delete ပြီး report/list မှာ မပါ

**Done:** Expense စာရင်း ထည့်/ပြင်/ဖျက် (soft) လုပ်နိုင်။
**စစ်ဆေးပြီး:** `flutter analyze` clean၊ `flutter test` 40 pass (10 expense tests)။

---

### Phase 3 — Reports (ခန့်မှန်း ၄–၅ ရက်)

- [x] Daily summary: completed count, booked count, cancelled count, income
- [x] Monthly report: completed count, income, expense by category (၅ မျိုး), total expense, net
- [x] Yearly report: တစ်နှစ်တာ စုစုပေါင်း + လ ၁၂ လ breakdown
- [x] Date range ကို MMT (UTC+6:30) အတိုင်း တွက် (date string compare)
- [x] Soft-deleted expense မပါ
- [x] Report screens (tabs, month/year picker)
- [x] Unit tests: manual calculation နဲ့ တိုက်စစ်

**Done:** နေ့/လ/နှစ် report ကို offline မှာ မှန်ကန်စွာ ပြနိုင်။
**စစ်ဆေးပြီး:** `flutter analyze` clean၊ `flutter test` 49 pass (report tests ၇ ခု + widget tests ၃ ခု)။

---

### Phase 4 — PIN + Biometric + i18n (ခန့်မှန်း ၄–၅ ရက်) — ✅ code + tests

- [x] PIN setup (first launch) + bcrypt hash + secure storage (SQLite mirror ပါ)
- [x] PIN unlock + attempt limit (၅ ကြိမ် → 30s cooldown၊ ထပ်မှား → တိုး)
- [x] Biometric unlock + PIN fallback
- [x] Recovery code ၁၂ လုံး generate + hash (secure store + server provisioning အတွက် mirror)
- [x] Forgot PIN flow (offline: local hash verify)
- [x] Change PIN + recovery code အသစ် rotate
- [x] i18n: ARB (`app_my.arb` / `app_en.arb`) + language setting
- [x] MMK + date/time formatting (locale အလိုက်)
- [x] Tests: PIN flows, lockout, recovery, biometric toggle, language, auth screens

**အကောင်အထည်ဖော်မှု:**
- `settings` table schema v2 — `failedAttempts`, `lockUntil`.
- PIN/recovery hashes ကို Keychain/Keystore (`flutter_secure_storage`) မှာ အဓိကသိမ်း၊
  မရရင် SQLite mirror ကို fallback + Phase 5 server provisioning အတွက် အသုံးပြု။
- Lockout state ကို settings row မှာ persist (app restart လုပ်လည်း ဆက်ရှိ)။
- Android: `FlutterFragmentActivity`, `USE_BIOMETRIC`, minSdk 24; iOS: `NSFaceIDUsageDescription`.

**Done:** App lock/unlock/recovery အားလုံး offline မှာ အလုပ်လုပ်။

> **ကျန်:** တကယ့် device မှာ biometric prompt / Keychain / Keystore ကို လက်တွေ့စမ်းရန် လိုသေးသည်
> (emulator/Xcode setup မပြည့်စုံသေး)။
>
> **စစ်ဆေးပြီး:** `flutter analyze` errors/warnings မရှိ (style info ၂ ခုသာ)၊ `flutter test` 71 pass။

---

### Phase 5 — Backend API + Auth (ခန့်မှန်း ၆–၈ ရက်) — ✅ code + tests

- [x] Express + TypeScript + Mongoose setup
- [x] Error format + validation middleware (Zod)
- [x] `settings` singleton + first-run setup endpoint
- [x] Auth: login, refresh, recovery, change-pin, logout
- [x] Rate limit + JWT (၆ လ)
- [x] Bookings endpoints + overlap unique index
- [x] Expenses endpoints (soft delete)
- [x] Reports endpoints (daily/monthly/yearly)
- [x] Health endpoint
- [x] API tests (Supertest + in-memory Mongo)

**အကောင်အထည်ဖော်မှု:**
- Mongoose 9 / MongoDB driver 7.10 + Zod 4 (audit clean for production deps)။
- PIN/recovery = bcryptjs; wrong PIN ၅ ကြိမ် → 30s lockout (settings row မှာ persist)။
- JWT ၆ လ + `jti`; refresh/logout က token အဟောင်းကို revoke (TTL collection)။
- Setup ကို server မှာ settings မရှိမှသာ ခွင့်ပြု; `SETUP_TOKEN` ထည့်ထားရင် `x-setup-token` header လိုအပ်။
  Offline-first အတွက် client ရဲ့ bcrypt hashes ကို တိုက်ရိုက် လက်ခံ; online-first အတွက် raw PIN/recovery ကို server မှာ hash လုပ်။
- Booking overlap ကို time range နဲ့ စစ် + `{date,startTime}` partial unique index။
- `endTime` ကို `startTime + durationMinutes` ကနေ server မှာ derive။
- ကုန်ဆုံးသွားတဲ့ `booked` booking ကို list/get/report ဖတ်ချိန်မှာ `completed` auto ပြောင်း (Myanmar time)။
- Expense delete = soft delete; query/report အားလုံး `deletedAt: null`။
- Report ကို bookings + expenses ကနေ တွက်; yearly မှာ လ ၁၂ လ breakdown ပါ။

**စစ်ဆေးပြီး:** `npm run lint` / `npm run typecheck` / `npm run build` clean၊ `npm test` **32 pass**၊
`npm audit --omit=dev` — 0 vulnerabilities။

> Dev-only `npm audit` (19 moderate) က jest 29 → glob ကြောင့် ဖြစ်ပြီး production bundle မပါ။
> jest 30 upgrade ကို သီးသန့် maintenance အလုပ်အဖြစ် ချန်ထားသည် (လက်ရှိ test အားလုံး pass)။

> **Phase 10 update:** PIN/recovery/lockout ကို server မှ ဖယ်၍ device-local သာ; auth ကို owner phone/password + admin env creds ဖြစ်သည်။
>
> **ပြီး:** MongoDB Atlas cluster + `MONGODB_URI` ချိတ်ဆက်ပြီး (`npm run db:check`၊ 2026-12-15)၊ local server smoke test အောင်မြင်။ **ကျန်:** production deploy host။
> Test မှာ `mongodb-memory-server` သုံးထားသည်။

---

### Phase 6 — Sync Engine (ခန့်မှန်း ၆–၈ ရက်) — ✅ code + tests

- [x] Outbox: create/update/delete operations ကို local မှာ queue (`sync_outbox`)
- [x] Push: batch upload (100), idempotent (UUID), per-item results
- [x] Pull: `since` cursor + `hasMore`/`nextSince` paging
- [x] Auto trigger: app start + connectivity ပြောင်း + local write (1.5s debounce)
- [x] Retry + error state (network/auth/conflict) + manual "Sync now"
- [x] Conflict: last-write-wins (`updatedAt`) + server `data` ကို local မှာ အစားထိုး
- [x] Soft delete tombstone sync (`op: delete`, `deletedAt`)
- [x] Sync status UI (home banner + settings tile; pending/syncing/synced/offline/error)
- [x] Server expired-booking auto-complete (pull/get/report ဖတ်ချိန်)
- [x] Offline PIN/recovery change → credential outbox → `POST /auth/credentials` mirror (Phase 10 တွင် PIN/recovery ကို device-local ပြောင်း၍ ဖယ်ပြီး)
- [x] SyncState table (deviceId, lastSyncedAt, lastError) + migration v3
- [x] Scenario tests:
  - offline create → online push
  - offline edits collapse → newest change push
  - conflict → server copy applied
  - pull create + expense tombstone
  - credential hash mirror (raw secret မပါ)
  - retry/idempotent + setup → login fallback

**လက်ရှိ test:** server **42 pass / 6 suites** (sync 10), app **91 pass** (sync engine 7, API client 5, sync UI/controller 8)။
**ပြီး:** MongoDB Atlas + Android emulator နဲ့ sync စမ်းပြီး (အောက် Phase 8 emulator QA)။ **ကျန်:** real-device/iOS sync၊ CI/GitHub push။

**Done:** Internet ပြတ်တောင်း/ပြန်ရတဲ့အခါ data မပျောက်၊ မထပ်၊ မကွဲ။

---

### Phase 7 — Polish & QA (ခန့်မှန်း ၃–၅ ရက်) — ✅ code + tests

- [x] Empty states (home/day/expense) + loading indicators
- [x] Error states with retry (home, day view, expense list, reports)
- [x] Offline banner + sync indicator (Phase 6)
- [x] Form UX: ရှိပြီးသား slot တွေကို picker မှာ disable + `Taken` label + validate
- [x] Money fields digit-only၊ validation messages အားလုံး my/en
- [x] Performance: ၁ နှစ်စာ (၂၄၀ ပွဲ + ၁၂ ထွက်ငွေ) report < ၁ စက္ကန့် (automated test)
- [x] Accessibility: text scale 1.4× / ၃၂၀px width မှာ overflow မရှိ (booking tile ကို responsive ပြင်)
- [x] i18n parity test — `my`/`en` key အားလုံး တူ၊ ဗလာ translation မရှိ
- [x] Edge cases: လ/နှစ် ကူးချိန်၊ leap day (2028-02-29)၊ သန်းခေါင်ကူး အချိန်
- [ ] Manual QA matrix — device-specific rows ကျန် (အောက်တွင်)

**Manual QA matrix**

| # | Scenario | Automated | Device/Manual |
| - | -------- | --------- | ------------- |
| 1 | ပထမဆုံး PIN setup → recovery code → ပြန် unlock | ✅ | ✅ Android emulator (setup + server sync) |
| 2 | PIN ၅ ကြိမ်မှား → 30s lock → ပြန်ဝင် | ✅ | ⏳ |
| 3 | Biometric unlock (Fingerprint/Face) | – | ⏳ emulator မှာ biometric မရှိ |
| 4 | Booking create/edit/cancel + deposit refund | ✅ | ✅ emulator (create/cancel/refund)၊ edit save ⏳ |
| 5 | Expense create/edit/soft delete | ✅ | ✅ emulator (create + soft delete) |
| 6 | Offline booking → online auto push | ✅ | ✅ emulator (offline expense → auto push) |
| 7 | Offline expense delete → server tombstone | ✅ | ✅ emulator (`deletedAt` server မှာ စစ်) |
| 8 | Conflict (server newer) → server copy ပြ | ✅ | ⏳ |
| 9 | ရက်/လ/နှစ် report totals + ၅ category | ✅ | ✅ emulator (3 ပွဲ/75,000/7,000/68,000) |
| 10 | my ⇄ en switch (restart ပြီးလည်း မှတ်ထား) | ✅ | ✅ emulator (live switch) |
| 11 | Large font (system text scale) | ✅ (1.4×) | ⏳ |
| 12 | Dark/light contrast | – | ⏳ |
| 13 | လ/နှစ် ကူး၊ leap day data | ✅ | ⏳ |
| 14 | Airplane mode → ပြန် online → no duplicates | ✅ | ✅ emulator (airplane mode → reconnect auto sync) |

**လက်ရှိ test:** app **113 pass**၊ server **47 pass**။
**ကျန်:** real device (Keychain/Keystore, biometric) နဲ့ စမ်းရန်။

---

### Phase 8 — Testing & Release (ခန့်မှန်း ၅–၇ ရက်) — 🟡 signed build + production deploy ပြီး၊ real device/store/backup ကျန်

- [x] Full test suite pass (unit + integration + widget) — app 110 / server 42
- [x] Package identity: `com.soccerfieldledger.app`, display name “Soccer Field Ledger”
- [x] Android release signing config (`key.properties`, debug fallback for CI) — throwaway keystore နဲ့ verified
- [x] iOS bundle id ကို Android နှင့် ညှိ
- [x] App build config: APK/AAB commands documented (`docs/release.md`) + local APK/AAB build verified
- [x] Server deploy files: `Dockerfile`, `.dockerignore`, env/secrets guide
- [x] CI: server test + Docker build၊ app test + release APK build
- [x] Monitoring/backup/release-notes runbook (`docs/release.md`)
- [x] Android emulator QA (headless Pixel_8a) + Atlas + local server — booking/expense/soft-delete/offline sync/report/i18n
- [x] Atlas cluster + `MONGODB_URI` connection (`npm run db:check`)
- [ ] Real device testing (Android + iOS) — iOS အတွက် Xcode + simulator runtime လိုအပ်
- [ ] PIN recovery test (offline/online) on device
- [ ] Atlas backup/monitoring ဖွင့်
- [x] Server deploy (HTTPS, env secrets) — Render `https://soccer-7do8.onrender.com`; `/api/v1/health`, `/admin`, `/privacy`, `/schedule/:publicId` live (2026-12-21)
- [x] Release keystore + signed AAB/APK — `~/soccer-release.jks`, `app/android/key.properties` (git-ignored); signed builds with Render dart-defines
- [ ] Store upload — ခဏရပ်ထား (real device ကို signed APK direct install ဖြင့် အရင်စမ်းမည်; နောက်မှ Play Console account + listing/screenshots + AAB upload)

**Emulator QA ရလဒ် (2026-12-15, Android emulator + Node server `10.0.2.2:3000` + Atlas):**
- Setup → recovery code → unlock → `settings` collection server ရောက်; token refresh/login မှန်။
- Booking ၃ ပွဲ ဖန်တီး၊ တားထားတဲ့ slot picker မှာ disable (`19:00/21:00 · မအားပါ`); creator cancel + deposit refund toggle မှန်; income = completed booking သာ (cancelled ၂၀,၀၀၀ မပါ)။
- Expense ဖန်တီး + soft delete — local list/report မပါ၊ server document က `deletedAt` tombstone ဖြင့် ကျန်။
- Airplane mode: အော့ဖ်လိုင်း banner + local save; ပြန် online → auto push (server 2 expenses)၊ ထပ်မတင်ဘူး။
- Report: ၃ ပွဲ / ဝင်ငွေ 75,000 / ထွက်ငွေ 7,000 (deleted 12,000 မပါ) / net 68,000 / category ၅ မျိုး (0 ပါ)။
- Settings မှာ sync status/last synced/now button, my ⇄ en live switch။
- QA အတွင်း တွေ့ပြီး ပြင်ခဲ့သော bug ၂ ခု:
  1. `pinUpdatedAt`/`recoveryCodeCreatedAt` ကို local time (Z မပါ) ပို့လို့ server setup validation reject → `toUtc()` + test ထည့်။
  2. Auth gate ကနေ home သို့ ကူးချိန် root `ScaffoldMessenger` မှာ deactivated Scaffold ကျန်၍ SnackBar throw → auth screens ကို ကိုယ်ပိုင် `ScaffoldMessenger` ထဲ ထည့်။

**Done:** MVP ကို ကိုယ်တိုင် အသုံးပြုနိုင်တဲ့ အနေအထား။
အသေးစိတ်: `docs/release.md`။

---

### Phase 9 — Public Customer Schedule (view-only) (ခန့်မှန်း ၂–၃ ရက်) — ✅ code + tests

- [x] Server: `GET /api/v1/public/schedule?date=YYYY-MM-DD` (auth မလို၊ rate limit 120/min/IP) — `booked`/`completed` = busy၊ `cancelled` = free၊ past flag၊ `days` = ဒီနေ့ + နောက် ၇ ရက်
- [x] Server: `/schedule` public HTML/CSS/JS page — date chips, အား/မအား/ကုန်ဆုံး, my/en toggle, ၆၀ စက္ကန့် auto refresh, `tel:` call button
- [x] Public payload မှာ အသင်းနာမည်/booking ဖုန်း/ဈေးနှုန်း/deposit/note/report data လုံးဝ မပါ
- [x] Owner phone: server `settings.ownerPhone` + app SQLite migration v4 + `AppSettings.ownerPhone` + Settings screen field + public link copy
- [x] Offline-first sync: `settings` outbox row → SyncEngine `_pushSettings()` → `PATCH /settings`
- [x] Tests: server public endpoint (no auth, busy → free after cancel, past date, invalid date, owner phone, auth guard) — server 47 pass; app repository outbox + sync push + settings widget — app 113 pass
- [x] Docs: `docs/api.md` §8, `docs/ui-flow.md` §3.12, `docs/requirements.md` US-11 / FR-21–22 / BR-20–21
- [x] Dockerfile copies `public/` asset folder
- [x] Public HTTPS deploy (Render) → `https://soccer-7do8.onrender.com/schedule/:publicId` live; per-owner link verified
- [ ] (optional) Custom domain / QR code for sharing

**Security note:** public page/API က read-only ဖြစ်ပြီး ကွင်းပိုင်ရှင် ဖုန်းနံပါတ်နဲ့ free/busy interval ပဲ ပြသည်။ Customer က booking create/edit/cancel လုပ်လို့ မရ။


---

### Phase 10 — Multi-tenant SaaS (Owner accounts, Billing, Admin panel) (ခန့်မှန်း ၇–၁၀ ရက်) — ✅ code + tests

**ပန်းတိုင်:** Server တစ်ခုတည်း၊ app တစ်ခုတည်းနဲ့ ကွင်းပိုင်ရှင် အများအပြား သုံးနိုင်ပြီး manual payment/billing ကို web admin panel ကနေ စီမံနိုင်ရန်။

- [x] Server models: `Owner` (`_id` uuid, unique normalized phone, bcrypt passwordHash, ownerName, fieldName, unique 10-hex publicId, status active/suspended, plan trial/monthly/yearly, planExpiresAt); `Settings._id = ownerId` (PIN/lockout ဖယ်); `Booking`/`Expense.ownerId` + owner-scoped indexes; `Payment`; `PlatformSettings` singleton
- [x] Subscription helpers: `TRIAL_DAYS=7`, `MONTHLY_DAYS=30`, `YEARLY_DAYS=365`; `ownerAccess` (`active`/`expired`/`suspended`); `extendOwnerPlan` from `max(now, currentExpiry)`
- [x] Server auth: `POST /auth/register|login|refresh|logout`; `/account/me`, `GET/POST /account/payments`; JWT roles `owner`/`admin`; old `/auth/setup`, PIN login/recovery/change-pin/credentials, server lockout, `services/lockout.ts` ဖယ်
- [x] Write guard `requireActiveSubscription`: settings PATCH, bookings create/update/complete/cancel, expenses create/update/delete, sync push → 403 `SUBSCRIPTION_EXPIRED`/`ACCOUNT_SUSPENDED` with `{access, planExpiresAt}`; reads ဆက်
- [x] Tenant isolation: all queries/mutations filter JWT `ownerId`; cross-tenant id → 404; sync foreign id → `FORBIDDEN`; booking partial unique index `{ownerId,date,startTime}`
- [x] Payments: amount derived from platform pricing; `PRICING_NOT_SET` (409); admin approve (extend + mark approved) / reject; repeat review → `PAYMENT_ALREADY_REVIEWED` (409)
- [x] Admin API: `POST /admin/login|logout`, owners list/search/filter/page/get/patch/extend, payments list/approve/reject, platform-settings get/put; env `ADMIN_USERNAME`/`ADMIN_PASSWORD` (prod ≥ ၈ လုံး)
- [x] Admin web panel: `server/admin/index.html|admin.css|admin.js` — English UI, `/admin`, CSP-safe local assets, `sessionStorage` token `sfl.admin.token`
- [x] Public: `GET /public/platform`; `GET /public/schedule/:publicId`; `/schedule/:publicId` page (fieldName title, legacy `/schedule` still serves); `/` → `/admin`
- [x] Flutter: account gate (`needsAccount`) → register/login → PIN Setup/Recovery (local) → Home; legacy install → account gate → unlock; sign-out clears local data/outbox/syncState/profile + resets PIN/recovery/biometric/token
- [x] Flutter DB schema v5: settings profile columns (`accountPhone`, `ownerName`, `fieldName`, `publicId`, `subscriptionPlan`, `subscriptionExpiresAt`, `accessMode`); migration deletes old `credentials` outbox rows; `AppSettings.isReadOnly/isExpired/isSuspended/hasAccount`
- [x] Flutter sync: `SyncEngine.syncNow` fetch profile → active push settings/pending + pull; inactive → `restricted` skip; write-guard errors map to `restricted`; `SyncStatus.restricted`
- [x] Flutter UI: `BillingScreen` (`/billing`) plan/price/transfer info/payment form/history/pricing-not-set notice; Settings Account/Subscription/Billing/sign-out/public link; `ReadOnlyBanner` + FAB/edit/save/complete/cancel/delete/ownerPhone/day-free-slot taps/forms disabled; `AppConfig.publicScheduleUrlFor(publicId)`; ARB my/en keys
- [x] Tests: server auth/tenant/admin/sync/public/health suites **56 pass**; Flutter **129 pass** (account/auth/screens/sync engine/status/repository/API/12-hour formatters) — ယခု Requirements ၄–၇ ပြီးနောက် **server 61 / app 146 pass**
- [x] Docs: requirements/data-model/api/ui-flow/security/implementation-plan/release/README updated for Phase 10
- [x] Production public HTTPS deploy (Render `https://soccer-7do8.onrender.com`, per-owner links, `/admin` panel, `/privacy` page)
- [x] Emulator QA: owner register/login/PIN/recovery/home/settings/public link/billing/sign-out/relogin; admin approve/reject/extend/suspend/activate/read-only; airplane-mode offline booking → reconnect auto sync; 12-hour AM/PM display; bug fixes `6813744`
- [x] Release keystore + signed AAB/APK built (local `~/soccer-release.jks`, git-ignored `key.properties`)
- [ ] Real device QA for account flow, read-only banner, Billing, sign-out, biometric/Keystore, airplane-mode sync
- [ ] Store upload — ခဏရပ်ထား; real-device QA ကို direct APK ဖြင့် စမ်း (`docs/device-testing.md`); iOS build
- [ ] Atlas backup/monitoring; Render paid instance; legacy pre-SaaS data decision

### Requirements ၄–၇ — Custom categories, themes, plan catalog, default fee, senderName (✅ code + tests, emulator QA ပြီး)

- [x] Server: `ExpenseCategory` owner-scoped model + `/sync` collection `expenseCategories` (create/update/delete conflict + pull) + expense/report custom UUID support; `PlatformSettings.plans` catalog (`effectivePlans` fallback legacy) + admin PUT plans + payment plan validation/duration; `Payment.senderName` required + `durationMonths`; owner `planMonths` + `extendOwnerPlanMonths`; admin extend accepts plan id or durationMonths; approve uses payment duration
- [x] Flutter DB schema v6: `expense_categories` table; `settings.themeMode`, `settings.subscriptionMonths`; outbox entity `expense_category`; `ExpenseCategory` value-class + sync mapper; custom category create/validate/soft-delete repository + UI (expense form add dialog + Settings management) + dynamic report/tile labels
- [x] Flutter theme: Settings → Appearance (System/Light/Dark) → `themeModeProvider` → `MaterialApp(themeMode, darkTheme: AppTheme.dark)`; theme persists across sign out
- [x] Booking form default fee `15000` prefill for new bookings (editable; edit keeps actual price)
- [x] Billing: configured plan chips (duration label via `planDuration`), `senderName` required field (`paymentSenderNameField`), history shows senderName/duration; `ApiClient.submitPayment` sends senderName
- [x] Admin web: plan catalog editor (1/3/6/12 presets + custom months, duration/price rows, save `plans`); owners extend by configured plan or custom months; payment card shows Transfer account name + duration; light/dark toggle on login/topbar with CSS variables + localStorage + flash-free head script
- [x] Tests: server 61 pass / 9 suites; Flutter 146 pass (added custom category repo/report/sync, theme persistence, default fee, plans/senderName API, custom category sync); analyzer/lint/typecheck clean
- [x] Docs updated (requirements/api/data-model/ui-flow/security/release/device-testing/implementation-plan/README)
- [x] Emulator QA + signed APK rebuilt with Render dart-defines; production QA owner/data cleaned before deploy

### Requirements ၈ — Custom payment months, one pending notice, owner delete history (✅ code + tests)

- [x] Server: `monthlyUnitPrice(platformSettings)` (1-month plan price / legacy `monthlyPrice`); `POST /account/payments` accepts `plan: 'custom'` + `durationMonths` 1–120 → `custom-{N}m`, `amount = monthlyRate × N`; one pending notice per owner (route check + partial unique index `owner_pending_payment_unique`) → `409 PAYMENT_PENDING_EXISTS`; `Payment.deletedByOwnerAt`; owner GET filters deleted; `DELETE /account/payments/:id` reviewed-only → pending `409 PAYMENT_REVIEW_PENDING`, cross-tenant 404; admin list retains deleted marker
- [x] Flutter: `PlatformInfo.customMonthlyRate` / `priceForCustomMonths`; `SyncApi.submitPayment(durationMonths)` + `deletePayment`; Billing custom months chip + field + breakdown, pending banner/form lock, reviewed history delete confirm; ARB my/en keys; fake API guards
- [x] Admin web: plans help text mentions custom months rule; payment card shows "Deleted by owner" timestamp
- [x] Tests: server **62 pass / 9 suites**; Flutter **151 pass** (custom pricing, pending guard, pending delete rejection, owner delete + audit, breakdown UI, delete confirm)
- [x] Docs updated (requirements/api/data-model/ui-flow/release/device-testing/launch checklist/implementation-plan/README)

### Requirements ၁၀ — Cumulative plan months + admin month correction (✅ code + tests)

- [x] `effectivePlanMonths` + `extendOwnerPlanMonths` cumulative: 1 month extended twice → `planMonths = 2`; payment approve also cumulative
- [x] `setOwnerPlanMonths` + `POST /admin/owners/:id/plan-months` `{months:1–120, planExpiresAt?}`: direct expiry override; without expiry active shifts by `(new−old)×30d`; expired increase starts from now; trial/custom normalize; invalid 400
- [x] Admin owner card adds compact `Edit` button beside month badge → modal with months + expiry datetime + `Set expiry from today (months × 30 days)`; extend/save responses update card badge + expiry immediately (DOM replace before reload); admin assets cache-busted `?v=10`
- [x] Admin plan catalog rows show duration + price with `Edit`; Edit/Add modal sets months (1–120) + monthly fee/price and auto-saves via `PUT /admin/platform-settings`; Remove confirms and auto-saves; client + server reject duplicate duration (`400 VALIDATION_ERROR`); admin assets cache-busted `?v=11`
- [x] Owner app `_planLabel` shows cumulative months for monthly/yearly plans when `planMonths` > base
- [x] Expiry-matched admin badge: `remainingPlanDuration` (`remainingMonths` / `remainingDays` / `remainingDaysTotal` on `publicOwner`, Myanmar date UTC+6:30, 30-day months) — Dec 23, 2026 → May 22, 2027 = 5 months; owner card badge derives from expiry; Edit modal syncs months↔expiry with live preview; assets `?v=12`
- [x] Tests: server **64 pass / 9 suites** (cumulative extend + edit months + validation + remaining duration examples); app **157 pass** (settings cumulative months widget test)
- [x] Docs updated

### Requirements ၉ — Report category filter + account name/phone edit (✅ code + tests)

- [x] Report UI: monthly/yearly `ExpenseBreakdownList` filters to categories with `expenseFor > 0`; empty state `noExpenses`; deleted custom category with historical expenses still shown by name
- [x] Server: `PATCH /account/me` updates `ownerName` and normalized unique `phone` (1–100 name, 6–30 phone pattern; duplicate → `409 PHONE_TAKEN`; empty body → 400); current token remains valid
- [x] Flutter: `SyncApi.updateAccount`; `AuthController.updateAccount` saves updated profile locally; Settings → Account edit button opens name/login-phone dialog (`editAccountButton`, `editAccountNameField`, `editAccountPhoneField`, `saveAccountButton`), maps `PHONE_TAKEN`/network errors, success snackbar; ARB my/en keys
- [x] Tests: server **63 pass / 9 suites**; Flutter **156 pass** (report breakdown hides zero categories + empty state, API PATCH, settings edit dialog success + conflict)
- [x] Docs updated

### Latest ၁–၃ — Current-time highlight, advance cancellation, admin owner delete (✅ code + tests)

- [x] Server: `isReleasedCancellation` (cancelledAt < scheduled start, Myanmar wall clock; local wall-clock timestamp normalization) + `/reports/daily` excludes released cancellations from `bookings` array and `cancelledCount` (income keeps retained deposit); `GET /public/schedule/:publicId` adds `nowTime`; `DELETE /admin/owners/:id` cascades bookings/expenses/expenseCategories/settings + owner, retains Payments for audit; owner auth rejects deleted owner (`401 UNAUTHORIZED`)
- [x] App domain: `isReleasedCancellation`, `isOngoingAt`, `isOngoingBooking`; `bookingAtSlot` hides released cancellations and allows rebooking; `DayStats.fromBookings(now:)` excludes released cancellations; `cancelBooking`/`createPastBooking` store `cancelledAt` as true UTC; l10n `now`, `currentTime` (my/en)
- [x] App UI: Day view 10s ticker + current Myanmar time chip + today-slot/ongoing booking highlight + `Now` badge; Home ticker + current time + ongoing booking highlight; `BookingTile.isNow`; free slot highlight
- [x] Public web: current Myanmar clock (15s refresh), `is-now` highlight on current slot, legend `Now`, `nowFree`/`nowBusy`/`clockLabel` my+en, assets `?v=3`
- [x] Admin web: Edit modal danger zone `Delete account…` with two-step confirm + DELETE call/error/loading/refresh; deleted owner payments display `Deleted owner` + audit note, pending actions hidden; assets `?v=14`; new logo across app/admin/public
- [x] Tests: server **67 pass / 9 suites** (reports advance/late/rebook, public nowTime, admin delete cascade/audit/token rejection/404); Flutter **161 pass** (slot schedule/current-time/advance-cancel/domain + widget now badge + repository UTC)
- [x] Docs updated (requirements/api/data-model/ui-flow/device-testing/implementation-plan/release/README)

**မှတ်ချက်:** PIN/recovery/lockout သည် ယခု device-local သာ။ Owner phone/fieldName/publicId ကို `/account/me` ကနေ fetch; payment/pricing info ကို `/public/platform` ကနေ fetch။ Admin panel ကို server နဲ့အတူ static serve လုပ်သည် (`server/admin`, Dockerfile `COPY admin ./admin`)။ Storage/API times က 24-hour `HH:mm` ဖြစ်ပြီး UI အားလုံးမှာ 12-hour AM/PM ပြသည်။

---

---

## 6. Estimate Summary

| Phase | ခန့်မှန်း (ရက်) |
| ----- | --------------- |
| 0 — Foundation | ၂–၃ |
| 1 — Local core (bookings) | ၆–၈ |
| 2 — Expenses + soft delete | ၃–၄ |
| 3 — Reports | ၄–၅ |
| 4 — PIN + biometric + i18n | ၄–၅ |
| 5 — Backend API + auth | ၆–၈ |
| 6 — Sync | ၆–၈ |
| 7 — Polish & QA | ၃–၅ |
| 8 — Testing & release | ၅–၇ |
| 9 — Public schedule (view-only) | ၂–၃ |
| 10 — Multi-tenant SaaS + admin panel | ၇–၁၀ |
| **စုစုပေါင်း** | **၄၈–၆၆ ရက် (≈ ၁၀–၁၃ ပတ်)** |

> တစ်ဦးတည်း full-time လုပ်ရင် ခန့်မှန်း။ Part-time ဆိုရင် ပိုကြာမည်။ Estimate က အကြမ်းဖျဉ်းပဲ။

---

## 7. Data & Sync Flow (အနှစ်ချုပ်)

```
User action
   ▼
UI — read-only (expired/suspended) ဆို ပိတ်
   ▼
Local SQLite (ချက်ချင်း ရေး)
   ▼
Outbox ထဲ operation ထည့်
   ▼
Online ရှိ? ── မရှိ → စောင့် (pending)
   │ ရှိ
   ▼
GET /account/me → profile/access local မှာ သိမ်း
   ├── access != active → restricted (push/pull မလုပ်; ကြည့်ရုံသာ)
   ▼ active
Push (batch, ownerId + active subscription) → Server က apply
   ▼
Pull (since lastSync) → local ကို update
   ▼
Synced
```

- **Source of truth (UI):** local SQLite
- **Cloud:** backup + multi-device အနာဂတ်အတွက်
- **Reports:** local မှာ တွက် (offline အတွက်)
- **Auto-complete:** app open / sync မတိုင်မီ local မှာ status ပြောင်း
- **Tenant:** Server query အားလုံး JWT `ownerId`; sync conflict = LWW + `FORBIDDEN` for foreign ids
- **PIN/recovery:** device-local သာ — sync မလုပ်

---

## 8. Testing Plan

| အဆင့် | ဘာစစ်မလဲ |
| ----- | -------- |
| Unit (server) | validation, report aggregation, auth |
| Integration (server) | API + DB (in-memory), overlap 409, soft delete, tenant isolation, admin/payment/subscription guard |
| Unit (app) | validators, formatters, report logic, sync queue |
| Widget (app) | forms, reports, PIN/account screens, billing/read-only states |
| Integration (app) | booking → report flow, offline → sync |
| Manual | real device, offline/online, language, PIN recovery |

**Manual QA Matrix**

| Scenario | စစ်ရန် |
| -------- | ----- |
| Offline booking create | local save + pending badge |
| Online ပြန်ရ | auto sync + synced |
| Overlap | error ပြ |
| Cancel + deposit | refund state မှန် |
| No-show | cancel ပြီး report မပါ |
| Soft delete expense | list/report မပါ |
| Month/year boundary | report မှန် |
| PIN မေ့ | recovery code နဲ့ reset |
| Biometric | unlock + fallback |
| Language switch | UI အားလုံး ပြောင်း |
| Token expire | auto refresh |
| Register/Login | phone/password, ၇ ရက် trial, `PHONE_TAKEN`/`INVALID_CREDENTIALS` |
| Read-only (expired/suspended) | reads OK; writes 403; UI disabled; renew ပြီး ပြန်သုံး |
| Manual payment | pricing-not-set block; submit → admin approve/reject → expiry မှန် |
| Sign out | local data/PIN/token cleared; language stays |
| Public per-owner link | `/schedule/:publicId` only သက်ဆိုင်ရာ slots + owner phone |

---

## 9. Environments & Config

| အပိုင်း | လိုအပ်ချက် |
| ------ | ---------- |
| MongoDB Atlas | dev/prod cluster (သို့) dev = local Mongo |
| Server env | `MONGODB_URI`, `JWT_SECRET`, `PORT`, `ADMIN_USERNAME`, `ADMIN_PASSWORD` (prod ≥ ၈ လုံး), `TOKEN_TTL_DAYS=180`, `AUTH_RATE_LIMIT=30` |
| App config | API base URL (dev/prod) — dart-define |
| Secrets | repo ထဲ မထည့်၊ CI secrets |
| HTTPS | production မှာ မဖြစ်မနေ |
| Backup | Atlas backup ဖွင့် |

---

## 10. Risks & Mitigations

| Risk | သက်ရောက်မှု | ဖြေရှင်းနည်း |
| ---- | ----------- | ------------ |
| Offline sync conflict | data ကွဲ | single device + LWW + tombstone + tests |
| Auto-complete က no-show ကို မှားယူ | income မှား | owner cancel လုပ်နိုင်၊ completed → cancelled ပြင်နိုင် |
| Token ၆ လ ရှည် | ဖုန်းပျောက်ရင် အန္တရာယ် | HTTPS + secure storage + revoke + device lock |
| Local DB encryption မရှိ | data ဖတ်နိုင် | device lock၊ app PIN၊ root/jailbreak မလုပ် |
| Atlas/Internet ပြတ် | sync ရပ် | offline-first၊ outbox + retry |
| Slot ထပ် (race) | booking နှစ်ခု | local check + server unique partial index |
| Timezone မှား | report မှား | MMT fixed +6:30၊ date string သိမ်း |
| App uninstall | local data ပျက် | sync ကို အမြဲဖွင့်၊ ပထမ sync မပြီးမချင်း သတိပေး |
| Manual payment approve မှား | သက်တမ်း မမှန် | admin reviewNote + audit fields; approve/reject တစ်ခါပဲ (409) |
| Admin password ပေါ့ | platform takeover | prod ≥ ၈ လုံး random, rotate, rate limit, HTTPS |
| Cross-tenant data leak | data breach | ownerId scope + tests; cross-tenant 404 / `FORBIDDEN` |

---

## 11. Definition of Done (MVP)

- [ ] User story US-01 → US-15 အားလုံး ပြည့်မီ
- [ ] Offline မှာ အဓိက flow အားလုံး အလုပ်လုပ်
- [ ] Sync မှာ data မပျောက်/မထပ်
- [ ] PIN + recovery + biometric အလုပ်လုပ်
- [ ] မြန်မာ/English နှစ်ဘာသာ ပြည့်စုံ
- [ ] Report ကို manual တွက်ချက်နဲ့ တိုက်စစ်ပြီး
- [ ] Test suite pass
- [ ] Real device မှာ တည်ငြိမ်

---

## 12. Release Checklist

- [ ] Atlas prod cluster + backup
- [ ] Server deploy + HTTPS + env secrets
- [ ] Admin username/password env သတ်မှတ် + `/admin` login စမ်း
- [ ] Platform pricing/payment info admin panel မှ ထည့်
- [ ] Per-owner public link `/schedule/:publicId` စမ်း
- [ ] App signing (Android keystore / iOS)
- [ ] Version + build number
- [ ] Privacy/data note (local storage + cloud sync)
- [ ] Offline/online final test
- [ ] PIN recovery final test
- [ ] Backup/restore အခြေအနေ စစ်
- [ ] Expired/suspended read-only + renew flow စမ်း

---

## 13. Out of Scope / Future

- Email/SMS OTP
- Report export (PDF/Excel)
- Per-owner multi-field (ကွင်းအများအပြား)
- Automatic payment gateway integration
- Admin roles/permissions အများအပြား
- Password reset / OTP
- Reminder notification
- Charts
- Local DB encryption
- Multi-device concurrent use

---

## 14. Next Step

1. **Commit/push Phase 10** → GitHub Actions CI (server lint/typecheck/test/build + Docker; app analyze/test/apk) စစ်။
2. **Deploy server (public HTTPS):** Render/Railway/VPS ပေါ် Dockerfile နဲ့ တင်၊ `MONGODB_URI`/`JWT_SECRET`/`ADMIN_USERNAME`/`ADMIN_PASSWORD` ထည့် → `https://<host>/admin` နဲ့ `/schedule/:publicId` ရမည်။
3. **Admin setup:** `/admin` login → Pricing & payment info (monthly/yearly, KBZPay/WavePay/bank, instructions) ထည့်။
4. **App build:** `--dart-define=API_BASE_URL=https://<host>/api/v1` (optional `PUBLIC_BASE_URL`) ဖြင့် build။
5. **Keystore + real device QA:** release keystore ဖန်တီး၊ register/login → PIN setup → booking sync → billing submit → admin approve → expiry တိုး → sign out → login ပြန် → expired/suspended read-only စမ်း။
6. **Store:** AAB upload + iOS archive၊ release notes ထုတ်။

### Latest — Production-level blue/white UI/UX redesign (✅ code + tests)

- [x] Flutter `AppTheme` rewritten (blue/white light + navy dark; rounded 14–24 inputs/buttons/cards/dialogs; modern tabs/chips/segmented buttons/FAB/date picker/snackbars)
- [x] Shared widgets `AppGradientCard`, `AppIconBadge`, `AppSectionHeader`, `AppEmptyState` (`app/lib/core/widgets/design_system.dart`)
- [x] Home, Day view + booking tile/stats pills/status chip, expense list/tile, booking/expense forms, reports summary/breakdowns/monthly, billing, settings, auth screens (account/setup/unlock/splash/recovery/forgot PIN/PIN field), sync/error widgets modernized
- [x] Admin CSS `?v=15`, public schedule CSS `?v=4`, privacy CSS `?v=3`, `theme-color=#2563eb`; light/dark blue palette
- [x] Tests: Flutter 161 passed + analyze clean; server 67 passed + lint/typecheck; JS syntax check clean

### Latest — Myanmar phone + transaction reference validation (2026-12-24)

- [x] Server helpers `src/utils/phone.ts` (`compactPhone`, `isValidMyanmarPhone`; `09`/`959`/`+959` + 9 digits after stripping space/`-`/`(`/`)`) and `src/utils/paymentRef.ts` (`^\d{15,25}$`).
- [x] Server validation wired: auth register/login, account `PATCH /me` + payment `senderPhone`, settings `ownerPhone`/`paymentAccountPhone`, booking create/update phone, sync booking phone, public online-booking `phone`/`senderPhone`/`transactionRef`, admin `platform-settings` phone fields. Billing `reference` remains optional/max100; no duplicate-ref blocking; income/report logic untouched.
- [x] Server tests updated/added: invalid phone/ref rejected (register/login/account/settings/bookings/sync/public booking + senderPhone + transactionRef/admin platform phone/billing senderPhone) — **96/96** (12 suites), lint/typecheck/build clean.
- [x] App shared validator `lib/domain/validators/myanmar_phone.dart` + use in `BookingValidator`, booking form, login/register account screen, account edit dialog, Settings owner phone, Billing sender phone, Online booking payment account phone; my/en l10n copy + generated localizations.
- [x] App tests: `test/domain/myanmar_phone_test.dart`, BookingValidator, account screen, billing, online booking settings — **202/202**, `flutter analyze` clean.
- [x] Public web `server/public/schedule.js`: `isValidMyanmarPhone`/`isValidTransactionRef` at booking/payment submit + my/en error copy/placeholder; `server/public/index.html` `schedule.js?v=5`; `node --check` clean.
- [x] Docs updated: `api.md`, `data-model.md`, `requirements.md` §17, `device-testing.md` §16, `release.md`.
- [x] Commit `1ce9378` pushed → Render auto-deploy live verified (health 200, malformed login phone → 400 validation, public `schedule.js?v=5` with validators).
- [x] Signed APK/AAB rebuilt from `1ce9378` (AAB 70,688,215 / APK 72,285,974; cert unchanged; local copies + 72h mirror hash verified).
- [ ] Real-device validation (§16); FCM killed-app retest and senderName English-only remain deferred.

### Latest — Cloudflare R2 image storage (2026-12-30)

- [x] Server `src/services/imageStorage.ts` — Cloudflare R2 (S3-compatible) uploader via `@aws-sdk/client-s3`; QR/slip data URLs → `soccer/qr|slips/<ownerId>/<uuid>.<ext>`; https URL pass-through; inline fallback when R2 unset; partial env fails startup; upload failure `502 IMAGE_UPLOAD_FAILED`.
- [x] Routes: `PATCH /settings` uploads `paymentQrImage`; `POST /public/online-bookings/:id/payment` uploads `slipImage`; `GET /health` includes `imageStorage: r2|inline|misconfigured`.
- [x] Migration script `scripts/migrate-images-to-r2.ts` + `npm run db:migrate-images` (default dry-run; `--apply`; idempotent; `settings` + `onlinebookings` collections).
- [x] Public web: `IMAGE_UPLOAD_FAILED` my/en copy; `index.html` cache-bust `schedule.js?v=6`; `node --check server/public/schedule.js` clean.
- [x] Tests: `test/imageStorage.test.ts` ၆ ခု (fake local S3 HTTP server) — server **109/109** (13 suites), lint/typecheck/build clean; Flutter **202/202** (no app changes).
- [x] Docs: `release.md` (§4.2.1 R2 setup + migration), `launch-operator-checklist.md` (§4.4), `api.md`, `data-model.md`, `device-testing.md` (§17), `requirements.md` (§18), `security.md`.
- [x] Commit `c70e776` pushed to `main` → Render auto-deploy live verified (`/api/v1/health` 200 `db: connected` + `imageStorage: inline`; `/schedule/:publicId` → `schedule.js?v=6`; `/api/v1/public/platform` 200).
- [ ] Render env `R2_*` (user) → health `imageStorage: r2` verify → backup → dry-run → user confirm → `db:migrate-images -- --apply`.
- [ ] Real-device QA: QR/slip uploads show R2 URLs and images still render (`device-testing.md` §17).
