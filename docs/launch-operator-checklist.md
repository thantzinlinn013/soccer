# Launch Operator Checklist — Soccer Field Ledger

> **အတွက်:** Live server ကို စီမံသူ (owner/operator) ကိုယ်တိုင် လုပ်ရမည့်အလုပ်များ
> အဆင့်ဆင့်။ Code ပိုင်းကို developer က လုပ်ပြီးသားဖြစ်ပြီး ဒီစာရွက်က သင့် account /
> dashboard ထဲမှာ သင်ကိုယ်တိုင် နှိပ်ရမည့်အရာများသာ ဖြစ်သည်။
>
> **လက်ရှိအခြေအနေ (2026-12-30):** Production server live
> `https://soccer-7do8.onrender.com`; R2 image storage code deploy live verified
> (`/api/v1/health` → `"imageStorage":"inline"`, `schedule.js?v=6`) — **Cloudflare R2
> env ထည့်ခြင်းနှင့် legacy image migration ကျန်သည်**; signed release APK ကို real Android
> device မှာ စမ်းမည်; **Play Store upload ကို ခဏရပ်ထားပြီး direct APK ဖြင့် စမ်းသုံးမည်။**
>
> **Last updated:** 2026-12-30

**အရေးကြီး:** Password, PIN, recovery code, `JWT_SECRET`, `MONGODB_URI`,
`ADMIN_PASSWORD`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` တို့ကို
chat/email/screenshot ထဲ မပို့ပါနဲ့။

---

## 1. အရင်ဆုံးလုပ်ရန် — Admin Password အသစ်ပြောင်းခြင်း (🔴 မဖြစ်မနေ)

Admin password ကို ယခင်က chat မှာ မျှဝေခဲ့ဖူးလို့ **အခုပဲ အသစ်ပြောင်းပါ**။

1. Browser မှာ https://dashboard.render.com ဖွင့်ပြီး login ဝင်ပါ။
2. Service **`soccer-7do8`** (သို့မဟုတ် သင့် service နာမည်) ကို နှိပ်ပါ။
3. ဘေးဘောင် **Environment** ကို နှိပ်ပါ။
4. **`ADMIN_PASSWORD`** ကို ရှာပြီး **Edit** နှိပ်ပါ။
5. အသစ်ထည့်ပါ — အနည်းဆုံး **၁၆ လုံး** (အက္ခရာ အကြီး/အသေး + နံပါတ် + သင်္ကေတ ရောပါ)။
   - ဥပမာ password manager က random generate လုပ်တဲ့ password ကို သုံးပါ။
   - ဒီ password ကို **password manager** (Bitwarden / 1Password / iCloud Keychain) ထဲ သိမ်းပါ။
6. **Save Changes** ကို နှိပ်ပါ → Render က အလိုလို redeploy လုပ်မည် (၁–၂ မိနစ် စောင့်ပါ)။
7. Redeploy ပြီးရင် https://soccer-7do8.onrender.com/admin မှာ password အသစ်နဲ့ login ဝင်ပြီး
   အတည်ပြုပါ။ Password အဟောင်းနဲ့ မဝင်နိုင်တော့ကြောင်း သေချာပါ။
8. `ADMIN_USERNAME` ကို မပြောင်းချင်ရင် ထားနိုင်သည် (default `admin`)။

> Environment ကို Save လုပ်ရင် server restart ဖြစ်ပြီး ခဏ (cold start) စောင့်ရနိုင်သည်။
> Owner data မပျက်ပါ။

---

## 2. Real Device စမ်းသပ်ခြင်း

အသေးစိတ်ကို **`docs/device-testing.md`** မှာ အဆင့်ဆင့်ရေးထားပါတယ်။ အကျဉ်းချုပ်:

1. APK ကို ဖုန်းဆီ ရယူပါ — ဖုန်း browser မှာ
   **`https://soccer-7do8.onrender.com/public/downloads/SoccerFieldLedger-v1.0.0-release.apk`**
   ဖွင့်ပြီး download လုပ်ပါ (သို့မဟုတ် Mac ပေါ်မှာ `~/Desktop/soccer field ledger/SoccerFieldLedger-v1.0.0-release.apk`
   ကို Telegram/USB ဖြင့် ပို့ပါ)။
