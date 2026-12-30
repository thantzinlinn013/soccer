# Release Guide — Soccer Field Ledger

> **Status:** Release candidate v0.9 — Phase 0–10 + Requirements ၄–၁၀ + ၁–၃ + blue/white UI/UX redesign + online booking/MMQR (Phase 1–3 live) + owner Delete/auto-delete/10-minute hold/notices/phone notification (`c9c4e9b`) + Admin User Management stats + paid/trial filter (`dacea45`) + **Location-based pricing** (`0856e92`; live on Render verified; signed APK/AAB rebuilt) + **Admin contact links + Owner ↔ Admin support chat** (`8f1ba0c`; live on Render verified; signed APK/AAB rebuilt) + **Android FCM push notifications** (`cc2f525`; Render code live verified; `FIREBASE_SERVICE_ACCOUNT_BASE64` env var ထည့်ရန် ကျန်; signed APK/AAB rebuilt) + **Myanmar phone + 15–25 digit transaction-ref validation** (`1ce9378`; Render live verified; signed APK/AAB rebuilt & mirror verified) + **Cloudflare R2 image storage** (`c70e776`; Render env + legacy image migration ကျန်; app rebuild မလို) + Phase 4 pending; production server live on Render; signed APK ဖြင့် real-device testing (Play Store upload ကို ခဏရပ်ထား); ကျန်ရှိ: R2 env + migration, new build real-device QA, Atlas backup/monitoring, legacy data decision
> **Last updated:** 2026-12-30
>
> **Related guides:** `docs/device-testing.md` (real Android device အဆင့်ဆင့် စမ်းသပ်ရန်) နှင့်
> `docs/launch-operator-checklist.md` (Render/Atlas/admin password/legacy data လုပ်ငန်းစဉ်)။

Phase 8 (Testing & Release) အတွက် build / signing / deploy / monitoring လမ်းညွှန်။
Real device QA နဲ့ Atlas cluster ဖန်တီးခြင်းကို ဤစာရွက်နဲ့အတူ လုပ်ရမည်။

### Current production deployment

| Item | Value |
| ---- | ----- |
| Server URL | `https://soccer-7do8.onrender.com` |
| Health check | `GET /api/v1/health` → `{"ok":true,"db":"connected","imageStorage":"r2"}` (R2 env မထည့်သေးရင် `"inline"`) |
| Admin panel | `https://soccer-7do8.onrender.com/admin` |
| Public schedule | `https://soccer-7do8.onrender.com/schedule/:publicId` |
| Privacy policy | `https://soccer-7do8.onrender.com/privacy` (Play Store listing URL) |
| Platform info API | `GET /api/v1/public/platform` |
| Render config | Root Directory `server`, Runtime Docker, Health check `/api/v1/health` |
| Render env (names only) | `NODE_ENV=production`, `MONGODB_URI`, `JWT_SECRET`, `ADMIN_USERNAME`, `ADMIN_PASSWORD`, `FIREBASE_SERVICE_ACCOUNT_BASE64`, `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `R2_BUCKET_NAME`, `R2_PUBLIC_BASE_URL` |

> Latest assets: admin `?v=19` (admin.css) / `?v=18` (admin.js) (support chat + admin contact + location pricing + blue/white production UI), public schedule CSS `?v=5` / JS `?v=6` (blue/white redesign + live Myanmar clock + current-slot highlight + online booking/MMQR UI + Myanmar phone/15–25 digit transaction-ref validation + `IMAGE_UPLOAD_FAILED` copy), privacy CSS `?v=3`, logo `?v=2`။ Owner delete လုပ်ရင် owner + bookings/expenses/expenseCategories/settings ဖျက်ပြီး payments audit ဆက်ရှိသည်; old owner token `401 UNAUTHORIZED`။
>
> Render free plan သည် idle ပြီးနောက် ပထမ request မှာ ~၆၀–၇၀ စက္ကန့် cold start ရှိသည်။
> Owner များ နေ့စဉ်သုံးမည်ဆိုလျှင် paid instance သို့ upgrade လုပ်ပါ။
> `ADMIN_PASSWORD` ကို လုံခြုံသော password manager မှာသာ သိမ်းပြီး မျှဝေပြီးပါက rotate လုပ်ပါ။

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

**လက်ရှိ release key (2026-12-21 ဖန်တီးပြီး):** `~/soccer-release.jks`၊ alias `soccer`၊
certificate `CN=Soccer Field Ledger, OU=Mobile, O=Soccer Field Ledger, L=Yangon, ST=Yangon, C=MM`၊
SHA-256 `41fec8b9ac37983b4257b629a55f199ba84f921a2de7da784ebda7dfec1a387a`။
Password ကို chat/doc မထည့်ဘဲ password manager / encrypted offline backup မှာ သိမ်းထားပြီး
`~/soccer-release.jks` နှင့် `app/android/key.properties` ကို တစ်နေရာတည်း backup လုပ်ပါ။
Keystore/password ပျောက်လျှင် Play Store update မတင်နိုင်တော့ပါ။

Build (production Render URL ကို ထည့်ထားသည်):

```bash
cd app
flutter build appbundle --release \
  --dart-define=API_BASE_URL=https://soccer-7do8.onrender.com/api/v1 \
  --dart-define=PUBLIC_BASE_URL=https://soccer-7do8.onrender.com
flutter build apk --release \
  --dart-define=API_BASE_URL=https://soccer-7do8.onrender.com/api/v1 \
  --dart-define=PUBLIC_BASE_URL=https://soccer-7do8.onrender.com
```

Output: `app/build/app/outputs/bundle/release/app-release.aab` နှင့်
`app/build/app/outputs/flutter-apk/app-release.apk`။ နောက်ဆုံး build (`0059ce5`၊ Phase 3 owner app online booking settings + requests + sync၊ Render dart-defines၊ 2026-12-23):
AAB 69.1MB (`f5c708b2…02e6`, SHA-256) / APK 71.1MB (`cec0a581…abeb`, SHA-256)။
APK/AAB copy များ — `~/Desktop/SoccerFieldLedger-v1.0.0-phase3-release.apk` နှင့်
`~/Desktop/SoccerFieldLedger-v1.0.0-phase3-release.aab`။ Signing certificate verify:
`CN=Soccer Field Ledger`၊ SHA-256 `41fec8b9ac37983b4257b629a55f199ba84f921a2de7da784ebda7dfec1a387a`။
ယခင် rc12 build (`a762322`) — AAB 65.0MB / APK 66.1MB (`8e6df0d1…e4c6`);
GitHub prerelease `v1.0.0-rc12` APK mirror `https://files.catbox.moe/gsmtpo.apk`။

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
| `R2_ACCOUNT_ID` | Cloudflare R2 account id (R2 Overview) |
| `R2_ACCESS_KEY_ID` | R2 API token Access Key ID |
| `R2_SECRET_ACCESS_KEY` | R2 API token Secret Access Key (တစ်ခါပဲ ပြ) |
| `R2_BUCKET_NAME` | R2 bucket အမည် (ဥပမာ `soccer-field-images`) |
| `R2_PUBLIC_BASE_URL` | Public bucket base URL (`https://pub-xxxx.r2.dev` သို့ custom domain; trailing slash မပါ) |
| `R2_KEY_PREFIX` | ရွေးချယ် — object key prefix (default `soccer`) |
| `R2_ENDPOINT` | ရွေးချယ် — default `https://<ACCOUNT_ID>.r2.cloudflarestorage.com` |

`R2_*` ငါးခုသည် **အတူတကွ** လိုအပ်သည် — တစ်ခုချင်း လွဲနေရင် server က boot မတက်ဘဲ error ပြမည် (base64 သို့ တိတ်တဆိတ် ပြန်မကျရန်)။ တစ်ခုမှ မထည့်ထားရင် local dev/test အတွက် image များ data URL အဖြစ် DB ထဲ ဆက်သိမ်းမည် — production တွင် မထားရ။

`JWT_SECRET`, `ADMIN_PASSWORD` နှင့် Atlas URI ကို git/.env.example ထဲ မထည့်ပါ (`.env` git-ignored, 0600)။ `JWT_SECRET` ပြောင်းလျှင် လက်ရှိ owner/admin token အားလုံး သက်တမ်းကုန်မည်။ Dev/test တွင် `ADMIN_PASSWORD` မထားရင် `admin-dev-password` fallback ရသည် — production မသုံးရ။

### 4.2.1 Cloudflare R2 (slip/QR image storage)

