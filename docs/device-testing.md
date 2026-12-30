# Real Android Device Testing Guide — Soccer Field Ledger

> **အတွက်:** Android ဖုန်းတစ်လုံးမှာ signed release APK ကို install လုပ်ပြီး
> app + admin panel + public schedule ကို စမ်းသုံးသူများအတွက် အဆင့်ဆင့်လမ်းညွှန်။
> **Last updated:** 2026-12-24
> **App version:** `1.0.0 (build 1)` · **Server:** `https://soccer-7do8.onrender.com`

> **မလုပ်ရ:** `ADMIN_PASSWORD`, owner password, PIN, recovery code, `server/.env`,
> `key.properties` နဲ့ `~/soccer-release.jks` တို့ကို ဘယ်သူ့ကိုမှ မပို့ပါနဲ့။
> Bug report ပို့တဲ့အခါ screenshot + ဖြစ်တဲ့အဆင့်ကိုသာ ပို့ပါ။

---

## 0. လိုအပ်တာများ (What you need)

| လိုအပ် | အသေးစိတ် |
| ------ | --------- |
| Android ဖုန်း | **Android 7.0 (API 24) နှင့် အထက်**; Play Store app မလိုပါ |
| အင်တာနက် | Wi-Fi သို့မဟုတ် mobile data (စမ်းသပ်စဉ်) |
| APK file | Mac ပေါ်မှာ **`~/Desktop/SoccerFieldLedger-v1.0.0-release.apk`** (၆၂ MB) |
| Browser | Admin panel အတွက် ဖုန်း/ကွန်ပျူတာ browser (Chrome/Safari) |
| မှတ်စုစာအုပ် | Recovery code, test account ဖုန်း/စကားဝှက်, bug ဖြစ်တဲ့အချိန် ရေးထားရန် |

**APK SHA-256 (optional စစ်ရန်):**
`61b8d46157a5ebace28c119561787238621676786a4a07c42a5af5ce4f1e1a32`

> Server က Render free plan ဖြစ်လို့ **ရက်သတ္တပတ်အတွင်း ပထမဆုံးဖွင့်ချိန်/ idle ပြီးနောက်
> ပထမ request မှာ ~၆၀–၇၀ စက္ကန့်** စောင့်ရနိုင်ပါတယ်။ Loading ပြနေတာ ပုံမှန်ပါ —
> app ကို ပိတ်မပစ်ဘဲ ၂ မိနစ်အထိ စောင့်ပါ။ Error တက်ရင် ၁ မိနစ်နေပြီး ထပ်စမ်းပါ။

---

## 1. APK ကို ဖုန်းဆီ ပို့ခြင်း

နည်းလမ်း **တစ်ခုခု** ရွေးပါ:

### နည်းလမ်း A — Google Drive / Telegram (အလွယ်ဆုံး)
1. Mac မှာ Google Drive (သို့) Telegram ကို ဖွင့်ပါ။
2. `Desktop` ထဲက **`SoccerFieldLedger-v1.0.0-release.apk`** ကို upload / ကိုယ့်ကိုယ်ကို ပို့ပါ။
3. ဖုန်းမှာ အဲဒီ link/file ကို ဖွင့်ပြီး **Download** လုပ်ပါ။
4. ဖုန်း **Files / Downloads** ထဲမှာ APK ရောက်လာမည်။

### နည်းလမ်း B — USB cable
1. ဖုန်းကို USB နဲ့ Mac မှာ ချိတ်ပါ။
2. ဖုန်း screen ပေါ်က USB notification → **File transfer / MTP** ကို ရွေးပါ
   (မပေါ်ရင် ဖုန်း Settings → Connected devices → USB → File transfer)။
3. Mac မှာ **Android File Transfer** app မရှိရင် အရင်ထည့်ပါ (optional) —
   ဒါမှမဟုတ် နည်းလမ်း A ကို သုံးတာ ပိုလွယ်ပါတယ်။
4. APK ကို ဖုန်း **Download** folder ထဲ copy လုပ်ပါ။

---

## 2. APK ကို Install လုပ်ခြင်း

1. ဖုန်းရဲ့ **Files** (သို့) **Downloads** ကို ဖွင့်ပြီး
   `SoccerFieldLedger-v1.0.0-release.apk` ကို နှိပ်ပါ။
2. **"Install unknown apps / Allow from this source"** မေးရင်:
   - **Settings** → toggle **Allow from this source** ကို ဖွင့်ပါ → Back နှိပ် → **Install**။
3. **Play Protect** က "app ကို မသိပါ / Install anyway?" မေးရင်:
   - **More details** → **Install anyway** (Play Store ကနေ မဟုတ်ဘဲ တိုက်ရိုက် APK ဖြစ်လို့ ပုံမှန်ပါ)။
4. **Open** ကို နှိပ်ပြီး app ဖွင့်ပါ။
5. Launch screen မှာ **Soccer Field Ledger** icon/နာမည် ပေါ်လာမည်။

> **"App not installed" / signature conflict** ဖြစ်ရင် — ဖုန်းထဲမှာ အရင် debug version
> ရှိနေလို့ပါ။ Settings → Apps → Soccer Field Ledger → **Uninstall** လုပ်ပြီး ထပ်တင်ပါ။
> (Uninstall လုပ်ရင် ဖုန်းထဲက local data ပျက်မည်; server data မပျက်ပါ။)

---

## 3. Account ဖွင့်ခြင်း → PIN → Home

1. App ဖွင့်ရင် **Welcome** screen — ဘာသာစကား **မြန်မာ / English** ရွေးနိုင်သည်။
2. **အကောင့်ဖွင့်ရန် / Create account** ကို နှိပ်ပါ။
3. ဖြည့်ပါ:
   - **ကွင်းပိုင်ရှင် အမည် / Owner name** — သင့်နာမည်
   - **ကွင်းအမည် / Field name** — ကွင်းနာမည်
   - **ဖုန်းနံပါတ် / Phone** — မတူတဲ့ နံပါတ် (ဥပမာ `09xxxxxxxxx`)
   - **စကားဝှက် / Password** — အနည်းဆုံး ၆ လုံး (လုံခြုံတဲ့ password သုံးပါ)
4. **အကောင့်ဖွင့်မည်** ကို နှိပ်ပါ။ Render cold start ဆိုရင် spinner ~၁ မိနစ်ခန့် စောင့်ပါ။
5. **PIN သတ်မှတ်** screen — ၆ လုံး PIN နှစ်ခါ ရိုက်ပါ (ဥပမာ `123456` မဟုတ်ဘဲ ကိုယ်မှတ်နိုင်တဲ့ PIN)။
6. **Recovery code** screen — ကုဒ် (ဥပမာ `XXXX-XXXX-XXXX`) ကို **တစ်ခါပဲ ပြမည်**။
   စာရွက်/မှတ်စုထဲ ရေးထားပါ → **သိမ်းထားပြီးပါပြီ** အမှန်ခြစ် → **ဆက်လုပ်**။
7. **Home** ရောက်ပါပြီ။ (Register လုပ်ပြီး **၇ ရက် free trial** ရပါသည်။)

### စစ်ရန် — Lock screen
- App ကို recent apps ကနေ ပိတ်ပြီး ပြန်ဖွင့်ပါ → **PIN unlock** screen ပေါ်လား?
- PIN မှန် → Home ရလား?
- PIN မှား ၅ ကြိမ် → ၃၀ စက္ကန့် cooldown ပြီးမှ ပြန်ထည့်နိုင်လား? (device local only)
- **မမှတ်မိရင်:** recovery code နဲ့ PIN ပြန်သတ်မှတ်နိုင်သည်; recovery code မရှိရင် app ထဲက data ပြန်မရနိုင်ပါ။

---

## 4. Biometric စမ်းခြင်း (ဖုန်းမှာ fingerprint/face ရှိရင်)

1. ဖုန်း Settings မှာ fingerprint/face unlock သတ်မှတ်ထားကြောင်း သေချာပါ။
2. App → **ဆက်တင် / Settings** → **လုံခြုံရေး / Security** → **Biometric ဖွင့်ခြင်း** switch ကို ဖွင့်ပါ။
3. App ကို ပိတ်ပြီး ပြန်ဖွင့်ပါ → biometric prompt ပေါ်လား? လက်ရာထိုး/မျက်နှာပြပြီး unlock လုပ်ပါ။
4. Switch မဖွင့်နိုင်ရင်/emulator လို "biometric မရပါ" ပြရင် — ဖုန်း model + screenshot ကို မှတ်ထားပါ။

---

## 5. Booking / Expense / Report စမ်းခြင်း

### 5.1 Booking
1. Home ရဲ့ **ပွဲအသစ် / New booking** (FAB) ကို နှိပ်ပါ။
2. ဖြည့်ပါ: အသင်းနာမည်, ဖုန်း (optional), **ရက်စွဲ** (မနက်ဖြန် ရွေးပါ),
   **စတင်ချိန်** — dropdown မှာ `6:00 AM`, `12:00 PM`, `7:00 PM` စသဖြင့် **AM/PM** ပြရမည်။
