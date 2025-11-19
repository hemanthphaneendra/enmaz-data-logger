import 'dart:convert';
import 'dart:io';

import 'package:enmaz_data_logger/models/view_data_model.dart';
import 'package:enmaz_data_logger/screens/view_graphs_screen.dart';
import 'package:enmaz_data_logger/widgets/dialog.dart';
import 'package:enmaz_data_logger/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/fft_peaks_model.dart';
import '../models/fft_values_model.dart';
import '../models/time_series_and_fft_model.dart';
import '../models/time_series_values_model.dart';
import '../services/repository.dart';
import '../theme/app_color.dart';
import '../widgets/common_widget.dart';

class ViewDataScreen extends StatefulWidget {
  const ViewDataScreen({
    super.key,
    required this.files,
    required this.deviceId,
    this.isAnalyzeScreen = false,
  });

  final List<String> files;
  final String deviceId;
  final bool isAnalyzeScreen;

  @override
  State<ViewDataScreen> createState() => _ViewDataScreenState();
}

class _ViewDataScreenState extends State<ViewDataScreen> {
  List<ViewDataModel> dataList = [];

  TimeSeriesAndFFTModel _timeSeriesAndFFTModel = TimeSeriesAndFFTModel(
    fftMax: 0,
    fftValues: [],
    timeSeriesValues: [],
    peaks: [],
    rms: 0,
    fftMin: 0,
    twfMax: 0,
    twfMin: 0,
  );

  void getDataList({
    required files,
  }) {
    dataList.clear();
    for (int i = 0; i < files.length; i++) {
      dataList.add(
        ViewDataModel(
          slNo: (i + 1).toString(),
          timeStamp: int.parse(files[i].split('.')[0]),
        ),
      );
    }
  }

  // Timestamps of selected data rows
  List<int> selectedItems = [];