2. ဖုန်းမှာ APK install လုပ်ပါ (Allow from this source → Install → Play Protect ဆို Install anyway)။
3. App ဖွင့် → Create account (၇ ရက် trial) → PIN ၆ လုံး → recovery code မှတ်ထား → Home။
4. Booking/expense/report, public link, Billing, Admin reject/suspend/activate, Airplane mode,
   Sign out → login စမ်းပါ။
5. စမ်းပြီးရင် checklist ကို ဖြည့်ပြီး bug တွေ့ရင် screenshot + အဆင့်လိုက် ဖြစ်စဉ် ပို့ပါ။

---

## 3. Render Plan (Cold Start လျှော့ရန် — ရွေးချယ်နိုင်သည်)

Render **Free** plan က idle ပြီးရင် ~၆၀–၇၀ စက္ကန့် စောင့်ရသည်။ စမ်းသပ်စဉ် ဒါက ပုံမှန်ပါ။
Owner များ နေ့စဉ်သုံးမည့်အချိန်ရောက်ရင်:

1. Render Dashboard → service **`soccer-7do8`** → **Settings** → **Instance Type** (သို့ **Plan**)။
2. **Starter** (paid) သို့ upgrade လုပ်ပါ → billing/payment method ထည့်ပါ။
3. Save → redeploy ပြီးနောက် cold start မရှိတော့ကြောင်း စမ်းပါ။

> ငွေမကုန်ချင်သေးရင် စမ်းသပ်စဉ် Free plan နဲ့ပဲ ဆက်ထားနိုင်သည်။

---

## 4. Backup & Monitoring (အရေးကြီး)

### 4.1 MongoDB Atlas Backup
1. https://cloud.mongodb.com → login → Project → Cluster ကို ဝင်ပါ။
2. **Backup** tab ကို ကြည့်ပါ။
   - **M10 အထက် (paid) cluster** ဆိုရင် → **Enable Cloud Backup** / backup policy ဖွင့်ပါ;
     retention (ဥပမာ ၇ ရက်) သတ်မှတ်ပါ။
   - **M0 Free cluster** ဆိုရင် automated cloud backup မပါပါ။ ရွေးချယ်စရာ:
     - **A.** Paid tier (M10+) သို့ upgrade လုပ်ပြီး automated backup ဖွင့်ပါ။
     - **B.** (အခမဲ့) အောက်က command နဲ့ backup ထုတ်ပြီး လစဉ်/အပတ်စဉ်
       ကိုယ့် computer / Google Drive / external drive မှာ သိမ်းပါ။
3. Backup ရလားဆိုတာ တစ်ခါ ပြန်စစ်ပါ (restore စမ်းရင် ပိုကောင်း)။

### 4.1.1 Backup ထုတ်ယူခြင်း (အခမဲ့ — script အသင့်ရှိပြီး)

အောက်က command ကို Mac Terminal မှာ run ပါ (production Atlas ကို **ဖတ်ရုံသာ** ဖတ်ပြီး
`server/backups/<timestamp>/` မှာ JSON ဖိုင်များ သိမ်းပေးသည် — data ကို မပြောင်းပါ):

```bash
cd ~/soccer/server
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
npm run db:backup
```

- ထွက်လာမည့် folder ကို Mac ပေါ်မှာ Google Drive / external drive သို့ copy လုပ်ပြီး သိမ်းပါ။
- ပထမဆုံး backup ကို 2026-12-21 မှာ ထုတ်ပြီးသား ဖြစ်သည် (`server/backups/` — git မတင်ရန် `.gitignore` လုပ်ထား)။
- **ပြန်လည်ထည့်သွင်းရန် (restore) — ဂရုတစိုက်:** လက်ရှိ data ကို `--drop` နဲ့ အစားထိုးမည်ဖြစ်လို့
  ကျွန်တော်တို့ကို အရင်မေးပါ။ Script က `--yes` မပါရင် ဘာမှမလုပ်ပါ;
  data ရှိနေပြီးသား collection ကို `--drop` မပါရင် ငြင်းပယ်ပါသည်။
  ```bash
  # ဥပမာ — မ run မီ သေချာစဉ်းစားပါ
  npm run db:restore -- backups/2026-12-21T08-05-33-538Z --yes
  ```