3. ပြီးဆုံးချိန် — ဥပမာ `8:00 PM · ၁ နာရီ` ပြရမည်။
4. ဈေးနှုန်း (ဥပမာ `50000`), စပေါ (optional), မှတ်ချက် → **သိမ်းမည်**။
5. Home တွင် booking ပေါ်လား? နှိပ်ပြီး edit လုပ်ကြည့်ပါ (ဈေးနှုန်း ပြောင်း → save)။
6. **ပြီးစီး / Mark completed** ကို နှိပ်ပါ → Home ဝင်ငွေ တိုးလား?
7. နောက် booking တစ်ခုဖန်တီးပြီး **ဖျက်သိမ်း / Cancel** စမ်းပါ (deposit refund toggle ပါ)။
   Cancel လုပ်ရင် မှတ်တမ်း မပျက်ဘဲ cancelled status ဖြစ်ရမည်။

### 5.2 Expense
1. Home → **ထွက်ငွေ စာရင်း / Expenses** → **ထွက်ငွေ အသစ်**။
2. Category (မီးဖိုး/ရေဖိုး/...), ပမာဏ, မှတ်ချက် → save။
3. Edit စမ်းပါ။
4. Delete လုပ်ပါ → list ထဲက ပျောက်သွားပေမယ့် report မှာ မပါတောက်ကြောင်း စစ်ပါ
   (soft delete — server မှာ `deletedAt` နဲ့ ကျန်သည်)။

### 5.3 Report
- Home → **Report** → လ/နှစ် ရွေးပြီး ပွဲအရေအတွက်၊ ဝင်ငွေ၊ ထွက်ငွေ၊ အသားတင် (net) နှင့်
  category breakdown တိုက်ဆိုင်မှုရှိမရှိ စစ်ပါ။ (မှတ်ချက်: ဝင်ငွေ = `completed` booking သာ)

### 5.4 ဘာသာစကား
- Settings → **မြန်မာ / English** ပြောင်းပါ → screen အားလုံးပြောင်းလား?
- App ပိတ်ပြီး ပြန်ဖွင့်ရင် ရွေးထားတဲ့ ဘာသာစကား မှတ်ထားလား?

---

## 6. Public Schedule Link စမ်းခြင်း

1. App → **Settings** → အောက်ကို scroll → **Public စာမျက်နှာ**။
2. **ဖုန်းနံပါတ်** ထည့်ပါ (customer ဖုန်းဆက်မည့် နံပါတ်) → **သိမ်းမည်**။
3. Link (ဥပမာ `https://soccer-7do8.onrender.com/schedule/xxxxxxxxxx`) ကို **လင့် ကူးယူ** နှိပ်ပါ။
4. ဖုန်း browser သို့မဟုတ် ကွန်ပျူတာ browser (incognito ကောင်းသည်) မှာ link ဖွင့်ပါ။
   စစ်ရန်:
   - ကွင်းအမည် ပေါ်လား? ရက်ရွေးချယ်မှု **ဒီနေ့ + နောက် ၇ ရက်** ရှိလား?
   - Slot များက `6:00 AM – 7:00 AM` … `10:00 PM – 11:00 PM` (AM/PM) ပြရမည်။
   - မနက်ဖြန် 7:00 PM booking ထားတဲ့ slot က **မအား / Booked** ဖြစ်နေလား?
   - Owner ဖုန်းနံပါတ် ပြပြီး **ဖုန်းဆက်မည်** ကို နှိပ်ရင် dialer ပွင့်လား? (`tel:`)
   - **EN / MY** toggle လုပ်လို့ရလား?
   - Customer အမည်၊ customer ဖုန်း၊ ဈေးနှုန်း၊ note များ **လုံးဝ မပါ** ရမည်။
   - Page ကို ဖွင့်ထားပြီး ၆၀ စက္ကန့်နေရင် auto refresh ဖြစ်သည် (booking အသစ်ထည့်ထားရင် ပြောင်းလား)။

---

## 7. Billing + Admin Panel စမ်းခြင်း

### 7.1 App — Billing
1. Settings → **သက်တမ်းနှင့် ငွေပေးချေမှု / Subscription & Billing**။
2. Admin က သတ်မှတ်ထားတဲ့ plan chips (ဥပမာ 1 month / 3 months / 6 months / 1 year / custom)
   နှင့် ဈေးနှုန်း၊ KBZPay/WavePay အချက်အလက်၊ instructions ပေါ်လား?
3. Plan တစ်ခုရွေး → **ငွေလွှဲအကောင့် အမည် (senderName)**၊ sender phone, reference
   (ဥပမာ `TEST-20261221`), note ထည့် → **ငွေပေးချေမှု အကြောင်းကြားမည်** နှိပ်ပါ။
   - ⚠️ **ဒါဟာ စမ်းသပ်မှုအတွက်သာ ဖြစ်ပါတယ် — ငွေအမှန်လွှဲစရာ မလိုပါ။**
   - Submit ပြီးရင် **pending** status နဲ့ history မှာ ပေါ်ရမည်။
   - Plan ရွေးချယ်မှုအလိုက် duration/amount ပြောင်းလား? senderName မထည့်ရင် validation error ပြလား?
4. History မှာ payment ကို အောက်ကို scroll ကြည့်ပါ။

### 7.2 Admin Panel — `/admin`
1. Browser မှာ **https://soccer-7do8.onrender.com/admin** ဖွင့်ပါ။
2. Render Environment မှာ သင်သတ်မှတ်ထားတဲ့ `ADMIN_USERNAME` / `ADMIN_PASSWORD` နဲ့ login ဝင်ပါ။
3. **Owners** tab → သင့်ဖုန်းနံပါတ် ရှာပါ → owner အချက်အလက်၊ plan, expiry, access ပြလား?
4. **Payments** tab → ခုနက `TEST-...` payment ကို **Reject** လုပ်ပါ → note ရေးထည့်ပါ။
   - App မှာ Billing → **refresh** (pull down သို့မဟုတ် refresh icon) → status **ပယ်ချပြီး / rejected**
     နဲ့ admin note ပေါ်လား?
   - Reject ထပ်လုပ်ရင် 409 error (already reviewed) ပြတာကို သတိထားပါ။
5. **Owners** tab → သင့်အကောင့်ကို **Suspend** လုပ်ပါ:
   - App မှာ Settings/Sync ကို refresh လုပ်ပါ → **Read-only banner** ပေါ်လား?
   - Home → **ပွဲအသစ်** FAB ပျောက်သွားလား? Booking edit/သိမ်း မရလား?
   - Public schedule page ကိုတော့ ဖတ်လို့ရနေသေးလား? (read-only)
6. Admin → **Activate** ပြန်လုပ်ပါ → App refresh → read-only banner ပျောက်ပြီး
   booking အသစ် ပြန်လုပ်နိုင်လား?

> **Approve စမ်းချင်ရင်:** Admin approve လုပ်ရင် သင့်အကောင့်ရဲ့ expiry ကို payment ရဲ့ plan duration
> (၁ လ = ၃၀ ရက်၊ ၁၂ လ = ၃၆၅ ရက်၊ custom N လ = N×၃၀ ရက်) အတိုင်း တိုးပေးမည်။ UI မှာ
> ပြန်လျှော့လို့ မရပါ — ဒါကြောင့် ငွေအမှန်လွှဲပြီး သက်တမ်းတိုးချင်ချိန် သို့မဟုတ် သီးသန့် test account နဲ့သာ approve စမ်းပါ။
>
> **Admin password:** ဘယ်သူ့ကိုမှ မပြောပါနဲ့။ ဖုန်း/ကွန်ပျူတာ မျှဝေသုံးရင် browser ပိတ်ပြီး
> **Logout** နှိပ်ပါ။

---

## 8. Airplane Mode (Offline → Auto Sync) စမ်းခြင်း

1. App ကို Home မှာ ထားပြီး ဖုန်း **Airplane mode ON** လုပ်ပါ (Wi-Fi/mobile data ပိတ်)။
2. **ပွဲအသစ်** → မနက်ဖြန် (သို့ future date)၊ စတင်ချိန် `7:00 PM` (သို့ မတူတဲ့ slot)၊
   အသင်းနာမည် `Offline Test FC`၊ ဈေးနှုန်း `45000` → **သိမ်းမည်**။
3. Home မှာ booking ပေါ်လား? အော့ဖ်လိုင်း banner (`အော့ဖ်လိုင်း — အွန်လိုင်းရရင် ချိတ်ဆက်မည်`) ပြလား?
4. Booking ကို edit/cancel စမ်းချင်ရင်လည်း offline မှာ လုပ်နိုင်ရမည်။
5. **Airplane mode OFF** ပြန်လုပ်ပါ။ App ကို မနှိပ်ဘဲ **၁၅–၃၀ စက္ကန့်** စောင့်ပါ။
   - Offline banner အလိုလိုပျောက်သွားလား? (auto sync)
   - Settings → **ယခု ချိတ်ဆက်** ကို နှိပ်ရင် "အားလုံး ချိတ်ဆက်ပြီးပါပြီ" ပြလား?
