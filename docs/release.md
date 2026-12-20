# Release Guide — Soccer Field Ledger

> **Status:** Draft v0.3 (Phase 10 SaaS — owner accounts, admin panel, per-owner public links)
> **Last updated:** 2026-12-20

Phase 8 (Testing & Release) အတွက် build / signing / deploy / monitoring လမ်းညွှန်။
Real device QA နဲ့ Atlas cluster ဖန်တီးခြင်းကို ဤစာရွက်နဲ့အတူ လုပ်ရမည်။

---

## 1. Release Identity

| Item | Value |
| ---- | ----- |
| Android applicationId | `com.soccerfieldledger.app` |
| iOS bundle identifier | `com.soccerfieldledger.app` |
| Display name | Soccer Field Ledger |
| App version | `pubspec.yaml` → `version: 1.0.0+1` (name+build) |

Bundle id ကို store တင်ပြီးနောက် ပြောင်း၍ မရပါ။ Android `namespace` နှင့်
Kotlin package (`android/app/src/main/kotlin/com/soccerfieldledger/app/`) ကို
applicationId နှင့် တွဲထားသည် — ပြောင်းလျှင် သုံးခုလုံး ပြောင်းရမည်။

### Version bump

```bash
cd app
# 1.0.1+2 ကဲ့သို့ name+build နှစ်ခုလုံး တင်ပါ (build ကို store upload တိုင်း +1)
# ပြီးလျှင်:
flutter build appbundle --release
```

---

## 2. Android Signing

Keystore ကို **တစ်ကြိမ်သာ** ဖန်တီးပြီး လုံခြုံစွာ backup လုပ်ပါ။ ပျောက်လျှင်
Play Store မှာ app အသစ်အနေနဲ့သာ တင်နိုင်မည်။

```bash
keytool -genkey -v -keystore ~/soccer-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias soccer
```

`app/android/key.properties.example` ကို `app/android/key.properties` အဖြစ်
copy ပြီး ဖြည့်ပါ (ဤဖိုင် နှင့် `*.jks` ကို git က မှတ်ထားပြီး ignore လုပ်ထားသည်)။

```properties
storePassword=...
keyPassword=...
keyAlias=soccer
storeFile=/Users/you/soccer-release.jks
```

`key.properties` မရှိလျှင် release build က debug key သုံးမည် — CI နှင့် local
dry run အတွက်သာ။ **Debug-signed build ကို store မတင်ရ။**

Build:

```bash
cd app
flutter build appbundle --release   # Play Store (AAB)
flutter build apk --release         # direct install / testing
flutter build apk --split-per-abi   # ABI အလိုက် APK သေးသေး
```

Output: `app/build/app/outputs/bundle/release/app-release.aab`

လိုအပ်ချက်: Android SDK **cmdline-tools** (Flutter က AAB ထဲမှာ debug symbols
ကျန်မကျန် စစ်ရန် `apkanalyzer` ကို ရှာသည်)။ မရှိလျှင် build ပြီးသော်လည်း
`failed to strip debug symbols` သတိပေးချက် ထွက်မည်။ `flutter doctor --android-licenses`
ဖြင့် license လက်ခံပါ။

---

## 3. iOS Signing

1. Xcode → `app/ios/Runner.xcworkspace` ဖွင့်။
2. Runner target → Signing & Capabilities → Team ရွေး၊ *Automatically manage signing* ဖွင့်။
3. Bundle Identifier `com.soccerfieldledger.app` ကို Apple Developer / App Store Connect မှာ မှတ်ပုံတင်ပါ။
4. `flutter build ipa --release` (archive) သို့မဟုတ် Xcode → Product → Archive။

Biometric (Face ID) အတွက် `Info.plist` မှာ `NSFaceIDUsageDescription` လိုအပ်နိုင်သည် —
device စမ်းချိန် crash/refusal ဖြစ်လျှင် ထည့်ပါ။

---

## 4. Server Deploy

### 4.1 MongoDB Atlas