Owner MMQR (`settings.paymentQrImage`) နှင့် customer slip (`onlinebookings.payment.slipImage`) image များကို MongoDB ထဲ base64 မသိမ်းဘဲ **Cloudflare R2** သို့ တင်၍ https URL ကိုသာ DB ထဲ သိမ်းသည်။ App နှင့် public page သည် URL ကို ပြီးသား support လုပ်ထားသဖြင့် **app rebuild မလို**။

**Cloudflare R2 ပြင်ဆင်ခြင်း (တစ်ခါတည်း):**

1. https://dash.cloudflare.com → **R2 Object Storage** → **Create bucket** (ဥပမာ `soccer-field-images`)။
2. Bucket → **Settings** → **Public access**:
   - အမြန်ဆုံး — **R2.dev subdomain** ကို Enable လုပ်ပြီး `https://pub-xxxxxxxx.r2.dev` ကို copy (rate limit ရှိသဖြင့် owner များလာရင် custom domain ကို ရွှေ့ပါ);
   - သို့မဟုတ် **Connect Domain** ဖြင့် ကိုယ်ပိုင် domain (ဥပမာ `https://img.yourdomain.com`) ချိတ်ပါ။
   - Bucket listing/public directory မဖွင့်ပါနှင့် — object key တွင် random UUID ပါသည်။
3. R2 → **Manage R2 API Tokens** → **Create API Token** → permission **Object Read & Write**၊ bucket ကို ရွေးချယ်ထားသော bucket အတွက်သာ scope လုပ်ပါ → Access Key ID နှင့် Secret Access Key ကို copy (Secret ကို တစ်ခါပဲ ပြ)။ Account ID ကို R2 Overview / sidebar မှ ယူပါ။
4. Render → service `soccer-7do8` → **Environment** → အောက်ပါ ၅ ခု ထည့်ပြီး Save (redeploy):
   - `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `R2_BUCKET_NAME`, `R2_PUBLIC_BASE_URL`
   - ရွေးချယ် — `R2_KEY_PREFIX` (default `soccer`), `R2_ENDPOINT`။
5. စစ်ဆေးခြင်း — `curl -s https://soccer-7do8.onrender.com/api/v1/health` တွင် `"imageStorage":"r2"` ပြနေရမည်။ `"inline"` ဆိုရင် env မသိမ်းရသေးပါ။ R2 var တစ်ပိုင်းတစ်စပ်သာ ထည့်ထားရင် server က boot မတက်ဘဲ Render deploy log တွင် error ပြမည် (health ကို မရနိုင်ပါ) — var ၅ ခုလုံး/အမည်ပေါင်းစုံ စစ်ပါ။
6. Owner app Settings → Online booking → QR ပုံအသစ် save → `GET /settings` တွင် `paymentQrImage` က `https://...` URL ဖြစ်နေရမည်။ Public page မှ slip ပါ payment တင် → owner requests detail တွင် slip ပုံပြ + `payment.slipImage` က `https://...` URL ဖြစ်နေရမည်။

**ရှိပြီးသား base64 image များကို ရွှေ့ခြင်း (backup + အတည်ပြုချက်ပြီးမှသာ):**

```bash
cd ~/soccer/server
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
# local server/.env တွင် MONGODB_URI နှင့် R2_* ငါးခု ထည့်ထားရမည် (secrets ကို chat မပို့ရ)
npm run db:backup                 # 1) backup ထုတ်ပြီး folder ကို စစ်ပါ
npm run db:migrate-images         # 2) dry-run — ဘာမှ မပြောင်း၊ အရေအတွက်သာ ပြ
npm run db:migrate-images -- --apply   # 3) user အတည်ပြုပြီးမှသာ — R2 တင်၍ URL ဖြင့် အစားထိုး
```

- Script သည် `settings.paymentQrImage` နှင့် `onlinebookings.payment.slipImage` ထဲက `data:image/...` များကိုသာ ရွှေ့သည်; https URL များကို ကျော်သည်။
- တစ်ပိုင်းပျက်သွားရင် ထပ်မံ run နိုင်သည် (ပြီးသား URL များ ထပ်မတင်)။ အောင်မြင်မှု/မအောင်မြင်မှု အရေအတွက်ကို ပြမည်။
- Migration မလုပ်မချင်း image အဟောင်းများသည် data URL အတိုင်း ဆက်ပြနေမည် (app/public page က data URL ကို ဆက်ပံ့ပိုးသည်)။
- **မလုပ်ရ:** backup မရှိဘဲ `--apply` မလုပ်ရ; `server/.env` နှင့် R2 keys ကို git/chat မပို့ရ။

**မှတ်ချက်:** R2 သို့ တင်ထားသော slip/QR သည် public bucket URL ဖြစ်သဖြင့် URL ရသူ ကြည့်နိုင်သည် (key တွင် random UUID ပါ၍ ခန့်မှန်းရခက်သည်)။ Slip URL များကို အများသို့ မျှဝေခြင်းမှ ရှောင်ပါ။ QR အဟောင်း/slip အဟောင်းကို R2 မှ အလိုအလျောက် မဖျက်ပါ — လိုအပ်ရင် R2 dashboard/lifecycle rule ဖြင့် နောက်ပိုင်း ရှင်းနိုင်သည်။ Upload မအောင်မြင်ရင် API က `502 IMAGE_UPLOAD_FAILED` ပြန်ပြီး DB ကို မပြောင်းပါ။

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

### 4.4.1 Time display

Storage/API သည် `HH:mm` (24-hour) ကို ဆက်သုံးသည်။ App (booking form/list/day view/settings/billing/sync),
public schedule page နှင့် admin panel တွင် 12-hour AM/PM (`7:00 PM`) ဖြင့် ပြသည်။
`app/lib/core/utils/formatters.dart` (`formatClockTime`), `server/public/schedule.js` (`formatTime`),
`server/admin/admin.js` (`formatDate`) တို့ကို စစ်ပါ။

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
2. **Pricing & payment info** → **Locations & monthly fees (MMK)** — default starter locations ၅၂ ခု (Region/State · Township; fee 0) ကို Region/State အလိုက် group ပြထားသည်။ လိုအပ်သော location ကို **Edit** → Monthly fee (MMK) သတ်မှတ် → **Save location** (ချက်ချင်း save); လိုအပ်ရင် **+ Add location** (Region/State, Township, Monthly fee); မလိုတော့သော location ကို **Delete** (ထို location ရှိ owners unassign ဖြစ်မည်ဟု confirm မေးမည်)။ KBZPay/WavePay/bank အချက်အလက်, instructions ထည့် → Save။ Owner ကို location မသတ်မှတ်ရသေးခြင်း သို့မဟုတ် fee ၀ ဆိုရင် owner app က admin ကို ဆက်သွယ်ရန် notice ပြပြီး payment submit ပိတ်ထားမည် (`409 PRICING_NOT_SET`)။ Owner custom months rate သည် ထို owner ရဲ့ location monthly fee × months ဖြစ်သည်။ Admin panel topbar (သို့) login screen မှာ **Dark mode / Light mode** toggle စမ်းပါ (refresh ပြီးလည်း မှတ်ထားသလား)။
3. **User management** → register လုပ်ထားတဲ့ owner ကို ရှာ → **Location…** ဖြင့် location assign စမ်း (Location filter နှင့် card ပြပုံ စစ်); suspend/activate စမ်း; **+1 month / +12 months / Custom months…** extend စမ်း။
4. **Payments** → owner app ကနေ senderName + senderPhone ထည့်ပြီး notice တင် (1 month / Custom months → breakdown amount = location fee × months) → admin card မှာ Transfer account name (senderName) + plan duration ပြလား စစ် → Approve (payment duration အတိုင်း expiry တိုး) / Reject (reviewNote) စမ်း။ Approved/rejected ကို ထပ်လုပ်ရင် 409 error ပြ။
   - Owner app တွင် pending notice ရှိနေစဉ် form ပိတ်ပြီး pending banner ပြ / ထပ်တင်ရင် `409 PAYMENT_PENDING_EXISTS` စမ်း; admin review ပြီး refresh လုပ်မှ ထပ်ပို့နိုင်။
   - Owner history မှ reviewed record ကို delete (confirm) → owner list မှ ပျောက်; admin Payments တွင် record ဆက်ရှိပြီး "Deleted by owner" marker ပြ; pending record ကို ဖျက်ရင် `409 PAYMENT_REVIEW_PENDING`။
