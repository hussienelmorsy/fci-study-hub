// lib/presentation/screens/lecture_schedule_screen.dart
import 'package:fci_app_new/data/models/lecture_time_model.dart';
import 'package:fci_app_new/presentation/controllers/lecture_schedule_controller.dart';
import 'package:fci_app_new/styles/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LectureScheduleScreen extends StatelessWidget {
  final LectureScheduleController controller =
      Get.find<LectureScheduleController>();

  LectureScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          switch (controller.currentTab.value) {
            case ScheduleTab.lectures:
              return Text('جدول المحاضرات'.tr);
            case ScheduleTab.upcoming:
              return Text('المؤقت'.tr);
          }
        }),
        centerTitle: true,
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(Icons.refresh,
                  color: controller.isLoading.value ? Colors.grey : null),
              onPressed: controller.isLoading.value
                  ? null
                  : controller.fetchLectureTimes,
              tooltip: '4.2'.tr,
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        } else if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('حدث خطأ: ${controller.errorMessage.value}'.tr),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: controller.fetchLectureTimes,
                  child: Text('إعادة المحاولة'.tr),
                ),
              ],
            ),
          );
        } else {
          return RefreshIndicator(
            onRefresh: controller.fetchLectureTimes,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Interactive tab cards
                  _buildTabCards(context),
                  const SizedBox(height: 20),
                  // Content based on selected tab
                  _buildTabContent(),
                ],
              ),
            ),
          );
        }
      }),
    );
  }

  // Interactive tab cards
  Widget _buildTabCards(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildTabCard(
          context,
          'lectures'.tr,
          'assets/images/lecture_schedule_screen/book_icon.png',
          ScheduleTab.lectures,
        ),
        _buildTabCard(
          context,
          'upcoming'.tr,
          'assets/images/lecture_schedule_screen/clock_icon.png',
          ScheduleTab.upcoming,
        ),
      ],
    );
  }

  // Interactive tab card widget
  Widget _buildTabCard(
      BuildContext context, String title, String imagePath, ScheduleTab tab) {
    return Obx(() {
      final isSelected = controller.currentTab.value == tab;
      return GestureDetector(
        onTap: () => controller.switchTab(tab),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: Card(
            elevation: isSelected ? 4 : 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.1)
                : Colors.white,
            child: SizedBox(
              width: Get.width * 0.25,
              height: 90,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      imagePath,
                      width: 30,
                      height: 30,
                      // color: isSelected ? AppColors.primary : null,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    title,
                    style: AppTextStyles.bodyTextSmall.copyWith(
                      color: isSelected ? AppColors.primary : Colors.black87,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  // Content based on selected tab
  Widget _buildTabContent() {
    return Obx(() {
      switch (controller.currentTab.value) {
        case ScheduleTab.lectures:
          return _buildLecturesContent();
        case ScheduleTab.upcoming:
          return _buildUpcomingContent();
      }
    });
  }

  // Lectures tab content
  Widget _buildLecturesContent() {
    if (controller.lectureTimes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text('لا توجد مواعيد محاضرات لعرضها'.tr),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('المواعيد'.tr, style: AppTextStyles.headline3),
        const SizedBox(height: 10),
        ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: controller.lectureTimes.length,
          itemBuilder: (context, index) {
            final lecture = controller.lectureTimes[index];
            return LectureTimeItem(lecture: lecture);
          },
        ),
        const SizedBox(height: 30),
        Text('إحصائيات التفاعل'.tr, style: AppTextStyles.headline3),
        const SizedBox(height: 10),
        _buildInteractionStats(),
        const SizedBox(height: 30),
        Text('نظرة عامة على الحضور'.tr, style: AppTextStyles.headline3),
        const SizedBox(height: 10),
        _buildAttendanceOverview(),
      ],
    );
  }

  // Upcoming tab content
  Widget _buildUpcomingContent() {
    return Obx(() {
      final nextLecture = controller.lectureTimes.isNotEmpty
          ? controller.lectureTimes.first
          : null;

      if (nextLecture == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Text(
              'لا توجد محاضرات قادمة'.tr,
              style: AppTextStyles.headline3,
              textAlign: TextAlign.center,
            ),
          ),
        );
      }

      return Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Next lecture details card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary.withValues(alpha: 0.1),
                        AppColors.secondary.withValues(alpha: 0.05),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header with icon
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.schedule,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'المحاضرة القادمة'.tr,
                              style: AppTextStyles.headline3.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Course name with icon
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.book,
                                color: AppColors.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  nextLecture.courseName,
                                  style: AppTextStyles.bodyTextBold.copyWith(
                                    fontSize: 18,
                                    color: Colors.black87,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Doctor name with icon
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.secondary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.person,
                                color: AppColors.secondary,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  nextLecture.doctorName,
                                  style: AppTextStyles.bodyTextSmall.copyWith(
                                    color: Colors.grey[700],
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Lecture time with icon
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.secondary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                color: AppColors.secondary,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _convertArabicTimeToEnglish(
                                      nextLecture.rangeTime),
                                  style: AppTextStyles.bodyTextSmall.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Countdown timer with animated border
                Obx(() {
                  final progress = controller.countdownProgress;
                  final timeText = controller.countdownText.value;
                  final timeParts = timeText.split(':');

                  return Container(
                    width: 220,
                    height: 220,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Animated circular progress border
                        SizedBox(
                          width: 220,
                          height: 220,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 8,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progress > 0.8
                                  ? Colors.red
                                  : progress > 0.5
                                      ? Colors.orange
                                      : AppColors.primary,
                            ),
                          ),
                        ),

                        // Inner circle with gradient
                        Container(
                          width: 190,
                          height: 190,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white,
                                Colors.grey[50]!,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Time display with units
                                if (timeParts.length >= 2) ...[
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      // Hours
                                      Text(
                                        timeParts[0],
                                        style: AppTextStyles.headline1Fill
                                            .copyWith(
                                          fontSize: 32,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      Text(
                                        ' ساعة',
                                        style: AppTextStyles.bodyTextSmall
                                            .copyWith(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Minutes
                                      Text(
                                        timeParts[1],
                                        style: AppTextStyles.headline1Fill
                                            .copyWith(
                                          fontSize: 32,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      Text(
                                        ' دقيقة',
                                        style: AppTextStyles.bodyTextSmall
                                            .copyWith(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else ...[
                                  // Fallback for single value
                                  Text(
                                    timeText,
                                    style: AppTextStyles.headline1Fill.copyWith(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],

                                const SizedBox(height: 8),
                                Text(
                                  'الوقت المتبقي'.tr,
                                  style: AppTextStyles.bodyTextSmall.copyWith(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      );
    });
  }

  // Helper method to convert Arabic numerals to English
  String _convertArabicTimeToEnglish(String rangeTime) {
    // تحويل الأرقام العربية إلى إنجليزية
    const arabicNumbers = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    const englishNumbers = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

    for (int i = 0; i < arabicNumbers.length; i++) {
      rangeTime = rangeTime.replaceAll(arabicNumbers[i], englishNumbers[i]);
    }

    return rangeTime;
  }

  // Widget مساعد لقسم إحصائيات التفاعل (بيانات وهمية)
  Widget _buildInteractionStats() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatItem('عدد الطلاب'.tr, '150'),
        _buildStatItem('محاضرات مكتملة'.tr, '30'),
        _buildStatItem('معدل إيجابية'.tr, '85%'),
      ],
    );
  }

  // Widget مساعد لقسم نظرة عامة على الحضور (بيانات وهمية)
  Widget _buildAttendanceOverview() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatItem('إجمالي المحاضرات'.tr, '5'),
        _buildStatItem('حضر'.tr, '3\n+1', isAttendance: true),
        _buildStatItem('متغيب'.tr, '2\n-1', isAttendance: true),
      ],
    );
  }

  // Widget مساعد لعرض عنصر إحصائي
  Widget _buildStatItem(String title, String value,
      {bool isAttendance = false}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: SizedBox(
        width: Get.width * 0.28,
        height: isAttendance ? 120 : 90,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title,
                  style: AppTextStyles.bodyTextSmall,
                  textAlign: TextAlign.center),
              const SizedBox(height: 5),
              Text(value,
                  style: AppTextStyles.headline3
                      .copyWith(color: AppColors.primary),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget مخصص لعرض عنصر موعد المحاضرة (مماثل لـ ProfileItem ولكن لبيانات المحاضرة)
class LectureTimeItem extends StatelessWidget {
  final LectureTimeModel lecture;

  const LectureTimeItem({super.key, required this.lecture});

  String _convertArabicTimeToEnglish(String rangeTime) {
    // تحويل الأرقام العربية إلى إنجليزية
    const arabicNumbers = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    const englishNumbers = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

    for (int i = 0; i < arabicNumbers.length; i++) {
      rangeTime = rangeTime.replaceAll(arabicNumbers[i], englishNumbers[i]);
    }

    return rangeTime;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(Icons.schedule, color: AppColors.secondary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lecture.courseName,
                    style: AppTextStyles.bodyTextBold,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lecture.doctorName,
                    style: AppTextStyles.bodyTextSmall
                        .copyWith(color: Colors.grey[600]),
                  ),
                  Text(
                    _convertArabicTimeToEnglish(lecture.rangeTime),
                    style: AppTextStyles.bodyTextSmall
                        .copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