1. Free/hobby cluster ဖန်တီး (region: Singapore ကဲ့သို့ မြန်မာနှင့် နီးသော region)။
2. Database user (read/write) ဖန်တီး။
3. Network Access → server host ၏ IP (သို့) `0.0.0.0/0` (ကာလတို စမ်းသပ်ရုံ)။
4. Connection string ကို `MONGODB_URI` အဖြစ် သိမ်း။ DB name `soccer` ထည့်ပါ။

### 4.2 Environment

`server/.env.example` ကို အခြေခံပြီး host ၏ secret manager မှာ ထည့်ပါ:

| Var | လိုအပ်ချက် |
| --- | --------- |
| `NODE_ENV` | `production` |
| `MONGODB_URI` | Atlas connection string |
| `JWT_SECRET` | ≥ ၃၂ လုံး random (မရှိလျှင် server က မတက်) |
| `ADMIN_USERNAME` | Admin panel username (default `admin`) |
| `ADMIN_PASSWORD` | Admin panel password — **production တွင် ≥ ၈ လုံး မဖြစ်မနေ** (မထားရင် admin login မရ) |
| `TOKEN_TTL_DAYS` | `180` (၆ လ) |
| `BCRYPT_ROUNDS` | `10` |
| `AUTH_RATE_LIMIT` | `30` (တစ်မိနစ်) |

`JWT_SECRET`, `ADMIN_PASSWORD` နှင့် Atlas URI ကို git/.env.example ထဲ မထည့်ပါ (`.env` git-ignored, 0600)။ `JWT_SECRET` ပြောင်းလျှင် လက်ရှိ owner/admin token အားလုံး သက်တမ်းကုန်မည်။ Dev/test တွင် `ADMIN_PASSWORD` မထားရင် `admin-dev-password` fallback ရသည် — production မသုံးရ။

### 4.3 Docker

```bash
cd server
docker build -t soccer-server .
docker run --rm -p 3000:3000 --env-file .env soccer-server
```

Render/Railway တွင် repo root ကို `server/` အဖြစ် သတ်မှတ်ပြီး Dockerfile ကို
အသုံးပြုနိုင်သည်။ TLS ကို platform က terminate လုပ်သည် (`trust proxy` ကို
production တွင် ဖွင့်ထားပြီး)။

### 4.4 Smoke test

```bash
curl -s https://<host>/api/v1/health
# {"ok":true,"db":"connected", ...}
curl -sI https://<host>/admin | head -n 1
# HTTP/2 200 — platform admin panel
curl -s https://<host>/api/v1/public/platform
curl -sI https://<host>/privacy | head -n 1
# HTTP/2 200 — privacy policy (Play Store listing URL: https://<host>/privacy)
```

ပြီးလျှင် app ထဲမှာ Create account (၇ ရက် trial) → PIN setup → booking sync → Billing notice စမ်းပါ။
Admin panel (`/admin`) မှာ owner ကို ရှာ၍ payment approve လုပ်ပြီး expiry တိုးကြောင်း စစ်ပါ။

### 4.5 Public schedule page (per-owner)

```bash
# publicId ကို owner profile (/account/me) သို့ admin owners list ကနေ ရနိုင်သည်
curl -s "https://<host>/api/v1/public/schedule/<publicId>" | head -c 400
curl -sI "https://<host>/schedule/<publicId>" | head -n 1
# HTTP/2 200 — login မလို customer page
```

