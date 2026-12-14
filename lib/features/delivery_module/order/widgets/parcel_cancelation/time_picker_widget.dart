import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// A little wheel for the hour or the minute: a soft rounded box in which the numbers scroll up and down, the chosen one big and
/// bold. It fills the width it is given (put it in an Expanded) and is 84 high.
class TimePickerWidget extends StatefulWidget {
  final List<String> times;
  final Function(int index) onChanged;
  final int initialPosition;
  const TimePickerWidget({super.key, required this.times, required this.onChanged, required this.initialPosition});

  @override
  State<TimePickerWidget> createState() => _MinMaxTimePickerWidgetState();
}

class _MinMaxTimePickerWidgetState extends State<TimePickerWidget> {
  late int selectedIndex = widget.initialPosition;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      height: 84,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: t.neutralTileBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.neutralTileBorder.withValues(alpha: 0.6)),
      ),
      child: CarouselSlider.builder(
        options: CarouselOptions(
          height: 60,
          autoPlay: false,
          enlargeCenterPage: true,
          disableCenter: true,
          viewportFraction: 0.44,
          initialPage: widget.initialPosition,
          onPageChanged: (index, reason) {
            setState(() {
              selectedIndex = index;
            });
            widget.onChanged(index);
          },
          scrollDirection: Axis.vertical,
        ),
        itemCount: widget.times.length,
        itemBuilder: (context, index, _) {
          return Center(child: Text(
            widget.times[index].toString(), maxLines: 1,
            style: selectedIndex == index
                ? robotoBold.copyWith(fontSize: 18, color: t.brandDark)
                : robotoRegular.copyWith(fontSize: 14, color: t.textMuted),
          ));
        },
      ),
    );
  }
}
