// lib/data/models/selection_state_model.dart
import 'package:fci_app_new/data/models/material_item_model.dart';

/// نموذج لإدارة حالة التحديد للعناصر في واجهة المستخدم
class SelectionStateModel {
  final bool isSelectionMode;
  final Set<String> selectedItemIds;
  final List<MaterialItemModel> selectedItems;
  final String currentAction; // 'download', 'delete', 'upload', 'none'

  const SelectionStateModel({
    this.isSelectionMode = false,
    this.selectedItemIds = const {},
    this.selectedItems = const [],
    this.currentAction = 'none',
  });

  /// إنشاء نسخة جديدة مع تحديث بعض الخصائص
  SelectionStateModel copyWith({
    bool? isSelectionMode,
    Set<String>? selectedItemIds,
    List<MaterialItemModel>? selectedItems,
    String? currentAction,
  }) {
    return SelectionStateModel(
      isSelectionMode: isSelectionMode ?? this.isSelectionMode,
      selectedItemIds: selectedItemIds ?? this.selectedItemIds,
      selectedItems: selectedItems ?? this.selectedItems,
      currentAction: currentAction ?? this.currentAction,
    );
  }

  /// تفعيل وضع التحديد مع تحديد الإجراء
  SelectionStateModel enableSelectionMode(String action) {
    return copyWith(
      isSelectionMode: true,
      currentAction: action,
      selectedItemIds: {},
      selectedItems: [],
    );
  }

  /// إلغاء وضع التحديد
  SelectionStateModel disableSelectionMode() {
    return copyWith(
      isSelectionMode: false,
      currentAction: 'none',
      selectedItemIds: {},
      selectedItems: [],
    );
  }

  /// إضافة عنصر للتحديد
  SelectionStateModel addSelectedItem(MaterialItemModel item) {
    final newSelectedIds = Set<String>.from(selectedItemIds)..add(item.id);
    final newSelectedItems = List<MaterialItemModel>.from(selectedItems)..add(item);
    
    return copyWith(
      selectedItemIds: newSelectedIds,
      selectedItems: newSelectedItems,
    );
  }

  /// إزالة عنصر من التحديد
  SelectionStateModel removeSelectedItem(String itemId) {
    final newSelectedIds = Set<String>.from(selectedItemIds)..remove(itemId);
    final newSelectedItems = selectedItems.where((item) => item.id != itemId).toList();
    
    return copyWith(
      selectedItemIds: newSelectedIds,
      selectedItems: newSelectedItems,
    );
  }

  /// تبديل حالة تحديد عنصر
  SelectionStateModel toggleItemSelection(MaterialItemModel item) {
    if (selectedItemIds.contains(item.id)) {
      return removeSelectedItem(item.id);
    } else {
      return addSelectedItem(item);
    }
  }

  /// تحديد جميع العناصر
  SelectionStateModel selectAllItems(List<MaterialItemModel> allItems) {
    final newSelectedIds = allItems.map((item) => item.id).toSet();
    
    return copyWith(
      selectedItemIds: newSelectedIds,
      selectedItems: List<MaterialItemModel>.from(allItems),
    );
  }

  /// إلغاء تحديد جميع العناصر
  SelectionStateModel clearSelection() {
    return copyWith(
      selectedItemIds: {},
      selectedItems: [],
    );
  }

  /// التحقق من تحديد عنصر معين
  bool isItemSelected(String itemId) {
    return selectedItemIds.contains(itemId);
  }

  /// الحصول على عدد العناصر المحددة
  int get selectedCount => selectedItemIds.length;

  /// التحقق من وجود عناصر محددة
  bool get hasSelectedItems => selectedItemIds.isNotEmpty;

  /// التحقق من إمكانية تنفيذ الإجراء الحالي
  bool get canExecuteAction {
    switch (currentAction) {
      case 'download':
      case 'delete':
        return hasSelectedItems;
      case 'upload':
        return true; // الرفع لا يحتاج لتحديد عناصر
      default:
        return false;
    }
  }

  @override
  String toString() {
    return 'SelectionStateModel(isSelectionMode: $isSelectionMode, '
           'selectedCount: $selectedCount, currentAction: $currentAction)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is SelectionStateModel &&
        other.isSelectionMode == isSelectionMode &&
        other.selectedItemIds.length == selectedItemIds.length &&
        other.selectedItemIds.containsAll(selectedItemIds) &&
        other.currentAction == currentAction;
  }

  @override
  int get hashCode {
    return isSelectionMode.hashCode ^
        selectedItemIds.hashCode ^
        currentAction.hashCode;
  }
}
