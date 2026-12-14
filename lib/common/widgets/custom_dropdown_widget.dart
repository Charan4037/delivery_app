import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';

class CustomDropdown<T> extends StatefulWidget {
  /// the child widget for the button, this will be ignored if text is supplied
  final Widget child;

  /// onChange is called when the selected option is changed.;
  /// It will pass back the value and the index of the option.
  final void Function(T, int)? onChange;

  /// list of DropdownItems
  final List<DropdownItem<T>> items;
  final DropdownStyle dropdownStyle;

  /// dropdownButtonStyles passes styles to OutlineButton.styleFrom()
  final DropdownButtonStyle dropdownButtonStyle;

  /// dropdown button icon defaults to caret
  final Icon? icon;
  final bool hideIcon;

  /// if true the dropdown icon will as a leading icon, default to false
  final bool leadingIcon;
  const CustomDropdown({
    super.key,
    this.hideIcon = false,
    required this.child,
    required this.items,
    this.dropdownStyle = const DropdownStyle(),
    this.dropdownButtonStyle = const DropdownButtonStyle(),
    this.icon,
    this.leadingIcon = false,
    this.onChange,
  });

  @override
  CustomDropdownState<T> createState() => CustomDropdownState<T>();
}

class CustomDropdownState<T> extends State<CustomDropdown<T?>>
    with TickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();
  late OverlayEntry _overlayEntry;
  bool _isOpen = false;
  bool _isClosing = false;
  int _currentIndex = -1;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _rotateAnimation = Tween(begin: 0.0, end: 0.5).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    // If the screen is closed while the list is open, take the list off the screen too.
    if (_isOpen) {
      _overlayEntry.remove();
      _isOpen = false;
    }
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    var style = widget.dropdownButtonStyle;
    final bool hasSelection = _currentIndex >= 0 && _currentIndex < widget.items.length;
    // link the overlay to the button
    return CompositedTransformTarget(
      link: _layerLink,
      child: SizedBox(
        width: style.width,
        height: style.height,
        child: InkWell(
          onTap: _toggleDropdown,
          borderRadius: BorderRadius.circular(14),
          hoverColor: t.brand.withValues(alpha: 0.06),
          highlightColor: t.brand.withValues(alpha: 0.06),
          splashColor: t.brand.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Row(
              mainAxisAlignment:
              style.mainAxisAlignment ?? MainAxisAlignment.center,
              textDirection:
              widget.leadingIcon ? TextDirection.rtl : TextDirection.ltr,
              mainAxisSize: MainAxisSize.max,
              children: [
                // The chosen value (or the hint) stays on one line and ends with "..." when it is too long.
                Expanded(
                  child: DefaultTextStyle.merge(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: hasSelection ? widget.items[_currentIndex] : widget.child,
                  ),
                ),
                if (!widget.hideIcon)
                  RotationTransition(
                    turns: _rotateAnimation,
                    child: widget.icon ?? Icon(Icons.keyboard_arrow_down_rounded, color: t.chevron),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  OverlayEntry _createOverlayEntry() {
    // find the size and position of the current widget
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;
    final ProfileTokens t = ProfileTokens.of(context);

    var offset = renderBox.localToGlobal(Offset.zero);
    var topOffset = offset.dy + size.height + 5;
    return OverlayEntry(
      // full screen GestureDetector to register when a
      // user has clicked away from the dropdown
      builder: (context) {
        final MediaQueryData mq = MediaQuery.of(context);
        // The list is never wider than the screen and is nudged back inside when the button sits near an edge.
        final double menuWidth = (widget.dropdownStyle.width ?? size.width).clamp(0.0, mq.size.width - 16).toDouble();
        final Offset followOffset = widget.dropdownStyle.offset ?? Offset(0, size.height + 5);
        double shiftX = 0;
        final double globalLeft = offset.dx + followOffset.dx;
        if (globalLeft + menuWidth > mq.size.width - 8) {
          shiftX = mq.size.width - 8 - menuWidth - globalLeft;
        }
        if (globalLeft + shiftX < 8) {
          shiftX = 8 - globalLeft;
        }
        final double maxMenuHeight = (mq.size.height - topOffset - mq.viewInsets.bottom - mq.padding.bottom - 15)
            .clamp(80.0, double.infinity).toDouble();

        return GestureDetector(
          onTap: () => _toggleDropdown(close: true),
          behavior: HitTestBehavior.translucent,
          // full screen container to register taps anywhere and close drop down
          child: SizedBox(
            height: mq.size.height,
            width: mq.size.width,
            child: Stack(
              children: [
                Positioned(
                  left: offset.dx,
                  top: topOffset,
                  width: menuWidth,
                  child: CompositedTransformFollower(
                    offset: followOffset + Offset(shiftX, 0),
                    link: _layerLink,
                    showWhenUnlinked: false,
                    child: Material(
                      elevation: widget.dropdownStyle.elevation ?? 6,
                      shadowColor: Colors.black.withValues(alpha: t.dark ? 0.5 : 0.22),
                      surfaceTintColor: Colors.transparent,
                      color: widget.dropdownStyle.color ?? t.card,
                      shape: RoundedRectangleBorder(
                        borderRadius: widget.dropdownStyle.borderRadius ?? BorderRadius.circular(14),
                        side: BorderSide(color: t.cardBorder),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: SizeTransition(
                        axisAlignment: 1,
                        sizeFactor: _expandAnimation,
                        child: ConstrainedBox(
                          constraints: widget.dropdownStyle.constraints ?? BoxConstraints(maxHeight: maxMenuHeight),
                          child: ListView(
                            padding: widget.dropdownStyle.padding ?? const EdgeInsets.symmetric(vertical: 4),
                            shrinkWrap: true,
                            children: widget.items.asMap().entries.map((item) {
                              Widget row = InkWell(
                                hoverColor: t.brand.withValues(alpha: 0.08),
                                highlightColor: t.brand.withValues(alpha: 0.08),
                                splashColor: t.brand.withValues(alpha: 0.12),
                                onTap: () {
                                  setState(() => _currentIndex = item.key);
                                  widget.onChange?.call(item.value.value, item.key);
                                  _toggleDropdown();
                                },
                                child: item.value,
                              );
                              // The option that is chosen right now gets the soft green fill.
                              if (item.key == _currentIndex) {
                                row = Ink(color: t.tileBg, child: row);
                              }
                              return row;
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _toggleDropdown({bool close = false}) async {
    if (_isOpen || close) {
      if (_isClosing) return;
      _isClosing = true;
      await _animationController.reverse();
      if (_isOpen) {
        _overlayEntry.remove();
      }
      _isClosing = false;
      if (mounted) {
        setState(() {
          _isOpen = false;
        });
      } else {
        _isOpen = false;
      }
    } else {
      _overlayEntry = _createOverlayEntry();
      Overlay.of(context).insert(_overlayEntry);
      setState(() => _isOpen = true);
      _animationController.forward();
    }
  }
}

/// DropdownItem is just a wrapper for each child in the dropdown list.\n
/// It holds the value of the item.
class DropdownItem<T> extends StatelessWidget {
  final T? value;
  final Widget? child;

  const DropdownItem({super.key, this.value, this.child});
  @override
  Widget build(BuildContext context) {
    return child!;
  }
}

class DropdownButtonStyle {
  final MainAxisAlignment? mainAxisAlignment;
  final ShapeBorder? shape;
  final double? elevation;
  final Color? backgroundColor;
  final EdgeInsets? padding;
  final BoxConstraints? constraints;
  final double? width;
  final double? height;
  final Color? primaryColor;
  const DropdownButtonStyle({
    this.mainAxisAlignment,
    this.backgroundColor,
    this.primaryColor,
    this.constraints,
    this.height,
    this.width,
    this.elevation,
    this.padding,
    this.shape,
  });
}

class DropdownStyle {
  final BorderRadius? borderRadius;
  final double? elevation;
  final Color? color;
  final EdgeInsets? padding;
  final BoxConstraints? constraints;

  /// position of the top left of the dropdown relative to the top left of the button
  final Offset? offset;

  ///button width must be set for this to take effect
  final double? width;

  const DropdownStyle({
    this.constraints,
    this.offset,
    this.width,
    this.elevation,
    this.color,
    this.padding,
    this.borderRadius,
  });
}
