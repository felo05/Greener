import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_image.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:material_ui/material_ui.dart';

/// Enum to control dropdown direction
enum DropdownDirection {
  down, // Show dropdown below the button
  up, // Show dropdown above the button
  auto, // Automatically choose based on available space
}

/// UniversalDropdown: A highly customizable dropdown supporting single/multi-select, grouped options, icons, accessibility, and all required visual states.
class UniversalDropdown<T> extends StatefulWidget {
  final String label;
  final String? helperText;
  final String? placeholder;
  final Color placeholderColor;
  final bool isMultiSelect;
  final bool hasTags;
  final bool isDisabled;
  final bool isReadOnly;
  final List<DropdownOptionGroup<T>> optionGroups;
  final List<T> selectedValues;
  final ValueChanged<List<T>> onChanged;
  final Widget? prefixIcon;
  final bool autofocus;
  final bool iconOnly;
  final double? maxWidth;
  final double? offsetX;

  final FontWeight? fontWeight;
  final PDropdownSizeStyle dropdownSize;
  final EdgeInsetsGeometry? menuItemPadding;
  final DropdownDirection dropdownDirection;
  final bool hasBorder;
  final bool resetOnOpen;

  /// Show a search input at the top of the menu and filter options by label.
  final bool hasSearch;
  final String? searchHint;

  /// Sticky footer that triggers an action (e.g. "+ Create room").
  final String? footerLabel;
  final String? footerIcon;
  final VoidCallback? onFooterTap;
  final Color? footerColor;

  const UniversalDropdown({
    super.key,
    required this.label,
    required this.optionGroups,
    required this.selectedValues,
    required this.onChanged,
    this.offsetX,
    this.helperText,
    this.placeholder,
    this.placeholderColor = Constants.gray500,
    this.isMultiSelect = false,
    this.hasTags = false,
    this.isDisabled = false,
    this.isReadOnly = false,
    this.prefixIcon,
    this.autofocus = false,
    this.iconOnly = false,
    this.maxWidth,
    this.fontWeight,
    this.menuItemPadding,
    this.dropdownDirection = DropdownDirection.down,
    this.hasBorder = true,
    this.resetOnOpen = false,
    this.dropdownSize = PDropdownSizeStyle.dropdownSM,
    this.hasSearch = false,
    this.searchHint,
    this.footerLabel,
    this.footerIcon,
    this.onFooterTap,
    this.footerColor,
  });

  @override
  State<UniversalDropdown<T>> createState() => _UniversalDropdownState<T>();
}

