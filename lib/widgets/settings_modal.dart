import 'package:enmaz_data_logger/widgets/dialog.dart';
import 'package:flutter/material.dart';

import '../theme/app_color.dart';

class SettingsModal extends StatefulWidget {
  const SettingsModal({super.key});

  @override
  State<SettingsModal> createState() => _SettingsModalState();
}

class _SettingsModalState extends State<SettingsModal> {
  List<String> samplingRates = [
    '500',
    '1000',
    '2000',
    '3000',
    '5000',
    '8000',
    '10000'
  ];
  String samplingRate = 'Select SR';

  List<String> normalFileIntervals = ['2 min', '5 min', '10 min', '15 min', '30 min'];
  List<String> shockDetectionFileIntervals = ['10 sec', '30 sec', '60 sec'];

  List<String> fileIntervals = [];
  String fileInterval = 'Select File Interval';

  List<String> mode= ['Normal', 'Shock Detection'];
  String modeSelected = 'Normal';

  late TextEditingController thresholdController;

  @override
  void initState() {
    super.initState();
    thresholdController = TextEditingController(text: '');
    fileIntervals = normalFileIntervals;
  }

  @override
  Widget build(BuildContext context) {
    if (modeSelected == 'Shock Detection') {
      setState(() {
        fileIntervals = shockDetectionFileIntervals;
      });
    } else {
      setState(() {
        fileIntervals = normalFileIntervals;
      });
    }
    return AppModal(
      showFooterDivider: false,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Settings',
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
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Mode of Operation',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            InputDecorator(
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.all(8),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton(
                  isExpanded: true,
                  hint: Text(
                    modeSelected,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                    ),
                    maxLines: 2,
                  ),
                  items: mode
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(e),
                        ),
                      )
                      .toList(),
                  onChanged: (newV) {
                    setState(() {
                      modeSelected = newV!;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            if(modeSelected == 'Shock Detection') ...[
              const Text(
                'Threshold Value',
                style: TextStyle(
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: thresholdController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: const BorderSide(color: AppColor.primaryColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: const BorderSide(color: AppColor.primaryColor),
                  ),
                  hintText: 'Enter Threshold Value',
                ),
              ),
              const SizedBox(height: 20),
            ],
            const Text(
              'Sampling Rate',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            InputDecorator(
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.all(8),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton(
                  isExpanded: true,
                  hint: Text(
                    samplingRate,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                    ),
                    maxLines: 2,
                  ),
                  items: samplingRates
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(e),
                        ),
                      )
                      .toList(),
                  onChanged: (newV) {
                    setState(() {
                      samplingRate = newV!;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'File Interval',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            InputDecorator(
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.all(8),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: AppColor.primaryColor),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton(
                  isExpanded: true,
                  hint: Text(
                    fileInterval,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                    ),
                    maxLines: 2,
                  ),
                  items: fileIntervals
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(e),
                        ),
                      )
                      .toList(),
                  onChanged: (newV) {
                    setState(() {
                      fileInterval = newV!;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, {
                      "sr": samplingRate,
                      "fileInterval": fileInterval.split(' ')[0],
                      "threshold": thresholdController.text,
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: samplingRate != 'Select SR' &&
                            fileInterval != 'Select File Interval'
                        ? const Color(0xFF006400)
                        : const Color(0xFF006400).withValues(alpha: 0.4),
                    disabledForegroundColor: Colors.white,
                    disabledBackgroundColor:
                    const Color(0xFF006400).withValues(alpha: 0.4),
                    side: BorderSide(
                      color: samplingRate != 'Select SR' &&
                              fileInterval != 'Select File Interval'
                          ? const Color(0xFF006400)
                          : const Color(0xFF006400).withValues(alpha: 0.4),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text('Save Settings'),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