5. Expired/suspended owner အကောင့်နဲ့ app ဝင်ကြည့် → read-only banner၊ writes disable၊ server 403 စစ်။ Renew → admin approve → app refresh → ပြန်သုံးနိုင်ကြောင်း စစ်။
6. Report → လစဉ်/နှစ်စဉ် → ထွက်ငွေရှိသော category များသာ ပြလား; 0 category များ မပြဘူးလား; ထွက်ငွေမရှိသေးရင် "ထွက်ငွေ မရှိသေးပါ" ပြလား?
7. Settings → Account → edit icon → name + login phone ပြင်ပြီး Save → ချက်ချင်း update ဖြစ်လား? Sign out → login ကို ဖုန်းအသစ်နဲ့ ဝင်လို့ရလား? ဖုန်းတူ owner ရှိရင် `PHONE_TAKEN` error ပြလား?
8. Admin → owner card တွင် expiry နှင့် active ဘေးက badge ကိုက်ညီလား? (Dec 23, 2026 → May 22, 2027 = `5 months`) `+1 month` → expiry ၃၀ ရက်တိုးပြီး badge လိုက်ပြောင်းလား? badge ဘေးက `Edit` → လပြောင်းရင် expiry အလိုလိုပြောင်း၊ expiry ပြောင်းရင် လ/badge preview update ဖြစ်ပြီး Save ပြီးနောက် နှစ်ခုကိုက်ညီလား?

---

## 5. CI

`.github/workflows/ci.yml`:

- **server** — `npm ci` → lint → typecheck → build → test (memory Mongo) → `docker build`
- **app** — `flutter pub get` → analyze → test → `flutter build apk --release`

CI တွင် keystore မရှိသောကြောင့် AAB သည် debug-signed ဖြစ်သည် (config စစ်ရုံ)။
GitHub remote (`thantzinlinn013/soccer`) သို့ push ပြီး CI run များကို စစ်နိုင်သည်။
လက်ရှိ suite: **server 67 tests / 9 suites**၊ **app 161 tests** (2026-12-23)။
Latest verified CI commit `6813744` passed; နောက်ဆုံး commits (`2d408bf` privacy page, `96586da` 12-hour time, `6f8f5a0` logo + booking rules) ကို push ပြီးပါပြီ။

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
Soccer Field Ledger is an offline-first booking and income/expense ledger for
soccer-field owners. Create an account with a 7-day free trial, record one-hour
match bookings in 12-hour AM/PM time, mark them completed or cancelled, and see
daily, monthly, and yearly match counts, income, expenses by category, and net
balance. Share a view-only public schedule link with customers so they can check
free slots and call you. PIN + recovery code + biometric lock stay on your device;
subscription renewal is a manual transfer notice reviewed by the admin.

**Full description (MY):**
Soccer Field Ledger သည် ဘောလုံးကွင်းပိုင်ရှင်များအတွက် offline-first ဘွတ်ကင်၊
ဝင်ငွေ/ထွက်ငွေ စာရင်းအက်ပ် ဖြစ်သည်။ အကောင့်ဖွင့်၍ ၇ ရက် အခမဲ့ စမ်းသုံးနိုင်ပြီး
တစ်နာရီစာ ပွဲဘွတ်ကင်များကို 12-hour AM/PM အချိန်ဖြင့် မှတ်တမ်းတင်ကာ
ပြီးစီး/ဖျက်သိမ်း သတ်မှတ်နိုင်သည်။ နေ့စဉ်၊ လစဉ်၊ နှစ်စဉ် ပွဲအရေအတွက်၊ ဝင်ငွေ၊
အမျိုးအစားလိုက် ထွက်ငွေ နှင့် အသားတင်ကို ကြည့်နိုင်သည်။ ဖောက်သည်များအတွက်
view-only public schedule link မျှဝေ၍ အားနေချိန်ကြည့်ပြီး ဖုန်းဆက်နိုင်သည်။
PIN၊ recovery code နှင့် biometric ကို device ပေါ်တွင်သာ ထားပြီး သက်တမ်းတိုးခြင်းကို
manual transfer notice ဖြင့် admin က စစ်ဆေးအတည်ပြုသည်။

**Category:** Business / Productivity
**Privacy Policy URL:** `https://soccer-7do8.onrender.com/privacy`
**Data safety:** No ads, no analytics SDK; no card numbers or bank PINs; account
and ledger data are stored per owner in MongoDB Atlas; PIN/recovery code stay
on-device; public schedule exposes only field name, free/busy slots, and the
owner phone chosen for publishing.
**Screenshots:** welcome/login, home dashboard, day schedule (AM/PM slots),
booking form, expense list, monthly report, billing, public schedule page,
settings (my + en).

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
- အချိန်အားလုံးကို 12-hour AM/PM (`7:00 PM`) ဖြင့် ပြခြင်း (app + public page + admin)
- Privacy Policy page (`/privacy`)
- ထွက်ငွေ custom category ထပ်ထည့်/ဖျက်နိုင်ခြင်း (default ၅ မျိုးအပြင်)
- App Settings → Appearance တွင် System / Light / Dark theme
- Booking အသစ်တွင် ကွင်းကြေး default 15,000 MMK (ပြင်နိုင်သည်)
- Location-based pricing: Region/State · Township default locations ၅၂ ခု (fee 0), admin location CRUD + owner assignment, payment = location monthly fee × months, unassigned/fee 0 → `PRICING_NOT_SET`
- Payment notice တွင် ငွေလွှဲအကောင့် အမည် (senderName) ထည့်ရန်; admin web light/dark mode

### ပြင်ဆင်မှု
- Auth screen Overlay crash နှင့် sign-out ပြီးနောက် route reset ပြင်ဆင်ခြင်း
- Offline booking → reconnect auto sync စမ်းပြီး duplicate မဖြစ်ကြောင်း အတည်ပြု

