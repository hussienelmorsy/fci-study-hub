// Script to fix super parameter issues
import 'dart:io';

void main() async {
  final libDirectory = Directory('lib');
  await processDirectory(libDirectory);
  print('Super parameter fixes applied successfully!');
}

Future<void> processDirectory(Directory directory) async {
  await for (final entity in directory.list(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      await processFile(entity);
    }
  }
}

Future<void> processFile(File file) async {
  try {
    String content = await file.readAsString();
    bool modified = false;

    // Fix super parameter patterns
    final patterns = [
      // Pattern: ({Key? key, ...}) : super(key: key);
      RegExp(r'\(\{Key\? key,([^}]*)\}\)\s*:\s*super\(key:\s*key\);'),
      // Pattern: ({super.key, ...})
      RegExp(r'\(\{Key\? key,([^}]*)\}\)'),
    ];

    // Replace with super parameter syntax
    if (content.contains('Key? key,') && content.contains('super(key: key)')) {
      content = content.replaceAllMapped(
        RegExp(r'\(\{Key\? key,([^}]*)\}\)\s*:\s*super\(key:\s*key\);'),
        (match) => '({super.key,${match.group(1)}});'
      );
      modified = true;
    }

    // Also handle cases without super(key: key)
    if (content.contains('Key? key,') && !content.contains('super.key')) {
      content = content.replaceAllMapped(
        RegExp(r'\(\{Key\? key,([^}]*)\}\)'),
        (match) => '({super.key,${match.group(1)}}'
      );
      modified = true;
    }

    if (modified) {
      await file.writeAsString(content);
      print('Updated: ${file.path}');
    }
  } catch (e) {
    print('Error processing ${file.path}: $e');
  }
}
