// lib/presentation/screens/search_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fci_app_new/data/models/major_model.dart';
import 'package:fci_app_new/presentation/controllers/majors_controller.dart';
import 'package:fci_app_new/presentation/widgets/major_card.dart';
import 'package:fci_app_new/styles/styles.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<MajorModel> _filteredMajors = [];
  List<MajorModel> _allMajors = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadMajors();
    _searchFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _loadMajors() {
    final MajorsController controller = Get.find<MajorsController>();
    _allMajors = controller.majors.toList();
    _filteredMajors = _allMajors;
    setState(() {});
  }

  void _performSearch(String query) {
    setState(() {
      _isSearching = true;
    });

    // Simulate search delay for better UX
    Future.delayed(const Duration(milliseconds: 300), () {
      if (query.isEmpty) {
        _filteredMajors = _allMajors;
      } else {
        _filteredMajors = _allMajors
            .where((major) =>
                major.title.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }

      setState(() {
        _isSearching = false;
      });
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _filteredMajors = _allMajors;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('search_departments'.tr),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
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
                hintText: 'search_department_hint'.tr,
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
            child: _isSearching
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : _filteredMajors.isEmpty
                    ? _buildEmptyState()
                    : _buildSearchResults(),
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
            Icons.search_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _searchController.text.isEmpty
                ? 'ابدأ بكتابة اسم القسم للبحث'.tr
                : 'لم يتم العثور على أقسام مطابقة'.tr,
            style: AppTextStyles.bodyText.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          if (_searchController.text.isNotEmpty) ...[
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
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Results count
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'تم العثور على ${_filteredMajors.length} قسم'.tr,
              style: AppTextStyles.bodyTextSmall.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ),

          // Results grid
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
                childAspectRatio: 0.9,
              ),
              itemCount: _filteredMajors.length,
              itemBuilder: (context, index) {
                final major = _filteredMajors[index];
                return MajorCard(major: major);
              },
            ),
          ),
        ],
      ),
    );
  }
}