6. Public schedule link (မနက်ဖြန်) ကို ဖွင့်ကြည့်ပါ → `7:00 PM` slot **မအား / Booked** ဖြစ်နေလား?
7. Sync ထပ်လုပ်ကြည့်ပြီး booking နှစ်ခု မထပ်ဖြစ်ကြောင်း စစ်ပါ။

---

## 9. Sign Out → Login → Restore စမ်းခြင်း

> ⚠️ Sign out လုပ်ရင် ဖုန်းထဲက local data၊ PIN၊ recovery code၊ biometric setting အားလုံး **ဖျက်မည်**။
> စမ်းသပ်မှုအတွက်သာ လုပ်ပါ; server data မပျက်ပါ။

1. Settings အောက်ဆုံး → **အကောင့်ထွက်ရန် / Sign out** → confirm။
2. App က Welcome/Login screen ပြန်ရောက်လား?
3. ဖုန်းနံပါတ် + စကားဝှက်နဲ့ **Sign in** ပြန်ဝင်ပါ → PIN အသစ် + recovery code အသစ် သတ်မှတ်ပါ။
4. Home မှာ ယခင် booking/expense များ server ကနေ ပြန်ဆွဲထုတ်ပြီး ပေါ်လား?
5. Billing history မှာ payment မှတ်တမ်းများ ပေါ်လား?

---

## 10. စမ်းသပ်ပြီးရင် (After testing)

- **Test account** ကို ဆက်မသုံးချင်ရင် ကျွန်တော်တို့ကို ပြောပါ — Atlas ကနေ ဖျက်ပေးပါမည်
  (owner + bookings + expenses + payments + settings အားလုံး)။
- **အမှန်တကယ်သုံးမည့် owner account** ကို သီးသန့်ဖွင့်ပါ (phone မတူအောင်)။
- Legacy data (pre-SaaS bookings/expenses) ကို ဘယ်လိုလုပ်မလဲ ဆုံးဖြတ်ပါ —
  `docs/launch-operator-checklist.md` §4 ကြည့်ပါ။

### Bug / ပြဿနာ တွေ့ရင် ပို့ရမည့်အချက်
```
1. ဖုန်း model + Android version (ဥပမာ Pixel 8a, Android 15)
2. App version: 1.0.0 (1)
3. ဘယ် screen မှာ ဘာလုပ်ရင် ဖြစ်တာလဲ (အဆင့်လိုက်)
4. မြင်ရတဲ့ error message / screenshot
5. ဖြစ်တဲ့ ရက်စွဲ + အချိန် (Myanmar time)
6. သုံးနေတဲ့ account ဖုန်းနံပါတ် (password/PIN/recovery code မပါရ)
```

---

## 11. စမ်းသပ်မှု မှတ်တမ်း ( checklist )

| # | စမ်းသပ်ရန် | ဟုတ်/မဟုတ် | မှတ်ချက် |
| - | ---------- | ----------- | -------- |
| 1 | APK install + app ဖွင့်နိုင် | ☐ | |
| 2 | Register (၇ ရက် trial) → PIN setup → recovery code → Home | ☐ | |
| 3 | App ပိတ်/ပြန်ဖွင့် → PIN unlock | ☐ | |
| 4 | PIN ၅ ကြိမ်မှား → ၃၀ စက္ကန့် cooldown | ☐ | |
| 5 | Biometric enable + unlock | ☐ | |
| 6 | Booking create/edit/complete/cancel | ☐ | |
| 7 | Expense create/edit/delete + report | ☐ | |
| 8 | Day view/booking form — AM/PM time ပြ | ☐ | |
| 9 | Language မြန်မာ ⇄ English | ☐ | |
| 10 | Settings → owner phone save → public link | ☐ | |
| 11 | Public schedule — AM/PM, 8 ရက်, busy/free, tel:, 60s refresh | ☐ | |
| 12 | Billing — pricing/payment info + submit notice | ☐ | |
| 13 | Admin — owner search, payment reject + app refresh | ☐ | |
| 14 | Admin — suspend → read-only → activate | ☐ | |
| 15 | Airplane mode booking → reconnect auto sync | ☐ | |
| 16 | Sign out → login → PIN setup → data restore | ☐ | |
| 17 | Current time + ongoing highlight (app + public) | ☐ | |
| 18 | Advance cancel hidden from daily cancelled list/count; slot rebookable | ☐ | |
| 19 | Late cancel appears as cancelled | ☐ | |
| 20 | Admin delete unused owner from Edit modal + audit payment retained | ☐ | |


---

## 8. Requirements ၄–၇ စမ်းသပ်ရန် (2026-12-23 အသစ်)

### 8.1 Custom expense category (Requirement ၄)
1. Expense → အသစ် → category dropdown ဘေး **+** button → အမျိုးအစားအမည် (ဥပမာ `ဂိုးဘောလုံး`) ထည့် → Add။
2. အဲဒီ category ကို ရွေးပြီး expense သိမ်း → list/report တွင် အမည်မှန်ပြလား?
3. Empty / ၆၀ လုံးကျော် / အမည်တူ ထည့်ရင် validation error ပြလား?
4. Settings → **Expense categories** → category ကို delete (confirm) → အသစ်ထည့်ရာတွင် မပြဘဲ
   ရှိပြီးသား expense/report တွင် အမည် ဆက်ပြလား?
5. Online ရချိန် sync → admin/DB မှာ `expenseCategories` sync ဖြစ်ပြီး အခြား device login ရင် ပေါ်လား?

### 8.2 App theme (Requirement ၅)
1. Settings → **Appearance** → System / Light / Dark ရွေးပါ။
2. Dark mode တွင် home/booking/expense/report/billing/settings အားလုံး နောက်ခံမည်း၊ စာသားဖတ်ရလွယ်လား?
3. App ပိတ်/ဖွင့် (သို့) sign out → login ပြန် → theme ရွေးထားတာ မှတ်ထားလား?

### 8.3 Booking default fee (Requirement ၆)
1. Booking → အသစ် → ကွင်းကြေး field တွင် **15,000** ကြိုဖြည့်ထားလား?
2. တခြားဂဏန်းနဲ့ ပြင်ပြီး သိမ်း → သိမ်းတဲ့ price မှန်/မမှန်; edit တွင် မူလ price ပြလား?

### 8.4 senderName + admin dark mode (Requirement ၇ — plan catalog ကို §14 location pricing ဖြင့် အစားထိုးပြီး)
1. Owner app Billing → location card တွင် `Region · Township` + monthly fee ပြလား? **1 month** နှင့် **Custom months** chip သာ ရှိလား?
2. Payment notice တွင် **ငွေလွှဲအကောင့် အမည်** + ဖုန်းနံပါတ် ထည့် → submit → history တွင် ပြလား?
3. Admin → Payments → ခုနက payment card တွင် **Transfer account name** နှင့် duration ပြလား?
   Approve → expiry က payment duration အတိုင်း တိုးလား?
4. Admin login/topbar → **Dark mode / Light mode** toggle → refresh ပြီးလည်း မှတ်ထားလား?
   Login screen, owners cards, payments, settings form, toast အားလုံး ဖတ်ရလွယ်လား?


---

## 9. Payment custom months, one pending notice, delete history (2026-12-23 အသစ်)

1. Admin → Pricing & payment info → owner ရဲ့ location (ဥပမာ Yangon Region · Hlaing) monthly fee ကို 40,000 သတ်မှတ်ထားကြောင်း စစ်ပါ → Save။ (location pricing အသေးစိတ်ကို §14 ကြည့်ပါ)
2. App → Subscription & billing → **Custom months** chip ရွေး → လအရေအတွက် (ဥပမာ 7) ထည့် →
   breakdown တွင် `7 × 40,000 = 280,000` ကဲ့သို့ မှန်ကန်စွာ ပြလား? 0 / 121 ထည့်ရင် validation error ပြလား?
3. Sender name + phone ဖြည့် → Submit → history တွင် `Custom months · 7 months` + amount ပြလား?
   Form အစား pending banner ပေါ်လား? ထပ်တင်လို့ မရကြောင်း စစ်ပါ။
4. Admin → Payments → ခုနက notice ကို Reject (သို့) Approve → App ရဲ့ refresh ကို နှိပ်ပါ →
   pending banner ပျောက်ပြီး form ပြန်ပေါ်လား? Approve ဆိုရင် expiry 7 လ × 30 ရက် = ရက် 210 တိုးလား?
5. Approved/rejected record ရဲ့ delete icon → confirm → owner history မှ ပျောက်လား?
   Admin → Payments တွင် record ဆက်ရှိပြီး **Deleted by owner** marker ပြလား?


---

## 10. Report category filter + account name/phone edit (2026-12-23 အသစ်)

1. Report → လစဉ်/နှစ်စဉ် → ထွက်ငွေထည့်ထားတဲ့ category များသာ ပြလား? မထည့်ရသေးတဲ့
   default/custom category များ မပြဘူးလား? ထွက်ငွေမရှိတဲ့ လ/နှစ်မှာ "ထွက်ငွေ မရှိသေးပါ" ပြလား?
