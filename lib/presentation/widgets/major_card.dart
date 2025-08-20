// lib/presentation/widgets/major_card.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fci_app_new/data/models/major_model.dart';
import 'package:fci_app_new/styles/styles.dart';
import 'package:fci_app_new/app_pages/app_routes.dart';

class MajorCard extends StatelessWidget {
  final MajorModel major;

  const MajorCard({super.key, required this.major});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to courses list screen with major data
        Get.toNamed(
          AppRoutes.coursesList,
          arguments: {
            'majorId': major.id,
            'majorName': major.title,
          },
        );
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: [
              // Image for the major - takes most of the space
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                    child: Image.asset(
                      _getMajorImage(major.title),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback to default image if specific image not found
                        return Image.asset(
                          'assets/images/major_screen/general.jpg',
                          fit: BoxFit.cover,
                        );
                      },
                    ),
                  ),
                ),
              ),

              // Major title - fixed height at bottom
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(15),
                    bottomRight: Radius.circular(15),
                  ),
                ),
                child: Text(
                  major.title,
                  style: AppTextStyles.headline3.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getMajorImage(String majorTitle) {
    // Return appropriate image based on major title
    final title = majorTitle.toLowerCase();

    if (title.contains('حاسب') ||
        title.contains('computer') ||
        title.contains('علوم الحاسب')) {
      return 'assets/images/major_screen/coumputer_since.jpg';
    } else if (title.contains('معلومات') ||
        title.contains('information') ||
        title.contains('نظم المعلومات')) {
      return 'assets/images/major_screen/information_system.jpg';
    } else if (title.contains('ذكي') ||
        title.contains('ai') ||
        title.contains('artificial') ||
        title.contains('اصطناعي')) {
      return 'assets/images/major_screen/Artificial.jpg';
    } else if (title.contains('حيوية') ||
        title.contains('bio') ||
        title.contains('معلوماتية حيوية')) {
      return 'assets/images/major_screen/Bioinformatics.jpg';
    } else if (title.contains('هندسة') ||
        title.contains('software') ||
        title.contains('برمجيات')) {
      return 'assets/images/major_screen/Software_Engineering.png';
    } else {
      return 'assets/images/major_screen/general.jpg'; // Default image
    }
  }
}
