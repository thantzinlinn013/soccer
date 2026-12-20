# UI Flow — ဘောလုံးကွင်း ဘွတ်ကင် & ဝင်ငွေ/ထွက်ငွေ စာရင်း

> **Status:** မူကြမ်း (Draft v0.3)
> **Platform:** Flutter (Android / iOS) + Public web page
> **Language:** မြန်မာ / English
> **Last updated:** 2026-12-16

---

## 1. Navigation Map

```
Bottom Navigation (၅ ခု)
├── 🏠 ပင်မ (Home)
├── 📅 ဘွတ်ကင် (Bookings)
├── 💸 စရိတ် (Expenses)
├── 📊 Report
└── ⚙️ Settings
```

Global:
- Offline banner (Internet မရှိရင်)
- Sync indicator (pending / syncing / synced / error)
- Language toggle (Settings မှာ)

Public (auth မလို, browser ပဲ):
- `/schedule` — customer တွေ ကြည့်ရုံသာ schedule + owner phone

---

## 2. Screen List

| # | Screen | ရည်ရွယ်ချက် |
| - | ------ | ----------- |
| 1 | Splash | App ဖွင့်၊ auth state စစ် |
| 2 | Language Select (first launch) | မြန်မာ / English ရွေး |
| 3 | PIN Setup (first launch) | PIN သတ်မှတ် |
| 4 | Recovery Code Display | Code ပြ + သိမ်းခိုင်း |
| 5 | PIN Unlock | PIN ဝင် / biometric |
| 6 | Home Dashboard | ဒီနေ့ + ဒီလ summary၊ quick actions |
| 7 | Booking Day View | ရက်အလိုက် အချိန်ဇယား |
| 8 | Booking Form | Booking အသစ် / ပြင် |
| 9 | Booking Detail | အချက်အလက် + complete/cancel |
| 10 | Cancel Dialog | Deposit refund ရွေး |
| 11 | Expense List | လအလိုက် စရိတ်စာရင်း + soft delete |
| 12 | Expense Form | စရိတ် အသစ် / ပြင် |
| 13 | Report | လစဉ် / နှစ်စဉ် |
| 14 | Settings | ဘာသာ၊ public page/phone၊ PIN၊ biometric၊ sync |
| 15 | Forgot PIN | Recovery code ထည့် |
| 16 | Change PIN | PIN အသစ် သတ်မှတ် |
| 17 | Public Schedule (web, `/schedule`) | Customer တွေ အား/မအား + owner phone ကြည့်ရုံ |

---

## 3. Key Flows

### 3.1 First Launch

```
Splash
  ▼
Language Select (my / en)
  ▼
PIN Setup (၆ လုံး)
  ▼
Recovery Code ပြ (တစ်ခါပဲ)
  ▼
"သိမ်းထားပြီးပြီ" အတည်ပြု (checkbox)
  ▼
Home
```

- Code ကို copy / share / screenshot လုပ်နိုင်တဲ့ option ထည့်
- "Code ပျောက်ရင် data ပြန်မရနိုင်ပါ" သတိပေးချက်

### 3.2 App Open (ပုံမှန်)

```
App ဖွင့်
  ▼
PIN Unlock (biometric ရှိရင် အရင်ပြ)
  ├── Biometric အောင် → Home
  └── မအောင် / မသုံး → PIN ထည့်
        ├── မှန် → Home
        └── မှား → ထပ် / "PIN မေ့ပါသလား?"
```

### 3.3 Booking အသစ် ဖန်တီး

```
Bookings tab → "+" (သို့) Home → "Booking အသစ်"
  ▼
Booking Form
  ├── အသင်းနာမည် (required)
  ├── ဖုန်းနံပါတ်
  ├── ရက် (date picker, default ဒီနေ့)
  ├── စတင်ချိန် (slot picker — ယူထားတဲ့ slot ကို disable + "မအားပါ/Taken" label)
  ├── ကြာချိန် (default 60 မိနစ်)
  ├── ဈေးနှုန်း (defaultPrice ရှိရင် auto ဖြည့်)
  ├── Deposit (optional)
  └── မှတ်ချက်
  ▼
Save
  ├── Slot မလွတ် → "ဒီအချိန် ယူထားပြီး" error
  ├── Offline → local သိမ်း + "sync စောင့်ဆိုင်း" badge
  └── အောင်မြင် → Booking Detail / Day View
```