2. Settings → Account → edit icon → အမည်နှင့် ဖုန်းနံပါတ် ပြင်ပြီး Save → Account တွင် ချက်ချင်းပြလား?
3. Sign out → login ကို ဖုန်းနံပါတ်အသစ်နဲ့ ဝင်ကြည့်ပါ → ဝင်လို့ရလား? ဖုန်းအဟောင်းနဲ့ မဝင်နိုင်တော့ဘူးလား?
4. အခြား owner သုံးထားတဲ့ ဖုန်းနံပါတ်နဲ့ ပြင်ကြည့်ပါ → "ဒီဖုန်းနံပါတ်ဖြင့် အကောင့်ဖွင့်ထားပြီးသား" error ပြလား?


---

## 11. Admin expiry-matched plan months + edit months (2026-12-23 အသစ်)

1. Admin owner card တွင် expiry နှင့် active ဘေးက badge ကိုက်ညီလား? ဥပမာ expiry `May 22, 2027` (ယနေ့ Dec 23, 2026) ဆိုရင် badge က `5 months` (150 ရက်) ဖြစ်လား? ရက်ပိုရှိရင် `X months Y days` ပြလား?
2. `+1 month` (သို့) `+12 months` button နှိပ်ပါ → expiry ၃၀ / ၃၆၅ ရက်တိုးပြီး badge လည်း ချက်ချင်းလိုက်ပြောင်းလား?
3. Admin owner card → active/month badge ဘေးက `Edit` → modal တွင် လက်ရှိကျန်လ prefill ဖြစ်ပြီး badge preview ပြလား? လ 3 ထည့်ပါ → expiry field က ယနေ့ကနေ ၉၀ ရက်အလိုလိုပြောင်းလား? Save → expiry နှင့် badge `3 months` ကိုက်ညီလား?
4. `Edit` → expiry ကို ကိုယ်တိုင်ရွေးပါ → months field နှင့် badge preview update ဖြစ်လား? Save → badge နှင့် expiry ကိုက်ညီလား?
5. လ 0 သို့မဟုတ် 121 ထည့်ပါ → error ပြပြီး မပြောင်းလဲဘူးလား?


---

## 12. Current-time highlight, advance cancellation, admin delete owner (2026-12-23 အသစ်)

### 12.1 Current time + ongoing highlight (App + Public schedule)
1. App **Bookings → Day view** ဖွင့်ပါ → summary အပေါ်တွင် `ယခု / Now` + လက်ရှိ Myanmar အချိန် (12h AM/PM) ပြလား?
   မိနစ်ပြောင်းလဲမှုကို 10 စက္ကန့်အတွင်း အလိုလို update ဖြစ်လား?
2. လက်ရှိအချိန်ကျရောက်နေသော slot (ဥပမာ 7:30 AM ဆိုရင် 7:00 AM–8:00 AM) ကို သီးသန့်အရောင် border/background
   နှင့် `Now / ယခု` badge ဖြင့် highlight ပြလား? (booking ရှိရင် card, မရှိရင် free slot)
3. Home screen တွင် ဒီနေ့ရက်စွဲဘေးမှာ လက်ရှိအချိန် ပြပြီး လက်ရှိကန်နေသော booking ကို highlight ပြလား?
4. Public schedule page ကို browser မှာဖွင့်ပါ → schedule header တွင် **Current time / လက်ရှိအချိန်** (AM/PM) ပြလား?
   လက်ရှိ slot က အပြာရောင် highlight + `Now · Free/Booked` (`ယခု · အား/မအား`) badge ပြလား?
   Legend တွင် `Now / ယခု` dot ပါလား? 15 စက္ကန့်တစ်ခါ clock update ဖြစ်လား?
5. Public page ကို Hard refresh (`Ctrl/Cmd+Shift+R`) လုပ်ပြီး assets အသစ် (`schedule.js?v=6`) load ဖြစ်ကြောင်း စစ်ပါ။

### 12.2 Advance cancellation vs late cancellation
1. မနက်ဖြန် (သို့ နောက်ရက်) 7:00 PM slot ကို booking တင်ပါ → ချက်ချင်း **Cancel** လုပ်ပါ (deposit မအမ်း/အမ်းရွေး)။
2. Day view မှာ အဲဒီ slot က **free** ပြပြီး `Now`/cancelled tile မပေါ်ဘဲ ပြန်ဘွတ်ကင်တင်လို့ရလား?
   Day summary ၏ cancelled count မတိုးလား?
3. အဲဒီ slot ကို team အသစ်နဲ့ ပြန်ဘွတ်ကင်တင်ပါ → slot တွင် team အသစ်သာ ပြလား?
   (record မဖျက်ခံရ — server DB/log မှာ cancelled record ကျန်သေးသည်; public page မှာ slot booked ပြ)
4. အတိတ်ရက် (သို့) လက်ရှိအချိန်ကျော်ပြီးသား slot ကို cancel (late cancellation) လုပ်ပါ →
   day view cancelled tile + cancelled count/list ထဲ ပါလား? Daily report API (`/reports/daily`) တွင်လည်း cancelledCount/bookings ထဲ ပါလား?
5. Advance-cancelled booking တွင် deposit မအမ်းထားရင် home/day stats ဝင်ငွေထဲ deposit ဆက်ပါလား?
   ပြန်အမ်းထားရင် မပါဘူးလား?

### 12.3 Admin delete unused owner account
> ⚠️ ဒီစမ်းသပ်မှုက data ကို အပြီးဖျက်မည်။ **စမ်းသပ်အကောင့်အသစ်** နဲ့သာ စမ်းပါ။
1. စမ်းသပ်အကောင့်အသစ် register → booking/expense/custom category တစ်ခုစီထည့် → payment notice တစ်စောင်တင် → admin က Reject/Approve လုပ်ထားပါ။
2. Admin → Owners → အဲဒီအကောင့်၏ **Edit** → modal အောက်က **Delete account…** → confirm နှစ်ဆင့်
   (`Keep account` / `Delete permanently`) ပြလား? `Delete permanently` နှိပ်ပြီး success toast + list မှ ပျောက်လား?
3. Admin → Payments → အဲဒီ payment record က ဆက်ရှိပြီး owner နေရာတွင် **Deleted owner** + audit note ပြလား?
4. ဖုန်းထဲက app မှာ အဲဒီအကောင့် token နဲ့ sync/write လုပ်ကြည့်ပါ → `401 UNAUTHORIZED` / sign-in လိုအပ်ကြောင်း ပြလား?
   Sign out → အဲဒီဖုန်း/စကားဝှက်နဲ့ login ပြန်ဝင်လို့ မရဘူးလား?
5. အဲဒီအကောင့်ရဲ့ public schedule link ကို browser မှာဖွင့်ပါ → invalid/404 ဖြစ်လား?
6. Admin က ဖျက်ထားတဲ့ owner id ကို ထပ်ဖျက်ရင် 404 error ပြလား?

---

## 13. Online booking + MMQR prepayment (Client web Phase 2 + Owner app Phase 3)

> Owner app တွင် Settings → **Online booking** (on/off, custom price, MMQR upload, payment account/instructions) နှင့် **Online booking requests** (approve/reject + review note), home notification badge/card တို့ ပါပြီ။ အောက်ပါ 13.1 client web flow ကို owner app ဖြင့် စမ်းနိုင်သည်; API ဖြင့်လည်း စမ်းနိုင်သည်။