class _UniversalDropdownState<T> extends State<UniversalDropdown<T>> {
  bool _isExpanded = false;
  final bool _isFocused = false;
  late FocusNode _focusNode;
  late List<T> _selected;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    _selected = List<T>.from(widget.selectedValues);
    _focusNode = FocusNode();
    // _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant UniversalDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update _selected when selectedValues prop changes
    if (oldWidget.selectedValues != widget.selectedValues) {
      setState(() {
        _selected = List<T>.from(widget.selectedValues);
      });
    }
  }

  @override
  void dispose() {
    _removeOverlay();
    //  _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _toggleDropdown() {
    if (widget.isDisabled || widget.isReadOnly) return;
    if (_isExpanded) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    setState(() {
      _isExpanded = true;
      // Reset selection if resetOnOpen is true
      if (widget.resetOnOpen) {
        _selected.clear();
      }
    });
    _focusNode.requestFocus();
    _insertOverlay();
  }

  void _closeDropdown() {
    setState(() {
      _isExpanded = false;
    });
    _focusNode.unfocus();
    _removeOverlay();
  }

  void _insertOverlay() {
    if (_overlayEntry != null) return;
    _overlayEntry = _buildOverlayEntry();
    Overlay.of(context, debugRequiredFor: widget).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  DropdownOption<T> _optionForSelectedValue(T val) {
    for (final DropdownOptionGroup<T> group in widget.optionGroups) {
      for (final DropdownOption<T> o in group.options) {
        if (o.value == val) {
          return o;
        }
      }
    }
    return DropdownOption<T>(value: val, label: _fallbackLabelForValue(val));
  }

  String _fallbackLabelForValue(T val) {
    if (val is Enum) return val.name;
    return val.toString();
  }

  OverlayEntry _buildOverlayEntry() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final buttonOffset = renderBox.localToGlobal(Offset.zero);
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    // Estimate menu width (could be improved by measuring content)
    const double estimatedMenuWidth = 200; // fallback minimum

    // Calculate estimated menu height
    final allOptions = widget.optionGroups.expand((g) => g.options).toList();
    const itemHeight = 48.0;
    const maxVisibleItems = 5;
    final searchHeight = widget.hasSearch ? 56.0 : 0.0;
    final footerHeight = widget.footerLabel != null ? 48.0 : 0.0;
    final estimatedMenuHeight = (allOptions.length > maxVisibleItems
            ? itemHeight * maxVisibleItems
            : itemHeight * allOptions.length) +
        searchHeight +
        footerHeight;

    // Smart alignment logic for horizontal position
    double dx = 0;
    if (buttonOffset.dx + estimatedMenuWidth > screenWidth - 8) {
      // Too close to right edge, align right
      dx = size.width - estimatedMenuWidth;
    } else if (buttonOffset.dx < 8) {
      // Too close to left edge, align left (default)
      dx = 0;
    } else {
      // Default: left align
      dx = 0;
    }

    // Determine vertical position based on dropdown direction
    double dy;
    bool shouldShowAbove = false;

    switch (widget.dropdownDirection) {
      case DropdownDirection.up:
        shouldShowAbove = true;
        break;
      case DropdownDirection.down:
        shouldShowAbove = false;
        break;
      case DropdownDirection.auto:
        // Check if there's enough space below
        final spaceBelow = screenHeight - (buttonOffset.dy + size.height);
        final spaceAbove = buttonOffset.dy;
        shouldShowAbove = spaceBelow < estimatedMenuHeight &&
            spaceAbove > estimatedMenuHeight;
        break;
    }

    if (shouldShowAbove) {
      dy = -estimatedMenuHeight; // Position above the button
    } else {
      dy = size.height; // Position below the button
    }

    return OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _closeDropdown,
              behavior: HitTestBehavior.translucent,
              child: Container(color: Colors.transparent),
            ),
          ),
          CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: Offset(widget.offsetX ?? (dx == 0 ? dx + 20 : dx),
                dy == 0 ? dy + 20 : dy),
            child: Material(
              elevation: 0,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                decoration: BoxDecoration(
                  color: Constants.baseWhite,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Constants.gray300),
                  boxShadow: Constants.shadowDropdown,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _DropdownMenu<T>(
                    optionGroups: widget.optionGroups,
                    selected: _selected,
                    isMultiSelect: widget.isMultiSelect,
                    hasTags: widget.hasTags,
                    fontWeight: widget.fontWeight,
                    dropdownSize: widget.dropdownSize,
                    menuItemPadding: getFieldPadding(widget.dropdownSize),
                    maxWidth: widget.maxWidth,
                    hasSearch: widget.hasSearch,
                    searchHint: widget.searchHint,
                    footerLabel: widget.footerLabel,
                    footerIcon: widget.footerIcon,
                    footerColor: widget.footerColor,
                    onSelect: _selectOption,
                    onFooterTap: widget.onFooterTap == null
                        ? null
                        : () {
                            _closeDropdown();
                            widget.onFooterTap!();
                          },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _selectOption(T value) {
    if (widget.isMultiSelect || widget.hasTags) {
      setState(() {
        if (_selected.contains(value)) {
          _selected.remove(value);
        } else {
          _selected.add(value);
        }
      });

      widget.onChanged(_selected);
      setState(() {
        _buildTaggedChips();
      });
      // Rebuild overlay so the menu reflects the new selection while
      // preserving the internal state (search query, focus).
      _overlayEntry?.markNeedsBuild();
      // Keep dropdown open for multi-select and hasTags modes
    } else {
      setState(() {
        _selected = [value];
      });
      widget.onChanged(_selected);
      _closeDropdown();
    }
  }

  void _removePill(T value) {
    setState(() {
      _selected.remove(value);
    });
    widget.onChanged(_selected);
  }

  Widget _buildPills() {
    if (widget.hasTags) {
      return _buildTaggedChips();
    }

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: _selected.map((val) {
        final DropdownOption<T> option = _optionForSelectedValue(val);
        return Chip(
          label: PText(
              title: option.label,
              size: PSize.small,
              fontColor: Constants.gray800),
          onDeleted: widget.isDisabled || widget.isReadOnly
              ? null
              : () => _removePill(val),
        );
      }).toList(),
    );
  }

  Widget _buildTaggedChips() {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      runAlignment: WrapAlignment.center,
      children: _selected.map((val) {
        final DropdownOption<T> option = _optionForSelectedValue(val);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Constants.baseWhite,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Constants.gray400, width: 1),
            boxShadow: Constants.shadowXS,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PText(
                title: option.label,
                size: PSize.medium,
                fontWeight: widget.fontWeight ?? FontWeight.w500,
                fontColor: Constants.gray700,
              ),
              if (!widget.isDisabled && !widget.isReadOnly) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => _removePill(val),
                  child: const PImage("Close",
                      width: 14, height: 14, color: Constants.gray400),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDropdownField() {
    if (widget.iconOnly) {
      return CompositedTransformTarget(
        link: _layerLink,
        child: IconButton(
          icon: widget.prefixIcon ?? const Icon(Icons.more_vert),
          onPressed:
              (widget.isDisabled || widget.isReadOnly) ? null : _toggleDropdown,
        ),
      );
    }
    final fillColor =
        widget.isDisabled ? Constants.gray100 : Constants.baseWhite;
    final fieldPadding = getFieldPadding(widget.dropdownSize);

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggleDropdown,
        child: AbsorbPointer(
          absorbing: widget.isDisabled || widget.isReadOnly,
          child: Container(
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: widget.hasBorder
                    ? (_isFocused
                        ? Constants.brand600
                        : (widget.isDisabled
                            ? Constants.gray300
                            : Constants.gray300))
                    : Colors.transparent,
                width: widget.hasBorder ? (_isFocused ? 2.0 : 1.0) : 0.0,
              ),
            ),
            child: Padding(
              padding: fieldPadding,
              child: Row(
                children: [
                  if (widget.prefixIcon != null) ...[
                    widget.prefixIcon!,
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: _selected.isEmpty ||
                            _selected.first == null ||
                            _selected.first.toString().isEmpty
                        ? PText(
                            title: widget.placeholder ?? 'Select',
                            fontColor: widget.placeholderColor,
                            size: getFieldText(widget.dropdownSize),
                            fontWeight: widget.fontWeight ?? FontWeight.w400,
                            overflow: TextOverflow.ellipsis,
                          )
                        : widget.hasTags
                            ? _buildPills()
                            : widget.isMultiSelect
                                ? PText(
                                    title: '${_selected.length} items selected',
                                    size: getFieldText(widget.dropdownSize),
                                    overflow: TextOverflow.ellipsis,
                                  )
                                : _buildSingleSelected(),
                  ),
                  Container(
                    margin: const EdgeInsets.only(left: 4),
                    child: Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Constants.gray600,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSingleSelected() {
    final option = widget.optionGroups.expand((g) => g.options).firstWhere(
          (o) => o.value == _selected.first,
          orElse: () => DropdownOption<T>(value: _selected.first, label: ''),
        );
    if (option.label.isEmpty) return const SizedBox();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (option.icon != null) ...[
          option.icon!,
          const SizedBox(width: 4),
        ],
        Expanded(
          child: PText(
            title: option.label,
            size: getFieldText(widget.dropdownSize),
            overflow: TextOverflow.ellipsis,
            fontColor: Constants.gray800,
            fontWeight: widget.fontWeight ?? FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      child: Semantics(
        label: widget.label,
        enabled: !widget.isDisabled,
        readOnly: widget.isReadOnly,
        child: _buildDropdownField(),
      ),
    );
  }
}

/// Option group for grouped dropdowns
class DropdownOptionGroup<T> {
  final String? header;
  final Widget? headerIcon;
  final Widget? headerIndicator;
  final List<DropdownOption<T>> options;
  DropdownOptionGroup(
      {this.header,
      this.headerIcon,
      this.headerIndicator,
      required this.options});
}

/// Option for dropdown
class DropdownOption<T> {
  final T value;
  final String label;
  final Widget? icon;
  final Widget? leading;
  final bool isDestructive;
  DropdownOption({
    required this.value,
    required this.label,
    this.icon,
    this.leading,
    this.isDestructive = false,
  });
}

/// Internal menu widget rendered inside the overlay. Owns the search query
/// state so the input keeps focus while the parent rebuilds on selection.
class _DropdownMenu<T> extends StatefulWidget {
  final List<DropdownOptionGroup<T>> optionGroups;
  final List<T> selected;
  final bool isMultiSelect;
  final bool hasTags;
  final FontWeight? fontWeight;
  final PDropdownSizeStyle dropdownSize;
  final EdgeInsetsGeometry menuItemPadding;
  final double? maxWidth;
  final bool hasSearch;
  final String? searchHint;
  final String? footerLabel;
  final String? footerIcon;
  final Color? footerColor;
  final void Function(T) onSelect;
  final VoidCallback? onFooterTap;

  const _DropdownMenu({
    super.key,
    required this.optionGroups,
    required this.selected,
    required this.isMultiSelect,
    required this.hasTags,
    required this.dropdownSize,
    required this.menuItemPadding,
    required this.onSelect,
    this.fontWeight,
    this.maxWidth,
    this.hasSearch = false,
    this.searchHint,
    this.footerLabel,
    this.footerIcon,
    this.footerColor,
    this.onFooterTap,
  });

  @override
  State<_DropdownMenu<T>> createState() => _DropdownMenuState<T>();
}

class _DropdownMenuState<T> extends State<_DropdownMenu<T>> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocus;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocus = FocusNode();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  bool _matches(DropdownOption<T> opt) {
    if (_query.isEmpty) return true;
    return opt.label.toLowerCase().contains(_query.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final filteredGroups = widget.optionGroups
        .map((g) => DropdownOptionGroup<T>(
              header: g.header,
              headerIcon: g.headerIcon,
              headerIndicator: g.headerIndicator,
              options: g.options.where(_matches).toList(),
            ))
        .where((g) => g.options.isNotEmpty)
        .toList();

    final allFiltered = filteredGroups.expand((g) => g.options).toList();
    const itemHeight = 48.0;
    const maxVisibleItems = 5;
    final listMaxHeight = itemHeight * maxVisibleItems;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: 0,
        maxWidth: widget.maxWidth ?? 320,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.hasSearch) _buildSearch(),
          Flexible(
            child: allFiltered.isEmpty
                ? _buildEmpty()
                : ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: allFiltered.length > maxVisibleItems
                          ? listMaxHeight
                          : double.infinity,
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children:
                          filteredGroups.expand(_buildGroupChildren).toList(),
                    ),
                  ),
          ),
          if (widget.footerLabel != null) _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Container(
        decoration: BoxDecoration(
          color: Constants.baseWhite,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Constants.brand500, width: 1.5),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            const PImage("Search",
                width: 16, height: 16, color: Constants.gray500),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocus,
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(
                  color: Constants.gray800,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  hintText: widget.searchHint ?? 'Search...',
                  hintStyle:
                      const TextStyle(color: Constants.gray500, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGroupChildren(DropdownOptionGroup<T> group) {
    return [
      if (group.header != null)
        Container(
          padding: EdgeInsets.symmetric(
              horizontal: Constants.getFixedHorizontalPadding(context),
              vertical: 8),
          color: Constants.gray100,
          child: Row(
            children: [
              if (group.headerIcon != null) ...[
                group.headerIcon!,
                const SizedBox(width: 4),
              ],
              PText(
                title: group.header!,
                fontWeight: widget.fontWeight ?? FontWeight.w200,
                size: getFieldText(widget.dropdownSize),
              ),
              if (group.headerIndicator != null) ...[
                const SizedBox(width: 8),
                group.headerIndicator!,
              ],
            ],
          ),
        ),
      ...group.options.map(_buildItem),
    ];
  }

  Widget _buildItem(DropdownOption<T> option) {
    final isSelected = widget.selected.contains(option.value);
    return InkWell(
      onTap: () => widget.onSelect(option.value),
      child: Container(
        color: isSelected && !widget.hasTags
            ? Constants.gray50
            : Constants.baseTransparent,
        padding: widget.menuItemPadding,
        child: Row(
          children: [
            if (widget.hasTags) ...[
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: isSelected ? Constants.brand600 : Constants.baseWhite,
                  border: Border.all(
                    color: isSelected ? Constants.brand600 : Constants.gray300,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: isSelected
                    ? const Icon(Icons.check,
                        color: Constants.baseWhite, size: 12)
                    : null,
              ),
              const SizedBox(width: 12),
            ] else if (option.leading != null) ...[
              option.leading!,
              const SizedBox(width: 10),
            ],
            Expanded(
              child: PText(
                title: option.label,
                size: getFieldText(widget.dropdownSize),
                fontWeight: widget.fontWeight ?? FontWeight.w400,
                fontColor: option.isDestructive
                    ? Constants.error500
                    : Constants.gray800,
              ),
            ),
            if (option.icon != null && !widget.hasTags) ...[
              const SizedBox(width: 8),
              SizedBox(
                width: 18,
                height: 18,
                child: option.icon!,
              ),
            ] else if (isSelected && !widget.hasTags) ...[
              const SizedBox(width: 8),
              const PImage('check',
                  color: Constants.brand600, width: 12, height: 12),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: PText(
        title: 'No results',
        fontColor: Constants.gray500,
        size: getFieldText(widget.dropdownSize),
      ),
    );
  }

  Widget _buildFooter() {
    final color = widget.footerColor ?? Constants.brand600;
    return InkWell(
      onTap: widget.onFooterTap,
      child: Container(
        decoration: const BoxDecoration(
          color: Constants.brand100,
          //   border: Border(top: BorderSide(color: Constants.gray200)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            if (widget.footerIcon != null) ...[
              PImage(widget.footerIcon!, width: 16, height: 16, color: color),
              const SizedBox(width: 8),
            ],
            PText(
              title: widget.footerLabel!,
              size: getFieldText(widget.dropdownSize),
              fontColor: color,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      ),
    );
  }
}