### 3.4 Booking Cancel (Deposit Refund)

```
Booking Detail → "ဖျက်သိမ်း"
  ▼
Confirm dialog
  ├── Deposit မရှိ → "ဖျက်သိမ်းမှာ သေချာလား?"
  └── Deposit ရှိ → ရွေး
        ├── အပြည့်အမ်း (deposit)
        └── မအမ်း (0)
  (တစ်စိတ်တစ်ပိုင်း ပြန်အမ်းခြင်း မပံ့ပိုး)
  ▼
Cancel အတည်ပြု
  ▼
status = cancelled၊ report မှာ မပါ
```

> No-show လည်း ဒီ flow အတိုင်း cancel လုပ်။

### 3.5 ပွဲပြီးစီး (Complete)

```
Booking ရဲ့ endTime ကုန်
  ▼
App ဖွင့် / sync ချိန် → status အလိုအလျောက် completed
  ▼
Report မှာ ဝင်ငွေ စတင် ပါ
```

- Booking Detail မှာ "ကန်ပြီးပြီ" manual button ရှိ
- မှားရင် ပြန်ပြင် (completed → booked) နိုင် (admin only = owner)

### 3.6 နေ့စဉ် ကြည့်ရှု

```
Bookings tab
  ▼
Date picker (default ဒီနေ့)
  ▼
အချိန်ဇယား (slot အလိုက်)
  ├── completed — အစိမ်း
  ├── booked — အပြာ
  └── cancelled — မီးခိုး (သီးသန့် section)
  ▼
Header summary: ကန်ပြီး X ပွဲ / ကျန် Y ပွဲ / ဝင်ငွေ Z ကျပ်
```

### 3.7 လစဉ် / နှစ်စဉ် Report

```
Report tab
  ├── Tab: လစဉ် | နှစ်စဉ်
  ▼
Month/Year picker
  ▼
Summary cards
  ├── ပွဲအရေအတွက်
  ├── စုစုပေါင်းဝင်ငွေ
  ├── စုစုပေါင်းထွက်ငွေ
  └── အသားတင် (net)
  ▼
ထွက်ငွေ breakdown table (၅ မျိုး)
  └── (နှစ်စဉ်) လ ၁၂ လ breakdown list
```

> Export မပါ။ app ထဲမှာ ကြည့်ရုံပဲ။

### 3.8 စရိတ် ထည့်

```
Expenses tab → "+"
  ▼
Expense Form
  ├── ရက်
  ├── အမျိုးအစား (မီးဖိုး / ရေဖိုး / ပြုပြင်ထိန်းသိမ်း / ဝန်ထမ်း / ဘောလုံးဖိုး)
  ├── ပမာဏ (MMK)
  └── မှတ်ချက်
  ▼
Save → list မှာ ပြ
```

- Expense ကို ဖျက်ရင် confirm ပြီး **soft delete** (list/report မှာ မပြ၊ မှတ်တမ်း ကျန်)

### 3.9 PIN မေ့ခြင်း (Forgot PIN)

```
PIN Unlock → "PIN မေ့ပါသလား?"
  ▼
Recovery Code ထည့်
  ├── Online → server verify
  └── Offline → device verify
  ▼
မှန် → PIN အသစ် သတ်မှတ်
  ▼
Recovery code အသစ် ပြ + သိမ်းခိုင်း
  ▼
Home
```

### 3.10 Settings

| Item | လုပ်ဆောင်ချက် |
| ---- | ------------- |
| ဘာသာစကား | မြန်မာ / English |
| Public page | Owner ဖုန်းနံပါတ် သိမ်း → server sync → public page မှာ ပြ၊ public link copy |
| PIN ပြောင်း | current PIN → new PIN → recovery code အသစ် |
| Biometric | on/off (device support ရှိမှ) |
| Sync ယခု | manual trigger + last sync time |
| App အကြောင်း | version, data policy |