### 13.1 Public page booking flow
1. Owner က `PATCH /settings` ဖြင့် `onlineBookingEnabled: true`, `onlineBookingPrice: 15000`, `paymentAccountName`, `paymentAccountPhone`, `paymentQrImage` (data URL), `paymentInstructions` ထည့်ပါ။
2. `/schedule/:publicId` ကို Hard refresh (`Ctrl/Cmd+Shift+R`) လုပ်ပြီး subtitle `အွန်လိုင်း ကြိုဘွတ်ကင်` + `အွန်လိုင်း ကြိုဘွတ်ကင် · 15,000 ကျပ်` chip ပြလား? `schedule.js?v=6` / `schedule.css?v=5` load ဖြစ်ကြောင်း စစ်ပါ။
3. မနက်ဖြန် (သို့ နောက်ရက်) slot တစ်ခုကို နှိပ်ပါ → modal တွင် slot/ကျသင့်ငွေ/no-refund warning + အမည်/ဖုန်း form ပြလား? ဖုန်းမှားရိုက်ပြီး ဆက်လုပ်ပါ → error ပြ + ရိုက်ထားတာ မပျောက်ဘူးလား?
4. မှန်ကန်စွာဖြည့်ပြီး **MMQR ဖြင့် ဆက်လုပ်မည်** → ၁၀ မိနစ် countdown, MMQR ပုံ, အကောင့်အချက်အလက်, no-refund warning ပြလား? Public schedule မှာ အဲဒီ slot ချက်ချင်း busy ဖြစ်သွားလား?
5. Sender အမည်/ဖုန်း/transaction ref (+ slip ပုံ optional) ဖြည့်ပြီး **ငွေလွှဲပြီးကြောင်း တင်မည်** → `Owner စစ်ဆေးနေသည်` pending screen ပြလား? Page reload လုပ်ရင် pending modal/banner ပြန်ပြနေလား?
6. Owner က `POST /online-bookings/:id/approve` (သို့မဟုတ် Phase 3 app) approve လုပ်ပါ → public page တွင် **အခြေအနေ ပြန်စစ်မည်** နှိပ်/၈ စက္ကန့်စောင့် → `ဘွတ်ကင် အတည်ပြုပြီး` ticket (Booking ID + payment ref) ပြလား? Slot က public schedule မှာ busy ဖြစ်နေလား?
7. Ticket မှ **ဘွတ်ကင် Cancel လုပ်မည်** → confirm → `Cancel လုပ်ပြီးပါပြီ` + **ငွေပြန်အမ်းမည်မဟုတ်ပါ** warning ပြလား? Slot ပြန်လွတ်သွားပြီး အခြားသူ ဘွတ်ကင်ပြန်လုပ်နိုင်လား?
8. မြန်မာ/English toggle နှိပ်ပြီး modal copy အားလုံး ပြောင်းလား? ဖုန်း dark mode နှင့် light mode နှစ်မျိုးလုံး ဖတ်ရှုရလွယ်ကူလား?
9. **QR privacy / slot lock:** Client A က slot တစ်ခုကို ရွေးပြီး MMQR payment screen ရောက်နေချိန် Client B ရဲ့ browser/phone (သို့မဟုတ် incognito) မှ schedule ကို ဖွင့်ပါ → အဲဒီ slot ကို **`ဘွတ်ကင်မရသေးပါ / Booking pending`** badge ဖြင့်သာ ပြပြီး click မရ/QR မပေါ်လား? Page source/network response ထဲမှာ `qrImage`/payment account/instructions မပါဘူးလား?
10. Client A က payment details တင်ပြီး `Owner စစ်ဆေးနေသည်` ရောက်နေချိန် Client B မှ ထို slot ကို ရွေးလို့မရ/တင်လို့မရဘူးလား? Owner က **Reject** လုပ်ပြီးမှ Client B (သို့မဟုတ် Client A) က slot ကို ပြန်ရွေးပြီး payment တင်လို့ရလား? Owner **Approve** လုပ်ရင်တော့ slot က confirmed booking အဖြစ် ဆက်ပိတ်နေလား?
11. Client A ရဲ့ payment screen ကို reload လုပ်ပါ → countdown + QR/payment details ပြန်ပေါ်လား? Payment details တင်ပြီး pending ဖြစ်နေချိန် reload လုပ်ရင်တော့ QR မလိုအပ်တော့ဘဲ pending status ပြန်ပေါ်လား?

### 13.2 Owner app (Phase 3)
1. Settings → **Online booking** → price blank ထားရင် `15,000` ပြပြီး custom `25000` ရိုက်ရင် effective price `25,000` ပြလား? `0` ရိုက်ပြီး save ရင် validation error ပြလား?
2. Online booking switch ဖွင့်ပြီး payment details မထည့်ဘဲ save ရင် "MMQR ပုံ သို့မဟုတ် ငွေလွှဲဖုန်း/အကောင့်အမည် ထည့်ပါ" error ပြလား? **QR ပုံ ရွေးမည်** → gallery မှ ပုံရွေး → preview ပြ + save ရင် server settings (`GET /settings`) တွင် `onlineBookingEnabled: true`, `onlineBookingPrice: 25000`, `paymentQrImage` သည် **R2 configured ဆိုရင် `https://...` URL** (မရှိသေးရင် data URL), account name/phone/instructions ရောက်လား?
3. Phone offline (airplane mode) ထားပြီး settings save လုပ်ပါ → local တွင် သိမ်းပြီး `PATCH /settings` outbox တွင် စောင့်နေလား? အင်တာနက်ပြန်ရင် auto sync ဖြင့် server ရောက်လား?
4. Client web မှ payment တင်လိုက်ရင် owner app Home တွင် bell badge + notification card (`{team} submitted an online payment`) ၃၀ စက္ကန့်အတွင်း/refresh/resume ရင် ပေါ်လား? **ကြည့်မည်** → Pending review filter ဖြင့် request ပေါ်လား? ဖုန်း system notification တွင် title **`Online booking စောင့်ဆိုင်းနေပါသည်`** နှင့် team/date/time body ပြလား? (Android 13+ ပထမအကြိမ် ဖွင့်ရင် notification permission ခွင့်ပြုရန် မေးလား — Allow လုပ်ပါ)
5. Request card နှိပ်ပြီး detail တွင် customer phone, sender name/phone/transaction ref, slip ပုံ, ငွေလွှဲအချိန် ပြလား? **ငွေပေးချေမှု အတည်ပြုမည်** → optional review note ထည့် → confirm → `ဘွတ်ကင် အတည်ပြုပြီးပါပြီ`; Home/Day တွင် booking အသစ် (Online · Paid 25,000) ပေါ်လား? Badge/card လျော့/ပျောက်လား?
6. အခြား request ကို **ပယ်ချမည်** + review note → client web တွင် rejected reason ပြပြီး slot ပြန်လွတ်လား?
7. Online booking ရွှေ့/ပြင်ဆင် သို့မဟုတ် cancel လုပ်ပါ → client web status/ticket တွင် အပြောင်းအလဲ မြင်ရလား? Prepaid booking cancel ရင် owner app confirm dialog တွင် no-refund notice ပြ + cancel ပြီးနောက် booking detail/tile တွင် "Cancel လုပ်ပြီး · ငွေကြိုလွှဲ ပြန်မအမ်း" ပြလား? Report income တွင် paid amount ဆက်ပါလား?
8. Owner account expired/suspended ဖြစ်နေရင် Online booking settings/card နှင့် approve/reject ခလုတ်များ disable ဖြစ်ပြီး read-only banner ပြလား?
9. Offline ချိန်တွင် Online booking requests screen ဖွင့်ရင် cache ထဲက request များ ဆက်မြင်ရပြီး refresh error banner ပြလား? App restart ပြီး login ဝင်ရင် cache ဆက်ရှိလား?

### 13.3 Owner side / edge cases (API သို့မဟုတ် Owner app)
1. `GET /online-bookings` တွင် customer phone + payment details/slip ပြလား? အခြား owner ရဲ့ request မမြင်ရဘူးလား?
2. Owner **reject** (`reviewNote` ပါ) → public page တွင် rejected reason ပြပြီး slot ပြန်လွတ်လား?
3. Hold ကို ၁၀ မိနစ်ကျော်စေပြီး schedule ဖွင့်ပါ → slot ပြန်လွတ်ပြီး public status `expired` ဖြစ်လား? ထို hold ကို payment တင်ရင် `HOLD_EXPIRED`/`ONLINE_BOOKING_NOT_PAYABLE` ပြန့်?
4. Owner subscription expired/suspended ဖြစ်နေရင် public page တွင် online booking UI ပျောက်ပြီး hold/payment `403 ONLINE_BOOKING_DISABLED` ပြန့်? ရှိပြီးသား paid request ကို approve မလုပ်နိုင်ဘူးလား?

### 13.4 Owner Delete + auto-delete + 10-minute hold + notices + phone notification (2026-12-24 အသစ်)

> **Phone notification limitation:** လက်ရှိ notification သည် app ဖွင့်ထားချိန် (foreground/OS ခွင့်ပြုသလောက် background) တွင် 30s sync polling/refresh ဖြင့် ရှာပြီး ပြသည်။ App ကို လုံးဝပိတ်/killed ထားချိန် remote push ရရန် FCM/APNs credentials လိုအပ်ပြီး မရှိသေးပါ — ထိုအချိန်တွင် app ပြန်ဖွင့်/sync လုပ်မှ notification/Home card ပေါ်လာမည်။

