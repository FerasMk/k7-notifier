# K7 NOTIFIER

**منبّه بث تويتش** — يراقب قنواتك المفضلة، ولما يبدأ أحد بثه يجيك صوت وينفتح البث لك. تقدر تقرأ الشات وتكتب فيه من نفس اللوحة.

Watches your favorite Twitch channels and, as soon as one goes live, plays a sound and opens the stream. You can also read and write chat from the same window.

## المزايا / Features
- تسجيل دخول بحساب تويتش، وكل مستخدم يضيف قنواته بنفسه / Sign in with Twitch; everyone adds their own channels
- فتح البث تلقائياً + صوت + إشعار على الجوال (ntfy) / Auto-open, sound, phone notifications
- شات متعدد (٣ شاتات مع بعض)، ستكرات، شارات، رد على الرسائل / Multi-chat, emotes, badges, replies
- تنبيه المنشن والكلمات بلون وصوت مختلف / Mention and keyword alerts
- ملخص اليوم، ترتيب القنوات بالسحب، عربي وإنجليزي، فاتح وداكن / Daily summary, drag to reorder, Arabic/English, light/dark

## التثبيت / Install (Windows)
1. نزّل `K7-Setup.exe` من صفحة [Releases](../../releases) وشغّله. / Download `K7-Setup.exe` from [Releases](../../releases) and run it.
2. لو ظهر تحذير ويندوز اضغط «مزيد من المعلومات» ثم «تشغيل على أي حال» (الملف غير موقّع رقمياً). / If Windows warns, click "More info" then "Run anyway" (the file is not code-signed).
3. افتح **K7 NOTIFIER** من سطح المكتب، وسجّل دخولك بتويتش. / Open **K7 NOTIFIER** from your desktop and sign in with Twitch.

## الخصوصية / Privacy
البرنامج يشتغل على جهازك وبياناتك تبقى عليه. اقرأ [PRIVACY.txt](PRIVACY.txt). / Runs on your computer; your data stays there. See [PRIVACY.txt](PRIVACY.txt).

الصلاحيات / Permissions: `chat:read`, `chat:edit` (sends a message only when you type it and press Send), `user:read:emotes`.

## بناء المثبّت / Build the installer
`build_installer.bat` (needs Node.js; uses Windows IExpress) → `dist\K7-Setup.exe`.

## ملاحظة / Note
مو تابع لتويتش ولا معتمد منها. / Not affiliated with or endorsed by Twitch.
