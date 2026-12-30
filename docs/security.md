# Security — Account, Device Lock, Tenant & Admin

> **Status:** အတည်ပြုပြီး (Accepted v1.4 — Phase 10 multi-tenant SaaS)
> **Last updated:** 2026-12-30

---

## 1. လိုအပ်ချက်

- Owner အကောင့်ကို **ဖုန်းနံပါတ် + စကားဝှက်** (register/login) နဲ့ ကာကွယ်
- Owner တစ်ဦးစီရဲ့ data ကို **tenant အလိုက် သီးသန့်** ထား
- Device ကို **၆ လုံး PIN + recovery code + biometric** နဲ့ ကာကွယ် — ဒါတွေက **device local သာ**၊ server ကို လုံးဝ မပို့
- PIN မေ့သွားရင် data မပျက်ဘဲ recovery code နဲ့ ပြန်ထုတ်နိုင်
- Expired/suspended အကောင့်ကို **read-only** လုပ်ထား (server write guard + app UI guard)
- Platform admin ကို separate credentials + role နဲ့ ကာကွယ်
- Public schedule link က login မလိုဘဲ **သက်ဆိုင်ရာ owner တစ်ဦးရဲ့** free/busy + owner phone ပဲ ပြ

---

## 2. Account Auth (Server)

| အချက် | လုပ်ဆောင်ချက် |
| ------ | ------------- |
| Identifier | ဖုန်းနံပါတ် (normalize — space/`-`/`()` ဖြုတ်)၊ unique |
| Password | ≥ ၆ လုံး (max ၁၀၀)၊ **bcrypt** hash (`BCRYPT_ROUNDS`, default 10) — plain text လုံးဝ မသိမ်း |
| Token | JWT, role `owner`, `sub = ownerId`, `jti` ပါ၊ သက်တမ်း **၆ လ** (`TOKEN_TTL_DAYS=180`) |
| Refresh | `POST /auth/refresh` — token အဟောင်း `jti` ကို `revokedtokens` မှာ revoke၊ အသစ်ထုတ် |
| Logout | `POST /auth/logout` — token revoke |
| Revoked store | `revokedtokens` collection (`jti`, `expiresAt` TTL) |
| Rate limit | `/api/v1/auth/*` = ၁ မိနစ်လျှင် ၃၀ request |
| Storage (app) | Token ကို device secure storage (Keychain/Keystore) |

- Register လုပ်ရင် ၇ ရက် free trial (`plan = trial`, `planExpiresAt = now + 7d`)။
- Login က expired/suspended အကောင့်ကိုလည်း ခွင့်ပြုသည် — ဒါပေမယ့် write အားလုံးကို server က 403 ပြန်သည်။
- Password reset / OTP မရှိသေးပါ (Out of scope)။ Password မေ့ရင် admin ကို ဆက်သွယ်ရမည်။

---

## 3. Device Lock (PIN + Recovery + Biometric) — Local Only

| အချက် | လုပ်ဆောင်ချက် |
| ------ | ------------- |
| PIN | ၆ လုံး; **bcrypt** hash + salt |
| Device storage | Keychain (iOS) / Keystore (Android) + SQLite mirror fallback |
| Server | PIN/recovery hash **မသိမ်း၊ မပို့** (old `/auth/setup`, `/auth/credentials`, `/auth/recovery`, `/auth/change-pin`, PIN login ဖျက်ပြီး) |
| Recovery code | ၁၂ လုံး random; setup မှာ တစ်ခါပဲ ပြ; bcrypt hash device မှာပဲ သိမ်း |
| Lockout | ၅ ကြိမ်မှား → 30s cooldown၊ ထပ်မှား (10, 15…) ရင် 30s × level; `failedAttempts`/`lockUntil` ကို device SQLite မှာ persist |
| Forgot PIN | recovery code ကို device မှာ verify (offline လည်းရ) → PIN အသစ် → recovery code အသစ် rotate |
| Biometric | fingerprint/face — device-local convenience; fail ရင် PIN fallback; recovery မဟုတ် |
| Auto-wipe | မလုပ်ရ (data ပျက်နိုင်) |

**Auto-lock flow**

1. App ဖွင့် → account မရှိသေးရင် Welcome/Account gate (register/login) အရင်။
2. Account ရပြီး PIN မရှိသေးရင် PIN Setup → Recovery Code Display → Home။
3. PIN ရှိပြီးသားဆို launch တိုင်း PIN/Biometric unlock → Home။
4. **Sign out** → local bookings/expenses/outbox/sync state/account profile/PIN/recovery/biometric/token အားလုံး ဖျက်; language သာ ကျန်။
5. Legacy install (PIN/local data ရှိပြီး account မရှိ) → Account gate အရင်၊ account ချိတ်ပြီး local data ကို sync တင်။

---

## 4. Multi-tenant Isolation

