import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../utils/category_icons.dart';

class CategoryFilterBar extends StatefulWidget {
  const CategoryFilterBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
    this.categoryCounts = const <String, int>{},
    this.totalCount = 0,
  });

  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onSelected;
  final Map<String, int> categoryCounts;
  final int totalCount;

  @override
  State<CategoryFilterBar> createState() => _CategoryFilterBarState();
}

class _CategoryFilterBarState extends State<CategoryFilterBar> {
  late final ScrollController _scrollController;
  late List<GlobalKey> _keys;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _initKeys();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToSelected(animate: false),
    );
  }

  @override
  void didUpdateWidget(CategoryFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categories.length != widget.categories.length) {
      _initKeys();
    }
    if (oldWidget.selectedCategory != widget.selectedCategory) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToSelected(animate: true),
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _initKeys() {
    _keys = List<GlobalKey>.generate(
      widget.categories.length + 1,
      (int index) => GlobalKey(),
    );
  }

  void _scrollToSelected({required bool animate}) {
    if (!mounted) return;
    int selectedIndex = 0;
    if (widget.selectedCategory != null) {
      selectedIndex = widget.categories.indexOf(widget.selectedCategory!) + 1;
    }
    if (selectedIndex < 0 || selectedIndex >= _keys.length) return;

    final BuildContext? context = _keys[selectedIndex].currentContext;
    if (context == null) return;

    if (animate) {
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: Duration.zero,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: widget.categories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            final CategoryDesign design = designForCategory('all');
            return _CategoryChip(
              key: _keys[0],
              label: 'All',
              design: design,
              count: widget.totalCount,
              isSelected: widget.selectedCategory == null,
              onTap: () => widget.onSelected(null),
            );
          }
          final String category = widget.categories[index - 1];
          final CategoryDesign design = designForCategory(category);
          return _CategoryChip(
            key: _keys[index],
            label: category,
            design: design,
            count: widget.categoryCounts[category] ?? 0,
            isSelected: widget.selectedCategory == category,
            onTap: () => widget.onSelected(category),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatefulWidget {
  const _CategoryChip({
    super.key,
    required this.label,
    required this.design,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final CategoryDesign design;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_CategoryChip> createState() => _CategoryChipState();
}

class _CategoryChipState extends State<_CategoryChip> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final bool selected = widget.isSelected;
    final CategoryDesign design = widget.design;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected
                ? LinearGradient(
                    colors: design.gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: <Color>[
                      AppColors.card,
                      AppColors.card.withValues(alpha: 0.75),
                    ],
                  ),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(
              color: selected
                  ? Colors.transparent
                  : AppColors.border.withValues(alpha: 0.6),
              width: 1.2,
            ),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: design.shadowColor.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                design.icon,
                size: 15,
                color: selected
                    ? Colors.white
                    : AppColors.accentSoft.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 7),
              Text(
                widget.label.toUpperCase(),
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
              if (widget.count > 0) ...<Widget>[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.2)
                        : AppColors.border.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${widget.count}',
                    style: TextStyle(
                      color: selected ? Colors.white : AppColors.textSecondary,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