### 3.11 Offline / Sync States

| State | UI |
| ----- | -- |
| Online, synced | 🟢 Synced (last time) |
| Offline | 🟠 Offline banner + "local မှာ သိမ်းထားမည်" |
| Pending | 🔵 "Sync စောင့်ဆိုင်း (N)" badge |
| Syncing | 🔄 Progress |
| Error | 🔴 "Sync မအောင်မြင်ပါ — ထပ်ကြိုးစား" button |

### 3.12 Public Schedule (Customer Web, auth မလို)

```
Customer က link ကို browser မှာ ဖွင့် (/schedule)
  ▼
ဒီနေ့ရဲ့ slot ၁၇ ခု (06:00–23:00) — အား / မအား / ကုန်ဆုံး
  ▼
Date chip (ဒီနေ့ + နောက် ၇ ရက်) နှိပ် → အဲဒီရက်ရဲ့ schedule
  ▼
Owner ဖုန်းနံပါတ် + "ဖုန်းဆက်မည်" (tel:) → ဖုန်းဆက်ပြီး ပွဲအချိန် ယူ
```

| အချက် | သတ်မှတ်ချက် |
| ----- | ----------- |
| Auth | မလို — register/login/PIN မရှိ |
| ပြသည် | date, slot start/end, အား/မအား/ကုန်ဆုံး, owner phone |
| မပြပါ | အသင်းနာမည်, booking ဖုန်း, ဈေးနှုန်း, deposit, note, report |
| ရက် | ဒီနေ့ + နောက် ၇ ရက် (၈ ရက်) |
| အား/မအား | `booked`/`completed` = မအား၊ `cancelled` = အား၊ အချိန်ကုန်/အတိတ်ရက် = ကုန်ဆုံး |
| ဘာသာ | my / en toggle (default my) |
| Refresh | ၆၀ စက္ကန့်တစ်ခါ auto ပြန် fetch |
| Owner phone | App Settings → Public page မှာ ထည့်၊ မထည့်ရင် "ဖုန်းနံပါတ် မထည့်ရသေးပါ" |

---

## 4. UI States & Edge Cases

| Case | လုပ်ဆောင်ချက် |
| ---- | ------------- |
| Slot ယူထားပြီး | Slot picker မှာ disable + tooltip |
| Booking မရှိတဲ့ ရက် | Empty state + "Booking အသစ်" CTA |
| Data load မအောင်မြင် | Error card + "ထပ်စမ်း/Try again" (home, day, expense, report) |
| Expense မရှိ | Empty state |
| Report data မရှိ | 0 ပြ (blank မဟုတ်) |
| PIN မှား ၅ ကြိမ် | Cooldown timer ပြ |
| Sync error | Data မဖျက်၊ retry button |
| Offline မှာ complete | Local မှာ complete၊ နောက် sync |
| Deposit > price | Error ပြ |
| Cancel ပြီး report | ချက်ချင်း update |

---

## 5. i18n Notes

- Flutter `flutter_localizations` + ARB files (`app_my.arb`, `app_en.arb`)
- ဘာသာစကား ရွေးတာကို `settings.language` မှာ သိမ်း
- ငွေပမာဏ: `NumberFormat.currency(locale: 'my_MM', symbol: 'Ks')` စသဖြင့်
- ရက်စွဲ: Myanmar timezone (UTC+6:30) နဲ့ ပြ
- မြန်မာစာ font (Padauk / Noto Sans Myanmar) ထည့်

---

## 6. Decisions (ဆုံးဖြတ်ပြီး)

- [x] Chart မလို — table/summary ပဲ
- [x] Booking reminder notification မလို
- [x] Biometric — app ဖွင့်တိုင်း ပြ (resume မှာ PIN)
- [x] Phone portrait layout ပဲ
- [x] Expense delete — soft delete
- [x] Customer public view = login မလိုတဲ့ web page (`/schedule`), view-only; booking create/edit/cancel မရ