### သိထားရမည်
- တစ်ကွင်း၊ တစ်ပွဲ = ၁ နာရီ
- Report export မရှိ (app ထဲကြည့်ရန်)
- သက်တမ်းတိုးခြင်းက manual payment — admin approve ပြီးမှ active
- PIN/recovery code က device မှာပဲ — server မပို့
- Public link က per-owner ဖြစ်ပြီး customer များအတွက် view-only သာ
```

---

### Latest changes — Cloudflare R2 image storage (2026-12-30)

> **Work state:** commit `c70e776` pushed to `main`; Render code deploy live verified (`/api/v1/health` 200 `{"ok":true,"db":"connected","imageStorage":"inline"}`; `/schedule/:publicId` → `schedule.js?v=6`; `/api/v1/public/platform` 200); **Render env `R2_*` ငါးခု ထည့်ပြီး legacy migration မလုပ်ရသေးပါ** — မထည့်သေးသရွေ့ `/api/v1/health` က `"imageStorage":"inline"` ပြပြီး image များ ယခင်အတိုင်း data URL အဖြစ် DB ထဲ ဆက်သိမ်းသည်။ App rebuild မလို (APK/AAB လက်ရှိ `1ce9378` build က URL ကို ပြီးသား support လုပ်သည်)။ Server **109/109** (13 suites) + lint/typecheck/build clean; Flutter **202/202** (မပြောင်း)။

- **Server storage service:** `server/src/services/imageStorage.ts` — `@aws-sdk/client-s3` ဖြင့် Cloudflare R2 (S3-compatible, `region: auto`, `forcePathStyle`, checksum `WHEN_REQUIRED`) upload; key `soccer/qr/<ownerId>/<uuid>.<ext>` နှင့် `soccer/slips/<ownerId>/<uuid>.<ext>`; `Content-Type` + `Cache-Control: public, max-age=31536000, immutable`; data URL ကို bytes စစ် (≤450KB) → R2 URL ပြန်; https URL ကို မတင်ဘဲ အတိုင်းထား; R2 မသတ်မှတ်ရင် data URL အတိုင်း (dev/test fallback); config တစ်ပိုင်းတစ်စပ်ရှိရင် boot မတက် (`assertImageStorageConfig`); upload fail → `502 IMAGE_UPLOAD_FAILED` + DB မပြောင်း။
- **Routes:** `PATCH /settings` က `paymentQrImage` data URL ကို R2 တင်၍ URL သိမ်း (empty/null ဆိုရင် clear); `POST /public/online-bookings/:id/payment` က `slipImage` ကို R2 တင်၍ URL သိမ်း; `GET /api/v1/health` တွင် `imageStorage: "r2" | "inline" | "misconfigured"` ထည့်။
- **Public web:** `schedule.js` တွင် `IMAGE_UPLOAD_FAILED` my/en error copy; cache-bust `schedule.js?v=6` (`schedule.css?v=5` အတိုင်း)။
- **Migration:** `server/scripts/migrate-images-to-r2.ts` + `npm run db:migrate-images` — default dry-run; `--apply` မှသာ R2 တင်; `settings.paymentQrImage` နှင့် `onlinebookings.payment.slipImage` (Mongoose collection name `onlinebookings`) မှ data URL များကိုသာ ရွှေ့; idempotent (https URL ကျော်); backup ထုတ်ပြီး user အတည်ပြုမှသာ run ရန်။
- **Tests:** `server/test/imageStorage.test.ts` ၆ ခု — fake S3 HTTP server ဖြင့် QR upload, slip upload + owner list, upload fail 502, unconfigured fallback, partial config, migration dry-run/apply/re-run။
- **Setup:** `docs/release.md` §4.2.1 နှင့် `docs/launch-operator-checklist.md` §4.4 တွင် Cloudflare R2 bucket/API token/Render env/migration အဆင့်ဆင့်။
- **Next:** user က Cloudflare R2 bucket + API token ဖန်တီးပြီး Render env ထည့် → health `"imageStorage":"r2"` စစ် → `npm run db:backup` → dry-run → user အတည်ပြုမှ `npm run db:migrate-images -- --apply` → QR/slip အသစ်နှင့် အဟောင်း ပြသမှု စမ်း။

---

### Latest changes — Myanmar phone + transaction reference validation (2026-12-24)

> **Work state:** commit `1ce9378` pushed to `main`; Render auto-deploy live verified (`/api/v1/health` 200 db connected; `/api/v1/auth/login` `phone:"123456"` → `400 VALIDATION_ERROR` with Myanmar-phone message; valid-format unknown phone → `401 INVALID_CREDENTIALS`; `/public/schedule.js?v=5` contains phone/ref validators; `/schedule/:publicId` references `schedule.js?v=5`; `/api/v1/public/platform` 200; `/api/v1/account/me` unauth 401)။ Signed AAB/APK rebuild ပြီး; mirror verified။ Server **96/96** (12 suites) + lint/typecheck/build clean; Flutter **202/202** + `flutter analyze` clean; `node --check server/public/schedule.js` clean။

- **Phone rule (all surfaces):** server shared `utils/phone.ts` နှင့် app `domain/validators/myanmar_phone.dart` က နေရာလွတ်/`-`/`()` ဖယ်ပြီး `09`/`959`/`+959` + ၉ ဂဏန်း (`09xxxxxxxxx`, `959xxxxxxxxx`, `+959xxxxxxxxx`) ကိုသာ လက်ခံသည်။ Register/Login, Owner account edit, Settings `ownerPhone`, `paymentAccountPhone`, booking phone (form/API/sync), online booking customer `phone` + `senderPhone`, subscription payment `senderPhone`, admin platform phone fields အားလုံးတွင် တူညီစွာ စစ်သည်။ မမှန် → `400 VALIDATION_ERROR` + localized field/inline error (app/public web)။
- **Transaction ref:** online booking payment `transactionRef` သည် ဂဏန်းသာ ၁၅–၂၅ လုံး; app/public web client-side နှင့် server နှစ်ဖက်စစ်။ Subscription billing `reference` (optional, max 100) ကို မပြောင်းပါ; duplicate ref blocking မထည့်ပါ။
- **Public web:** `schedule.js` helpers + error copy (my/en) + placeholder; `index.html` cache-bust `schedule.js?v=5`။
- **Owner app:** `myanmar_phone.dart` validator; BookingValidator/booking form/account login-register-edit/settings owner phone/billing sender phone/online-booking payment account phone updates; ARB my/en error copy + generated l10n။
- **မပြောင်းလဲသောအရာ:** income/report logic (user ငြင်းပယ်ထားသည်) နှင့် senderName English-only (မဆွေးနွေးရသေး)။ FCM killed/lock-screen delivery ကို user က ခဏကျော်ထားသည်။
- **မှတ်ချက်:** ဖုန်းနံပါတ် တကယ်ရှိမရှိကို OTP/SMS/KBZPay API မပါဘဲ မစစ်နိုင်ပါ — format/length သာ။
- **Deploy/build:** ✅ commit `1ce9378` pushed; Render live verified; signed AAB **70,688,215 bytes** — SHA-256 `e30d264139d3f59e0c1bf9a515cfbc73f5a5c078de2217c2923bcb2d439a9de9`; APK **72,285,974 bytes** — SHA-256 `f26d4a326b8605629224636934594448cc6377ae66cb4697ef7e3386b3722489`; signing cert SHA-256 `41fec8b9ac37983b4257b629a55f199ba84f921a2de7da784ebda7dfec1a387a` (same as prior); local copies `~/Desktop/SoccerFieldLedger-v1.0.0-release.aab/.apk` updated; APK mirror `https://litter.catbox.moe/3bri2o.apk` (72h temporary, downloaded & SHA-256 verified; main catbox new upload returned 0-byte URL, so using verified litterbox link)။
- **Next:** real-device validation (§16); FCM killed-app retest and senderName English-only remain deferred။

---

### Latest changes — Android FCM push notifications (2026-12-24)

> **Work state:** commit `cc2f525` pushed to `main`; Render deploy live verified (`POST /api/v1/push/register` unauth → 401); **Render env var `FIREBASE_SERVICE_ACCOUNT_BASE64` ထည့်ပြီး redeploy ရန် ကျန်** (မထည့်ထားသေးပါက server က push ကို disable ထားပြီး log warning ပြသည်); signed AAB/APK rebuild ပြီး။

- **Server:** `PushToken` collection (`_id` = FCM token, `ownerId`, `platform`, index `{ownerId: 1}`); `POST /push/register` / `POST /push/unregister` (Bearer owner; expired/suspended လည်း သုံးနိုင်; device ပေါ် owner အသစ် login ဝင်ရင် token reassign); `firebase-admin` sender (`services/push.ts`) — high-priority Android notification, channel `soccer_updates`, best-effort, invalid token cleanup။
- **Events:** customer payment submit (`pending_review`) → `Online booking စောင့်ဆိုင်းနေပါသည်`; customer cancel → `Online booking ပယ်ဖျက်ခံရပါပြီ`; admin payment approve → `ငွေပေးချေမှု အတည်ပြုပြီးပါပြီ`; admin payment reject → `ငွေပေးချေမှု ပယ်ဖျက်ခံရပါပြီ`။ Support chat reply push မပါသေး (30s polling ဆက်သုံး)။
- **App:** `firebase_core 5.3.0` + `firebase_messaging 17.2.0`; manual Firebase options (`firebase_options.dart`; Gradle Google Services plugin မလို); `FirebasePushNotificationService` (unlock ရင် permission + token register; token refresh; sign-out မတိုင်မီ unregister; foreground local notification `showPush`; background/terminated ကို Android auto notification; manifest default channel/icon meta-data); main.dart Firebase init + background handler။
- **Credential files:** `app/android/app/google-services.json`, `server/firebase-service-account.json` local သိမ်းထားပြီး `.gitignore` ထဲ ထည့်ထားသဖြင့် repo ထဲ မပါ။ Server အတွက် Render env var `FIREBASE_SERVICE_ACCOUNT_BASE64` (သို့ local `FIREBASE_SERVICE_ACCOUNT_PATH`)။
- **Tests/verification:** server **95/95** (12 suites; push token + triggers tests ၃ ခု အသစ်) + lint/typecheck/build clean; Flutter **197/197** (API push test အသစ်) + `flutter analyze` clean; `flutter build appbundle --release` + `flutter build apk --release` (Render dart-defines) အောင်မြင်။
- **Deploy/build:** ✅ commit `cc2f525` pushed; Render code live (`/api/v1/push/register` unauth 401); signed AAB 70,715,837 bytes — SHA-256 `054ad6bf641732b1e7d6a36ebe3b26bb6bf2b78b7f77b8ad22f573cba9629c5a`; APK 72,285,974 bytes — SHA-256 `2623c2b6332b5fb420a8753db456f806a67e0f0e2e2bdaa3110d60b033d1f74d`; signing cert SHA-256 `41fec8b9ac37983b4257b629a55f199ba84f921a2de7da784ebda7dfec1a387a`; local copies `~/Desktop/SoccerFieldLedger-v1.0.0-release.aab/.apk`; APK mirror `https://files.catbox.moe/masiap.apk` verified။
- **သိထားရမည်:** ဖုန်း power off/internet မရှိချိန် notification မကျနိုင်; tap လုပ်ရင် app ဖွင့်ရုံသာ (deep-link routing မရှိသေး)။
- **Real-device QA:** Render env var ထည့်ပြီးနောက် new signed APK ဖြင့် `docs/device-testing.md` §15.4 (killed-app push) ကို စမ်းရန် ကျန်။