  @override
  void initState() {
    super.initState();
    getDataList(files: widget.files);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Title and Back button
              Padding(
                padding: const EdgeInsets.only(top: 20, right: 20, left: 20),
                child: Row(
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ButtonStyle(
                        backgroundColor: WidgetStateColor.resolveWith(
                          (states) => const Color(0xFF006400),
                        ),
                        foregroundColor: WidgetStateColor.resolveWith(
                          (states) => Colors.white,
                        ),
                        padding: WidgetStateProperty.all<EdgeInsets>(
                          const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        side: WidgetStateProperty.all<BorderSide>(
                          const BorderSide(
                            color: Color(0xFF006400),
                          ),
                        ),
                      ),
                      child: const Text(
                        'Back',
                        style: TextStyle(fontSize: 17),
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'View Data',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColor.primaryColor,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Divider(),
              // Clear and Download buttons
              Padding(
                padding: const EdgeInsets.only(top: 20, right: 20, left: 20),
                child: Row(
                  children: [
                    OutlinedButton(
                      onPressed: selectedItems.isNotEmpty
                          ? () {
                              _showDeleteModal(
                                context: context,
                              );
                            }
                          : null,
                      style: ButtonStyle(
                        backgroundColor: WidgetStateColor.resolveWith(
                          (states) => selectedItems.isNotEmpty
                              ? AppColor.darkGreen
                              : AppColor.darkGreen.withOpacity(0.4),
                        ),
                        foregroundColor: WidgetStateColor.resolveWith(
                          (states) => Colors.white,
                        ),
                        padding: WidgetStateProperty.all<EdgeInsets>(
                          const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        side: WidgetStateProperty.all<BorderSide>(
                          BorderSide(
                            color: selectedItems.isNotEmpty
                                ? AppColor.darkGreen
                                : AppColor.darkGreen.withOpacity(0.4),
                          ),
                        ),
                      ),
                      child: const Text(
                        'Clear Data',
                        style: TextStyle(fontSize: 17),
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: selectedItems.isNotEmpty
                          ? () async {
                              onLoading(context, 'Downloading Data...');
                              for (int i = 0; i < selectedItems.length; i++) {
                                Map<String, dynamic> rawData =
                                    await Repository().downloadData(
                                  context: context,
                                  timestamp: selectedItems[i],
                                );

                                if (rawData.containsKey('error')) {
                                  Snackbars.showTextSnackBar(
                                    text: 'Failed to download data',
                                    context: context,
                                    type: "error",
                                  );
                                  Navigator.of(context).pop();
                                  return;
                                }

                                Map<String, dynamic> data = {
                                  "fileName": '${selectedItems[i]}.json',
                                  "deviceId": widget.deviceId,
                                  "rawData": rawData['rawData'],
                                  "sr": rawData['SR'],
                                };

                                writeData(data: data).then((file) {
                                  Snackbars.showTextSnackBar(
                                    text: 'Data saved successfully!!',
                                    context: context,
                                    type: "success",
                                  );
                                }).onError(
                                  (error, stackTrace) {
                                    Snackbars.showTextSnackBar(
                                      text: 'Failed to save data',
                                      context: context,
                                      type: "error",
                                    );
                                  },
                                );
                                ;
                              }
                              Navigator.of(context).pop();
                            }
                          : null,
                      style: ButtonStyle(
                        backgroundColor: WidgetStateColor.resolveWith(
                          (states) => selectedItems.isNotEmpty
                              ? AppColor.darkGreen
                              : AppColor.darkGreen.withOpacity(0.4),
                        ),
                        foregroundColor: WidgetStateColor.resolveWith(
                          (states) => Colors.white,
                        ),
                        padding: WidgetStateProperty.all<EdgeInsets>(
                          const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        side: WidgetStateProperty.all<BorderSide>(
                          BorderSide(
                            color: selectedItems.isNotEmpty
                                ? AppColor.darkGreen
                                : AppColor.darkGreen.withOpacity(0.4),
                          ),
                        ),
                      ),
                      child: const Text(
                        'Bulk Download',
                        style: TextStyle(fontSize: 17),
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              // Data Table containing
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowHeight: 70,
                  dividerThickness: 0,
                  dataRowMinHeight: 56,
                  dataRowMaxHeight: 70,
                  headingRowColor: WidgetStateProperty.resolveWith(
                    (states) => const Color(0xFFefeef7),
                  ),
                  checkboxHorizontalMargin: 20,
                  border: const TableBorder(
                    horizontalInside: BorderSide(color: AppColor.colorGray1),
                  ),
                  columns: [
                    const DataColumn(
                      label: SizedBox(
                        width: 50,
                        child: Text(
                          'Sl No.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const DataColumn(
                      label: SizedBox(
                        width: 100,
                        child: Text(
                          'Date',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const DataColumn(
                      label: SizedBox(
                        width: 70,
                        child: Text(
                          'Actions',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const DataColumn(
                      label: SizedBox(
                        width: 50,
                        child: Text(
                          'Share',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    if (widget.isAnalyzeScreen)
                      const DataColumn(
                        label: SizedBox(
                          width: 50,
                          child: Text(
                            'Analyze',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                  ],
                  rows: List<DataRow>.generate(
                    dataList.length,
                    (index) {
                      DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(
                          (dataList[index].timeStamp) * 1000);

                      DateTime localDateTime = dateTime.toLocal();

                      // Format the DateTime to 12-hour format
                      String formattedDateTime =
                          DateFormat('yyyy-MM-dd hh:mm:ss a')
                              .format(localDateTime);

                      return DataRow(
                        selected:
                            selectedItems.contains(dataList[index].timeStamp),
                        onSelectChanged: (isSelected) {
                          if (isSelected != null && isSelected) {
                            setState(() {
                              selectedItems.add(dataList[index].timeStamp);
                            });
                          } else {
                            setState(() {
                              selectedItems.remove(dataList[index].timeStamp);
                            });
                          }
                        },
                        cells: [
                          DataCell(
                            SizedBox(
                              width: 50,
                              child: Text(
                                dataList[index].slNo,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            SizedBox(
                              width: 100,
                              child: Text(
                                formattedDateTime,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    onLoading(context, 'Downloading data...');
                                    Map<String, dynamic> rawData =
                                        await Repository().downloadData(
                                      context: context,
                                      timestamp: dataList[index].timeStamp,
                                    );

                                    if (rawData.containsKey('error')) {
                                      Snackbars.showTextSnackBar(
                                        text: 'Failed to download data',
                                        context: context,
                                        type: "error",
                                      );
                                      Navigator.of(context).pop();
                                      return;
                                    }

                                    Map<String, dynamic> data = {
                                      "fileName": widget.files[index],
                                      "deviceId": widget.deviceId,
                                      "rawData": rawData['rawData'],
                                      "sr": rawData['SR'],
                                    };

                                    writeData(data: data).then((file) {
                                      Snackbars.showTextSnackBar(
                                        text: 'Data saved successfully!!',
                                        context: context,
                                        type: "success",
                                      );
                                    }).onError(
                                      (error, stackTrace) {
                                        Snackbars.showTextSnackBar(
                                          text: 'Failed to save data',
                                          context: context,
                                          type: "error",
                                        );
                                      },
                                    );
                                    Navigator.of(context).pop();
                                  },
                                  child: const Icon(
                                    Icons.cloud_download_outlined,
                                    color: AppColor.colorGray13,
                                  ),
                                ),
                                const SizedBox(
                                  width: 15,
                                ),
                                GestureDetector(
                                  onTap: () async {
                                    _showDeleteModal(
                                      context: context,
                                      timestamp:
                                          dataList[index].timeStamp.toString(),
                                    );
                                  },
                                  child: const Icon(
                                    Icons.delete,
                                    color: AppColor.statusRed,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            GestureDetector(
                              onTap: () async {
                                onLoading(context, 'Getting data ready...');
                                var rawData = await Repository().downloadData(
                                  context: context,
                                  timestamp: dataList[index].timeStamp,
                                );
                                Navigator.of(context).pop();

                                final fileName = '${widget.files[index]}.json';

                                SharePlus.instance.share(
                                  ShareParams(
                                    fileNameOverrides: [fileName],
                                    files: [
                                      XFile.fromData(
                                        utf8.encode(
                                            '{"Mode": ${rawData['MODE']}, "fileName": "${widget.files[index]}", "deviceId": "${widget.deviceId}", "sr": "${rawData['SR']}", "rawData": "${rawData['rawData']}"}'),
                                        name: fileName,
                                        mimeType: 'application/json',
                                      ),
                                    ],
                                  ),
                                );
                              },
                              child: const Icon(
                                Icons.share,
                                color: AppColor.colorGray13,
                              ),
                            ),
                          ),
                          if (widget.isAnalyzeScreen)
                            DataCell(
                              GestureDetector(
                                onTap: () async {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ViewGraphsScreen(
                                        timeSeriesAndFFTModel:
                                            _timeSeriesAndFFTModel,
                                        enabled: true,
                                        axis: 'X',
                                        timestamp:
                                            '${dataList[index].timeStamp}',
                                        showFrequencySeparation: false,
                                      ),
                                    ),
                                  );

                                  var timeSeriesAndFFTData =
                                      await Repository().getFftSeriesData(
                                    context: context,
                                    timestamp: '${dataList[index].timeStamp}',
                                    axis: 'X',
                                    // Changed: Use selected axis for this row
                                    isFreqSeparationEnabled: false,
                                    isMaximizeScreen: false,
                                    type: 'Velocity',
                                  );
                                  print(timeSeriesAndFFTData.fftValues);

                                  List<FFTValuesModel> fftVals = [];
                                  List<TimeSeriesValuesModel> timeSeriesValues =
                                      [];
                                  List<FFTPeaksModel> fftPeaks = [];

                                  for (int i = 0;
                                      i < timeSeriesAndFFTData.fftValues.length;
                                      i++) {
                                    fftVals.add(
                                      FFTValuesModel.fromJson(
                                        {
                                          'x': timeSeriesAndFFTData.fftValues[i]
                                              [0],
                                          'y': timeSeriesAndFFTData.fftValues[i]
                                              [1],
                                        },
                                      ),
                                    );
                                  }

                                  print(fftVals);

                                  for (int i = 0;
                                      i <
                                          timeSeriesAndFFTData
                                              .timeSeriesValues.length;
                                      i++) {
                                    timeSeriesValues.add(
                                      TimeSeriesValuesModel.fromJson(
                                        {
                                          'x': timeSeriesAndFFTData
                                              .timeSeriesValues[i][0],
                                          'y': timeSeriesAndFFTData
                                              .timeSeriesValues[i][1],
                                        },
                                      ),
                                    );
                                  }

                                  for (int i = 0;
                                      i < timeSeriesAndFFTData.peaks.length;
                                      i++) {
                                    fftPeaks.add(
                                      FFTPeaksModel.fromJson(
                                        {
                                          'x': timeSeriesAndFFTData.peaks[i][0],
                                          'y': timeSeriesAndFFTData.peaks[i][1],
                                        },
                                      ),
                                    );
                                  }

                                  _timeSeriesAndFFTModel =
                                      TimeSeriesAndFFTModel(
                                    fftMax: timeSeriesAndFFTData.fftMax,
                                    fftValues: fftVals,
                                    timeSeriesValues: timeSeriesValues,
                                    peaks: fftPeaks,
                                    rms: timeSeriesAndFFTData.rms,
                                    fftMin: timeSeriesAndFFTData.fftMin,
                                    twfMax: timeSeriesAndFFTData.twfMax,
                                    twfMin: timeSeriesAndFFTData.twfMin,
                                  );

                                  setState(() {
                                    _timeSeriesAndFFTModel =
                                        _timeSeriesAndFFTModel;
                                  });
                                  Navigator.of(context).pop();

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ViewGraphsScreen(
                                        timeSeriesAndFFTModel:
                                            _timeSeriesAndFFTModel,
                                        enabled: false,
                                        axis: 'X',
                                        // Changed: Use selected axis for this row
                                        timestamp:
                                            '${dataList[index].timeStamp}',
                                        showFrequencySeparation: false,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColor.darkGreen,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: const Text(
                                    'Analyze',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteModal({
    required BuildContext context,
    String? timestamp,
  }) async {
    if (!context.mounted) return;
    context.showModal(
      (context) => AppModal(
        title: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Confirm Deletion',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(
                height: 22,
                width: 40,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.topCenter,
                  icon: const Icon(
                    Icons.close,
                    color: Color(0xFF707070),
                    size: 22,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              )
            ],
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Are you sure you want to delete?',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            const Text(
              'This action cannot be undone.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(
              height: 30,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateColor.resolveWith(
                      (states) => AppColor.secondaryTextColor,
                    ),
                    foregroundColor: WidgetStateColor.resolveWith(
                      (states) => const Color(0xFF707070),
                    ),
                    padding: WidgetStateProperty.all<EdgeInsets>(
                      const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(
                  width: 20,
                ),
                TextButton(
                  onPressed: () async {
                    // Delete the selected data
                    var response = await Repository().deleteFile(
                      context: context,
                      timestamps: timestamp != null
                          ? [timestamp]
                          : selectedItems.map((e) => e.toString()).toList(),
                    );

                    if (timestamp == null) {
                      setState(() {
                        selectedItems = [];
                      });
                    } else {
                      setState(() {
                        selectedItems.remove(timestamp);
                      });
                    }
                    if (response['Response'] == 'Data Deleted') {
                      List<String> allFiles = await Repository().getFiles();
                      if (allFiles.isEmpty) {
                        setState(() {
                          dataList = [];
                        });
                      } else {
                        setState(() {
                          getDataList(files: allFiles);
                        });
                      }
                    }
                    Navigator.of(context).pop();
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateColor.resolveWith(
                      (states) => Color(0xFFfa0d1c),
                    ),
                    foregroundColor: WidgetStateColor.resolveWith(
                      (states) => Colors.white,
                    ),
                    padding: WidgetStateProperty.all<EdgeInsets>(
                      const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  child: const Text(
                    'Delete',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> _localFile({
    required String fileName,
  }) async {
    final path = await _localPath;
    return File('$path/$fileName');
  }

  Future<File> writeData({
    required data,
  }) async {
    final file = await _localFile(fileName: data['fileName']);

    String jsonData = json.encode(data);

    return file.writeAsString(jsonData);
  }
}
