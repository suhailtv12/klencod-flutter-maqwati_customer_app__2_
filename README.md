# تطبيق مقوتي للعملاء (MAQWATI Customer App)

تطبيق Flutter متكامل لتوصيل القات اليمني، مربوط مباشرةً بلوحة التحكم (`maqwati_admin_final`) عبر **Supabase** مع تتبع حي للطلبات عبر **Google Maps**.

## خطوات التشغيل والنشر على Google Play
1. افتح `android/app/src/main/AndroidManifest.xml` واستبدل `YOUR_GOOGLE_MAPS_API_KEY` بمفتاح الخرائط من Google Cloud Console.
2. شغّل أمر SQL الموجود في `supabase_schema_update.sql` داخل **Supabase SQL Editor** مرة واحدة.
3. تأكد من رفع المشروع في GitHub وسيقوم `.github/workflows/build_apk.yml` ببناء ملف APK تلقائياً.
