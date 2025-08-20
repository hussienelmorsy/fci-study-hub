// lib/presentation/screens/courses_search_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fci_app_new/presentation/controllers/courses_list_controller.dart';
import 'package:fci_app_new/data/models/course_model.dart';
import 'package:fci_app_new/styles/styles.dart';
import 'package:fci_app_new/app_pages/app_routes.dart';

class CoursesSearchScreen extends StatefulWidget {
  const CoursesSearchScreen({super.key});

  @override
  State<CoursesSearchScreen> createState() => _CoursesSearchScreenState();
}

class _CoursesSearchScreenState extends State<CoursesSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late CoursesListController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<CoursesListController>();

    // التركيز على حقل البحث عند فتح الشاشة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    controller.searchCourses(query);
  }

  void _clearSearch() {
    _searchController.clear();
    controller.clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('البحث في المقررات'.tr),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            controller.clearSearch(); // مسح البحث عند الخروج
            Get.back();
          },
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                hintText: 'search_hint'.tr,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: _clearSearch,
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide(color: AppColors.primary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[800]
                    : Colors.grey[100],
              ),
              onChanged: _performSearch,
            ),
          ),

          // Search Results
          Expanded(
            child: Obx(() {
              if (controller.isSearching.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              } else if (controller.searchQuery.isEmpty) {
                return _buildEmptyState();
              } else if (controller.hasNoSearchResults) {
                return _buildNoResultsState();
              } else {
                return _buildSearchResults();
              }
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'ابدأ بكتابة اسم المقرر أو اسم الدكتور للبحث'.tr,
            style: AppTextStyles.bodyText.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'يمكنك البحث في أسماء المقررات وأسماء الدكاترة'.tr,
            style: AppTextStyles.bodyTextSmall.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'لم يتم العثور على مقررات مطابقة'.tr,
            style: AppTextStyles.bodyText.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'جرب البحث بكلمات مختلفة أو تأكد من الإملاء'.tr,
            style: AppTextStyles.bodyTextSmall.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _clearSearch,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text('مسح البحث'.tr),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return Column(
      children: [
        // Search Results Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Text(
                'النتائج: ${controller.searchResultsCount} مقرر'.tr,
                style: AppTextStyles.bodyTextSmall.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const Spacer(),
              if (controller.searchQuery.isNotEmpty)
                TextButton(
                  onPressed: _clearSearch,
                  child: Text(
                    'مسح البحث'.tr,
                    style: TextStyle(color: AppColors.primary),
                  ),
                ),
            ],
          ),
        ),

        // Results Grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16.0,
              mainAxisSpacing: 16.0,
              childAspectRatio: 0.65,
            ),
            itemCount: controller.filteredCourses.length,
            itemBuilder: (context, index) {
              final course = controller.filteredCourses[index];
              return _buildCourseCard(course);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCourseCard(CourseModel course) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // عنوان المقرر
            Text(
              course.title,
              style: AppTextStyles.headline3,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 5),
            // اسم الدكتور
            Row(
              children: [
                Icon(Icons.person, size: 18, color: AppColors.secondary),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    'د. ${course.doctorName ?? 'غير متاح'.tr}',
                    style: AppTextStyles.bodyTextSmall
                        .copyWith(color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // الأيقونات والمربعات الفرعية
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 8.0,
                mainAxisSpacing: 4.0,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildMaterialTypeItem('Exams', Icons.assignment,
                      course.examsCount, 'exams', course),
                  _buildMaterialTypeItem('PDFs', Icons.picture_as_pdf,
                      course.pdfsCount, 'pdfs', course),
                  _buildMaterialTypeItem(
                      'Books', Icons.book, course.booksCount, 'books', course),
                  _buildMaterialTypeItem('Videos', Icons.play_circle_fill,
                      course.videosCount, 'videos', course),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialTypeItem(String title, IconData icon, int count,
      String materialType, CourseModel course) {
    return GestureDetector(
      onTap: () {
        Get.toNamed(AppRoutes.materialViewer, arguments: {
          'courseId': course.id,
          'materialType': materialType,
          'courseTitle': course.title,
          'doctorName': course.doctorName,
        });
      },
      child: Card(
        color: AppColors.secondary.withOpacity(0.1),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 4.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Icon(icon, size: 24, color: AppColors.secondary),
              ),
              Flexible(
                child: Text(
                  title,
                  style: AppTextStyles.bodyTextSmall.copyWith(fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
              Flexible(
                child: Text(
                  '$count items'.tr,
                  style: AppTextStyles.bodyTextSmall
                      .copyWith(color: Colors.grey[600], fontSize: 9),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