---

### Latest changes — Admin contact links + Owner ↔ Admin support chat (2026-12-24)

> **Work state:** commit `8f1ba0c` pushed to `main`; Render deploy live verified (health HTTP 200, `/admin` တွင် `admin.css?v=19` + `admin.js?v=18` + `tab-support` + `support-threads` + `adminTelegramUrl`, `/api/v1/public/platform` တွင် `adminContactPhone: 09-450516036` / `adminTelegramUrl: https://t.me/thant013` / `adminContactNote: ""` / locations ၅၃ ခု; `/api/v1/support/messages` နှင့် `/api/v1/admin/support/threads` unauth 401); signed AAB/APK rebuild ပြီး။

- **Admin contact channels:** `PlatformSettings` တွင် `adminContactPhone` (`09-450516036`), `adminTelegramUrl` (`https://t.me/thant013`), `adminContactNote` (default `""`) ထည့်ပြီး `/public/platform` မှ owner app သို့ ရောက်သည်။ Admin **Pricing & payment info → Admin contact (shown to owners)** တွင် ပြင်နိုင်သည်; `PUT /admin/platform-settings` က fields သုံးခုလက်ခံသည်။
- **Support chat (text-only MVP):** `SupportMessage` collection (`ownerId`, `sender: owner|admin`, `body` 1–1000 chars, `readByOwnerAt`, `readByAdminAt`, timestamps; indexes `{ownerId, createdAt}` နှင့် `{sender, readByAdminAt}`)။ Owner endpoints — `GET /support/messages` (admin replies mark read), `GET /support/unread`, `POST /support/messages` (rate limit 30/min/IP); expired/suspended owner လည်း သုံးနိုင်သည်။ Admin endpoints — `GET /admin/support/unread`, `GET /admin/support/threads`, `GET /admin/support/threads/:ownerId/messages`, `POST /admin/support/threads/:ownerId/messages`; thread list တွင် owner business counts မပါ။
- **Admin Web UI:** **Support** tab (`data-tab="support"`, unread badge, 30s polling, owner thread list + chat + reply box); admin contact fieldset; assets `admin.css?v=19`, `admin.js?v=18`။
- **Owner app:** `PlatformInfo` contact fields + Telegram/phone URI helpers; `url_launcher 6.3.3` + Android manifest queries (`https`, `tel`); Billing blocked card (`PRICING_NOT_SET`/unassigned/fee 0) တွင် **Contact admin** card — Telegram / Call / Chat ခလုတ်များ; Settings → **Contact admin** tile (server unread badge) → `/support` **Admin chat** screen (message bubbles, send, refresh, 30s polling, offline banner/retry, inline send error, header Telegram/Call shortcuts); my/en l10n keys အသစ်။
- **Docs:** `api.md` (§8 public contact fields, §9c support endpoints, §9 admin settings), `requirements.md` (§15), `data-model.md` (`supportMessages` + settings fields), `ui-flow.md` (§3.18), `device-testing.md` (§15), `launch-operator-checklist.md`, `release.md` update ပြီး။
- **Tests/verification:** server **92/92** (11 suites) + lint/typecheck/build clean; Flutter **196/196** (support screen load/send/error/retry + billing contact actions + settings unread badge + API support/contact tests) + `flutter analyze` clean; admin `node --check` clean။
- **Deploy/build:** ✅ commit `8f1ba0c` pushed; Render live verified; signed AAB 69,777,300 bytes — SHA-256 `878772e1090ac376d6e9f399cb3568f85d028ee68712f923f23a97910b7cc031`; APK 71,574,505 bytes — SHA-256 `f0f9276b2d7d4a69960891a4b768e50cf0298a64487e06a4b4e8eaa111761b94`; signing cert SHA-256 `41fec8b9ac37983b4257b629a55f199ba84f921a2de7da784ebda7dfec1a387a`; local copies `~/Desktop/SoccerFieldLedger-v1.0.0-release.aab/.apk`; APK mirror `https://files.catbox.moe/x2t5vy.apk` (download verified, SHA-256 match)။
- **သိထားရမည်:** Admin reply ကို owner app က 30s polling / refresh / screen reopen ဖြင့် လက်ခံသည်; app ပိတ်ထားချိန် remote push အတွက် FCM/APNs လိုအပ်ဆဲ။
- **Real-device QA:** new signed APK ဖြင့် `docs/device-testing.md` §15 (support chat/contact buttons) နှင့် §14/§13.4 ကို စမ်းရန် ကျန်။

---

### Latest changes — Location-based pricing: Region/State · Township (2026-12-24)

> **Work state:** commit `0856e92` pushed to `main`; Render deploy live verified (health HTTP 200, `/admin` တွင် `admin.css?v=18` + `admin.js?v=17` + `locations-list` ပြ, `/api/v1/public/platform` locations ၅၂ ခု / regions ၁၅ ခု ပြန်, `/api/v1/admin/stats` unauth 401); signed AAB/APK rebuild ပြီး။

- **Server/model:** `PlatformSettings.locations = [{ id, region, township, monthlyPrice }]`; default starter locations **၅၂ ခု** (Region/State ၁၅ ခု — Naypyitaw အပါအဝင်) ကို `locationsInitialized` flag ဖြင့် တစ်ကြိမ်သာ seed (fee `0` = not set); global plan catalog (`plans`/`monthlyPrice`/`yearlyPrice`) ဖယ်ရှားသည်။ Admin က location အားလုံးကို `PUT /admin/platform-settings` ဖြင့် add/edit/delete လုပ်နိုင်သည် (id သို့မဟုတ် region+township case-insensitive ထပ် → `400`); location ဖျက်လျှင် affected owners အားလုံး၏ `locationId` ကို `null` ပြောင်းပြီး payment blocked ဖြစ်စေသည်။
- **Owner assignment & payment:** `Owner.locationId` (nullable) + `publicOwner.location` live resolve; `PATCH /admin/owners/:id` `locationId`, `GET /admin/owners?locationId=` filter; `POST /account/payments` က `monthly` = fee×1, `yearly` = fee×12, `custom`+`durationMonths` = fee×N ကို live location fee မှ derive; location မရှိ/fee≤0 → `409 PRICING_NOT_SET` (contact admin message); fee ပြောင်းလဲမှုက assigned owners အားလုံးအတွက် live ဖြစ်ပြီး တင်ပြီး/approve ပြီး payment records ရဲ့ amount မပြောင်းပါ။
- **Admin UI:** **Pricing & payment info** → **Locations & monthly fees (MMK)** (Region/State အလိုက် group, `+ Add location`, Edit modal Region/State datalist ၁၅ ခု + Township + Monthly fee min 0, Delete confirm owners-unassign warning, ချက်ချင်း save); User management → **Location** filter + owner card Location/fee (or Not set) + **Location…** modal (live fee/unset preview) + extend buttons `+1 month` / `+12 months` / `Custom months…`; payment card shows owner location; assets `admin.css?v=18`, `admin.js?v=17`။
- **Owner app:** Billing screen တွင် Location card (`Region · Township`, Monthly fee/Not set), 1 month + Custom months chips, unassigned/fee-0 ဆို contact-admin notice ပြပြီး form ပိတ်; payment submit မတိုင်မီ `/public/platform` + `/account/me` refresh; my/en l10n keys အသစ်; global plans model ဖယ်ရှား။
- **Docs:** `api.md`, `requirements.md` (§14 + FR-45/BR-37 etc.), `data-model.md`, `ui-flow.md`, `release.md`, `device-testing.md` (§14), `launch-operator-checklist.md` update ပြီး။
- **Tests/verification:** server **88/88** (10 suites) + lint/typecheck/build clean; Flutter **189/189** + `flutter analyze` clean; admin `node --check` clean။
- **Deploy/build:** ✅ commit `0856e92` pushed; Render live verified; signed AAB 69,657,731 bytes — SHA-256 `ec4bfacd9278c4955c23e1222d8b6c7e85ecf35204068a2432726bb122485886`; APK 71,440,910 bytes — SHA-256 `bff85760387b688f79445086f5d71d37484640017476f594c2f4f9831c45eaad`; signing cert SHA-256 `41fec8b9ac37983b4257b629a55f199ba84f921a2de7da784ebda7dfec1a387a`; local copies `~/Desktop/SoccerFieldLedger-v1.0.0-release.aab/.apk` (catbox mirror upload timeout — မလုပ်နိုင်ပါ)။
- **Real-device QA:** new signed APK ဖြင့် `docs/device-testing.md` §14 (location pricing/admin/owner billing) နှင့် §13.4 ကို စမ်းရန် ကျန်။