- `https://<host>/schedule/<publicId>` ကို သက်ဆိုင်ရာ owner က customer တွေဆီ share လုပ်နိုင်သည် (HTTPS ဖြစ်ရမည်)။ Owner တစ်ဦးစီရဲ့ link သီးသန့်ဖြစ်ပြီး app **Settings → Public page** မှာ copy လုပ်နိုင်သည်။
- App settings ရဲ့ **Public page** မှာ owner phone ထည့်ပြီး Save → sync ဖြစ်ကြောင်း စစ်ပါ (expired/suspended ဆို save disable)။
- ဖုန်းနံပါတ် မထည့်ထားရင် page မှာ "ဖုန်းနံပါတ် မထည့်ရသေးပါ" ပြမည်။
- App build မှာ `--dart-define=API_BASE_URL=https://<host>/api/v1` သုံးပါ။ Link ကို သီးခြား domain နဲ့ ပြချင်ရင် `--dart-define=PUBLIC_BASE_URL=https://<public-host>` ထည့်ပါ။
- Docker image ထဲမှာ `public/` နဲ့ `admin/` folder နှစ်ခုလုံး ပါဖို့ Dockerfile က copy လုပ်ထားသည် — deploy ပြီး `/schedule/<publicId>` နဲ့ `/admin` 200 ပြန်မလား စစ်ပါ။

### 4.6 Admin panel & billing setup

1. `https://<host>/admin` → login (`ADMIN_USERNAME`/`ADMIN_PASSWORD`)။ Token ကို `sessionStorage` မှာသာ သိမ်းသည်။
2. **Pricing & payment info** → monthlyPrice, yearlyPrice, KBZPay/WavePay/bank အချက်အလက်, instructions ထည့် → Save။ မထည့်သေးရင် owner app က `PRICING_NOT_SET` ပြပြီး submit ပိတ်ထားမည်။
3. **Owners** → register လုပ်ထားတဲ့ owner ကို ရှာ → suspend/activate စမ်း; extend 30d/365d စမ်း။
4. **Payments** → owner app ကနေ လွှဲပြီး notice တင် → Approve (expiry တိုး) / Reject (reviewNote) စမ်း။ Approved/rejected ကို ထပ်လုပ်ရင် 409 error ပြ။
5. Expired/suspended owner အကောင့်နဲ့ app ဝင်ကြည့် → read-only banner၊ writes disable၊ server 403 စစ်။ Renew → admin approve → app refresh → ပြန်သုံးနိုင်ကြောင်း စစ်။

---

## 5. CI

`.github/workflows/ci.yml`:

- **server** — `npm ci` → lint → typecheck → build → test (memory Mongo) → `docker build`
- **app** — `flutter pub get` → analyze → test → `flutter build apk --release`

CI တွင် keystore မရှိသောကြောင့် AAB သည် debug-signed ဖြစ်သည် (config စစ်ရုံ)။
GitHub remote (`thantzinlinn013/soccer`) သို့ push ပြီး CI run များကို စစ်နိုင်သည် (Phase 0–9 commit `de83382` CI passed)။
Phase 10 တွင် server tests 54 / app tests 122 ဖြစ်သည်။

---

## 6. Monitoring & Backup

- **Health:** `GET /api/v1/health` — uptime checker (UptimeRobot/Better Stack) နှင့် ၅ မိနစ်တစ်ကြိမ်။
- **Logs:** platform log drain; `[api] failed to start` နှင့် 5xx ကို alert။
- **Atlas backup:** cluster → Backup → automated backup ဖွင့်၊ retention သတ်မှတ်။
  လစဉ် restore ကို staging cluster သို့ စမ်းပါ။
- **Secrets:** ပြောင်းလဲမှုကို မှတ်တမ်းတင်ပါ; token revoke လိုအပ်လျှင် `JWT_SECRET` rotate။

---

## 7. Store Listing (draft)

**Title:** Soccer Field Ledger

**Short description (EN, ≤80 chars):**
Book matches, track income and expenses for one soccer field — offline first.

**Short description (MY):**
ဘောလုံးကွင်း တစ်ကွင်းအတွက် ဘွတ်ကင်၊ ဝင်ငွေ/ထွက်ငွေ စာရင်း — offline သုံးနိုင်။

**Full description (EN):**
Soccer Field Ledger is a simple, offline-first ledger for a single soccer-field
owner. Record one-hour match bookings, mark them completed or cancelled, and see
daily, monthly, and yearly match counts, income, expenses by category, and net
balance. PIN + recovery code + biometric unlock keep the ledger private, and
changes sync automatically when the phone is online.

