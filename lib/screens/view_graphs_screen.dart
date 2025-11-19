import 'package:enmaz_data_logger/screens/maximized_fft_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../models/fft_peaks_model.dart';
import '../models/fft_values_model.dart';
import '../models/time_series_and_fft_model.dart';
import '../models/time_series_values_model.dart';
import '../services/repository.dart';
import '../theme/app_color.dart';
import '../theme/app_theme.dart';

class ViewGraphsScreen extends StatefulWidget {
  const ViewGraphsScreen({
    super.key,
    required this.timeSeriesAndFFTModel,
    required this.enabled,
    required this.axis,
    required this.timestamp,
    required this.showFrequencySeparation,
  });

  final TimeSeriesAndFFTModel timeSeriesAndFFTModel;
  final bool enabled;
  final String axis;
  final String timestamp;
  final bool showFrequencySeparation;

  @override
  State<ViewGraphsScreen> createState() => _ViewGraphsScreenState();
}

class _ViewGraphsScreenState extends State<ViewGraphsScreen> {
  late ZoomPanBehavior _fftZoomBehavior;
  late TooltipBehavior _fftTooltipBehavior;

  late ZoomPanBehavior _timeSeriesZoomBehavior;
  late TooltipBehavior _timeSeriesTooltipBehavior;

  late TimeSeriesAndFFTModel _timeSeriesAndFFTModel;

  List<String> types = ['Velocity', 'Acceleration', 'Acceleration Envelope'];
  String type = 'Velocity';

  List<String> axes = ['X', 'Y', 'Z'];
  String axis = '';

  bool _showFrequencySeparation = false;

  double _fftMin = 0;

  double _fftMax = 0;

  bool _showTimeSeries = false;