| အချက် | လုပ်ဆောင်ချက် |
| ------ | ------------- |
| Scope | Owner endpoints အားလုံး JWT `sub` (`ownerId`) နဲ့ filter |
| Models | `Booking.ownerId`, `Expense.ownerId` required; `Settings._id = ownerId`; `Payment.ownerId` |
| Unique slot | `{ownerId, date, startTime}` partial unique index — owner တစ်ဦးအတွင်းသာ slot မထပ် |
| Cross-tenant id | `GET/PATCH/complete/cancel` မှာ အခြား owner record → `404 NOT_FOUND` (ရှိ/မရှိ မပေါ်စေ) |
| Sync | `POST /sync/push` item ရဲ့ id က အခြား owner ပိုင်ဆိုင်ရင် `FORBIDDEN`; pull က ကိုယ့် data ပဲ |
| Body ownerId | Client ပို့တဲ့ `ownerId` ကို လက်မခံ — server က token ကနေ ထည့် |
| Public | `/public/schedule/:publicId` — ထို owner ရဲ့ free/busy + ownerPhone + fieldName ပဲ; team/phone/price/deposit/note/report မပါ |

---

## 5. Subscription & Write Guard

- `ownerAccess(owner)` = `suspended` (status suspended) | `expired` (`planExpiresAt <= now`) | `active`။
- `requireActiveSubscription` ကို write route အားလုံးမှာ ခံသည် — settings PATCH, bookings create/update/complete/cancel, expenses create/update/delete, sync push။
- Block ရင် `403` — `ACCOUNT_SUSPENDED` သို့ `SUBSCRIPTION_EXPIRED`; body မှာ `{ access, planExpiresAt }` ပါ။
- Reads (bookings/expenses/reports/settings GET, sync pull, account/me, account/payments) က ဆက်ရနိုင်သည် — owner က data ကြည့်ရုံသာ။
- Payment submit (`POST /account/payments`) ကို write guard မခံ — expired/suspended owner လည်း renew ရန် notice တင်နိုင်သည်။
- Plan: trial ၇ ရက်; monthly ၃၀ ရက်; yearly ၃၆၅ ရက်; extend/approve က `max(now, currentExpiry)` ကနေ တွက်။
- Payment amount ကို `platformSettings` ကနေ server derive; client amount ကို လက်မခံ။ Pricing ၀ ဆို `409 PRICING_NOT_SET`။
- Admin review တစ်ခါပဲ — ထပ်ရင် `409 PAYMENT_ALREADY_REVIEWED`။ Reject က expiry မပြောင်း။

---

## 6. Platform Admin

| အချက် | လုပ်ဆောင်ချက် |
| ------ | ------------- |
| Credentials | env `ADMIN_USERNAME` (default `admin`) / `ADMIN_PASSWORD` |
| Production | `ADMIN_PASSWORD` ≥ ၈ လုံး မဖြစ်မနေ (မရှိရင် server က admin login ကို ငြင်း/မတက်) |
| Dev/test | `ADMIN_PASSWORD` မထားရင် `admin-dev-password` fallback |
| Login | `POST /api/v1/admin/login` — timing-safe compare, rate limit 30/min; JWT role `admin`, `sub = 'admin'` |
| Token storage | Web panel က `sessionStorage` key `sfl.admin.token` (tab ပိတ်ရင် ပျောက်); `Authorization: Bearer` |
| Logout | `POST /api/v1/admin/logout` — revoke |
| Role separation | Owner token နဲ့ `/admin/*` မဝင်နိုင်; admin token နဲ့ owner API မဝင်နိုင် (`401 UNAUTHORIZED`) |
| Web assets | `server/admin/` static — CDN/external script မသုံး, CSP-safe, self-hosted JS/CSS |
| Capabilities | owners list/search/filter/paginate/inspect, activate/suspend, extend 30/365d; payments list/filter/approve/reject + reviewNote; platform pricing/payment info edit |

> `ADMIN_PASSWORD` ကို git/.env.example ထဲ မထည့်ပါ (`.env` git-ignored, 0600)။ Production မှာ ရှည်လျားသော random password သုံးပြီး rotate လုပ်ပါ။

---

## 7. Public Surface

- `GET /api/v1/public/platform` — pricing + KBZPay/WavePay/bank transfer info (secrets/timestamps မပါ)။
- `GET /api/v1/public/schedule/:publicId?date=` — free/busy slots + `ownerPhone` + `fieldName`; team name, booking phone, price, deposit, note, report လုံးဝ မပါ။
- `GET /schedule/:publicId` — static HTML/CSS/JS customer page; my/en toggle; ၆၀ စက္ကန့် auto refresh; `tel:` call button။
- `GET /admin` — platform admin panel; `/admin-assets/*` static။ `/` → `/admin` redirect။
- Public rate limit = ၁၂၀/min/IP။ Public API က read-only သာ — booking create/edit/cancel လုပ်လို့ မရ။

