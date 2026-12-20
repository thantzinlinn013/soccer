# Security — PIN & Recovery

> **Status:** အတည်ပြုပြီး (Accepted v1.3)
> **Last updated:** 2026-12-14

---

## 1. လိုအပ်ချက်

- App ကို PIN နဲ့ ကာကွယ်
- PIN ကို **device နဲ့ server နှစ်ခုလုံး** မှာ သိမ်း
- PIN မေ့သွားရင် data မပျက်ဘဲ ပြန်ထုတ်နိုင်
- Biometric (fingerprint/face) နဲ့ အမြန် unlock လုပ်နိုင်
- Single user ဖြစ်တာမို့ UX ရိုးရှင်းရမည်

---

## 2. PIN Storage

| အချက် | လုပ်ဆောင်ချက် |
| ------ | ------------- |
| Hash | **bcrypt** (`bcrypt` package, logRounds 10) — plain text လုံးဝ မသိမ်း |
| Salt | user တစ်ဦးချင်း random salt |
| Device | Keychain (iOS) / Keystore (Android) မှာ hash သိမ်း (မရရင် SQLite mirror fallback) |
| Server | `settings.pinHash` + `pinSalt` (Phase 5 provisioning) |
| Sync | PIN ပြောင်းရင် device + server နှစ်ခုလုံး update |
| Attempts | ၅ ကြိမ် မှားရင် 30s cooldown၊ ထပ်မှား (10, 15…) ရင် 30s × level |
| Persistence | `failedAttempts` / `lockUntil` ကို settings row မှာ persist |
| Auto-wipe | မလုပ်ရ (data ပျက်နိုင်) |

---

## 3. Recovery Code (အဓိက)

**အလုပ်လုပ်ပုံ**

1. PIN သတ်မှတ်တဲ့အခါ **၁၂ လုံး** random recovery code ကို တစ်ခါပဲ ပြ
2. သုံးစွဲသူက စာရွက် / password manager မှာ သိမ်း
3. Code ရဲ့ hash ကို server + device နှစ်ခုလုံးမှာ သိမ်း
4. PIN မေ့ရင် code ထည့် → PIN အသစ် သတ်မှတ် → code အသစ် ထုတ်

**အားသာချက်**

- Internet မလိုဘဲ (device hash ရှိရင်) reset လုပ်နိုင်
- ကုန်ကျစရိတ် မရှိ၊ single user အတွက် ရိုးရှင်း

**အားနည်းချက်**

- Code ပျောက်ရင် ပြန်မရနိုင် → setup မှာ သတိပေးရမည်
- စာရွက်ပေါ် ရေးထားရင် တခြားသူ မြင်နိုင်

---

## 4. Biometric Unlock

- Device မှာ fingerprint/face ရှိရင် PIN အစား အမြန်ဝင်ရန်
- Biometric မအောင်ရင် PIN ပြန်တောင်း (fallback)
- Biometric က recovery မဟုတ် — PIN ကို အစားထိုးတဲ့ convenience ပဲ
- Setting မှာ on/off လုပ်နိုင်

---

## 5. Token & Session

| အချက် | သတ်မှတ်ချက် |
| ------ | ----------- |
| Token သက်တမ်း | **၆ လ** |
| Auto refresh | သက်တမ်း ကုန်ခါနီး (ဥပမာ ၇ ရက်အလို) app က အလိုအလျောက် refresh |
| သိမ်းဆည်း | Device secure storage (Keychain/Keystore) |
| သယ်ယူ | `Authorization: Bearer <token>` |
| Transport | HTTPS ပဲ |
| PIN ပြောင်း / recovery | Token အသစ် ထုတ်၊ token အားလုံး revoke |
| Rate limit | Login endpoint မှာ ကန့်သတ် (429) |

> Token က ၆ လ ရှည်တာမို့ ဖုန်းပျောက်ရင် အန္တရာယ် ရှိနိုင်သည်။ ဒါကြောင့် device lock + HTTPS + secure storage ကို မဖြစ်မနေ လိုက်နာရမည်။

---

## 6. Local Data

| အချက် | ဆုံးဖြတ်ချက် |
| ------ | ------------ |
| Local DB | SQLite |
| Encryption | **မသုံး** |
| ကာကွယ်မှု | Device lock (PIN/pattern/biometric) + app PIN ပေါ်မှီး |

> Encryption မသုံးတာမို့ device ကို root/jailbreak လုပ်ထားရင် local data ကို ဖတ်နိုင်သည်။ Single-user၊ ကိုယ်ပိုင်ဖုန်းအတွက် လက်ခံနိုင်တဲ့ အနေအထားအဖြစ် သတ်မှတ်။

---

## 7. ထပ်ဆောင်း လုံခြုံရေး

- PIN ပြောင်းတိုင်း / recovery ပြီးတိုင်း recovery code အသစ် ထုတ်
- API ကို HTTPS ပဲ သုံး
- Login attempt rate limit (server ဘက်မှာပါ)
- Sync token ကို secure storage မှာ သိမ်း
- Backup မလုပ်ရင် ဖုန်းပျက်ရင် data ပျက် — cloud sync ကို အမြဲဖွင့်ထားရန်
- Public schedule (`/api/v1/public/schedule`, `/schedule`) က auth မလိုသော်လည်း read-only ပဲ — free/busy interval နဲ့ owner phone မှလွဲ၍ ဘာမှ မပြန်။ Rate limit ၁၂၀/min/IP။ Booking create/edit/cancel endpoint အားလုံး auth လိုသည်။

---

## 8. Decisions (အတည်ပြု)

| ရက်စွဲ | ဆုံးဖြတ်ချက် |
| ------ | ------------ |
| 2026-12-13 | PIN ကို device + server နှစ်ခုလုံးမှာ သိမ်း |
| 2026-12-13 | Recovery code (၁၂ လုံး) သုံး |
| 2026-12-13 | Biometric unlock ထည့် |
| 2026-12-13 | Email OTP ကို နောက်ပိုင်းမှ |
| 2026-12-13 | Token သက်တမ်း ၆ လ + auto refresh |
| 2026-12-13 | Local DB = SQLite၊ encryption မသုံး |
| 2026-12-14 | PIN/recovery hash = bcrypt၊ PIN ပြောင်း/reset တိုင်း recovery code အသစ် rotate |
| 2026-12-14 | JWT ကို `jti` ပါတဲ့ token အဖြစ် ထုတ်၊ refresh/logout ချိန် အဟောင်း revoke (TTL list) |
| 2026-12-14 | Server PIN lockout (၅ ကြိမ် → 30s) ကို settings row မှာ persist |
| 2026-12-14 | Deploy ပြီး first-run setup ကို `SETUP_TOKEN` နဲ့ ကာကွယ်နိုင် |
| 2026-12-16 | Public schedule page (`/schedule`) — login မလို view-only၊ free/busy + owner phone သာ ပြ |

---

## 9. Decisions (ဆုံးဖြတ်ပြီး)

- [x] Device မှာ recovery code hash သိမ်း (offline reset အတွက်)
- [x] Token refresh = sliding expiry၊ refresh ချိန် token အဟောင်း revoke
- [x] Email OTP — post-MVP
- [x] Backup — cloud auto sync အပေါ် မှီး (manual backup မလို)
