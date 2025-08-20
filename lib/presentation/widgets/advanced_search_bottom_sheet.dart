// lib/presentation/widgets/advanced_search_bottom_sheet.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fci_app_new/styles/styles.dart';

class AdvancedSearchBottomSheet extends StatefulWidget {
  final String title;
  final String hintText;
  final Function(String) onSearch;
  final Function() onClear;
  final Widget Function() buildSuggestions;
  final Widget Function(String query) buildResults;
  final Widget Function() buildNoResults;
  final RxBool isSearching;
  final RxString searchQuery;

  const AdvancedSearchBottomSheet({
    Key? key,
    required this.title,
    required this.hintText,
    required this.onSearch,
    required this.onClear,
    required this.buildSuggestions,
    required this.buildResults,
    required this.buildNoResults,
    required this.isSearching,
    required this.searchQuery,
  }) : super(key: key);

  @override
  State<AdvancedSearchBottomSheet> createState() => _AdvancedSearchBottomSheetState();

  /// دالة مساعدة لعرض البحث المتقدم
  static void show({
    required String title,
    required String hintText,
    required Function(String) onSearch,
    required Function() onClear,
    required Widget Function() buildSuggestions,
    required Widget Function(String query) buildResults,
    required Widget Function() buildNoResults,
    required RxBool isSearching,
    required RxString searchQuery,
  }) {
    Get.bottomSheet(
      AdvancedSearchBottomSheet(
        title: title,
        hintText: hintText,
        onSearch: onSearch,
        onClear: onClear,
        buildSuggestions: buildSuggestions,
        buildResults: buildResults,
        buildNoResults: buildNoResults,
        isSearching: isSearching,
        searchQuery: searchQuery,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

class _AdvancedSearchBottomSheetState extends State<AdvancedSearchBottomSheet> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Get.height * 0.85,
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
          
          // Header
          _buildHeader(),
          
          // Search Field
          _buildSearchField(),
          
          const SizedBox(height: 20),
          
          // Search Results Header
          _buildResultsHeader(),
          
          const SizedBox(height: 20),
          
          // Search Results
          Expanded(
            child: Obx(() {
              if (widget.searchQuery.value.isEmpty) {
                return widget.buildSuggestions();
              }
              
              if (widget.searchQuery.value.isNotEmpty) {
                return widget.buildResults(widget.searchQuery.value);
              }
              
              return widget.buildNoResults();
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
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
                  widget.title,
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
    );
  }

  Widget _buildSearchField() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(color: Colors.grey[500]),
          prefixIcon: Icon(Icons.search, color: AppColors.primary),
          suffixIcon: Obx(() {
            if (widget.isSearching.value) {
              return Container(
                padding: const EdgeInsets.all(12),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
              );
            } else if (widget.searchQuery.value.isNotEmpty) {
              return IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  widget.onClear();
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
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        onChanged: (value) => widget.onSearch(value),
        autofocus: true,
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildResultsHeader() {
    return Obx(() {
      if (widget.searchQuery.value.isNotEmpty) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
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
              color: AppColors.primary.withValues(alpha: 0.2),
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
                'نتائج البحث',
                style: AppTextStyles.bodyTextBold.copyWith(
                  color: AppColors.primary,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.searchQuery.value,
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
    });
  }
}
