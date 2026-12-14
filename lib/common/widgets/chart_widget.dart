import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/ride_module/trip/controllers/trip_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The earning line chart: a soft green line with a faded area under it, light dashed guide lines, muted labels (they follow the
/// light / dark theme) and a small dark tooltip with the amount. It takes the width and (when the parent gives one) the height it is
/// given; the room kept for the amounts on the left shrinks on narrow phones.
class ChartWidget extends StatefulWidget {
  const ChartWidget({super.key});

  @override
  State<ChartWidget> createState() => _ChartWidgetState();
}

class _ChartWidgetState extends State<ChartWidget> {

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return LayoutBuilder(builder: (context, constraints) {
      /// room for the amounts on the left: 65 on a roomy chart, less on a narrow one
      final double leftSpace = (constraints.maxWidth * 0.17).clamp(44.0, 65.0);

      final Widget chart = Padding(
        padding: const EdgeInsets.only(right: 18, left: 8, top: 24, bottom: 12),
        child: GetBuilder<TripController>(builder: (tripController) => LineChart(mainData(
          t, tripController.earningChartList, tripController.maxValue, leftSpace,
        ))),
      );

      return constraints.hasBoundedHeight ? SizedBox(width: constraints.maxWidth, height: constraints.maxHeight, child: chart)
          : AspectRatio(aspectRatio: 1.95, child: chart);
    });
  }

  Widget bottomTitleWidgets(ProfileTokens t, double value, TitleMeta meta) {
    final bool isToday = Get.find<TripController>().selectedOverview == 'today';
    final TextStyle style = robotoRegular.copyWith(color: t.textMuted, fontSize: 10);

    Widget text;

    switch (value.toInt()) {
      case 0:
        text = Text('', style: style);
        break;
      case 1:
        text =  Text(isToday ? '6am' : 'Sun', style: style);
        break;
      case 2:
        text = Text(isToday ? '10am' :'Mon', style: style);
        break;
      case 3:
        text = Text(isToday ? '2pm' : 'Tue', style: style);
        break;
      case 4:
        text = Text(isToday ? '6pm' : 'Wed', style: style);
        break;
      case 5:
        text = Text(isToday ? '10pm' : 'Thu', style: style);
        break;
      case 6:
        text = Text(isToday ? '2am' : 'Fri', style: style);
        break;
      case 7:
        text = Text(isToday ? '' : 'Sat', style: style);
        break;

      default:
        text = Text('', style: style);
        break;
    }

    return SideTitleWidget(axisSide: meta.axisSide, child: text);
  }

  Widget leftTitleWidgets(ProfileTokens t, double value, TitleMeta meta) {

    String value = meta.formattedValue;

    if(value.toLowerCase().contains('k')) {
      value = '${PriceConverterHelper.convertPrice(double.parse(value.toLowerCase().replaceAll('k', '')))}K';

    }else if(value.toLowerCase().contains('m')) {
      value = '${PriceConverterHelper.convertPrice(double.parse(value.toLowerCase().replaceAll('m', '')))}M';

    }else{
      value = PriceConverterHelper.convertPrice(double.parse(value.toLowerCase()));

    }

    // the amount shrinks instead of being cut when the room on the left is small
    return SideTitleWidget(axisSide: meta.axisSide, child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(value, textDirection: TextDirection.ltr, style: robotoRegular.copyWith(fontSize: 10, color: t.textMuted)),
    ));

  }




  LineChartData mainData(ProfileTokens t, List<FlSpot>? spots, double maxValue, double leftSpace) {
    return LineChartData(
      lineTouchData: lineTouchData(t),
      gridData: gridData(t),
      titlesData: titlesData(t, maxValue, leftSpace),
      borderData: borderData,
      minX: 0,
      maxX: 8,
      minY: 0,
      maxY: maxValue > 0 ? maxValue : 1,
      lineBarsData: lineBarsData(t, spots),
    );
  }

  /// a small dark tooltip with the amount in white (the same in light and dark theme)
  LineTouchData lineTouchData(ProfileTokens t) => LineTouchData(
    handleBuiltInTouches: true,
    touchTooltipData: LineTouchTooltipData(
        getTooltipColor: (touchedSpot) => t.dark ? const Color(0xFF2C3A32) : const Color(0xFF14201A),
        tooltipRoundedRadius: 10,
        fitInsideHorizontally: true,
        tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        getTooltipItems: (List<LineBarSpot> touchedSpots){
          return touchedSpots.map((spot){
            return LineTooltipItem(PriceConverterHelper.convertPrice(spot.y), robotoBold.copyWith(fontSize: 12.5, color: Colors.white));
          }).toList();
        }
    ),
  );

  /// light dashed guide lines across the chart
  FlGridData gridData(ProfileTokens t) => FlGridData(
    show: true,
    drawVerticalLine: false,
    drawHorizontalLine: true,
    getDrawingHorizontalLine: (value) {
      return FlLine(color: t.divider, strokeWidth: 1, dashArray: const [5, 4]);
    },
  );

  FlTitlesData titlesData(ProfileTokens t, double maxValue, double leftSpace) => FlTitlesData(
      show: true,
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false),),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      bottomTitles: AxisTitles(sideTitles: SideTitles(
        showTitles: true, reservedSize: 30, interval: 1, getTitlesWidget: (double value, TitleMeta meta) => bottomTitleWidgets(t, value, meta),
      )),
      leftTitles: AxisTitles(sideTitles: SideTitles(
        showTitles: true, getTitlesWidget: (double value, TitleMeta meta) => leftTitleWidgets(t, value, meta),
        reservedSize: leftSpace, interval: maxValue / 5 <= 0 ? 1 : maxValue / 5,
      ))
  );

  FlBorderData get borderData => FlBorderData(show: false);

  List<LineChartBarData> lineBarsData(ProfileTokens t, List<FlSpot>? spots) => [
    LineChartBarData(
      spots: spots??[],
      isCurved: true,
      barWidth: 2.5,
      isStrokeCapRound: true,
      color: t.brand,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(radius: 3, color: t.brand, strokeWidth: 1.5, strokeColor: t.card),
      ),
      belowBarData: BarAreaData(show: true,
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [t.brand.withValues(alpha: 0.28), t.brand.withValues(alpha: 0.0)]),
      ),
    ),
  ];
}