---

### Previous changes — Admin User Management: stats + owner data summary + access filter fix (2026-12-24)

> **Work state:** commit `dacea45` pushed to `main`; Render deploy live verified (health HTTP 200, `/admin` တွင် User management + `owner-plan` filter + `admin.js?v=16` ပြ, `/admin/stats` unauth 401)။

- **Stats API:** `GET /api/v1/admin/stats` — `owners: { total, active, paid, trial, expired, suspended, newLast7Days }` သာ; **owner bookings/expenses/online requests counts မပါ**။ Active user = `status: "active"` နှင့် `planExpiresAt > now` (active access)။
- **Data minimization:** Admin သည် owner ရဲ့ business data counts များကို UI/API မှ မမြင်ရတော့ပါ; owner info + subscription/payment status သာ ရသည်။ Delete cascade မှာ online booking records ပါ ဆက်ဖျက်သည်။
- **Access/plan filter fix:** `GET /admin/owners?access=active|expired|suspended&planType=paid|trial` ကို server-side query ဖြင့် စစ်သဖြင့် `total`/pagination နှင့် ကိုက်ညီသည်။
- **Admin UI:** tab အမည် **User management**; Total users / Active users / Paid owners / Trial owners / Expired / Suspended cards; Paid/Trial filter; owner card တွင် data counts မပြ; existing manage actions (suspend/activate, extend, edit months/expiry, delete) အားလုံး ဆက်ရှိ; `admin.css?v=17`, `admin.js?v=16`။
- **Delete cascade:** owner delete တွင် `OnlineBooking` records ပါ ဖျက်သည်; payment audit records ဆက်ရှိသည်။
- **Tests/verification:** server **88 tests / 10 suites** pass (admin stats/filter/planType/delete cascade; data counts hidden) + lint/typecheck/build clean; Flutter **186 tests** ဆက်လက် pass (app code မပြောင်း); docs (`api.md`, `requirements.md` §13, `ui-flow.md`) update ပြီး။
- **Commit/deploy/build:** ✅ committed `dacea45`, pushed, Render live verified; Flutter app code မပြောင်းသဖြင့် APK/AAB rebuild မလို။

---

### Previous changes — Owner online booking Delete + auto-delete + 10-minute hold + notices + phone notification (2026-12-24)

> **Work state:** commit `c9c4e9b` pushed to `main`; signed AAB (69.7MB, SHA-256 `da638c4e7b9c4044540cf34e55daea038af3fc240604724e236c4d381083a015`) နှင့် APK (71.4MB, SHA-256 `19d7c08a863cb1912a2032b439b4b2f146d037fccf9e0510d37816641e9dad7f`) rebuild ပြီး; Render deploy live verified (health HTTP 200)။

- **10-minute payment hold:** `awaiting_payment` hold ကို ၁၅ မိနစ်မှ **၁၀ မိနစ်** သို့ ပြောင်းသည် (`PAYMENT_HOLD_MINUTES = 10`; API `holdMinutes: 10`; public web countdown 10 min)။ Hold ကုန်ရင် `expired` + slot ပြန်လွတ်; ထိုမှ ၂၄ နာရီအကြာ auto-archive။
- **Owner Delete button:** Online booking requests screen card နှင့် detail sheet တွင် Delete ခလုတ် — `confirmed`, `rejected`, `cancelled`, `expired` တို့အတွက်သာ။ `awaiting_payment`/`pending_review` တွင် လုံးဝမပြ; network + active subscription လိုအပ်; confirmation dialog + snackbar + localized errors (`ONLINE_BOOKING_NOT_DELETABLE`); read-only ဆိုရင် disable။ **OnlineBooking list မှသာ soft delete** ဖြစ်ပြီး linked `Booking` ledger/history/report/client ticket ကို မထိပါ။
- **Auto-delete (system archive):** `autoArchiveStaleOnlineBookings` lazy sweep ကို owner list/notices, sync pull နှင့် public schedule တွင် run သည် (cron မလို)။ `confirmed` → ပွဲ `date + endTime` (Asia/Yangon) ကုန်ပြီးနောက်; `pending_review` → `payment.submittedAt + 24h` တွင် `status: expired` ပြောင်း + archive (slot ပြန်လွတ်; payment data archive တွင် ကျန်; `Booking`/income မဖန်တီး); `rejected`/`cancelled`/`expired` → reference timestamp + 24h။ Archive fields: `deletedAt`, `deletedBy: 'system'`, `deleteReason: confirmed_ended/stale_24h/pending_timeout`။
- **Server APIs:** `DELETE /online-bookings/:id` (active subscription + terminal statuses only; `409 ONLINE_BOOKING_NOT_DELETABLE` for active holds); `GET /online-bookings/notices` (last 7 days system auto-deleted, max 100); `GET /online-bookings` filters `deletedAt: null`; sync pull sends archived records as `op: 'delete'` + metadata; approve/reject ignore archived records။
- **Auto-delete in-app notice:** App တွင် Online booking screen အတွင်းသာ dismissible banner (`online_booking_notices`; reason-specific copy); dismiss လုပ်ရင် `dismissedAt` persist ဖြစ်ပြီး refresh/re-pull ရင်လည်း ပြန်မပေါ်။ Home/global မပြ; **client web auto-delete notice လုံးဝ မပြ**။
- **Pending-review phone notification:** Client payment တင်ပြီး `pending_review` ရောက်ရင် owner ဖုန်း system notification — title ကို ဘာသာစကားမရွေး **`Online booking စောင့်ဆိုင်းနေပါသည်`** ပုံသေ; body က team/date/time (12h AM/PM) localized။ `flutter_local_notifications 23.2.0` (Android channel `online_booking_requests`; Android 13+ `POST_NOTIFICATIONS`; iOS permission); booking id တစ်ခုလျှင် တစ်ကြိမ် alert ဖြစ်အောက် `online_booking_alerts` dedupe ကို **notification အောင်မြင်မှသာ** မှတ်သည်။ Detection ကို 30s periodic sync + list refresh ဖြင့် လုပ်သည်။ **Limitation:** app ကို လုံးဝပိတ်/killed ထားချိန် remote push ရရန် FCM/APNs credentials လိုအပ်ပြီး လက်ရှိတွင် မရှိသေးပါ — app ပြန်ဖွင့်/sync လုပ်ချိန်မှ notification/Home card ပေါ်လာမည်။
- **Local DB schema v9:** `online_booking_notices` + `online_booking_alerts` tables; migration v8→v9; sign-out cleanup; `OnlineBooking` model archive fields + `canDelete`; `FakeSyncApi`/`FakeLocalNotificationService` tests။
- **Android/iOS config:** Android `compileSdk = 37` (flutter_local_notifications requirement), core library desugaring `com.android.tools:desugar_jdk_libs:2.1.4`, `multiDexEnabled = true`, `POST_NOTIFICATIONS` + `VIBRATE`, monochrome notification icon `ic_stat_online_booking`; iOS AppDelegate `UNUserNotificationCenter` delegate။
- **Tests/verification:** server **87 tests / 10 suites** pass (`online.test.ts` 20 tests — Delete gating/subscription/auto-archive/24h/ledger preservation/10-min hold) + lint/typecheck/build clean; Flutter **186 tests** pass (repository/alert/notices/sync/model + widget Delete confirm/success/error/read-only/notice dismiss/phone notification) + `flutter analyze` clean; Android debug APK build verified (Gradle `assembleDebug`)။
- **Docs:** `docs/api.md` §9b/sync pull, `docs/requirements.md` §12, `docs/data-model.md` §5c + schema v9, `docs/device-testing.md` §13.4, `docs/ui-flow.md` §3.17。
- **Commit/deploy/build:** ✅ committed `c9c4e9b`, pushed, Render live verified; signed AAB/APK rebuilt (SHA-256 အထက်)။

---

### Previous changes — Phase 3 owner app: online booking settings + request review (2026-12-23)

