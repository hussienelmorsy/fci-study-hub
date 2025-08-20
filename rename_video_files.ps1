# rename_video_files.ps1
# سكريبت PowerShell لإعادة تسمية ملفات الفيديو

Write-Host "🎬 بدء عملية إعادة تسمية ملفات الفيديو..." -ForegroundColor Green

# التحقق من وجود مجلد الفيديو
$videoDir = "assets\dummy\video"
if (-not (Test-Path $videoDir)) {
    Write-Host "❌ مجلد الفيديو غير موجود: $videoDir" -ForegroundColor Red
    exit 1
}

Write-Host "📁 مجلد الفيديو موجود: $videoDir" -ForegroundColor Yellow

# قائمة الملفات للإعادة تسمية
$renameMap = @{
    "What are the benefits of E-learning_.mp4" = "elearning_benefits.mp4"
    "Why e-learning is killing education _ Aaron Barth _ TEDxKitchenerED.mp4" = "elearning_education_tedx.mp4"
    "youtube video #YBzn1-aDvHs.mp4" = "youtube_sample_video.mp4"
}

# قائمة إضافية للأسماء البديلة
$alternativeNames = @(
    "youtube video #YBzn1-aDVHs.mp4"
)

# تغيير المجلد الحالي
Set-Location $videoDir

Write-Host "📋 قائمة الملفات الحالية:" -ForegroundColor Cyan
Get-ChildItem -Filter "*.mp4" | ForEach-Object { Write-Host "  - $($_.Name)" }

$renamedCount = 0

foreach ($oldName in $renameMap.Keys) {
    $newName = $renameMap[$oldName]

    if (Test-Path $oldName) {
        try {
            # التحقق من عدم وجود الملف الجديد
            if (Test-Path $newName) {
                Write-Host "⚠️  الملف الجديد موجود بالفعل: $newName" -ForegroundColor Yellow
                Write-Host "   سيتم حذف الملف القديم: $oldName" -ForegroundColor Yellow
                Remove-Item $oldName -Force
            } else {
                Rename-Item $oldName $newName
                Write-Host "✅ تم إعادة تسمية: $oldName -> $newName" -ForegroundColor Green
                $renamedCount++
            }
        }
        catch {
            Write-Host "❌ فشل في إعادة تسمية: $oldName" -ForegroundColor Red
            Write-Host "   الخطأ: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    else {
        Write-Host "⚠️  الملف غير موجود: $oldName" -ForegroundColor Yellow
    }
}

# التحقق من الأسماء البديلة
foreach ($altName in $alternativeNames) {
    if (Test-Path $altName) {
        if (Test-Path "youtube_sample_video.mp4") {
            Write-Host "⚠️  الملف الجديد موجود بالفعل، سيتم حذف: $altName" -ForegroundColor Yellow
            Remove-Item $altName -Force
        } else {
            Rename-Item $altName "youtube_sample_video.mp4"
            Write-Host "✅ تم إعادة تسمية: $altName -> youtube_sample_video.mp4" -ForegroundColor Green
            $renamedCount++
        }
    }
}

Write-Host "`n📋 قائمة الملفات بعد إعادة التسمية:" -ForegroundColor Cyan
Get-ChildItem -Filter "*.mp4" | ForEach-Object { Write-Host "  - $($_.Name)" -ForegroundColor White }

Write-Host "`n🎯 تم إعادة تسمية $renamedCount ملف بنجاح!" -ForegroundColor Green

# العودة للمجلد الأصلي
Set-Location ..\..\..\

Write-Host "`n📝 الخطوات التالية:" -ForegroundColor Cyan
Write-Host "1. تشغيل: flutter clean" -ForegroundColor White
Write-Host "2. تشغيل: flutter pub get" -ForegroundColor White
Write-Host "3. تشغيل: flutter run -t lib/main_video_test.dart" -ForegroundColor White

Write-Host "`n✨ انتهت عملية إعادة التسمية!" -ForegroundColor Green
