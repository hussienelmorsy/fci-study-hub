// rename_video_files.dart
// أداة لإعادة تسمية ملفات الفيديو لتجنب مشاكل الرموز الخاصة

import 'dart:io';

void main() {
  final videoDir = Directory('assets/dummy/video');
  
  if (!videoDir.existsSync()) {
    print('مجلد الفيديو غير موجود: ${videoDir.path}');
    return;
  }
  
  print('البحث عن ملفات الفيديو في: ${videoDir.path}');
  
  final videoFiles = videoDir
      .listSync()
      .where((file) => file is File && file.path.toLowerCase().endsWith('.mp4'))
      .cast<File>()
      .toList();
  
  print('تم العثور على ${videoFiles.length} ملف فيديو');
  
  for (File file in videoFiles) {
    final originalName = file.uri.pathSegments.last;
    final newName = sanitizeFileName(originalName);
    
    if (originalName != newName) {
      final newPath = '${videoDir.path}/$newName';
      print('إعادة تسمية: $originalName -> $newName');
      
      try {
        file.renameSync(newPath);
        print('✓ تم بنجاح');
      } catch (e) {
        print('✗ فشل: $e');
      }
    } else {
      print('لا حاجة لإعادة تسمية: $originalName');
    }
  }
  
  print('\nالملفات الحالية:');
  final updatedFiles = videoDir
      .listSync()
      .where((file) => file is File && file.path.toLowerCase().endsWith('.mp4'))
      .cast<File>()
      .toList();
      
  for (File file in updatedFiles) {
    print('- ${file.uri.pathSegments.last}');
  }
}

String sanitizeFileName(String fileName) {
  // الحفاظ على امتداد الملف
  final parts = fileName.split('.');
  final extension = parts.last;
  final nameWithoutExtension = parts.sublist(0, parts.length - 1).join('.');
  
  // تنظيف اسم الملف
  String cleanName = nameWithoutExtension
      .replaceAll(' ', '_')           // استبدال المسافات بـ _
      .replaceAll('#', '')            // إزالة #
      .replaceAll('&', 'and')         // استبدال & بـ and
      .replaceAll('?', '')            // إزالة ?
      .replaceAll('!', '')            // إزالة !
      .replaceAll('(', '')            // إزالة (
      .replaceAll(')', '')            // إزالة )
      .replaceAll('[', '')            // إزالة [
      .replaceAll(']', '')            // إزالة ]
      .replaceAll('{', '')            // إزالة {
      .replaceAll('}', '')            // إزالة }
      .replaceAll(':', '')            // إزالة :
      .replaceAll(';', '')            // إزالة ;
      .replaceAll('"', '')            // إزالة "
      .replaceAll("'", '')            // إزالة '
      .replaceAll(',', '')            // إزالة ,
      .replaceAll('<', '')            // إزالة <
      .replaceAll('>', '')            // إزالة >
      .replaceAll('|', '')            // إزالة |
      .replaceAll('\\', '')           // إزالة \
      .replaceAll('/', '')            // إزالة /
      .replaceAll('*', '')            // إزالة *
      .replaceAll('+', 'plus')        // استبدال + بـ plus
      .replaceAll('=', 'equals')      // استبدال = بـ equals
      .replaceAll('%', 'percent')     // استبدال % بـ percent
      .replaceAll('@', 'at')          // استبدال @ بـ at
      .replaceAll(RegExp(r'_+'), '_') // استبدال _ متعددة بـ _ واحدة
      .replaceAll(RegExp(r'^_+'), '') // إزالة _ من البداية
      .replaceAll(RegExp(r'_+$'), ''); // إزالة _ من النهاية
  
  return '$cleanName.$extension';
}

// قائمة بأسماء الملفات المقترحة
void printSuggestedNames() {
  final originalNames = [
    'What are the benefits of E-learning_.mp4',
    'Why e-learning is killing education _ Aaron Barth _ TEDxKitchenerED.mp4',
    'youtube video #YBzn1-aDvHs.mp4'
  ];
  
  print('أسماء الملفات المقترحة:');
  for (String name in originalNames) {
    print('$name -> ${sanitizeFileName(name)}');
  }
}