### 4.2 Atlas Alerts
1. Atlas → Project → **Alerts** (သို့ **Project Settings → Alerts**)။
2. Email alert ထည့်ပါ — cluster down / disk usage / connection spike စသည့် alert များ။
3. Alert လက်ခံမည့် email ကို စစ်ပါ။

### 4.3 Uptime Monitor (ရွေးချယ်နိုင်သည်)
1. https://uptimerobot.com (သို့ Better Stack) မှာ free account ဖွင့်ပါ။
2. **Add New Monitor** → Type **HTTP(s)** → URL:
   `https://soccer-7do8.onrender.com/api/v1/health`
3. Interval **5 minutes** → alert email ထည့်ပါ။
4. ဒီ monitor က server down ဖြစ်ရင် email ပို့မည်; free Render ကို နိုးနေစေဖို့လည်း
   အထောက်အကူပြုနိုင်သည် (သို့သော် paid plan လောက် မအာမခံပါ)။

### 4.4 Cloudflare R2 image storage (QR/slip) — setup + migration

Image များကို MongoDB base64 မဟုတ်ဘဲ Cloudflare R2 တွင် သိမ်းမည်။ App rebuild မလို။
Code (`c70e776`) က Render ပေါ် deploy ပြီးသားဖြစ်သည်; အောက်ပါအဆင့်များကို သင်ကိုယ်တိုင် လုပ်ရမည်။

**A. R2 bucket + API token ဖန်တီးခြင်း**

1. https://dash.cloudflare.com → **R2 Object Storage** → **Create bucket** (ဥပမာ `soccer-field-images`)။
2. Bucket → **Settings** → **Public access**:
   - **R2.dev subdomain** ကို Enable လုပ်ပြီး `https://pub-xxxxxxxx.r2.dev` copy (အမြန်ဆုံး; owner များလာရင် custom domain ရွှေ့ပါ);
   - သို့မဟုတ် **Connect Domain** ဖြင့် ကိုယ်ပိုင် domain ချိတ်ပါ။
   - Bucket listing မဖွင့်ပါနှင့်။
3. R2 → **Manage R2 API Tokens** → **Create API Token** → permission **Object Read & Write**၊ ဒီ bucket အတွက်သာ scope → **Access Key ID** နှင့် **Secret Access Key** copy (Secret ကို တစ်ခါပဲ ပြ)။
4. **Account ID** ကို R2 Overview / sidebar မှ ယူပါ။

**B. Render Environment ထည့်ခြင်း**

1. Render → service `soccer-7do8` → **Environment** → အောက်ပါ ၅ ခု ထည့်ပါ:
   - `R2_ACCOUNT_ID`
   - `R2_ACCESS_KEY_ID`
   - `R2_SECRET_ACCESS_KEY`
   - `R2_BUCKET_NAME`
   - `R2_PUBLIC_BASE_URL` (`https://pub-xxxxxxxx.r2.dev` သို့ custom domain; အဆုံးမှာ `/` မထည့်ပါ)
2. Save → Render redeploy စောင့်ပါ။
3. စစ်ဆေးခြင်း — `https://soccer-7do8.onrender.com/api/v1/health` တွင် `"imageStorage":"r2"` ပြရမည်။
   - `"inline"` = R2 env မသိမ်းရသေးပါ (image များ base64 အတိုင်း ဆက်သိမ်းနေသည်);
   - R2 var တစ်ပိုင်းတစ်စပ်သာ ထည့်ထားရင် server က boot မတက်ဘဲ deploy log တွင် error ပြမည် — var ၅ ခုလုံး အမည်ပေါင်းစုံ စစ်ပါ။
4. Owner app Settings → Online booking → **QR ပုံအသစ်** save → `GET /settings` ၏ `paymentQrImage` သည် `https://...` URL ဖြစ်ကြောင်း စစ်ပါ။
5. Public page မှ slip ပါ payment တင် → Owner app requests detail တွင် slip ပုံပြ + `GET /online-bookings` ၏ `payment.slipImage` သည် `https://...` URL ဖြစ်ကြောင်း စစ်ပါ။

