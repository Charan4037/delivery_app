import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';

class DropDownWidget<T> extends StatefulWidget {
  final List<CustomDropdownMenuItem> items;
  final Function onChanged;
  final String hintText;
  final double borderRadius;
  final double maxListHeight;
  final double borderWidth;
  final int defaultSelectedIndex;
  final bool enabled;
  final Widget icon;
  final bool showText;
  final double? menuItemWidth;
  final bool showLeftSide;
  final double? padding;
  final bool showDivider;

  const DropDownWidget(
      {required this.items,
        required this.onChanged,
        this.hintText = "",
        this.borderRadius = 0,
        this.borderWidth = 1,
        this.maxListHeight = 100,
        this.defaultSelectedIndex = -1,
        super.key,
        this.enabled = true,
        required this.icon,
        this.showText = true,
        this.menuItemWidth,
        this.showLeftSide = true,
        this.padding,
        this.showDivider = true
      });

  @override
  DropDownWidgetState createState() => DropDownWidgetState();
}

class DropDownWidgetState extends State<DropDownWidget> with WidgetsBindingObserver {
  bool _isOpen = false, _isAnyItemSelected = false, _isReverse = false;
  late OverlayEntry _overlayEntry;
  late RenderBox? _renderBox;
  Widget? _itemSelected;
  late Offset dropDownOffset;
  final LayerLink _layerLink = LayerLink();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          dropDownOffset = getOffset();
        });
      }
      if (widget.defaultSelectedIndex > -1) {
        if (widget.defaultSelectedIndex < widget.items.length) {
          if (mounted) {
            setState(() {
              _isAnyItemSelected = true;
              _itemSelected = widget.items[widget.defaultSelectedIndex];
              widget.onChanged(widget.items[widget.defaultSelectedIndex].value);
            });
          }
        }
      }
    });
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  void _addOverlay() {
    if (mounted) {
      setState(() {
        _isOpen = true;
      });
    }

    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry);
  }

  void _removeOverlay() {
    if (mounted) {
      setState(() {
        _isOpen = false;
      });
      _overlayEntry.remove();
    }
  }

  @override
  dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // If the screen is closed while the list is open, take the list off the screen too.
    if (_isOpen) {
      _overlayEntry.remove();
      _isOpen = false;
    }
    super.dispose();
  }

  /// The list is never wider than the screen.
  double _menuWidth(double buttonWidth) {
    final double screenWidth = MediaQuery.of(context).size.width;
    return (widget.menuItemWidth ?? buttonWidth).clamp(0.0, screenWidth - 16).toDouble();
  }

  OverlayEntry _createOverlayEntry() {
    _renderBox = context.findRenderObject() as RenderBox?;

    var size = _renderBox!.size;
    final ProfileTokens t = ProfileTokens.of(context);
    final double menuWidth = _menuWidth(size.width);

    dropDownOffset = getOffset();

    return OverlayEntry(
        maintainState: false,
        builder: (context) => Align(
          alignment: Alignment.center,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: dropDownOffset,
            child: SizedBox(
              height: widget.maxListHeight,
              width: menuWidth,
              child: Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: _isReverse
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                children: <Widget>[
                  Padding(padding: const EdgeInsets.only(top: 5, bottom: 5),
                    child: Container(
                      constraints: BoxConstraints(maxHeight: (widget.maxListHeight - 10).clamp(0.0, double.infinity).toDouble(), maxWidth: menuWidth),
                      decoration: BoxDecoration(
                        color: t.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: t.cardBorder),
                        boxShadow: t.dark ? null : [BoxShadow(
                            offset: const Offset(0, 6), blurRadius: 16,
                            color: Colors.black.withValues(alpha: 0.1))],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Material(
                          elevation: 0,
                          color: Colors.transparent,
                          child: ListView(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            children: widget.items
                                .map((item) => InkWell(
                              hoverColor: t.brand.withValues(alpha: 0.08),
                              highlightColor: t.brand.withValues(alpha: 0.08),
                              splashColor: t.brand.withValues(alpha: 0.12),
                              child: Column(
                                children: [
                                  const SizedBox(height: 7),
                                  item.child,
                                  const SizedBox(height: 7),
                                  if( widget.items.indexOf(item) != widget.items.length - 1 && widget.showDivider)
                                    Container(height: 1, width: 60, color: t.divider)
                                ],
                              ),
                              onTap: () {
                                if (mounted) {
                                  setState(() {
                                    _isAnyItemSelected = true;
                                    _itemSelected = item.child;
                                    _removeOverlay();
                                    widget.onChanged(item.value);
                                  });
                                }
                              },
                            ))
                                .toList(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ));
  }

  Offset getOffset() {
    RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double menuWidth = _menuWidth(renderBox!.size.width);
    double y = renderBox.localToGlobal(Offset.zero).dy;
    double x = renderBox.localToGlobal(Offset.zero).dx;
    double spaceAvailable = _getAvailableSpace(y + renderBox.size.height);

    // Left edge of the list, then nudged back inside the screen when the button sits near an edge.
    double dx = widget.showLeftSide ? 0 : renderBox.size.width - (widget.menuItemWidth ?? 0);
    if (x + dx + menuWidth > screenWidth - 8) {
      dx = screenWidth - 8 - menuWidth - x;
    }
    if (x + dx < 8) {
      dx = 8 - x;
    }

    if (spaceAvailable > widget.maxListHeight) {
      _isReverse = false;
      return Offset(dx, renderBox.size.height);
    } else {
      _isReverse = true;
      return Offset(
          dx,
          renderBox.size.height -
              (widget.maxListHeight + renderBox.size.height));
    }
  }

  double _getAvailableSpace(double offsetY) {
    double safePaddingTop = MediaQuery.of(context).padding.top;
    double safePaddingBottom = MediaQuery.of(context).padding.bottom;

    double screenHeight =
        MediaQuery.of(context).size.height - safePaddingBottom - safePaddingTop;

    return screenHeight - offsetY;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: widget.enabled
            ? () {
          _isOpen ? _removeOverlay() : _addOverlay();
        }
            : null,
        child: Container(
          decoration: _getDecoration(),
          padding: EdgeInsets.all(widget.padding ?? 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              widget.showText ?
              Flexible(
                flex: 3,
                child: _isAnyItemSelected ?
                Padding(
                  padding: const EdgeInsets.only(left: 4.0),
                  // The chosen value stays on one line and ends with "..." when it is too long.
                  child: DefaultTextStyle.merge(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: _itemSelected!,
                  ),
                ) : Padding(
                  padding:
                  const EdgeInsets.only(left: 4.0), // change it here
                  child: Text(
                    widget.hintText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ) :
              const SizedBox(),
              Flexible(
                flex: 1,
                child: widget.icon,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Decoration? _getDecoration() {
    if (_isOpen && !_isReverse) {
      return BoxDecoration(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(widget.borderRadius),
              topRight: Radius.circular(
                widget.borderRadius,
              )));
    } else if (_isOpen && _isReverse) {
      return BoxDecoration(
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(widget.borderRadius),
              bottomRight: Radius.circular(
                widget.borderRadius,
              )));
    } else if (!_isOpen) {
      return BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(widget.borderRadius)));
    }
    return null;
  }
}

class CustomDropdownMenuItem<T> extends StatelessWidget {
  final T value;
  final Widget child;

  const CustomDropdownMenuItem({super.key, required this.value, required this.child});

  @override
  Widget build(BuildContext context) {
    return child;
  }
}
