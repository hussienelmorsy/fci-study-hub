# تعليمات إعادة تسمية ملفات الفيديو

## الملفات الحالية والأسماء الجديدة:

### الملفات الحالية (مشكلة):
1. `What are the benefits of E-learning_.mp4`
2. `Why e-learning is killing education _ Aaron Barth _ TEDxKitchenerED.mp4`
3. `youtube video #YBzn1-aDvHs.mp4`

### الأسماء الجديدة (آمنة):
1. `elearning_benefits.mp4`
2. `elearning_education_tedx.mp4`
3. `youtube_sample_video.mp4`

## خطوات إعادة التسمية:

### في Windows:
1. افتح مجلد `assets/dummy/video/`
2. انقر بالزر الأيمن على كل ملف واختر "Rename"
3. غير الأسماء كما هو موضح أعلاه

### أو استخدم Command Prompt:
```cmd
cd assets\dummy\video
ren "What are the benefits of E-learning_.mp4" "elearning_benefits.mp4"
ren "Why e-learning is killing education _ Aaron Barth _ TEDxKitchenerED.mp4" "elearning_education_tedx.mp4"
ren "youtube video #YBzn1-aDvHs.mp4" "youtube_sample_video.mp4"
```

### أو استخدم PowerShell:
```powershell
cd assets\dummy\video
Rename-Item "What are the benefits of E-learning_.mp4" "elearning_benefits.mp4"
Rename-Item "Why e-learning is killing education _ Aaron Barth _ TEDxKitchenerED.mp4" "elearning_education_tedx.mp4"
Rename-Item "youtube video #YBzn1-aDvHs.mp4" "youtube_sample_video.mp4"
```

## بعد إعادة التسمية:
1. تحقق من وجود الملفات بالأسماء الجديدة
2. احذف الملفات القديمة إذا كانت لا تزال موجودة
3. تابع مع تحديث الكود