#### A. Delete button (finished requests only)
1. Owner app → Settings → Online booking ဖွင့်ထားပြီး client web မှ request တစ်ခု `pending_review` ဖြစ်နေချိန် Online booking requests screen ကို ဖွင့်ပါ → ထို card တွင် **ဖျက်မည် / Delete** ခလုတ် **မပါ** ရမည်; detail sheet ထဲတွင်လည်း Delete မပါရမည်။ (`awaiting_payment` လည်း မပါရ)
2. Request ကို owner **Approve** လုပ်ပြီး ပြီးစီး/confirmed ဖြစ်ပါ (သို့မဟုတ် client cancel/reject/expire ဖြစ်ပါ) → card နှင့် detail sheet တွင် **Delete** ပေါ်လာလား?
3. Card Delete နှိပ်ပါ → confirm dialog (`အွန်လိုင်း ဘွတ်ကင်စာရင်းမှ ဖျက်မလား?` + history/report မပြောင်းလဲကြောင်း hint) ပြလား? `ပိတ်မည်` နှိပ်ရင် ဘာမှမဖျက်ဘူးလား? ပြန်နှိပ်ပြီး အတည်ပြုရင် card/list မှ ပျောက်သွားပြီး `အွန်လိုင်း ဘွတ်ကင်စာရင်းမှ ဖျက်ပြီးပါပြီ` snackbar ပြလား?
4. **Booking ledger/report untouched:** Home/Day view တွင် ထို booking (confirmed/Online/Paid) နှင့် report ဝင်ငွေ ဆက်ရှိလား? Client web ticket လည်း ဆက်အလုပ်လုပ်လား?
5. Detail sheet ထဲက Delete နှိပ်ပြီး confirm လုပ်ရင်လည်း list မှ ပျောက်ပြီး sheet ပိတ်သွားလား?
6. Offline/network မရှိချိန် Delete နှိပ်ရင် network error ပြပြီး local list မှ မဖျက်ခံရဘူးလား? Account expired/suspended (read-only) ဆိုရင် Delete ခလုတ် disable ဖြစ်နေလား?
7. API ဖြင့် `pending_review`/`awaiting_payment` ကို `DELETE /online-bookings/:id` ခေါ်ကြည့်ပါ → `409 ONLINE_BOOKING_NOT_DELETABLE` ပြန့်? Archived record ကို ထပ်ဖျက်ရင် `404 ONLINE_BOOKING_NOT_FOUND` ပြန့်?

#### B. Auto-delete (system archive) + in-app notice
1. **Confirmed ended:** ပွဲအချိန် (`date` + `endTime`, Myanmar time) ကုန်သွားပြီးနောက် Online booking requests screen ကို refresh/open ပါ → ထို confirmed request list မှ auto-hidden ဖြစ်လား? Screen အပေါ်တွင် dismissible notice banner (`အွန်လိုင်း ဘွတ်ကင်စာရင်းမှ အလိုအလျောက် ဖျက်ပြီး` + ပွဲအချိန်ကျော်သွားကြောင်း) ပြလား? Booking history/report မပြောင်းလဲဘူးလား?
2. **Pending timeout 24h:** `pending_review` ဖြစ်ပြီး `payment.submittedAt` မှ ၂၄ နာရီကျော်သွားအောင် စမ်းပါ (သို့မဟုတ် test/DB time ဖြင့်) → request က `expired` ဖြစ်ပြီး list မှ auto-hidden ဖြစ်လား? Slot က public schedule တွင် ပြန်လွတ်လား? Payment record archive တွင် ကျန်ပြီး Booking/income အသစ် မဖန်တီးထားဘူးလား? Notice banner တွင် `ငွေပေးချေမှု စစ်ဆေးရန် ၂၄ နာရီ ကျော်သွားသဖြင့်...` ပြလား?
3. **Rejected / cancelled / expired + 24h:** `reviewedAt` / `cancelledAt` / `holdExpiresAt` မှ ၂၄ နာရီကျော်ပြီးနောက် list မှ auto-hidden ဖြစ်ပြီး ၂၄ နာရီ stale notice ပြလား?
4. **Notice dismiss:** banner ရဲ့ `×` / `ပိတ်မည်` ကို နှိပ်ပါ → banner ပျောက်သွားလား? ထပ်ပြီး refresh လုပ်ရင်လည်း ပြန်မပေါ်ဘူးလား? App ပိတ်/ပြန်ဖွင့်ရင်လည်း မပေါ်တော့ဘူးလား?
5. Notice သည် **Online booking requests screen အတွင်းသာ** ပြကြောင်း စစ်ပါ — Home/other screen တွင် auto-delete banner မပါရ။ Client web schedule/status တွင် auto-delete notice လုံးဝ မပြရ။
6. **10-minute hold:** Client web တွင် slot ရွေး → hold ရပြီး countdown **၁၀:၀၀ မိနစ်** မှ စတင်လား? ၁၀ မိနစ်ကုန်သွားရင် slot ပြန်လွတ်ပြီး status `expired` ဖြစ်လား? ထို hold ကို payment တင်ရင် `HOLD_EXPIRED`/`ONLINE_BOOKING_NOT_PAYABLE` ပြန့်? `awaiting_payment` ကို owner app မှ manual Delete မလုပ်နိုင်ဘူးလား?
7. **Sync pull archive:** app refresh/sync လုပ်ရင် archived system record က local cache မှ ဖျက်ပြီး notice အသစ်တစ်ခုသာ ပေါ်လာလား? Owner manual delete အတွက် auto-delete notice မပေါ်ရ။

#### C. Pending-review phone notification
1. Android 13+ ဖုန်းတွင် app ကို ဖွင့်ထားပြီး (notification permission Allow ထားပြီး) client web မှ payment တင်ပါ → ၃၀ စက္ကန့်အတွင်း/refresh လုပ်ရင် ဖုန်း system notification ပေါ်လား? Title က **`Online booking စောင့်ဆိုင်းနေပါသည်`** ဖြစ်ပြီး body တွင် team + ရက် + အချိန် (12h AM/PM) ပါလား?
2. App language ကို English ပြောင်းထားလည်း notification title က **`Online booking စောင့်ဆိုင်းနေပါသည်`** အတိုင်း ပြီး body က English ဖြစ်လား?
3. ထို request အတွက် refresh/sync ထပ်လုပ်ပါ → notification ထပ်မပေါ်ဘူးလား (booking id တစ်ခုလျှင် တစ်ကြိမ်)? အခြား request အသစ် `pending_review` ဝင်လာရင် notification အသစ်တစ်ခု ထပ်ပေါ်လား? `awaiting_payment` hold အတွက် notification မပေါ်ရ။
4. Notification permission ငြင်းထားရင်/ပိတ်ထားရင် app/sync error မတက်ဘဲ Home bell/card ဆက်အလုပ်လုပ်လား? Permission ပြန်ဖွင့်ပြီး request အသစ်ဝင်လာရင် notification ပေါ်လာလား?
5. **Limitation စစ်ရန်:** app ကို recent apps မှ လုံးဝပိတ်/killed ထားပြီး client payment တင်ပါ → ဖုန်း notification ချက်ချင်း မပေါ်နိုင်ပါ (FCM/APNs မရှိသေး)။ App ပြန်ဖွင့်/login/sync လုပ်ရင် ဖုန်း notification နှင့် Home card/bell ပေါ်လာလား? ဤ limitation ကို bug မဟုတ်ဟု မှတ်ထားပါ။

---

## 14. Location-based Pricing — Region/State · Township (2026-12-24 အသစ်)

> **ပြင်ဆင်မှု:** Global plan catalog (1/3/6/12 presets) ကို ဖယ်ရှားပြီး **Region/State + Township တစ်ခုချင်းစီရဲ့ monthly fee** ဖြင့် သတ်မှတ်သည်။ Owner တစ်ဦးကို location တစ်ခု assign လုပ်ပြီး payment amount = `location.monthlyPrice × months`။

### 14.1 Admin — Locations & monthly fees
1. Admin → **Pricing & payment info** → **Locations & monthly fees (MMK)** တွင် default starter locations **၅၂ ခု** (Yangon/Mandalay/Naypyitaw/Shan/… ၁၅ ခုသော တိုင်းဒေသကြီး/ပြည်နယ်) Region/State အလိုက် group ဖြစ်ပြီး fee အားလုံး `Fee not set` (0) ပြလား?
2. `Yangon Region · Hlaing` ကို **Edit** → Monthly fee `30000` → **Save location** → row တွင် `30,000 MMK` ပြလား? Page refresh ပြီးလည်း ဆက်ရှိလား?
3. **+ Add location** → Region `Yangon Region`, Township `Test Ward`, Monthly fee `25000` → Save → list ထဲ ထည့်ဝင်လား? တူညီသော `Region + Township` (case-insensitive) ထပ်ထည့်ရင် error ပြလား?
4. Location တစ်ခုကို **Delete** → confirm dialog တွင် affected owners unassign ဖြစ်မည်ဟု သတိပေးလား? Confirm ပြီးနောက် row ပျောက်ပြီး refresh ပြီးလည်း ပြန်မပေါ်လား (default seed ပြန်မဖြည့်)?
5. KBZPay/WavePay/bank fields + instructions save → `/api/v1/public/platform` တွင် `locations` + transfer details ချက်ချင်းထင်ဟပ်လား?

### 14.2 Admin — Owner location assignment
1. User management → **Location** filter တွင် `Hlaing (30,000)` ရွေး → Hlaing assigned owners သာ ပြပြီး total/pagination ကိုက်ညီလား?
2. Owner card တွင် `Location: Yangon Region · Hlaing · 30,000 MMK/month` ပြလား? Location မသတ်မှတ်ရသေးသော owner တွင် `Not set` ပြလား?
3. Owner card → **Location…** → modal တွင် location select + live fee/unset preview ပြ → `Yangon Region · Hlaing` ရွေး → Save → card ချက်ချင်း update ဖြစ်လား? Refresh ပြီးလည်း ဆက်ရှိလား?
4. Owner card ရဲ့ extend buttons များသည် **+1 month / +12 months / Custom months…** သာ ဖြစ်ပြီး payment approve က payment duration အတိုင်း expiry တိုးလား?
5. Assigned location တစ်ခုကို Pricing tab မှ **Delete** → ထို owner ရဲ့ card တွင် `Location: Not set` ဖြစ်သွားပြီး app billing တွင် payment form ပိတ်သွားလား?