---

## 8. Local Data

| အချက် | ဆုံးဖြတ်ချက် |
| ------ | ------------ |
| Local DB | SQLite (schema v6) |
| Encryption | **မသုံး** |
| သိမ်း | bookings, expenses, custom expense categories, sync outbox/state, settings (language, themeMode, ownerPhone, account profile/subscription cache, accessMode), PIN/recovery hashes, lockout fields, biometric flag |
| ကာကွယ်မှု | Device lock (PIN/pattern/biometric) + app PIN + secure storage (token/PIN hashes) |
| Sign out | local data + credentials ဖျက် |

> Encryption မသုံးတာမို့ device ကို root/jailbreak လုပ်ထားရင် local data ကို ဖတ်နိုင်သည်။ ကိုယ်ပိုင်ဖုန်းအတွက် လက်ခံနိုင်တဲ့ အနေအထားအဖြစ် သတ်မှတ်။

---

## 9. ထပ်ဆောင်း လုံခြုံရေး

- API ကို HTTPS ပဲ သုံး; production တွင် `trust proxy` ဖွင့်။
- Helmet (CSP) + CORS; production မှာ `upgrade-insecure-requests` ပါ။
- `JWT_SECRET` ≥ ၃၂ လုံး; rotate လုပ်ရင် token အားလုံး သက်တမ်းကုန်။
- Auth/admin login rate limit (server ဘက်မှာပါ); bcrypt rounds 10။
- Token ကို secure storage မှာ သိမ်း; sign out ချိန် server logout + local clear။
- Sync token က ၆ လ ရှည်တာမို့ ဖုန်းပျောက်ရင် device lock + server revoke (logout/refresh) ကို အသုံးပြုပါ။
- Backup မလုပ်ရင် ဖုန်းပျက်ရင် data ပျက် — cloud sync ကို အမြဲဖွင့်ထားရန်။
- Atlas credentials, `JWT_SECRET`, `ADMIN_PASSWORD`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` ကို git/chat/log မှာ မပေါ်စေရ။
- **Cloudflare R2 (slip/QR images):** R2 API token ကို bucket တစ်ခုတည်းအတွက် Object Read & Write သာ scope လုပ်ပါ; bucket listing မဖွင့်ပါနှင့်။ Object key တွင် random UUID ပါသော်လည်း public bucket URL ရသူ ကြည့်နိုင်သဖြင့် slip URL များကို အများသို့ မမျှဝေရ။ Upload မအောင်မြင်ရင် `502 IMAGE_UPLOAD_FAILED` ပြန်ပြီး DB မပြောင်းပါ; R2 env တစ်ပိုင်းတစ်စပ်ရှိရင် server boot မတက်ပါ။

---

## 10. Decisions (အတည်ပြု)

| ရက်စွဲ | ဆုံးဖြတ်ချက် |
| ------ | ------------ |
| 2026-12-13 | PIN + recovery + biometric ကို device lock အဖြစ် သုံး |
| 2026-12-13 | Recovery code (၁၂ လုံး) သုံး |
| 2026-12-13 | Token သက်တမ်း ၆ လ + auto refresh |
| 2026-12-13 | Local DB = SQLite၊ encryption မသုံး |
| 2026-12-14 | PIN/recovery hash = bcrypt၊ PIN ပြောင်း/reset တိုင်း recovery code အသစ် rotate |
| 2026-12-14 | JWT ကို `jti` ပါတဲ့ token အဖြစ် ထုတ်၊ refresh/logout ချိန် အဟောင်း revoke (TTL list) |
| 2026-12-14 | Device PIN lockout (၅ ကြိမ် → 30s × level) ကို settings row မှာ persist |
| 2026-12-16 | Public schedule page — login မလို view-only၊ free/busy + owner phone သာ ပြ |
| 2026-12-20 | **Phase 10:** Owner auth = phone + password (bcrypt) + JWT role `owner`; PIN/recovery/lockout server မှ ဖယ်၍ device-local သာ |
| 2026-12-20 | Multi-tenant: `ownerId` scope အားလုံး; cross-tenant 404; sync `FORBIDDEN` |
| 2026-12-20 | Expired/suspended = read-only; write guard `403 SUBSCRIPTION_EXPIRED`/`ACCOUNT_SUSPENDED`; reads ဆက် |
| 2026-12-20 | Payment amount = server-derived from `platformSettings`; pricing ၀ → `PRICING_NOT_SET`; admin review တစ်ခါပဲ |
| 2026-12-20 | Admin = env credentials + JWT role `admin`; static `/admin` panel; token in `sessionStorage` |
| 2026-12-30 | Slip/QR images = Cloudflare R2 (https URL in DB); R2 keys env-only; legacy base64 migrated only after backup + confirmation |
| 2026-12-20 | Public schedule per owner `/schedule/:publicId`; platform info `/api/v1/public/platform` |