**Full description (MY):**
Soccer Field Ledger သည် ဘောလုံးကွင်း တစ်ကွင်းတည်း ပိုင်ဆိုင်သူအတွက် ရိုးရှင်းပြီး
offline-first စာရင်းအင်းအက်ပ် ဖြစ်သည်။ တစ်နာရီစာ ပွဲဘွတ်ကင်များ မှတ်တမ်းတင်ပြီး
ပြီးစီး/ဖျက်သိမ်း သတ်မှတ်နိုင်ကာ နေ့စဉ်၊ လစဉ်၊ နှစ်စဉ် ပွဲအရေအတွက်၊ ဝင်ငွေ၊
အမျိုးအစားလိုက် ထွက်ငွေ နှင့် အသားတင်ကို ကြည့်နိုင်သည်။ PIN၊ recovery code နှင့်
biometric ဖြင့် ကာကွယ်ထားပြီး အင်တာနက်ရှိချိန် အလိုအလျောက် sync လုပ်သည်။

**Category:** Business / Productivity
**Data safety:** No ads, no analytics SDK; data stays on-device (SQLite) and in
the owner's private MongoDB Atlas database.
**Screenshots:** home dashboard, day schedule, booking form, expense list, monthly
report, settings (my + en).

---

## 8. Release Notes Template

```markdown
## Soccer Field Ledger v1.0.0 (build 1)

### အသစ်
- ဘွတ်ကင်၊ ဝင်ငွေ/ထွက်ငွေ၊ နေ့/လ/နှစ် report
- Owner account (phone + password)၊ ၇ ရက် free trial
- Subscription & billing — manual transfer notice + admin approve/reject
- PIN + recovery code + biometric (device lock)
- Offline-first + auto sync
- Per-owner public schedule link (`/schedule/:publicId`)
- Read-only mode for expired/suspended accounts

### ပြင်ဆင်မှု
-

### သိထားရမည်
- တစ်ကွင်း၊ တစ်ပွဲ = ၁ နာရီ
- Report export မရှိ (app ထဲကြည့်ရန်)
- သက်တမ်းတိုးခြင်းက manual payment — admin approve ပြီးမှ active
- PIN/recovery code က device မှာပဲ — server မပို့
```

---

## 9. Phase 8 Checklist

| Item | Status |
| ---- | ------ |
| Package id / display name | ✅ `com.soccerfieldledger.app` |
| Android release signing config | ✅ `key.properties` (throwaway keystore နဲ့ စမ်းပြီး၊ ဖျက်ထား) |
| iOS bundle id | ✅ |
| CI: test + release build + Docker | ✅ config (push မရှိသေး) |
| Server deploy files | ✅ `Dockerfile`, `.dockerignore`, `.env.example` |
| Full test suite | ✅ app 122 / server 54 |
| Local release build | ✅ APK 64.1MB / AAB 63.2MB (debug-signed, id `com.soccerfieldledger.app` စစ်ပြီး) |
| Android emulator QA (booking/expense/soft-delete/report/i18n) | ✅ headless Pixel_8a + local server + Atlas (2026-12-15) |
| Offline → online sync | ✅ emulator (airplane mode → reconnect auto push) |
| Real device QA (Android + iOS) | ⏳ device လိုအပ် (iOS အတွက် Xcode + simulator runtime) |
| PIN recovery on device | ⏳ |
| Atlas cluster + connection | ✅ `npm run db:check` → `soccer` DB connected |
| Atlas backup/monitoring | ⏳ ဖွင့်ရန် |
| Store upload / release notes | ⏳ signing key + store account လိုအပ် |
| Phase 10: multi-tenant SaaS (owner accounts, billing, admin panel, read-only, per-owner schedule) | ✅ code + tests (server 54 / app 122) |
| Phase 10: production deploy + admin pricing + public HTTPS per-owner link | ⏳ |
| Phase 10: real device QA (register/login, billing, read-only, sign-out, PIN local) | ⏳ |
