<div dir="rtl">

<p align="center">
  <img src="web/icons/Icon-192.png" width="96" alt="CarDoc">
</p>

<h1 align="center">CarDoc</h1>

<p align="center"><b>راحة بال كل مشوار</b></p>

<p align="center">
  <a href="https://rama-rhk.github.io/CarDoc-App/"><b>جرّب التطبيق في المتصفح</b></a>
</p>

تطبيق جوال يشرح للسائقين المبتدئين حالة السيارة وخطوتهم التالية بكلام بسيط، ويذكّر بمواعيدها، ويدلّ على أقرب الورش. صُمّم للسائقين من 18 إلى 25 سنة في السعودية، بالعربية والإنجليزية.

> **رابط التجربة** نسخة عرض ببيانات وهمية، تعمل على أي جهاز بلا تسجيل دخول. المساعد والقارئ فيها يعرضان ردوداً جاهزة، والنسخة الكاملة على أندرويد متصلة بـ Supabase وClaude.

<p align="center">
  <img src="docs/screenshots/home.png" width="240" alt="الرئيسية">
  <img src="docs/screenshots/assistant.png" width="240" alt="المساعد الذكي">
  <img src="docs/screenshots/workshops.png" width="240" alt="أقرب الورش">
</p>

## المشكلة

السائق المبتدئ لا يعرف معنى لمبة في الطبلون أو صوت غريب، ولا متى تنتهي الاستمارة أو يحين الفحص الدوري، ولا أين يجد ورشة مناسبة. فيتأخر أو يدفع أكثر أو يقود والسيارة غير آمنة.

## ما يقدمه CarDoc

- **المساعد الذكي:** يصف المستخدم ما يحدث بكلماته، فيرد المساعد بتشخيص مبدئي منظّم: السبب المحتمل، ودرجة الخطورة، والخطوة التالية، وهل القيادة آمنة الآن. يعرف بيانات السيارة وسجل صيانتها، وفي الحالات الطارئة يظهر زر الطوارئ مباشرة. المحادثة لا تُحفظ.
- **قراءة الاستمارة بالتصوير:** يصوّر المستخدم الاستمارة فتُملأ بيانات السيارة تلقائياً، ثم يراجعها قبل الحفظ. لا تُخزَّن أرقام الهوية، وتُحذف الصورة بعد القراءة.
- **التذكيرات:** الاستمارة، والفحص الدوري، والتأمين، والصيانة، ورخصة القيادة، مع إشعارات قبل الموعد وفي يومه، وأزرار تفتح أبشر ومنصة الفحص الدوري.
- **سجل الصيانة:** تغيير الزيت والإطارات وغيرها، بالتاريخ والعداد.
- **أقرب الورش:** كروت حسب نوع الخدمة تفتح البحث في خرائط Google، بلا ترشيح لورشة بعينها.
- **الطوارئ بلا إنترنت:** أرقام الإسعاف والمرور وأمن الطرق ونجم، وبجانب كل رقم جهته.

## التقنيات

| الجزء | التقنية |
| --- | --- |
| التطبيق | Flutter (أندرويد والويب)، Riverpod، go_router |
| الخادم | Supabase: الدخول برمز OTP، وPostgres مع RLS، وEdge Functions |
| الذكاء الاصطناعي | Claude API (Haiku) داخل Edge Functions، بمخرجات JSON منظمة وحد يومي لكل مستخدم |
| الخرائط | روابط خرائط Google، بلا مفتاح |

**الأمان:** مفتاح Claude محفوظ في أسرار Supabase ولا يصل إلى التطبيق أبداً. كل جدول محمي بسياسات RLS، فلا يرى المستخدم إلا بياناته.

## هيكل المشروع

```
lib/features/        الشاشات: home, assistant, cars, reminders, maintenance, workshops, emergency, settings
lib/core/            الثيم والترجمة والتنقل ووضع المعاينة
supabase/functions/  assistant-chat (المساعد) و read-document (قارئ الاستمارة)
supabase/migrations/ الجداول والصلاحيات
docs/SPEC.md         الوصف التقني الكامل
test/                اختبارات Flutter
```

## التشغيل محلياً

نسخة المعاينة، ببيانات وهمية وبلا حساب:

```bash
flutter pub get
flutter run --dart-define=PREVIEW=true
```

النسخة الكاملة تحتاج مشروع Supabase. انسخ `.env.example` إلى `.env` وضع فيه `SUPABASE_URL` و`SUPABASE_ANON_KEY` (المفتاح العام فقط)، ثم:

```bash
flutter run --dart-define-from-file=.env
```

الاختبارات:

```bash
flutter test
node --test supabase/functions/
```

## الحالة

نسخة أولى قابلة للتطوير. من الإضافات الممكنة لاحقاً: قراءة أعطال السيارة عبر OBD، وحجز مواعيد الورش، وتقدير الأسعار.

</div>

---

**CarDoc** helps new drivers in Saudi Arabia understand their car: an AI assistant with structured first-step diagnoses, registration-card scanning, reminders, nearby workshops on Google Maps, and offline emergency numbers. Built with Flutter, Supabase and the Claude API. [Try the web demo](https://rama-rhk.github.io/CarDoc-App/) (sample data, no sign-in).