  @override
  void initState() {
    super.initState();

    _fftZoomBehavior = ZoomPanBehavior(
      // Enables pinch zooming
      enablePinching: true,
      enablePanning: true,
      zoomMode: ZoomMode.x,
    );
    _fftTooltipBehavior = TooltipBehavior(
      enable: true,
      decimalPlaces: 10,
      duration: 10000,
    );

    _timeSeriesZoomBehavior = ZoomPanBehavior(
      // Enables pinch zooming
      enablePinching: true,
      enablePanning: true,
      zoomMode: ZoomMode.x,
    );
    _timeSeriesTooltipBehavior = TooltipBehavior(
      enable: true,
      decimalPlaces: 10,
      duration: 10000,
    );

    _timeSeriesAndFFTModel = widget.timeSeriesAndFFTModel;
    axis = widget.axis;

    setState(() {
      _timeSeriesAndFFTModel = _timeSeriesAndFFTModel;
      _showFrequencySeparation = widget.showFrequencySeparation;
      axis = axis;
      _fftMin = _timeSeriesAndFFTModel.fftMin;
      _fftMax = _timeSeriesAndFFTModel.fftMax;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        leadingWidth: 100,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20, top: 20),
          child: OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            style: ButtonStyle(
              backgroundColor: WidgetStateColor.resolveWith(
                (states) => AppColor.darkGreen,
              ),
              foregroundColor: WidgetStateColor.resolveWith(
                (states) => Colors.white,
              ),
              padding: WidgetStateProperty.all<EdgeInsets>(
                const EdgeInsets.symmetric(horizontal: 15),
              ),
              shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              side: WidgetStateProperty.all<BorderSide>(
                const BorderSide(
                  color: AppColor.darkGreen,
                ),
              ),
            ),
            child: const Text('Back'),
          ),
        ),
        backgroundColor: AppColor.backgroundColor,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20, top: 20),
            child: OutlinedButton(
              onPressed: () {},
              style: ButtonStyle(
                backgroundColor: WidgetStateColor.resolveWith(
                  (states) => AppColor.darkGreen,
                ),
                foregroundColor: WidgetStateColor.resolveWith(
                  (states) => Colors.white,
                ),
                padding: WidgetStateProperty.all<EdgeInsets>(
                  const EdgeInsets.symmetric(horizontal: 15),
                ),
                shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                side: WidgetStateProperty.all<BorderSide>(
                  const BorderSide(
                    color: AppColor.darkGreen,
                  ),
                ),
              ),
              child: const Text('Logout'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Skeletonizer(
          enabled: widget.enabled,
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Rms values
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'RMS Value : ${_timeSeriesAndFFTModel.rms.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // Type and Axis Selection
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: InputDecorator(
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.all(8),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide:
                                const BorderSide(color: AppColor.primaryColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide:
                                const BorderSide(color: AppColor.primaryColor),
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton(
                            isExpanded: true,
                            hint: Text(
                              type,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                              maxLines: 2,
                            ),
                            items: types
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (newV) {
                              setState(() {
                                type = newV!;
                              });

                              newData(
                                timestamp: widget.timestamp,
                                axis: axis,
                                type: type,
                                isFreqSeparationEnabled:
                                    _showFrequencySeparation,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 30),
                    Expanded(
                      child: InputDecorator(
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.only(
                              top: 8, bottom: 8, right: 8, left: 20),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide:
                                const BorderSide(color: AppColor.primaryColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide:
                                const BorderSide(color: AppColor.primaryColor),
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton(
                            isExpanded: true,
                            hint: Text(
                              axis,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                              maxLines: 2,
                            ),
                            items: axes
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (newV) {
                              setState(() {
                                axis = newV!;
                              });

                              newData(
                                timestamp: widget.timestamp,
                                axis: axis,
                                type: type,
                                isFreqSeparationEnabled:
                                    _showFrequencySeparation,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Frequency Separation Button
              OutlinedButton(
                onPressed: () async {
                  setState(() {
                    _showFrequencySeparation = !_showFrequencySeparation;
                  });

                  newData(
                    timestamp: widget.timestamp,
                    axis: axis,
                    type: type,
                    isFreqSeparationEnabled: _showFrequencySeparation,
                  );
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateColor.resolveWith(
                    (states) => AppColor.darkGreen,
                  ),
                  foregroundColor: WidgetStateColor.resolveWith(
                    (states) => Colors.white,
                  ),
                  padding: WidgetStateProperty.all<EdgeInsets>(
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  ),
                  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  side: WidgetStateProperty.all<BorderSide>(
                    const BorderSide(
                      color: AppColor.darkGreen,
                    ),
                  ),
                ),
                child: Text(
                  !_showFrequencySeparation
                      ? 'Show Frequency Separation'
                      : 'Close Frequency Separation',
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // FFT Series Plot
              Container(
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: widget.enabled
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                          top: 10, left: 10, right: 20, bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'FFT Plot',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () async {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) {
                                      return MaximizedFftScreen(
                                        fftValues: (_timeSeriesAndFFTModel
                                            .fftValues) as List<FFTValuesModel>,
                                        fftMin: _fftMin,
                                        fftMax: _fftMax,
                                        fftPeaks: _timeSeriesAndFFTModel.peaks
                                            as List<FFTPeaksModel>,
                                        type: type,
                                        timestamp: widget.timestamp,
                                        isFreqSeparationEnabled:
                                            _showFrequencySeparation,
                                        axis: axis,
                                      );
                                    }),
                                  );
                                },
                                style: ButtonStyle(
                                  backgroundColor: WidgetStateColor.resolveWith(
                                    (states) => AppColor.darkGreen,
                                  ),
                                  foregroundColor: WidgetStateColor.resolveWith(
                                    (states) => Colors.white,
                                  ),
                                  padding: WidgetStateProperty.all<EdgeInsets>(
                                    const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 15),
                                  ),
                                  shape: WidgetStateProperty.all<CircleBorder>(
                                    const CircleBorder(),
                                  ),
                                  side: WidgetStateProperty.all<BorderSide>(
                                    const BorderSide(
                                      color: AppColor.darkGreen,
                                    ),
                                  ),
                                ),
                                child: const Icon(Icons.expand),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'FFT Series - $type > $axis > ${formattedDate(timestamp: int.parse(widget.timestamp))}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    widget.enabled
                        ? const SfCartesianChart()
                        : SfCartesianChart(
                            palette: const [
                              Color(0xFF000033),
                            ],
                            zoomPanBehavior: _fftZoomBehavior,
                            tooltipBehavior: _fftTooltipBehavior,
                            onTooltipRender: (TooltipArgs args) {
                              String xValue = args.text != null
                                  ? double.parse(args.text!.split(' : ')[0])
                                      .toStringAsFixed(3)
                                  : '';
                              String yValue = args.text != null
                                  ? args.text!.split(' : ')[1]
                                  : '';
                              args.header = 'x : y';
                              args.text = '$xValue : $yValue';
                            },
                            primaryXAxis: NumericAxis(
                              // anchorRangeToVisiblePoints: false,
                              edgeLabelPlacement: EdgeLabelPlacement.shift,
                              minimum: _fftMin,
                              maximum: _fftMax,
                            ),
                            primaryYAxis: const NumericAxis(
                              decimalPlaces: 5,
                            ),
                            series: widget.enabled
                                ? <FastLineSeries<FFTValuesModel, double>>[]
                                : <FastLineSeries<FFTValuesModel, double>>[
                                    FastLineSeries<FFTValuesModel, double>(
                                      dataSource: (_timeSeriesAndFFTModel
                                          .fftValues) as List<FFTValuesModel>,
                                      enableTooltip: true,
                                      xValueMapper:
                                          (FFTValuesModel fftValues, _) =>
                                              fftValues.x,
                                      yValueMapper:
                                          (FFTValuesModel fftValues, _) =>
                                              fftValues.y,
                                      width: 0.6,
                                    ),
                                  ],
                          ),
                    widget.enabled
                        ? const Text('')
                        : Transform.translate(
                            offset: const Offset(-5, -16),
                            child: SizedBox(
                              width: 50,
                              child: Text(
                                _timeSeriesAndFFTModel.fftMax
                                    .toStringAsFixed(2),
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                    Row(
                      children: [
                        const SizedBox(width: 20),
                        Expanded(
                          child: TextField(
                            keyboardType: TextInputType.number,
                            onChanged: (val) {
                              if (val == '') {
                                setState(() {
                                  _fftMin = 0.0;
                                });
                              } else {
                                setState(() {
                                  _fftMin = double.parse(val);
                                });
                              }
                            },
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Enter Min val.',
                              labelStyle:
                                  const TextStyle(color: AppColor.primaryColor),
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              hintStyle: kTextStyle2.copyWith(
                                  color: AppColor.colorGray12),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 25,
                                vertical: 15,
                              ),
                              enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(3),
                                  gapPadding: 10,
                                  borderSide: const BorderSide(
                                      color: AppColor.primaryColor)),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(3),
                                  gapPadding: 10,
                                  borderSide: const BorderSide(
                                      color: AppColor.primaryColor)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            keyboardType: TextInputType.number,
                            onChanged: (val) {
                              if (val.isEmpty) {
                                setState(() {
                                  _fftMax = _timeSeriesAndFFTModel.fftMax;
                                });
                              } else {
                                setState(() {
                                  _fftMax = double.parse(val);
                                });
                              }
                            },
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Enter Max val.',
                              labelStyle:
                                  const TextStyle(color: AppColor.primaryColor),
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              hintStyle: kTextStyle2.copyWith(
                                  color: AppColor.colorGray12),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 25,
                                vertical: 15,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(3),
                                gapPadding: 10,
                                borderSide: const BorderSide(
                                    color: AppColor.primaryColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(3),
                                gapPadding: 10,
                                borderSide: const BorderSide(
                                    color: AppColor.primaryColor),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Show Time Series Button
              OutlinedButton(
                onPressed: () async {
                  setState(() {
                    _showTimeSeries = !_showTimeSeries;
                  });
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateColor.resolveWith(
                    (states) => AppColor.darkGreen,
                  ),
                  foregroundColor: WidgetStateColor.resolveWith(
                    (states) => Colors.white,
                  ),
                  padding: WidgetStateProperty.all<EdgeInsets>(
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  ),
                  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  side: WidgetStateProperty.all<BorderSide>(
                    const BorderSide(
                      color: AppColor.darkGreen,
                    ),
                  ),
                ),
                child: Text(
                  _showTimeSeries
                      ? 'Close Time Series Plot'
                      : 'View Time Series PLot',
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
              ),
              // Time Series Plot
              if (_showTimeSeries)
                Container(
                  color: Colors.white,
                  margin: const EdgeInsets.only(top: 20),
                  child: Column(
                    crossAxisAlignment: widget.enabled
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                            top: 10, left: 10, right: 20, bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Time Series Plot',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Time Series - $type > $axis > ${formattedDate(timestamp: int.parse(widget.timestamp))}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      widget.enabled
                          ? const SfCartesianChart()
                          : SfCartesianChart(
                              palette: const [
                                Color(0xFF000033),
                              ],
                              zoomPanBehavior: _timeSeriesZoomBehavior,
                              tooltipBehavior: _timeSeriesTooltipBehavior,
                              onTooltipRender: (TooltipArgs args) {
                                String xValue = args.text != null
                                    ? double.parse(args.text!.split(' : ')[0])
                                        .toStringAsFixed(3)
                                    : '';
                                String yValue = args.text != null
                                    ? args.text!.split(' : ')[1]
                                    : '';
                                args.header = 'x : y';
                                args.text = '$xValue : $yValue';
                              },
                              primaryXAxis: NumericAxis(
                                // anchorRangeToVisiblePoints: false,
                                edgeLabelPlacement: EdgeLabelPlacement.shift,
                                minimum: _timeSeriesAndFFTModel.twfMin,
                              ),
                              primaryYAxis: const NumericAxis(
                                decimalPlaces: 5,
                              ),
                              series: widget.enabled
                                  ? <FastLineSeries<TimeSeriesValuesModel,
                                      double>>[]
                                  : <FastLineSeries<TimeSeriesValuesModel,
                                      double>>[
                                      FastLineSeries<TimeSeriesValuesModel,
                                          double>(
                                        dataSource: (_timeSeriesAndFFTModel
                                                .timeSeriesValues)
                                            as List<TimeSeriesValuesModel>,
                                        enableTooltip: true,
                                        xValueMapper: (TimeSeriesValuesModel
                                                    timeSeriesValues,
                                                _) =>
                                            timeSeriesValues.x,
                                        yValueMapper: (TimeSeriesValuesModel
                                                    timeSeriesValues,
                                                _) =>
                                            timeSeriesValues.y,
                                        width: 0.6,
                                      ),
                                    ],
                            ),
                      widget.enabled
                          ? const Text('')
                          : Transform.translate(
                              offset: const Offset(-5, -16),
                              child: SizedBox(
                                width: 50,
                                child: Text(
                                  '${_timeSeriesAndFFTModel.timeSeriesValues.last.x}',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  void newData({
    required String timestamp,
    required String axis,
    required String type,
    required bool isFreqSeparationEnabled,
  }) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ViewGraphsScreen(
          timeSeriesAndFFTModel: _timeSeriesAndFFTModel,
          enabled: true,
          axis: axis,
          timestamp: timestamp,
          showFrequencySeparation: isFreqSeparationEnabled,
        ),
      ),
    );

    var timeSeriesAndFFTData = await Repository().getFftSeriesData(
      context: context,
      timestamp: timestamp,
      axis: axis,
      isFreqSeparationEnabled: isFreqSeparationEnabled,
      isMaximizeScreen: false,
      type: type,
    );

    List<FFTValuesModel> fftValues = [];
    List<TimeSeriesValuesModel> timeSeriesValues = [];
    List<FFTPeaksModel> fftPeaks = [];

    for (int i = 0; i < timeSeriesAndFFTData.fftValues.length; i++) {
      fftValues.add(
        FFTValuesModel.fromJson(
          {
            'x': timeSeriesAndFFTData.fftValues[i][0],
            'y': timeSeriesAndFFTData.fftValues[i][1],
          },
        ),
      );
    }

    for (int i = 0; i < timeSeriesAndFFTData.timeSeriesValues.length; i++) {
      timeSeriesValues.add(
        TimeSeriesValuesModel.fromJson(
          {
            'x': timeSeriesAndFFTData.timeSeriesValues[i][0],
            'y': timeSeriesAndFFTData.timeSeriesValues[i][1],
          },
        ),
      );
    }

    for (int i = 0; i < timeSeriesAndFFTData.peaks.length; i++) {
      fftPeaks.add(
        FFTPeaksModel.fromJson(
          {
            'x': timeSeriesAndFFTData.peaks[i][0],
            'y': timeSeriesAndFFTData.peaks[i][1],
          },
        ),
      );
    }

    _timeSeriesAndFFTModel = TimeSeriesAndFFTModel(
      fftMax: timeSeriesAndFFTData.fftMax,
      fftValues: fftValues,
      timeSeriesValues: timeSeriesValues,
      peaks: fftPeaks,
      rms: timeSeriesAndFFTData.rms,
      fftMin: timeSeriesAndFFTData.fftMin,
      twfMax: timeSeriesAndFFTData.twfMax,
      twfMin: timeSeriesAndFFTData.twfMin,
    );

    setState(() {
      _timeSeriesAndFFTModel = _timeSeriesAndFFTModel;
    });
    Navigator.of(context).pop();
    Navigator.of(context).pop();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ViewGraphsScreen(
          timeSeriesAndFFTModel: _timeSeriesAndFFTModel,
          enabled: false,
          axis: axis,
          timestamp: timestamp,
          showFrequencySeparation: isFreqSeparationEnabled,
        ),
      ),
    );
  }

  String formattedDate({required int timestamp}) {
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);

    DateTime localDateTime = dateTime.toLocal();

    // Format the DateTime to 12-hour format
    String formattedDateTime =
        DateFormat('yyyy-MM-dd hh:mm:ss a').format(localDateTime);

    return formattedDateTime;
  }
}