**C. ရှိပြီးသား base64 image များကို R2 ရွှေ့ခြင်း (🔴 backup + အတည်ပြုချက်မှသာ)**

1. Mac ရဲ့ `~/soccer/server/.env` (git-ignored) တွင် `MONGODB_URI` နှင့် `R2_*` ငါးခု ထည့်ပါ (Render ထဲက values ကို copy; chat မပို့ရ)။
2. **Backup အရင် ထုတ်ပါ** (`§4.1.1`):
   ```bash
   cd ~/soccer/server
   export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
   npm run db:backup
   ```
   ထွက်လာသော `server/backups/<timestamp>/` ကို စစ်ပြီး Drive/external drive သို့ copy လုပ်ပါ။
3. **Dry-run** (ဘာမှ မတင်၊ မပြောင်း — အရေအတွက်သာ ပြ):
   ```bash
   npm run db:migrate-images
   ```
4. ကျွန်တော်တို့ကို dry-run output ပို့ပြီး **အတည်ပြုချက် ရမှသာ**:
   ```bash
   npm run db:migrate-images -- --apply
   ```
   - Script က `settings.paymentQrImage` နှင့် `onlinebookings.payment.slipImage` ထဲက data URL များကိုသာ R2 တင်၍ URL ဖြင့် အစားထိုးမည်။ https URL များကို ကျော်မည်။
   - ပျက်သွားရင် ထပ်မံ run နိုင်သည် (ပြီးသား URL များ ထပ်မတင်)။ `failed 0` ဖြစ်ကြောင်း စစ်ပါ။
5. Owner app/Public page တွင် QR နှင့် slip အဟောင်းများ ဆက်ပြမနေလား စစ်ပါ။
   - **မလုပ်ရ:** backup မရှိဘဲ `--apply` မလုပ်ရ; R2 Secret Key ကို chat/screenshot/git မထည့်ရ။

---

## 5. Legacy (Pre-SaaS) Data — ဆုံးဖြတ်ရန်

လက်ရှိ production Atlas `soccer` DB မှာ **ownerId မပါတဲ့** အဟောင်း data ကျန်နေသည်:

- bookings **6**
- expenses **4**
- settings **1**

ဒီ data တွေက အခု owner account အသစ်တွေရဲ့ app မှာ **မပေါ်ပါ** (သီးသန့်ဖြစ်နေသည်)။
ရွေးချယ်စရာ ၃ မျိုး:

| ရွေးချယ်မှု | လုပ်ရမည် | မှတ်ချက် |
| ---------- | -------- | -------- |
| **A. ဒီအတိုင်းထားမည် (အကြံပြု — စမ်းသပ်စဉ်)** | ဘာမှမလုပ်ရ | Data မပျက်; ဘယ်သူ့မှ မမြင်ရ; နောက်မှ ဆုံးဖြတ်နိုင် |
| **B. Backup ထုတ်ပြီး ဖျက်မည်** | ကျွန်တော်တို့ကို "legacy data backup ထုတ်ပြီး ဖျက်ပါ" ဟု အတည်ပြုပြောပါ | Backup JSON ကို သင့်ဆီပေးမည်; ပြီးမှ DB ထဲက ဖျက်မည် |
| **C. Owner account အသစ်အောက် ရွှေ့မည်** | အရင် app မှာ owner account တစ်ခု register လုပ်ပါ → ဖုန်းနံပါတ်ကို ကျွန်တော်တို့ကို ပြောပါ (password မပြောပါနဲ့) | Legacy bookings/expenses/settings ကို အဲဒီ owner အောက် ရွှေ့ပေးမည်; ပြီးရင် app မှာ ပေါ်လာမည် |

> **မည်သည့်ရွေးချယ်မှုမဆို သင့်အတည်ပြုချက်မရဘဲ legacy data ကို မဖျက်ပါ။**

---

## 6. Pricing & Payment Info ပြင်ဆင်ခြင်း

