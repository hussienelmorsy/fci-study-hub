// lib/presentation/screens/material_viewer_screen.dart
import 'package:fci_app_new/presentation/screens/pdf_viewer_screen.dart';
import 'package:fci_app_new/presentation/widgets/video_player_screen.dart';
import 'package:fci_app_new/presentation/widgets/floating_action_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fci_app_new/presentation/controllers/material_viewer_controller.dart'; //
import 'package:fci_app_new/data/models/material_item_model.dart'; //
import 'package:fci_app_new/styles/styles.dart'; //

class MaterialViewerScreen extends StatefulWidget {
  // **التعديل الحاسم هنا:** قم بإزالة كلمة 'required' من المعاملات
  final String? courseId;
  final String? courseTitle;
  final String? initialMaterialType; // 'pdfs', 'videos', 'books', 'exams'

  const MaterialViewerScreen({
    Key? key,
    this.courseId, // <--- تم إزالة 'required'
    this.courseTitle, // <--- تم إزالة 'required'
    this.initialMaterialType, // <--- تم إزالة 'required'
  }) : super(key: key);

  @override
  State<MaterialViewerScreen> createState() => _MaterialViewerScreenState();
}

class _MaterialViewerScreenState extends State<MaterialViewerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late MaterialViewerController controller;

  // عناوين التبويبات التي ستظهر للمستخدم
  final List<String> _tabTitles = [
    'books'.tr,
    'videos'.tr,
    'pdfs'.tr,
    'exams'.tr
  ];
  // أنواع المواد المقابلة لنقاط النهاية أو المنطق (يجب أن تتطابق مع 'type' في MaterialItemModel)
  final List<String> _materialTypes = ['books', 'videos', 'pdfs', 'exams'];

  // متغير لتخزين عنوان المقرر الذي سيتم عرضه في الـ AppBar
  String _courseTitle = 'المواد'; // قيمة افتراضية

  @override
  void initState() {
    super.initState();
    // الحصول على المتحكم
    controller = Get.put(
        MaterialViewerController(Get.find(), Get.find(), Get.find())); //

    // الحصول على الـ arguments هنا في initState
    final arguments = Get.arguments as Map<String, dynamic>?;
    final String courseId = arguments?['courseId'] as String? ?? '';
    final String initialMaterialType =
        arguments?['materialType'] as String? ?? 'pdfs';
    _courseTitle = arguments?['courseTitle'] as String? ?? 'المواد';

    // تهيئة المتحكم بالـ courseId و initialMaterialType
    controller.currentCourseId.value = courseId;
    controller.currentMaterialType.value =
        initialMaterialType; // تحديد التبويب الأولي في المتحكم

    // تحديد التبويب الأولي لـ TabController بناءً على الـ arguments
    final initialIndex = _materialTypes.indexOf(initialMaterialType);
    _tabController = TabController(
      length: _tabTitles.length,
      vsync: this,
      initialIndex: initialIndex != -1 ? initialIndex : 0,
    );

    // جلب البيانات للتبويب الأولي
    controller.fetchMaterials(_materialTypes[_tabController.index]);

    // إضافة listener للتعامل مع تغيير التبويبات (النقر والتمرير)
    _tabController.addListener(_onTabChanged);
  }

  /// دالة للتعامل مع تغيير التبويبات (النقر والتمرير)
  void _onTabChanged() {
    // التحقق من أن الفهرس صالح وأن الانيميشن مكتمل
    if (_tabController.index >= 0 &&
        _tabController.index < _materialTypes.length &&
        !_tabController.indexIsChanging) {
      final currentType = _materialTypes[_tabController.index];
      // جلب البيانات فقط إذا كان النوع مختلف عن النوع الحالي
      if (controller.currentMaterialType.value != currentType) {
        controller.fetchMaterials(currentType);
      }
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: TabBarView(
        controller: _tabController,
        children: _materialTypes.map((type) {
          return _buildMaterialGrid(type);
        }).toList(),
      ),
      floatingActionButton: _buildFloatingActionMenu(),
    );
  }

  /// بناء شريط التطبيق
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Obx(() {
        // إذا كان في وضع التحديد، نعرض عدد العناصر المحددة
        if (controller.selectionState.value.isSelectionMode) {
          final selectedCount = controller.selectionState.value.selectedCount;
          return Text('تم تحديد $selectedCount عنصر');
        }
        // إذا كان هناك بحث نشط، نعرض حالة البحث
        if (controller.searchQuery.value.isNotEmpty) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_courseTitle, style: const TextStyle(fontSize: 16)),
              Text(
                'البحث: "${controller.searchQuery.value}"',
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.normal),
              ),
            ],
          );
        }
        return Text(_courseTitle);
      }),
      centerTitle: true,
      leading: Obx(() {
        // إذا كان في وضع التحديد، نعرض زر إلغاء
        if (controller.selectionState.value.isSelectionMode) {
          return IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => controller.disableSelectionMode(),
          );
        }
        return IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        );
      }),
      actions: _buildAppBarActions(),
      bottom: TabBar(
        controller: _tabController,
        tabs: _tabTitles.map((title) => Tab(text: title)).toList(),
        isScrollable: true,
        labelStyle: AppTextStyles.bodyTextBold,
        unselectedLabelStyle: AppTextStyles.bodyTextSmall,
        indicatorColor: AppColors.primary,
      ),
    );
  }

  /// بناء أزرار شريط التطبيق
  List<Widget> _buildAppBarActions() {
    return [
      Obx(() {
        if (controller.selectionState.value.isSelectionMode) {
          // في وضع التحديد، نعرض زر تحديد الكل
          return IconButton(
            icon: const Icon(Icons.select_all),
            onPressed: () => controller.selectAllItems(),
          );
        } else if (controller.searchQuery.value.isNotEmpty) {
          // إذا كان هناك بحث نشط، نعرض زر مسح البحث
          return IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () => controller.clearSearch(),
          );
        } else {
          // في الوضع العادي، نعرض زر البحث
          return IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(),
          );
        }
      }),
    ];
  }

  /// بناء قائمة الإجراءات العائمة
  Widget _buildFloatingActionMenu() {
    return Obx(() {
      final isSelectionMode = controller.selectionState.value.isSelectionMode;

      if (isSelectionMode) {
        // في وضع التحديد، نعرض أزرار التنفيذ والإلغاء
        return _buildSelectionModeButtons();
      } else {
        // في الوضع العادي، نعرض قائمة الإجراءات
        return _buildNormalModeMenu();
      }
    });
  }

  /// أزرار وضع التحديد
  Widget _buildSelectionModeButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // زر تنفيذ الإجراء
        FloatingActionButton(
          heroTag:
              "execute_action_fab_${DateTime.now().millisecondsSinceEpoch}",
          onPressed: () => controller.executeCurrentAction(),
          backgroundColor: AppColors.primary,
          child: Obx(() {
            final action = controller.selectionState.value.currentAction;
            IconData icon;
            switch (action) {
              case 'download':
                icon = Icons.download;
                break;
              case 'delete':
                icon = Icons.delete;
                break;
              default:
                icon = Icons.check;
            }
            return Icon(icon, color: Colors.white);
          }),
        ),
        const SizedBox(height: 8),

        // زر إلغاء التحديد
        FloatingActionButton(
          heroTag:
              "cancel_selection_fab_${DateTime.now().millisecondsSinceEpoch}",
          mini: true,
          onPressed: () => controller.disableSelectionMode(),
          backgroundColor: Colors.grey[600],
          child: const Icon(Icons.close, color: Colors.white),
        ),
      ],
    );
  }

  /// قائمة الوضع العادي
  Widget _buildNormalModeMenu() {
    final menuItems = <FloatingActionMenuItem>[];

    // إضافة عنصر التنزيل (متاح لجميع المستخدمين)
    menuItems.add(
      FloatingActionMenuItem(
        label: 'تنزيل',
        icon: Icons.download,
        iconColor: Colors.blue,
        onTap: () => controller.enableSelectionMode('download'),
      ),
    );

    // إضافة عناصر المدرسين فقط
    if (controller.isTeacher.value) {
      menuItems.add(
        FloatingActionMenuItem(
          label: 'حذف',
          icon: Icons.delete,
          iconColor: Colors.red,
          onTap: () => controller.enableSelectionMode('delete'),
        ),
      );

      menuItems.add(
        FloatingActionMenuItem(
          label: 'رفع ملف',
          icon: Icons.upload,
          iconColor: Colors.green,
          onTap: () => controller.uploadMaterial(),
        ),
      );
    }

    return FloatingActionMenu(
      menuItems: menuItems,
      onClose: () {
        // يمكن إضافة منطق إضافي عند إغلاق القائمة
      },
    );
  }

  // دالة مساعدة لبناء شبكة المواد لكل تبويب
  Widget _buildMaterialGrid(String materialType) {
    return Obx(() {
      // عرض مؤشر التحميل فقط للتبويب النشط
      if (controller.isLoading.value &&
          controller.currentMaterialType.value == materialType) {
        return const Center(child: CircularProgressIndicator());
      } else if (controller.errorMessage.isNotEmpty &&
          controller.currentMaterialType.value == materialType) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('حدث خطأ: ${controller.errorMessage.value}'.tr), //
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => controller.fetchMaterials(materialType), //
                child: Text('إعادة المحاولة'.tr),
              ),
            ],
          ),
        );
      } else {
        final List<MaterialItemModel> materials =
            controller.getMaterialsForType(materialType); //
        if (materials.isEmpty) {
          return Center(child: Text('لا توجد عناصر لعرضها في هذا القسم'.tr));
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16.0),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, //
            crossAxisSpacing: 16.0,
            mainAxisSpacing: 16.0,
            childAspectRatio: 0.75, // Increased to provide more height
          ),
          itemCount: materials.length,
          itemBuilder: (context, index) {
            final material = materials[index];
            return MaterialItemCard(
                material: material, controller: controller); //
          },
        );
      }
    });
  }

  /// عرض شاشة البحث المحسنة
  void _showSearchDialog() {
    final TextEditingController searchController = TextEditingController();

    Get.bottomSheet(
      DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Header - Fixed at top
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.search,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'البحث المتقدم',
                              style: AppTextStyles.bodyTextBold.copyWith(
                                fontSize: 20,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              'ابحث في ${_tabTitles[_tabController.index]}',
                              style: AppTextStyles.bodyTextSmall.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.close),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.grey[100],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                    ),
                    child: Column(
                      children: [
                        // Search Field
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          child: TextField(
                            controller: searchController,
                            decoration: InputDecoration(
                              hintText:
                                  'ابحث عن العنوان، اسم الدكتور، أو الوصف...',
                              hintStyle: TextStyle(color: Colors.grey[500]),
                              prefixIcon:
                                  Icon(Icons.search, color: AppColors.primary),
                              suffixIcon: Obx(() {
                                if (controller.isSearching.value) {
                                  return Container(
                                    padding: const EdgeInsets.all(12),
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                AppColors.primary),
                                      ),
                                    ),
                                  );
                                } else if (controller
                                    .searchQuery.value.isNotEmpty) {
                                  return IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      searchController.clear();
                                      controller.clearSearch();
                                    },
                                  );
                                }
                                return const SizedBox.shrink();
                              }),
                              filled: true,
                              fillColor: Colors.grey[50],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide(
                                    color: AppColors.primary, width: 2),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 16),
                            ),
                            onChanged: (value) {
                              controller.searchMaterials(value);
                              // تحديث الـ UI لإظهار/إخفاء زر المسح
                              searchController.text = value;
                            },
                            autofocus: true,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Search Results Header
                        Obx(() {
                          if (controller.searchQuery.value.isNotEmpty) {
                            final currentType =
                                _materialTypes[_tabController.index];
                            final filteredCount = controller
                                .getMaterialsForType(currentType)
                                .length;
                            return Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary.withValues(alpha: 0.1),
                                    AppColors.primary.withValues(alpha: 0.05),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.analytics_outlined,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'تم العثور على $filteredCount نتيجة',
                                    style: AppTextStyles.bodyTextBold.copyWith(
                                      color: AppColors.primary,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '$filteredCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        }),

                        const SizedBox(height: 20),

                        // Search Results
                        SizedBox(
                          height: Get.height * 0.4, // ارتفاع ثابت للنتائج
                          child: Obx(() {
                            if (controller.searchQuery.value.isEmpty) {
                              return _buildSearchSuggestions();
                            }

                            final currentType =
                                _materialTypes[_tabController.index];
                            final filteredMaterials =
                                controller.getMaterialsForType(currentType);

                            if (filteredMaterials.isEmpty) {
                              return _buildNoResultsWidget();
                            }

                            return _buildSearchResults(filteredMaterials);
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  /// بناء اقتراحات البحث
  Widget _buildSearchSuggestions() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_outlined,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 20),
            Text(
              'ابدأ بكتابة كلمة البحث',
              style: AppTextStyles.bodyTextBold.copyWith(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'يمكنك البحث في العناوين، أسماء الدكاترة، أو الأوصاف',
              style: AppTextStyles.bodyTextSmall.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            _buildSearchTips(),
          ],
        ),
      ),
    );
  }

  /// بناء نصائح البحث
  Widget _buildSearchTips() {
    final tips = [
      {'icon': Icons.title, 'text': 'search_by_title'.tr},
      {'icon': Icons.person, 'text': 'search_by_doctor'.tr},
      {'icon': Icons.description, 'text': 'search_by_description'.tr},
    ];

    return Column(
      children: tips
          .map((tip) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                  children: [
                    Icon(
                      tip['icon'] as IconData,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        tip['text'] as String,
                        style: AppTextStyles.bodyTextSmall.copyWith(
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }

  /// بناء widget عدم وجود نتائج
  Widget _buildNoResultsWidget() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 20),
          Text(
            'لا توجد نتائج',
            style: AppTextStyles.bodyTextBold.copyWith(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'لم نجد أي نتائج تطابق بحثك في ${_tabTitles[_tabController.index]}',
            style: AppTextStyles.bodyTextSmall.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => controller.clearSearch(),
            icon: const Icon(Icons.refresh),
            label: const Text('مسح البحث'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// بناء نتائج البحث
  Widget _buildSearchResults(List<MaterialItemModel> materials) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: materials.length,
      itemBuilder: (context, index) {
        final material = materials[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _getIconForMaterial(material.type),
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              title: Text(
                material.title,
                style: AppTextStyles.bodyTextBold.copyWith(fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (material.doctorName != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      material.doctorName!,
                      style: AppTextStyles.bodyTextSmall.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                  if (material.description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      material.description!,
                      style: AppTextStyles.bodyTextSmall.copyWith(
                        color: Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey[400],
                size: 16,
              ),
              onTap: () {
                Get.back(); // إغلاق شاشة البحث
                _openMaterial(material);
              },
            ),
          ),
        );
      },
    );
  }

  /// الحصول على الأيقونة المناسبة لنوع المادة
  IconData _getIconForMaterial(String type) {
    switch (type) {
      case 'pdfs':
      case 'books':
      case 'exams':
        return Icons.picture_as_pdf;
      case 'videos':
        return Icons.play_circle_fill;
      default:
        return Icons.folder;
    }
  }

  /// فتح المادة
  void _openMaterial(MaterialItemModel material) {
    if (material.url.isNotEmpty) {
      if (material.type == 'pdfs' ||
          material.type == 'books' ||
          material.type == 'exams') {
        Get.to(() => PdfViewerScreen(material: material));
      } else if (material.type == 'videos') {
        Get.to(() => VideoPlayerScreen(videoUrl: material.url));
      } else {
        Get.snackbar('غير مدعوم', 'نوع المادة غير مدعوم حالياً للعرض.');
      }
    } else {
      Get.snackbar('خطأ', 'لا يوجد رابط للمادة');
    }
  }
}

// Widget مخصص لبطاقة عنصر المادة (PDF, Video, Exam, Book)
class MaterialItemCard extends StatelessWidget {
  final MaterialItemModel material;
  final MaterialViewerController controller;

  const MaterialItemCard(
      {super.key, required this.material, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelectionMode = controller.selectionState.value.isSelectionMode;
      final isSelected =
          controller.selectionState.value.isItemSelected(material.id);

      return GestureDetector(
        onTap: () => _handleTap(isSelectionMode),
        child: Stack(
          children: [
            Card(
              elevation: isSelected ? 4 : 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: isSelected
                    ? BorderSide(color: AppColors.primary, width: 2)
                    : BorderSide.none,
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.1)
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildIcon(),
                    const SizedBox(height: 8),
                    Flexible(
                      child: _buildTitle(),
                    ),
                    const SizedBox(height: 4),
                    _buildDownloadProgress(),
                    if (!isSelectionMode)
                      Flexible(
                        child: _buildActionButtons(),
                      ),
                  ],
                ),
              ),
            ),

            // مؤشر التحديد
            if (isSelectionMode)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isSelected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: isSelected ? Colors.white : Colors.grey[600],
                    size: 24,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  void _handleTap(bool isSelectionMode) {
    if (isSelectionMode) {
      // في وضع التحديد، نبدل حالة التحديد
      controller.toggleItemSelection(material);
    } else {
      // في الوضع العادي، نفتح الملف
      _openMaterial();
    }
  }

  void _openMaterial() {
    if (material.url.isNotEmpty) {
      if (material.type == 'pdfs' ||
          material.type == 'books' ||
          material.type == 'exams') {
        Get.to(() => PdfViewerScreen(material: material));
      } else if (material.type == 'videos') {
        Get.to(() => VideoPlayerScreen(videoUrl: material.url));
      } else {
        Get.snackbar('غير مدعوم', 'نوع المادة غير مدعوم حالياً للعرض.');
      }
    } else {
      Get.snackbar('خطأ', 'لا يوجد رابط للمادة');
    }
  }

  Widget _buildIcon() {
    IconData itemIcon;
    switch (material.type) {
      case 'pdfs':
      case 'books':
      case 'exams':
        itemIcon = Icons.picture_as_pdf;
        break;
      case 'videos':
        itemIcon = Icons.play_circle_fill;
        break;
      default:
        itemIcon = Icons.folder;
    }

    return Icon(itemIcon, size: 44, color: AppColors.primary);
  }

  Widget _buildTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6.0),
      child: Text(
        material.title,
        style: AppTextStyles.bodyTextBold.copyWith(fontSize: 12),
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildDownloadProgress() {
    return Obx(() {
      final progress = controller.downloadProgress[material.id];
      if (progress != null && progress < 1.0) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Column(
            children: [
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
              const SizedBox(height: 4),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTextStyles.bodyTextSmall,
              ),
            ],
          ),
        );
      }
      return const SizedBox.shrink();
    });
  }

  Widget _buildActionButtons() {
    return Obx(() {
      if (controller.isTeacher.value) {
        return SizedBox(
          height: 36, // Fixed height to prevent overflow
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (material.canEdit)
                IconButton(
                  icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                  onPressed: () => _showEditDialog(material),
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
              if (material.canDelete)
                IconButton(
                  icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                  onPressed: () => _showDeleteDialog(material),
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
            ],
          ),
        );
      }
      return const SizedBox.shrink();
    });
  }

  /// عرض حوار تعديل العنوان
  void _showEditDialog(MaterialItemModel material) {
    final TextEditingController titleController =
        TextEditingController(text: material.title);

    Get.dialog(
      AlertDialog(
        title: const Text('تعديل العنوان'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(
            labelText: 'العنوان الجديد',
            border: OutlineInputBorder(),
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final newTitle = titleController.text.trim();
              if (newTitle.isNotEmpty && newTitle != material.title) {
                controller.editMaterial(material, newTitle);
              }
              Get.back();
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  /// عرض حوار تأكيد الحذف
  void _showDeleteDialog(MaterialItemModel material) {
    Get.dialog(
      AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف "${material.title}"؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              // إضافة المادة لقائمة التحديد وحذفها
              controller.toggleItemSelection(material);
              controller.deleteSelectedMaterials();
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