### 14.3 Owner app — Billing with location fee
1. Billing screen တွင် **Location card** (`Region · Township`, `Monthly fee: 30,000 MMK/month`) ပြလား? Global plan chips (3 months / 6 months / 1 year) မရှိတော့ဘဲ **1 month** နှင့် **Custom months** သာ ရှိလား?
2. **1 month** ရွေး → breakdown/amount `30,000` ပြလား? Sender name/phone ဖြည့် → Submit → history တွင် 1 month + 30,000 ပြလား?
3. **Custom months** ရွေး → `3` ရိုက် → breakdown `3 × 30,000 = 90,000` ပြလား? Submit → admin Payment card တွင် `Custom 3 months` + 90,000 ပြလား? Approve → expiry ရက် ၉၀ တိုးလား?
4. Admin က ထို location fee ကို `30000 → 40000` ပြောင်းပါ → Owner app Billing ကို refresh/reopen → `40,000 MMK/month` ချက်ချင်းပြပြီး အသစ်တင်မည့် payment breakdown က 40,000 × months ဖြစ်လား?
   - ရှိပြီးသား submitted/approved payment history records ရဲ့ amount (30,000/90,000) မပြောင်းဘူးလား?
5. Owner ကို **unassign** လုပ်ပါ (Location… → မသတ်မှတ်) → Billing တွင် `Location not assigned` + contact admin notice ပြပြီး payment form လုံးဝ မပြဘူးလား? API ဖြင့် payment submit ကြည့်ရင် `409 PRICING_NOT_SET` ပြန့်?
6. Location fee ကို `0` ပြန်ထားပါ → Billing တွင် `Fee not set` + contact admin notice ပြပြီး form ပိတ်လား? Fee `35000` ပြန်သတ်မှတ်ရင် form ပြန်ပေါ်လား?
7. App ကို offline ထားပြီး Billing ဖွင့်ရင် cached profile/location ပြလား? Online ပြန်ရင် refresh တွင် fee အသစ် update ဖြစ်လား?
8. Android 13+ ဖုန်းတွင် signed APK အသစ်ဖြင့် Billing flow အားလုံး (location card, 1 month, custom months, unassigned/fee-0 blocked notice + Telegram/Call/Chat ခလုတ်များ) စမ်းပြီး မှတ်တမ်းတင်ပါ။

---

## 15. Admin contact links + Owner ↔ Admin support chat (2026-12-24 အသစ်)

### 15.1 Admin — Contact info
1. Admin → **Pricing & payment info** → **Admin contact (shown to owners)** တွင် Phone `09-450516036`, Telegram `https://t.me/thant013` default ဖြည့်ထားလား? Note ထည့်ပါ (ဥပမာ `Reply within 24 hours`) → **Save settings**။
2. `/api/v1/public/platform` တွင် `adminContactPhone`, `adminTelegramUrl`, `adminContactNote` ချက်ချင်းပြန်လား?
3. Phone/Telegram ပြောင်းပြီး Save → Owner app Settings → Contact admin / Billing blocked notice တွင် value အသစ်ပေါ်လား?

### 15.2 Admin — Support chat
1. Owner app မှ admin ကို စာတစ်စောင် ပို့ပါ (ဥပမာ `Please set my location fee`)။
2. Admin panel → **Support** tab တွင် unread badge (≥1) ပေါ်လား? Thread list တွင် owner name/field/phone + last message + unread count ပြလား?
3. Thread ကို click → messages ပြပြီး owner message ကို read mark လုပ်သဖြင့် badge လျော့/ပျောက်သွားလား?
4. Reply ရေး → Send → owner app ကို 30s အတွင်း (သို့ refresh) reply ပေါ်လား? Owner Settings → Contact admin tile တွင် unread badge ပေါ်လား? Chat screen ဖွင့်ပြီးရင် badge ပျောက်လား?
5. Owner ၂ ဦးရှိရင် တစ်ဦးရဲ့ thread ကို အခြားတစ်ဦး မမြင်ရကြောင်း စစ်ပါ။
6. Expired/suspended owner လည်း chat ဖွင့်ပြီး admin ကို စာပို့နိုင်လား? (Payment/booking write တွေ ပိတ်ထားဆဲ)

### 15.4 FCM push notifications (app ပိတ်/kill ထားချိန်)

1. Owner app ကို install ပြီး login/unlock လုပ်ပါ။ Notification permission prompt ပေါ်လာရင် **Allow** ပေးပါ။
2. Android Settings → Apps → Soccer Field Ledger → Notifications တွင် permission ဖွင့်ထားကြောင်း စစ်ပါ။
3. App ကို **recent apps မှ swipe ပြီး kill** ထားပါ (သို့ home ခလုတ်နှိပ်ပြီး screen lock ထားပါ)။
4. Customer web မှ online booking တစ်ခု တင်ပြီး payment reference submit လုပ်ပါ (သို့မဟုတ် admin က owner ရဲ့ pending payment ကို approve/reject လုပ်ပါ)။
5. ဖုန်းပေါ်တွင် notification **ချက်ချင်းကျ** လား? Title/body မှန်‌လား? (booking: `Online booking စောင့်ဆိုင်းနေပါသည်`; payment approve: `ငွေပေးချေမှု အတည်ပြုပြီးပါပြီ`)
6. Notification ကို tap လုပ်ရင် app ဖွင့်လား? Login/PIN ပြီး data refresh ဖြစ်လား?
7. Customer က online booking ကို cancel လုပ်ရင် `Online booking ပယ်ဖျက်ခံရပါပြီ` notification ကျလား?
8. App ဖွင့်ထားချိန် (foreground) တွင် event ဖြစ်ရင်လည်း notification ကျလား? (double notification မဖြစ်ရ)
9. Sign out လုပ်ပြီး အခြား owner login မဝင်ဘဲ ထားပါ — ထို device ကို push မရောက်တော့ကြောင်း စစ်ပါ။
10. ဖုန်းကို power off ထားရင် notification မကျနိုင်ကြောင်း၊ ပြန်ဖွင့်ပြီး internet ရရင် deliver ဖြစ်နိုင်/မဖြစ်နိုင်ကို မှတ်တမ်းတင်ပါ။

---

## 16. ဖုန်းနံပါတ်နှင့် Transaction Reference စစ်ဆေးမှု (2026-12-24 အသစ်)

> **စည်းမျဉ်း:** ဖုန်းနံပါတ်များအားလုံးသည် နေရာလွတ်/`-`/`()` ဖယ်ပြီးနောက် `09xxxxxxxxx` / `959xxxxxxxxx` / `+959xxxxxxxxx` (prefix + ဂဏန်း ၉ လုံး) ဖြစ်ရမည်။ Online booking payment `transactionRef` သည် ဂဏန်းသာ ၁၅–၂၅ လုံး ဖြစ်ရမည်။ ဤစစ်ဆေးမှုသည် **format/length သာ** ဖြစ်ပြီး ဖုန်းနံပါတ် တကယ်ရှိမရှိ/မှန်ကန်မှုကို OTP/SMS/KBZPay API ဖြင့် မစစ်ပါ (MVP)။ Subscription billing `reference` သည် optional/max 100 အတိုင်း မပြောင်းပါ။ Duplicate transaction ref ကို block မလုပ်ပါ။

### 16.1 Owner app — Login/Register/Account/Settings

1. Account screen (Register) တွင် ဖုန်း `123456` / `091234` / `0998765432a` / `+95998765432` ထည့်ပြီး ဖောင်တင်ပါ → ဖုန်း field အောက်တွင် `မြန်မာဖုန်းနံပါတ် မှန်ကန်စွာ ထည့်ပါ (ဥပမာ 09xxxxxxxxx)` (English mode တွင် `Enter a valid Myanmar phone number (e.g. 09xxxxxxxxx)`) ပြပြီး server သို့ မပို့ရ။
2. ဖုန်း `09 123 456 789` သို့မဟုတ် `+95 9 123 456 789` ထည့်ပါ → register အောင်မြင်ပြီး stored phone သည် spacing ဖယ်ထားသော `09123456789` / `+959123456789` ဖြစ်လား?
3. Login တွင် ဖုန်း `123456` ထည့်ပါ → field validation error ပြပြီး login request မထွက်ရ။ မှန်သော ဖုန်း/စကားဝှက်ဖြင့် ဝင်နိုင်ဆဲလား?
4. Settings → **Public page → Owner phone** တွင် `123456` ထည့် → save မလုပ်ဘဲ `Enter a valid Myanmar phone number...` error ပြလား? `09 123 456 789` ဖြင့် save → အောင်မြင်ပြီး public page တွင် ပြလား?
5. Settings → Account → edit dialog တွင် ဖုန်း `abcdef` / `08123456789` ထည့် → field error ပြပြီး save မဖြစ်ရ။ `09 777 111 222` ဖြင့် save → account update ဖြစ်ပြီး login အသစ်ဖြင့် ဝင်နိုင်လား?