1. https://soccer-7do8.onrender.com/admin → login။
2. **Pricing & payment info** tab။
3. ပြင်နိုင်သည့်အရာ —
   - **Locations & monthly fees (MMK):** Region/State · Township တစ်ခုချင်းစီရဲ့ monthly fee သတ်မှတ်ခြင်း (default starter locations ၅၂ ခု fee 0 ဖြင့် ကြိုထည့်ထား; add/edit/delete လုပ်နိုင်; location ဖျက်လျှင် ထို location ရှိ owners unassign ဖြစ်ပြီး payment blocked ဖြစ်မည်)
   - **Admin contact (shown to owners):** Admin ဖုန်းနံပါတ် (default `09-450516036`), Telegram link (default `https://t.me/thant013`), Note — owner app ရဲ့ Billing blocked notice (Telegram/Call/Chat) နှင့် Settings → Contact admin တွင် ပြသည်။
   - KBZPay / WavePay အကောင့်အမည်နှင့် ဖုန်း, bank အချက်အလက်, instructions။

   Owner ကိုယ်တိုင်ရွေးသော custom months ကျသင့်ငွေသည် **ထို owner ရဲ့ location monthly fee × months** ဖြစ်သည်။
4. User management → owner ကို **Location…** ဖြင့် သက်ဆိုင်ရာ Region · Township assign လုပ်ပါ။
5. **Save** နှိပ်ပါ။
6. App → Billing → refresh → Location card, monthly fee, အချက်အလက် အသစ်ပေါ်လား စစ်ပါ။
7. ⚠️ **Owner ကို location မသတ်မှတ်ရသေးရင် / location fee 0 ဖြစ်နေရင်** owner app က
   contact-admin notice နှင့် **Telegram / Call / Chat** ခလုတ်များ ပြပြီး payment submit ပိတ်ထားမည်
   (`PRICING_NOT_SET`) — location နှင့် fee သတ်မှတ်ထားကြောင်း သေချာပါ။
8. Owner က Admin ကို **Settings → Contact admin → Admin chat** မှ စာပို့နိုင်သည်; Admin panel →
   **Support** tab တွင် thread များကို ဖတ်/ပြန်နိုင်သည် (unread badge ပါ)။ Admin contact info ကို
   **Pricing & payment info → Admin contact** တွင် အချိန်မရွေး ပြင်နိုင်သည်။
9. ⚠️ **FCM push notifications (Render env var):** Firebase Console → Project settings → Service accounts
   မှ service account JSON ကို base64 လုပ်ပြီး Render service ၏ Environment ထဲတွင်
   `FIREBASE_SERVICE_ACCOUNT_BASE64` အဖြစ် ထည့်ပါ (local အတွက် `FIREBASE_SERVICE_ACCOUNT_PATH`)။
   မထည့်ထားရင် server က push ကို disable လုပ်ထားမည် (app/API အလုပ်တော့ ဆက်လုပ်သည်)။
   ထည့်ပြီးနောက် Render redeploy → owner app unlock → `/push/register` ခေါ်ပြီး token သိမ်းထားကြောင်း
   DB `pushTokens` collection တွင် စစ်ပါ။

---

## 7. App ဖြန့်ဖြူးခြင်း (Play Store မတင်သေးဘဲ)

**လက်ရှိနည်းလမ်း:** Signed release APK ကို တိုက်ရိုက်ပို့ခြင်း (sideload)။

- APK file (phone direct download): **`https://soccer-7do8.onrender.com/public/downloads/SoccerFieldLedger-v1.0.0-release.apk`** (72,285,974 bytes ≈ 69 MB; Render live verified SHA-256 match)
  - Local copy: `~/Desktop/soccer field ledger/SoccerFieldLedger-v1.0.0-release.apk`
- SHA-256: `f26d4a326b8605629224636934594448cc6377ae66cb4697ef7e3386b3722489` (build at `1ce9378`)
- **မှတ်ချက်:** 72 MB APK ကို repo ထဲ `server/public/downloads/` တွင် ယာယီ host ထားသည်; R2/Play Store စတင်တဲ့အခါ ရွှေ့/ဖယ်ရှားနိုင်သည် (repo history တွင် ကျန်နိုင်သည်)။
- Build အသစ်ပြန်ထုတ်ရင် (code ပြင်ပြီး) — ကျွန်တော်တို့က signed AAB/APK ပြန် build ပေးမည်;
  APK version ကို `app/pubspec.yaml` (`version: 1.0.0+1`) မှာ build တိုင်း +1 တင်ပါ။
