// lib/presentation/widgets/floating_action_menu.dart
import 'package:flutter/material.dart';

/// نموذج لعنصر في قائمة الإجراءات العائمة
class FloatingActionMenuItem {
  final String label;
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onTap;
  final bool isVisible;

  const FloatingActionMenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.iconColor,
    this.isVisible = true,
  });
}

/// قائمة الإجراءات العائمة مع أنيميشن
class FloatingActionMenu extends StatefulWidget {
  final List<FloatingActionMenuItem> menuItems;
  final bool isSelectionMode;
  final VoidCallback? onClose;

  const FloatingActionMenu({
    Key? key,
    required this.menuItems,
    this.isSelectionMode = false,
    this.onClose,
  }) : super(key: key);

  @override
  State<FloatingActionMenu> createState() => _FloatingActionMenuState();
}

class _FloatingActionMenuState extends State<FloatingActionMenu>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _rotationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  bool _isMenuOpen = false;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.125, // 45 degrees (1/8 of a full rotation)
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    setState(() {
      _isMenuOpen = !_isMenuOpen;
    });

    if (_isMenuOpen) {
      _animationController.forward();
      _rotationController.forward();
    } else {
      _animationController.reverse();
      _rotationController.reverse();
      widget.onClose?.call();
    }
  }

  void _closeMenu() {
    if (_isMenuOpen) {
      setState(() {
        _isMenuOpen = false;
      });
      _animationController.reverse();
      _rotationController.reverse();
      widget.onClose?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    // إذا كان في وضع التحديد، نعرض أزرار مختلفة
    if (widget.isSelectionMode) {
      return _buildSelectionModeButtons();
    }

    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        // خلفية شفافة لإغلاق القائمة عند النقر خارجها
        if (_isMenuOpen)
          Positioned.fill(
            child: GestureDetector(
              onTap: _closeMenu,
              child: Container(
                color: Colors.black.withOpacity(0.3),
              ),
            ),
          ),

        // عناصر القائمة
        ...widget.menuItems
            .asMap()
            .entries
            .where((entry) => entry.value.isVisible)
            .map((entry) {
          final index = entry.key;
          final item = entry.value;

          return AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  margin: EdgeInsets.only(
                    bottom: 70.0 + (index * 60.0),
                    right: 8.0,
                  ),
                  child: _buildMenuItem(item),
                ),
              );
            },
          );
        }).toList(),

        // الزر الرئيسي
        Container(
          margin: const EdgeInsets.all(16.0),
          child: AnimatedBuilder(
            animation: _rotationAnimation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationAnimation.value * 2 * 3.14159,
                child: FloatingActionButton(
                  heroTag:
                      "main_fab_menu_${DateTime.now().millisecondsSinceEpoch}",
                  onPressed: _toggleMenu,
                  backgroundColor: const Color(0xFF0C8CE9),
                  child: Icon(
                    _isMenuOpen ? Icons.close : Icons.menu,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(FloatingActionMenuItem item) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // تسمية العنصر
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(20.0),
          ),
          child: Text(
            item.label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8.0),

        // أيقونة العنصر
        FloatingActionButton(
          heroTag:
              "menu_item_${item.label}_${DateTime.now().millisecondsSinceEpoch}",
          mini: true,
          onPressed: () {
            item.onTap();
            _closeMenu();
          },
          backgroundColor: Colors.white,
          elevation: 4.0,
          child: Icon(
            item.icon,
            color: item.iconColor ?? const Color(0xFF0C8CE9),
            size: 20.0,
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionModeButtons() {
    return Container(
      margin: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // زر إلغاء التحديد
          FloatingActionButton(
            heroTag:
                "selection_cancel_fab_${DateTime.now().millisecondsSinceEpoch}",
            mini: true,
            onPressed: widget.onClose,
            backgroundColor: Colors.grey[600],
            child: const Icon(
              Icons.close,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8.0),

          // زر تنفيذ الإجراء
          FloatingActionButton(
            heroTag:
                "selection_execute_fab_${DateTime.now().millisecondsSinceEpoch}",
            onPressed: () {
              // سيتم تنفيذ الإجراء من خلال المتحكم
            },
            backgroundColor: const Color(0xFF0C8CE9),
            child: const Icon(
              Icons.check,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
