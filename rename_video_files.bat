@echo off
chcp 65001 >nul
echo 🎬 بدء عملية إعادة تسمية ملفات الفيديو...

REM التحقق من وجود مجلد الفيديو
if not exist "assets\dummy\video" (
    echo ❌ مجلد الفيديو غير موجود: assets\dummy\video
    pause
    exit /b 1
)

echo 📁 مجلد الفيديو موجود: assets\dummy\video

REM الانتقال لمجلد الفيديو
cd assets\dummy\video

echo.
echo 📋 قائمة الملفات الحالية:
dir *.mp4 /b

echo.
echo 🔄 بدء عملية إعادة التسمية...

REM إعادة تسمية الملفات
if exist "What are the benefits of E-learning_.mp4" (
    if exist "elearning_benefits.mp4" (
        echo ⚠️ الملف الجديد موجود بالفعل: elearning_benefits.mp4
        echo    سيتم حذف الملف القديم...
        del "What are the benefits of E-learning_.mp4"
    ) else (
        ren "What are the benefits of E-learning_.mp4" "elearning_benefits.mp4"
        echo ✅ تم إعادة تسمية: What are the benefits of E-learning_.mp4 -^> elearning_benefits.mp4
    )
) else (
    echo ⚠️ الملف غير موجود: What are the benefits of E-learning_.mp4
)

if exist "Why e-learning is killing education _ Aaron Barth _ TEDxKitchenerED.mp4" (
    if exist "elearning_education_tedx.mp4" (
        echo ⚠️ الملف الجديد موجود بالفعل: elearning_education_tedx.mp4
        echo    سيتم حذف الملف القديم...
        del "Why e-learning is killing education _ Aaron Barth _ TEDxKitchenerED.mp4"
    ) else (
        ren "Why e-learning is killing education _ Aaron Barth _ TEDxKitchenerED.mp4" "elearning_education_tedx.mp4"
        echo ✅ تم إعادة تسمية: Why e-learning is killing education _ Aaron Barth _ TEDxKitchenerED.mp4 -^> elearning_education_tedx.mp4
    )
) else (
    echo ⚠️ الملف غير موجود: Why e-learning is killing education _ Aaron Barth _ TEDxKitchenerED.mp4
)

if exist "youtube video #YBzn1-aDvHs.mp4" (
    if exist "youtube_sample_video.mp4" (
        echo ⚠️ الملف الجديد موجود بالفعل: youtube_sample_video.mp4
        echo    سيتم حذف الملف القديم...
        del "youtube video #YBzn1-aDvHs.mp4"
    ) else (
        ren "youtube video #YBzn1-aDvHs.mp4" "youtube_sample_video.mp4"
        echo ✅ تم إعادة تسمية: youtube video #YBzn1-aDvHs.mp4 -^> youtube_sample_video.mp4
    )
) else (
    echo ⚠️ الملف غير موجود: youtube video #YBzn1-aDvHs.mp4
)

REM محاولة مع الاسم البديل
if exist "youtube video #YBzn1-aDVHs.mp4" (
    if exist "youtube_sample_video.mp4" (
        echo ⚠️ الملف الجديد موجود بالفعل: youtube_sample_video.mp4
        echo    سيتم حذف الملف القديم...
        del "youtube video #YBzn1-aDVHs.mp4"
    ) else (
        ren "youtube video #YBzn1-aDVHs.mp4" "youtube_sample_video.mp4"
        echo ✅ تم إعادة تسمية: youtube video #YBzn1-aDVHs.mp4 -^> youtube_sample_video.mp4
    )
)

echo.
echo 📋 قائمة الملفات بعد إعادة التسمية:
dir *.mp4 /b

REM العودة للمجلد الأصلي
cd ..\..\..

echo.
echo 🎯 انتهت عملية إعادة التسمية!
echo.
echo 📝 الخطوات التالية:
echo 1. تشغيل: flutter clean
echo 2. تشغيل: flutter pub get  
echo 3. تشغيل: flutter run -t lib/main_video_test.dart
echo.
echo ✨ يمكنك الآن اختبار مشغل الفيديو!

pause
