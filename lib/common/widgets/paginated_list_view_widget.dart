import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/helper/responsive_helper.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

class PaginatedListViewWidget extends StatefulWidget {
  final ScrollController scrollController;
  final Function(int? offset) onPaginate;
  final int? totalSize;
  final int? lastPage;
  final int? offset;
  final Widget productView;
  final bool enabledPagination;
  final bool showLoadingInUpper;
  const PaginatedListViewWidget({super.key, required this.scrollController, required this.onPaginate, required this.totalSize, this.lastPage,
    required this.offset, required this.productView, this.enabledPagination = true, this.showLoadingInUpper = false});

  @override
  State<PaginatedListViewWidget> createState() => _PaginatedListViewWidgetState();
}

class _PaginatedListViewWidgetState extends State<PaginatedListViewWidget> {
  int? _offset;
  late List<int?> _offsetList;
  bool _isLoading = false;

  void _onScroll() {
    if (widget.scrollController.position.pixels == widget.scrollController.position.maxScrollExtent
        && widget.totalSize != null && !_isLoading && widget.enabledPagination) {
      if(mounted && !ResponsiveHelper.isDesktop(context)) {
        _paginate();
      }
    }
  }

  @override
  void initState() {
    super.initState();

    _offset = 1;
    _offsetList = [1];

    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _paginate() async {
    int pageSize = widget.lastPage ?? (widget.totalSize! / 10).ceil();
    if (_offset! < pageSize && !_offsetList.contains(_offset!+1)) {

      setState(() {
        _offset = _offset! + 1;
        _offsetList.add(_offset);
        _isLoading = true;
      });
      await widget.onPaginate(_offset);
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }

    }else {
      if(_isLoading) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if(widget.offset != null) {
      _offset = widget.offset;
      _offsetList = [];
      for(int index=1; index<=widget.offset!; index++) {
        _offsetList.add(index);
      }
    }

    final bool hideLoaders = ResponsiveHelper.isDesktop(context)
        && (widget.totalSize == null || _offset! >= (widget.totalSize! / 10).ceil() || _offsetList.contains(_offset!+1));

    return Column(children: [

      hideLoaders ? const SizedBox() : _loader(context, upper: true),

      widget.productView,

      hideLoaders ? const SizedBox() : _loader(context, upper: false),

    ]);
  }

  /// The small green spinner (or, on a wide screen, the "view more" button) shown above or below the list.
  Widget _loader(BuildContext context, {required bool upper}) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool showSpinner = _isLoading && (upper ? widget.showLoadingInUpper : !widget.showLoadingInUpper);

    Widget content;
    if (showSpinner) {
      content = SizedBox(height: 28, width: 28, child: CircularProgressIndicator(strokeWidth: 3, color: t.brand));
    } else if (isDesktop && widget.totalSize != null) {
      content = InkWell(
        onTap: _paginate,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall, horizontal: Dimensions.paddingSizeLarge),
          margin: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: t.brand,
          ),
          child: Text('view_more'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: Colors.white)),
        ),
      );
    } else {
      content = const SizedBox();
    }

    return Center(child: Padding(
      padding: (_isLoading || isDesktop) ? const EdgeInsets.all(Dimensions.paddingSizeSmall) : EdgeInsets.zero,
      // The lower spinner keeps clear of the phone's bottom bar / gesture area.
      child: (showSpinner && !upper) ? SafeArea(top: false, child: content) : content,
    ));
  }
}