- Owner တစ်ဦးကို ပို့ရင် — APK + `docs/device-testing.md` (သို့ short install instructions) ကို ပို့ပါ။
- **မပို့ရ:** `~/soccer-release.jks`, `app/android/key.properties`, `server/.env`,
  admin password, owner password/PIN။

**Play Store upload (နောက်မှ — လိုအပ်တာများ):**
- Google Play Console account (one-time $25)
- App icon, feature graphic, ဖုန်း screenshots, short/full description
- Privacy Policy URL — ✅ `https://soccer-7do8.onrender.com/privacy`
- Data Safety form
- Signed AAB — `app/build/app/outputs/bundle/release/app-release.aab`
- Version/build number တိုး → AAB upload → review စောင့်

---

## 8. Security & Maintenance

- [ ] `ADMIN_PASSWORD` အသစ်ပြောင်းပြီး password manager မှာ သိမ်း
- [ ] `~/soccer-release.jks` နှင့် password ကို လုံခြုံတဲ့ backup (encrypted drive / password manager) ၂ နေရာ သိမ်း
- [ ] `server/.env` ကို git မတင်မိကြောင်း သေချာ (`git status` မှာ မပေါ်ရ)
- [ ] Admin panel ကို မျှဝေကွန်ပျူတာမှာ သုံးပြီးရင် **Logout** နှိပ်
- [ ] Owner password များကို admin က မသိရှိရန် (owner ကိုယ်တိုင် သတ်မှတ်)
- [ ] Atlas DB user password ကို လိုအပ်ရင် rotate (Render `MONGODB_URI` ပါ ပြောင်းရမည်)
- [ ] `JWT_SECRET` rotate လုပ်ရင် owner/admin token အားလုံး သက်တမ်းကုန်မည် (အားလုံး ပြန် login ရမည်)

---

## 9. iOS (နောက်မှ)

iOS build အတွက် လိုအပ်သည်:
- macOS မှာ **Xcode.app** + **CocoaPods** (လက်ရှိ Mac မှာ မရှိသေးပါ)
- **Apple Developer Program** ($99/year)
- `flutter build ipa --release` → TestFlight / App Store Connect

Android ကို အရင် real device စမ်းပြီး အသုံးပြုသူ feedback စုပြီးမှ iOS ကို လုပ်တာ အမြန်ဆုံးပါ။

---

## 10. သင် လုပ်ရမည့်အလုပ်များ — အကျဉ်းချုပ် (အစဉ်လိုက်)

1. [ ] **Render → Environment → `ADMIN_PASSWORD` အသစ်ပြောင်း** → Save → admin login စစ် (🔴 ဒီနေ့)
2. [ ] **Real device စမ်းသပ်** — `docs/device-testing.md` အတိုင်း APK install → account → flows → checklist ဖြည့်
3. [ ] Bug တွေ့ရင် screenshot + အဆင့်လိုက်ဖြစ်စဉ် ပို့ → ကျွန်တော်တို့ ပြင်မည်
4. [ ] **Legacy data** ရွေးချယ်မှု ပြော (A ထားမည် / B backup+ဖျက် / C owner အောက်ရွှေ့)
5. [ ] **Atlas Backup + Alerts** စစ်/ဖွင့် (M0 ဆိုရင် `npm run db:backup` နဲ့ လစဉ် backup ထုတ်ပြီး Drive မှာ သိမ်း / သို့ upgrade ရွေး)
6. [ ] **Cloudflare R2 image storage** — bucket + API token ဖန်တီး → Render `R2_*` ၅ ခု ထည့် → health `"imageStorage":"r2"` စစ် → backup → dry-run → အတည်ပြုပြီး `db:migrate-images -- --apply` (`§4.4`)
7. [ ] (ရွေးချယ်) **Render paid plan** upgrade — cold start မလိုချင်ရင်
8. [ ] (ရွေးချယ်) **UptimeRobot** monitor ထည့်
9. [ ] စမ်းသပ်ပြီး အဆင်ပြေရင် **အမှန်တကယ်သုံးမည့် owner account** ဖွင့် + pricing/payment info စစ်
10. [ ] နောင်အခါ **Play Store upload** (Play Console account + screenshots + AAB)