- **Settings → Online booking (custom price + MMQR)**: enable/disable switch, custom `onlineBookingPrice` (blank = default `15,000` MMK; 1–100,000,000 validated; live effective price preview), MMQR/payment QR image picker (`image_picker` + `image` compression to data URL ≤600k chars; preview/remove), payment account name/phone/instructions. Saves locally + sync outbox `PATCH /settings`; merges with queued owner phone; read-only expired/suspended disables editing.
- **Local model/sync**: Drift schema **v8** — `bookings` gains `source`, `paymentStatus`, `paidAmount`, `cancelledBy`, `onlineBookingId`; new `online_bookings` cache table. `GET /sync/pull` now includes an `onlineBookings` collection (owner view with customer phone + full payment/slip); app pulls `GET /settings` when no settings edit is pending and applies server booking metadata; owner booking edits/cancellations pushed from app now propagate to the linked `OnlineBooking` server-side (`sync.ts` patch).
- **Online booking requests screen** (`/online-bookings`): cached list with pull-to-refresh, status filter chips, detail sheet (customer phone, sender name/phone/transaction ref/time, slip preview, review note) and Approve / Reject with optional review note; calls `POST /online-bookings/:id/approve|reject`, updates local cache, triggers background sync so the new booking appears. Localized API error messages (SLOT_TAKEN/SLOT_PAST/PAYMENT_NOT_SUBMITTED/...).
- **Paid-cancellation no-refund notice in owner app**: cancelling a prepaid online booking shows `cancelPaidBookingHint` + bilingual no-refund notice in the confirm dialog; booking tile/detail show "prepayment retained (no refund)"; retained `paidAmount` counted in daily/monthly/yearly reports/local day stats.
- **In-app notifications**: Home bell with pending-review count badge + notification card (`{team} submitted an online payment` + View); refreshed every 30s, on app resume, pull-to-refresh and sync pull.
- **Tests/verification:** Flutter **175 tests** pass + `flutter analyze` clean; server **81 tests / 10 suites** pass + lint/typecheck/build clean; Android debug + **signed release APK (71.1MB) / AAB (69.1MB)** rebuilt with Render dart-defines (`0059ce5`), `apksigner` cert verified; iOS `NSPhotoLibraryUsageDescription` added.
- **Docs:** `docs/api.md` §9b/sync pull, `docs/requirements.md` §11 Phase 3, `docs/device-testing.md` §13.2.
- **Deploy:** commit `0059ce5` pushed to `main` (2026-12-23) → Render auto-deploy; production smoke `/api/v1/health` 200 `db: connected`, `/admin` 200, `/privacy` 200, owner endpoints 401 without token; real-device QA ကျန်ရှိ။

---

### Previous changes — online booking + MMQR prepayment (Phase 1 server + Phase 2 client web) (2026-12-23)

- **Phase 1 — server foundation** (commit `5cc530c`, pushed to `main`): `Settings` online booking/MMQR fields, `OnlineBooking` model + 10-min hold (ယခု 10-min; Phase 1 တွင် 15-min မှ နောက်ပိုင်းပြောင်း), public hold/payment/status/cancel endpoints, owner approve/reject/list endpoints, active-hold conflict protection for schedule/manual booking/sync push, `Booking` `source`/`paymentStatus`/`paidAmount`/`cancelledBy`/`onlineBookingId`, paid cancellation no-refund notice + retained income in reports (including paid `pending_review` cancel), payment blocked when owner subscription inactive.
- **Phase 2 — client public web UI** (`server/public/index.html`, `schedule.css?v=5`, `schedule.js?v=4`): slot selection → team/phone modal → 10-min hold with live countdown (ယခု) → MMQR/account details + no-refund warning → sender/ref (+ optional compressed slip) submit → pending/review polling → confirmed ticket → cancel no-refund notice; my/en + light/dark; active booking restored from `localStorage`; draft inputs preserved on validation/error re-render; terminal no-refund warning shown once.
- **Payment lock + QR privacy:** public schedule API မှ `qrImage`/payment account/instructions ကို ဖြုတ်ပြီး hold ဖန်တီးသူနှင့် ကိုယ်ပိုင် `awaiting_payment` status request ကိုသာ ပြန်ပေးသည်; အခြား client များသည် slot ကို `pending: true` + `ဘွတ်ကင်မရသေးပါ / Booking pending` badge ဖြင့်သာ မြင်ပြီး click/pay မရ; `pending_review` ကို owner accept/reject လုပ်ပြီးမှ reject ဖြစ်ရင် slot/payment ပြန်လုပ်နိုင်သည်။ Tests: `online.test.ts` expanded (slot pending flags, QR hidden, refresh restore, reject → rebook/pay). Browser smoke: second tab သည် QR မမြင်ဘဲ pending badge သာ ပြ; reload ရင် ကိုယ်ပိုင် hold QR/countdown ပြန်; console errors 0.
- **Verification:** server `npm run lint`, `typecheck`, `build` clean; **78 tests / 10 suites pass** (`online.test.ts` 11 tests). Local browser smoke with memory DB passed full flow (slot → hold → payment → owner approve → ticket → cancel no-refund notice) + pending/QR privacy checks with zero console errors; `node --check server/public/schedule.js` pass.
- **Docs:** `docs/api.md` §9b + public page, `docs/requirements.md` §11 Phase 2, `docs/device-testing.md` §13 updated.
- **Deploy:** Phase 1 pushed (`5cc530c`) → Render auto-deploy trigger; Phase 2 client web commit ကို user confirm ပြီးမှ push/deploy လုပ်မည်။

---

### Previous changes — v1.0.0-rc13 (2026-12-23)

- **Production-level blue/white UI/UX redesign** — App တစ်ခုလုံးကို blue (`#2563EB`/`#1D4ED8`) + white palette ဖြင့် modern design system အဖြစ် ပြန်လုပ်သည်; dark mode ကို navy surface (`#070D1A`/`#0F172A`) ဖြင့် လိုက်ဖက်သည်။
  - `AppTheme` အသစ်: rounded 14–24 inputs/buttons/cards/dialogs, elevated blue FAB, modern tabs/chips/segmented controls, date picker, snackbars, switches, list tiles။
  - Shared widgets: `AppGradientCard`, `AppIconBadge`, `AppSectionHeader`, `AppEmptyState` (`core/widgets/design_system.dart`).
  - Screens: Home (blue gradient income hero + quick action grid + modern upcoming list), Day view (modern date navigator, current-time chip, stats pills, slot cards), booking/expense tiles, expense list (blue total hero + month navigator), reports (summary cards + blue net card + breakdowns), billing (blue subscription hero + payment history cards), settings (grouped section headers), auth (blue gradient hero login/register card, blue gradient splash, logo card PIN unlock, modern setup/recovery screens).
  - Web: admin panel `admin.css?v=15`, public schedule `schedule.css?v=4`, privacy `privacy.css?v=3`, `theme-color` `#2563eb` — blue/white light + navy dark mode, modern buttons/tabs/cards/badges/modals/call bar။
- **Tests:** Flutter 161 widget/unit tests + `flutter analyze` clean; server 67 tests/9 suites + lint/typecheck clean; JS `node --check` clean။
- **Build rc13:** AAB 65,146,144 bytes — SHA-256 `55e8c831fea880366f33bdac81879bfa9130dbe99bed2cf9ef162c332f981902`; APK 66,260,984 bytes — SHA-256 `d50db14daf352881d02e684bef7e1efa7db9e70a040abc2d87c086af58214df5`; local copies `~/Desktop/SoccerFieldLedger-v1.0.0-release.apk/.aab`; APK mirror `https://files.catbox.moe/03dhq9.apk`; GitHub prerelease `https://github.com/thantzinlinn013/soccer/releases/tag/v1.0.0-rc13`။
- **Production deploy:** Render live on `a055d14`; `/api/v1/health` ok/db connected, admin `admin.css?v=15`, privacy `privacy.css?v=3` verified။

---

### Latest changes — v1.0.0-rc12 (2026-12-23)

