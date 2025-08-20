// lib/presentation/widgets/search_bar_widget.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fci_app_new/styles/styles.dart';

class SearchBarWidget extends StatefulWidget {
  final String hintText;
  final Function(String) onChanged;
  final Function()? onClear;
  final bool isLoading;
  final String? initialValue;
  final bool autofocus;
  final Widget? prefixIcon;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final EdgeInsetsGeometry? contentPadding;

  const SearchBarWidget({
    Key? key,
    required this.hintText,
    required this.onChanged,
    this.onClear,
    this.isLoading = false,
    this.initialValue,
    this.autofocus = false,
    this.prefixIcon,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 15.0,
    this.contentPadding,
  }) : super(key: key);

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _focusNode = FocusNode();
    
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Colors.grey[50],
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: widget.borderColor != null 
            ? Border.all(color: widget.borderColor!)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(
            color: Colors.grey[500],
            fontSize: 16,
          ),
          prefixIcon: widget.prefixIcon ?? 
              Icon(Icons.search, color: AppColors.primary),
          suffixIcon: _buildSuffixIcon(),
          filled: true,
          fillColor: Colors.transparent,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          contentPadding: widget.contentPadding ?? 
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        onChanged: widget.onChanged,
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget? _buildSuffixIcon() {
    if (widget.isLoading) {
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
    } else if (_controller.text.isNotEmpty) {
      return IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          _controller.clear();
          widget.onChanged('');
          widget.onClear?.call();
        },
      );
    }
    return null;
  }
}

/// مكون بحث مع اقتراحات
class SearchWithSuggestions extends StatefulWidget {
  final String hintText;
  final List<String> suggestions;
  final Function(String) onSearch;
  final Function(String)? onSuggestionTap;
  final Widget Function(String)? suggestionBuilder;
  final bool showSuggestions;
  final int maxSuggestions;

  const SearchWithSuggestions({
    Key? key,
    required this.hintText,
    required this.suggestions,
    required this.onSearch,
    this.onSuggestionTap,
    this.suggestionBuilder,
    this.showSuggestions = true,
    this.maxSuggestions = 5,
  }) : super(key: key);

  @override
  State<SearchWithSuggestions> createState() => _SearchWithSuggestionsState();
}

class _SearchWithSuggestionsState extends State<SearchWithSuggestions> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  List<String> _filteredSuggestions = [];
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    
    _focusNode.addListener(() {
      setState(() {
        _showSuggestions = _focusNode.hasFocus && 
                          widget.showSuggestions && 
                          _filteredSuggestions.isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _filterSuggestions(String query) {
    if (query.isEmpty) {
      _filteredSuggestions = [];
    } else {
      _filteredSuggestions = widget.suggestions
          .where((suggestion) => 
              suggestion.toLowerCase().contains(query.toLowerCase()))
          .take(widget.maxSuggestions)
          .toList();
    }
    
    setState(() {
      _showSuggestions = _focusNode.hasFocus && 
                        widget.showSuggestions && 
                        _filteredSuggestions.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SearchBarWidget(
          hintText: widget.hintText,
          onChanged: (value) {
            _filterSuggestions(value);
            widget.onSearch(value);
          },
          autofocus: true,
        ),
        
        if (_showSuggestions) ...[
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: _filteredSuggestions.map((suggestion) {
                return ListTile(
                  leading: Icon(Icons.search, color: Colors.grey[400]),
                  title: widget.suggestionBuilder?.call(suggestion) ?? 
                         Text(suggestion),
                  onTap: () {
                    _controller.text = suggestion;
                    widget.onSearch(suggestion);
                    widget.onSuggestionTap?.call(suggestion);
                    _focusNode.unfocus();
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}

/// مكون بحث سريع للاستخدام في AppBar
class QuickSearchButton extends StatelessWidget {
  final String title;
  final String hintText;
  final Function(String) onSearch;
  final Function()? onClear;
  final RxBool? isSearching;
  final RxString? searchQuery;

  const QuickSearchButton({
    Key? key,
    required this.title,
    required this.hintText,
    required this.onSearch,
    this.onClear,
    this.isSearching,
    this.searchQuery,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.search),
      onPressed: () => _showQuickSearch(context),
    );
  }

  void _showQuickSearch(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SearchBarWidget(
          hintText: hintText,
          onChanged: onSearch,
          onClear: onClear,
          isLoading: isSearching?.value ?? false,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () {
              onClear?.call();
              Navigator.of(context).pop();
            },
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('تم'),
          ),
        ],
      ),
    );
  }
}