### 16.2 Owner app — Booking/Billing/Online booking settings

1. Booking form အသစ် → Phone field တွင် `123456` ထည့် → field error ပြပြီး save မဖြစ်ရ။ Phone ကို blank ထားလျှင် (optional) save ဖြစ်နိုင်ဆဲလား? `+95 9 555 444 333` ဖြင့် save → booking အောင်မြင်လား?
2. Billing → Payment form တွင် ဖုန်း `123456` ထည့် → field error ပြပြီး submit မဖြစ်ရ။ `09 123 456 789` ဖြင့် submit → payment notice တင်နိုင်လား? (Billing reference ကို `REF123` စသည့် စာလုံးပါ ထည့်၍ ရနေဆဲလား?)
3. Settings → Online booking → Payment account phone တွင် `123456` ထည့်ပြီး save → inline error ပြပြီး save မဖြစ်ရ။ Blank သို့မဟုတ် `09 555 000 111` ဖြင့် save → အောင်မြင်လား?

### 16.3 Public web schedule — Client booking/payment

1. Public page ကို **Hard refresh** (`Ctrl/Cmd+Shift+R`) လုပ်ပြီး `schedule.js?v=6` load ဖြစ်ကြောင်း Network tab တွင် စစ်ပါ။
2. Slot ရွေး → booking modal တွင် ဖုန်း `123456` / `091234` / `0998765432a` ထည့် → modal အောက်တွင် `မြန်မာဖုန်းနံပါတ် မှန်ကန်စွာ ထည့်ပါ (ဥပမာ 09xxxxxxxxx)` / English error ပြပြီး hold မဖန်တီးရ။
3. `09 123 456 789` သို့မဟုတ် `+95 9 123 456 789` ဖြင့် hold ဖန်တီးပါ → payment screen ရောက်လား?
4. Payment form တွင် sender phone `123456` ထည့် → phone error ပြပြီး submit မဖြစ်ရ။ `09 123 456 789` ဖြင့် ပြန်စမ်းပါ → အောင်မြင်လား?
5. Transaction ref တွင် `TXN-1234567890`, `12345678901234` (၁၄ လုံး), `12345678901234567890123456` (၂၆ လုံး), `123456789012345abc` ထည့် → `ငွေလွှဲ ref ကို ဂဏန်း ၁၅–၂၅ လုံးသာ ထည့်ပါ` / English error ပြပြီး submit မဖြစ်ရ။
6. Transaction ref တွင် `123456789012345` (၁၅ လုံး) သို့မဟုတ် `12345678901234567890` (၂၀ လုံး) ထည့် → payment submit အောင်မြင်ပြီး `pending_review` ဖြစ်လား? Owner ဖုန်း/App review detail တွင် ref မှန်ကန်စွာ ပြလား?

### 16.4 API/Server sanity (optional)

1. `POST /api/v1/auth/register` / `login` တွင် `"phone":"123456"` → `400 VALIDATION_ERROR`; `"phone":"+95 9 111 222 333"` → register 201 / normalized `+959111222333`။
2. `PATCH /api/v1/settings` တွင် `"ownerPhone":"123456"` → `400`; `"paymentAccountPhone":"123456"` → `400`။
3. `PATCH /api/v1/bookings/:id` သို့မဟုတ် `POST /api/v1/sync/push` booking phone `"123456"` → `400` / `VALIDATION_ERROR`။
4. `POST /api/v1/public/online-bookings/:id/payment` တွင် `senderPhone:"123456"` → `400`; `transactionRef:"TXN-123"`/14-digit/26-digit → `400`; 15-digit numeric + valid senderPhone → `200`။

### 16.5 မစမ်းရသေးသောအရာ (deferred)

- FCM killed/lock-screen delivery (user က ခဏကျော်ထားသည်; နောက် session တွင် §15.4 အတိုင်း ပြန်စမ်းရန်)။
- `senderName` English-only validation (မဆွေးနွေးရသေး; လုပ်မည်ဟု အတည်ပြုပြီးမှ ထည့်ရန်)။
- Income/report logic ပြင်ဆင်ခြင်း (user က ငြင်းပယ်ထားသည် — မပြောင်းရ)။

---

### 15.3 Owner app — Contact buttons + chat
1. Location unassigned/fee 0 account ဖြင့် Billing ဖွင့် → blocked notice အောက်တွင် **Contact admin** card နှင့် **Telegram / Call / Chat** ခလုတ် ၃ ခု ပေါ်လား?
2. **Telegram** → Telegram app/website `t.me/thant013` ဖွင့်လား? **Call** → phone dialer `09-450516036` ဖြည့်ထားလား?
3. **Chat** → Admin chat screen ဖွင့်လား? Header တွင် note + Telegram/Call shortcuts ပြလား?
4. စာရိုက် → Send → bubble ချက်ချင်းပေါ်ပြီး input ရှင်းလား? Admin reply ကို 30s အတွင်း/refresh နှင့် မြင်ရလား?
5. Airplane mode ဖွင့်ထားစဉ် chat ဖွင့် → ရှိပြီးသား messages ဆက်ပြ + offline banner ပြ; စာပို့ကြည့်ရင် inline error ပြပြီး စာသား မပျက်ဘဲ ကျန်နေလား? Online ပြန်ရင် Send ထပ်နှိပ်ပြီး ပို့နိုင်လား?
6. Chat screen ကို ပိတ်ပြီး ပြန်ဖွင့်ရင် messages ဆက်ရှိလား? App restart ပြီးလည်း server thread ပြန်ဆွဲပြီး messages ပေါ်လား?

---

## 17. Cloudflare R2 image storage (2026-12-30 အသစ်)

> **မစမ်းမီ:** `docs/release.md` §4.2.1 / `docs/launch-operator-checklist.md` §4.4 အတိုင်း R2 bucket + Render env ထည့်ထားပြီး `/api/v1/health` တွင် `"imageStorage":"r2"` ဖြစ်ရမည်။ App rebuild မလို — လက်ရှိ signed APK ကို ဆက်သုံးနိုင်သည်။

### 17.1 Health + QR image အသစ်

1. Browser တွင် `https://soccer-7do8.onrender.com/api/v1/health` ဖွင့်ပါ → `"imageStorage":"r2"` ပြလား? (`"inline"` ဆိုရင် Render env မသိမ်းရသေးပါ; health ကို လုံးဝမရနိုင်ရင် R2 var တစ်ပိုင်းတစ်စပ်/မှားနေသဖြင့် server boot မတက်ခြင်း ဖြစ်နိုင်သည် — Render log စစ်ပါ။)
2. Owner app Settings → Online booking → **QR ပုံ** အသစ်ရွေး → Save → `GET /api/v1/settings` response တွင် `paymentQrImage` သည် `https://...` URL ဖြစ်ပြီး `data:image` မပါလား? App ထဲတွင် QR preview ပုံ ဆက်ပြလား?
3. ထို URL ကို browser တွင် ဖွင့်ပါ → QR ပုံ ပေါ်လား? Public page (`/schedule/:publicId`) မှာ slot ရွေး → payment screen တွင် QR ပုံ ပေါ်လား?
4. Public page ကို Hard refresh (`Ctrl/Cmd+Shift+R`) လုပ်ပြီး Network tab တွင် `schedule.js?v=6` load ဖြစ်ကြောင်း စစ်ပါ။
5. (စမ်းလိုရင်) R2 dashboard → bucket → Objects တွင် `soccer/qr/<ownerId>/<uuid>.<ext>` object ပေါ်နေလား?

### 17.2 Customer slip အသစ်

1. Public page မှ slot တစ်ခု hold လုပ်ပြီး payment form တွင် slip ပုံ (ဥပမာ PNG/JPEG) ရွေး → sender name/phone/valid 15–25 digit ref ဖြည့် → Submit။
2. Owner app → Online booking requests → detail/ticket တွင် slip ပုံ ပေါ်လား? (Network response `payment.slipImage` သည် `https://...` URL ဖြစ်ပြီး base64 မဟုတ်; payload သိသိသာသာ ပေါ့လား?)
3. R2 dashboard → Objects တွင် `soccer/slips/<ownerId>/<uuid>.<ext>` object ရှိလား?
4. R2 bucket/API token ကို ခဏပိတ်ထားပြီး (သို့မဟုတ် မမှန်သော key ဖြင့်) slip submit စမ်းပါ → Public page တွင် `ပုံ တင်မရပါ။ ခဏစောင့်ပြီး ထပ်စမ်းပါ။` / English error ပြပြီး request က `awaiting_payment` အတိုင်း ကျန်၍ retry လုပ်နိုင်ဆဲလား? (စမ်းပြီးရင် Render env မှန်ကန်အောင် ပြန်ထားပါ)
5. Migration လုပ်ပြီးရင် (user အတည်ပြုချက်ဖြင့် `db:migrate-images -- --apply`) — အဟောင်း QR နှင့် slip များ ဆက်ပြသလား? DB ထဲတွင် `data:image` မကျန်ကြောင်း စစ်ပါ။