- **လက်ရှိအချိန်နှင့် Now highlight** — App Day view/Home တွင် လက်ရှိ Myanmar အချိန် (12h AM/PM) chip ကို 10s တစ်ခါ refresh လုပ်ပြီး လက်ရှိအချိန်ကျရောက်နေသော booking/free slot ကို သီးသန့်အရောင်နှင့် `Now/ယခု` badge ဖြင့် highlight ပြသည်။ Public schedule တွင် live Myanmar clock (15s refresh), `is-now` highlight/legend နှင့် `nowTime` API field ပါသည် (`schedule.js?v=3`)။
- **Advance cancellation** — ပွဲမစမီ cancel လုပ်သော ပွဲများကို နေ့စဉ် cancelled count/list နှင့် day stats မှ ဖယ်ပြီး slot ပြန်လွတ်/ပြန်ဘွတ်ကင်ရသည်; cancelled record ကို မဖျက်ဘဲ သိမ်းထားပြီး မအမ်း deposit ဝင်ငွေဆက်တွက်သည်။ Late cancellation (cancel ချိန် ≥ start) က cancelled စာရင်း/count ထဲ ဆက်ပါသည်။ App `cancelledAt` ကို true UTC အဖြစ် သိမ်းသည်။
- **Admin owner delete** — Owner `Edit` modal အောက်က **Delete account…** → confirm နှစ်ဆင့်ဖြင့် `DELETE /admin/owners/:id`; owner + bookings/expenses/expenseCategories/settings ဖျက်ပြီး payments ကို audit အတွက် ချန်ထားသည် (admin payments တွင် `Deleted owner` + audit note)။ Old owner token `401 UNAUTHORIZED`, login/public link မအလုပ်လုပ်။ Admin assets `?v=14`။
- **Logo အသစ်** — App logo/splash/auth screen/PIN unlock screen (lock icon အစား logo), Android launcher icons, iOS AppIcon/LaunchImage, admin/public/privacy favicon နှင့် header logo အားလုံးကို new Soccer Field Ledger logo ဖြင့် အစားထိုးပြီး; web references `logo.png?v=2` (cache-bust)။
- Tests: server **67 pass / 9 suites**; Flutter **161 pass**; `flutter analyze`, server lint/typecheck clean။
- Production deploy: commit `main` push → Render auto-deploy (`5a60ab4`); `/api/v1/health`, admin `?v=14`, public `?v=3`, logo `?v=2` စစ်ပြီး real device တွင် `docs/device-testing.md` §12 အဆင့်ဆင့်စမ်းရန်။

---

## 9. Release Checklist

| Item | Status |
| ---- | ------ |
| Package id / display name | ✅ `com.soccerfieldledger.app` / Soccer Field Ledger |
| Android release signing config | ✅ `~/soccer-release.jks` + `app/android/key.properties` (git-ignored, 0600) |
| iOS bundle id | ✅ (build အတွက် Xcode/CocoaPods/Apple account လိုအပ်) |
| CI: server lint/typecheck/test/build + Docker build, app analyze/test/release APK | ✅ latest verified run passed |
| Server deploy files | ✅ `Dockerfile`, `.dockerignore`, `.env.example` |
| Full test suite | ✅ app **202** / server **109** (2026-12-30; Cloudflare R2 image storage `c70e776`; app unchanged since `1ce9378`) |
| Phone / transaction-ref validation deploy | ✅ commit `1ce9378` pushed; Render live verified (`/api/v1/auth/login` malformed phone → 400 validation; `/public/schedule.js?v=5` live); signed APK/AAB rebuilt + mirror verified |
| Cloudflare R2 image storage | 🟡 commit `c70e776` pushed; Render env `R2_*` + backup + `db:migrate-images -- --apply` ကျန်; လမ်းညွှန် `release.md` §4.2.1 / `launch-operator-checklist.md` §4.4 |
| Production server deploy | ✅ Render `https://soccer-7do8.onrender.com` (`/api/v1/health` → 200 db connected); commit `8f1ba0c` support chat + admin contact live verified (`/admin` `admin.css?v=19` + `admin.js?v=18` + `tab-support` + `support-threads` + `adminTelegramUrl`; `/api/v1/public/platform` `adminContactPhone` `09-450516036` / `adminTelegramUrl` `https://t.me/thant013` / locations 53; `/api/v1/support/messages` + `/api/v1/admin/support/threads` unauth 401); previous live check `0856e92` location pricing; previous live checks: `5a60ab4` logo/admin `?v=14`/public `?v=3`, production smoke PASS for account edit, conflict/validation, custom payment, pending guards, report shape; QA owners cleaned |
| Admin panel + pricing/payment info | ✅ `/admin` live; location pricing CRUD (52 default locations, fee 0) + owner location assign/filter + light/dark mode + senderName |
| Public schedule per-owner HTTPS link | ✅ `/schedule/:publicId` live; verified slots/phone/refresh |
| Privacy policy | ✅ `/privacy` live (my + en) |
| Signed release build | ✅ AAB 70,688,215 bytes (`e30d2641...9a9de9`) / APK 72,285,974 bytes (`f26d4a32...22489`) at `1ce9378` — Myanmar phone + transaction-ref validation ပါပြီး; signing cert SHA-256 `41fec8b9...1a387a`; local copies `~/Desktop/SoccerFieldLedger-v1.0.0-release.aab/.apk`; APK mirror `https://litter.catbox.moe/3bri2o.apk` (72h, verified; expired); **direct phone download** `https://soccer-7do8.onrender.com/public/downloads/SoccerFieldLedger-v1.0.0-release.apk` (`7b327b8`; Render live verified, Content-Length 72,285,974 + SHA-256 `f26d4a32...22489` match); Render env var `FIREBASE_SERVICE_ACCOUNT_BASE64` configured |
| Emulator QA — owner flows | ✅ register/login/PIN/recovery/home/settings/public link/billing submit/history/sign-out/relogin/restart |
| Emulator QA — admin flows | ✅ approve/reject (+409 repeat), extend, suspend/activate, read-only banner, app refresh |
| Emulator QA — offline sync | ✅ airplane mode booking saved locally → reconnect auto sync → server verified, no duplicates |
| Emulator QA — 12-hour AM/PM display | ✅ app booking form/dropdown/settings expiry + public schedule live |
| Emulator QA — Requirements ၄–၇ | ✅ custom category add/delete/sync/report; app dark/light theme; booking default 15,000; billing plan chips + senderName; admin plan editor/dark mode (CSP-safe persistence) |
| Upgrade path QA | ✅ v5-app data → new v6 APK installed over signed old build; PIN unlock, data kept, new Settings sections appear |
| Real device QA (Android + iOS) | ⏳ device လိုအပ် — biometric, Keychain/Keystore, airplane mode; new Delete/auto-delete/10-min hold/notices/phone notification (`docs/device-testing.md` §13.4), location-based pricing/admin UI/owner billing (`§14`), support chat/contact buttons (`§15`), Myanmar phone + transaction-ref validation (`§16`) ကို new signed APK ဖြင့် စမ်းရန် |
| Atlas cluster + connection | ✅ production Atlas connected |
| Atlas backup/monitoring | 🟡 `npm run db:backup` / `db:restore` scripts + first production backup (2026-12-21) ✅; Atlas Backup (paid) + alerts/uptime monitor ဖွင့်ရန် ကျန် |
| Render paid instance / cold start | ⏳ free plan ~60–70s cold start — launch မတိုင်မီ upgrade စဉ်းစားရန် |
| Legacy pre-SaaS data decision | ⏳ bookings 6 / expenses 4 / settings 1 (owner မရှိ) — migrate or archive/delete |
| Owner Delete/auto-delete/notices/phone notification deploy | 🟡 code + tests verified; commit/push/Render deploy + signed APK/AAB rebuild ကို user confirm ပြီးမှ လုပ်ရန် |
| Store upload / release notes | ⏸ ခဏရပ်ထား — real device ကို signed APK direct install ဖြင့် အရင်စမ်းမည်; နောက်မှ Play Console account + listing assets/screenshots + AAB upload |
| iOS release | ⏳ Xcode + CocoaPods + Apple Developer account |

### QA summary (2026-12-20 – 2026-12-21)

- Phase 10 end-to-end emulator QA (Pixel_8a + Render production API + release APK):
  owner register/login, PIN + recovery local, public schedule link, owner phone,
  booking + auto-complete, sync pull/push, sign-out/relogin/restart, billing payment
  submit/history, admin approve/reject/extend/suspend/activate, read-only mode, and
  airplane-mode offline booking → reconnect auto sync.
- Bugs found and fixed during QA: (1) auth screen `Overlay` crash from tooltips —
  fixed with keyed `ScaffoldMessenger` + nested `Navigator` in `auth_gate.dart`;
  (2) after sign-out the next login landed on Settings instead of Home — router
  reset via `ref.listen(authControllerProvider)` in `app.dart`. Commit `6813744`.
- QA test accounts/data (QA Owner, Offline QA, Time QA) were removed from Atlas after
  verification; legacy pre-SaaS data remains untouched pending a decision.
- Reminder: rotate `ADMIN_PASSWORD` in Render after any sharing; never commit `.env`,
  `key.properties`, or keystore.
