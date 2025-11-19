import 'package:enmaz_data_logger/screens/login_screen.dart';
import 'package:enmaz_data_logger/screens/view_data_screen.dart';
import 'package:enmaz_data_logger/services/repository.dart';
import 'package:enmaz_data_logger/widgets/dialog.dart';
import 'package:enmaz_data_logger/widgets/loading.dart';
import 'package:enmaz_data_logger/widgets/settings_modal.dart';
import 'package:flutter/material.dart';
import 'package:plugin_wifi_connect/plugin_wifi_connect.dart';

import '../theme/app_color.dart';
import '../widgets/common_widget.dart';
import '../widgets/map_to_device.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String connectedDevice = '';

  int sr = 0;
  int fileInterval = 0;
  String threshold = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColor.primaryColorLight,
        elevation: 0,
        toolbarHeight: kToolbarHeight + 20,
        title: OutlinedButton(
          onPressed: () async {
            if (connectedDevice == '') {
              Snackbars.showTextSnackBar(
                text: 'Please connect to the device',
                context: context,
                type: "error",
              );
              return;
            }
            onLoading(context, 'Loading files...');
            List<String> allFiles = await Repository().getFiles();
            if (allFiles.length == 1 && allFiles[0] == '') {
              Navigator.pop(context);
              context.showModal((context) {
                return AppModal(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'No Files',
                        style: TextStyle(
                          fontSize: 22,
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
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'No files found.',
                        style: TextStyle(fontSize: 20),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Please try again after some time',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ButtonStyle(
                          backgroundColor:
                          WidgetStateColor.resolveWith(
                                (states) => AppColor.buttonColor,
                          ),
                          foregroundColor:
                          WidgetStateColor.resolveWith(
                                (states) => Colors.white,
                          ),
                          padding:
                          WidgetStateProperty.all<EdgeInsets>(
                            const EdgeInsets.symmetric(
                              horizontal: 30,
                              vertical: 13,
                            ),
                          ),
                          shape: WidgetStateProperty.all<
                              RoundedRectangleBorder>(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          side: WidgetStateProperty.all<BorderSide>(
                            const BorderSide(
                              color: AppColor.buttonColor,
                            ),
                          ),
                        ),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              });
              return;
            }
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ViewDataScreen(
                  files: allFiles,
                  deviceId: connectedDevice,
                  isAnalyzeScreen: true,
                ),
              ),
            );
            // await PluginWifiConnect.disconnect().then(
            //   (value) {
            //     if (value ?? false) {
            //       Snackbars.showTextSnackBar(
            //         text: 'Disconnected from the device',
            //         context: context,
            //         type: "success",
            //       );
            //     }
            //   },
            // );
            // Navigator.push(
            //   context,
            //   MaterialPageRoute(
            //     builder: (context) => const LoginScreen(),
            //   ),
            // );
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
                horizontal: 30,
                vertical: 13,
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
            'Analyze',
            style: TextStyle(fontSize: 17),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Column(
              children: [
                const SizedBox(
                  height: 10,
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: Colors.green,
                  ),
                  child: IconButton(
                    onPressed: () {
                      _mapToDevice(context);
                    },
                    icon: const Icon(
                      Icons.router,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 60, left: 10, right: 10),
        padding: const EdgeInsets.all(20),
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFFFFFFFF),
          boxShadow: [
            BoxShadow(
              color: const Color(0xB4BABAB1).withOpacity(0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.devices_outlined,
                ),
                const SizedBox(width: 10),
                Text(
                  connectedDevice == ''
                      ? 'Device Connection'
                      : 'Connected to Device',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColor.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              connectedDevice == ''
                  ? 'Please connect to the device to continue.'
                  : 'You’re connected to $connectedDevice.',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: AppColor.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: const Color(0xFF006400),
                  ),
                  margin: const EdgeInsets.only(left: 30),
                  child: IconButton(
                    onPressed: () {
                      if (connectedDevice == '') {
                        Snackbars.showTextSnackBar(
                          text: 'Please connect to the device',
                          context: context,
                          type: "error",
                        );
                        return;
                      }
                      _settingsModal(context);
                    },
                    icon: const Icon(
                      Icons.settings,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: const Color(0xFF006400),
                  ),
                  child: IconButton(
                    onPressed: sr != 0 && fileInterval != 0
                        ? () async {
                            if (connectedDevice == '') {
                              Snackbars.showTextSnackBar(
                                text: 'Please connect to the device',
                                context: context,
                                type: "error",
                              );
                              return;
                            }

                            onLoading(context, 'Starting recording...');
                            var response = await Repository().startRecording(
                              sr: sr,
                              fileInterval: fileInterval,
                              timestamp: DateTime.now()
                                      .toUtc()
                                      .millisecondsSinceEpoch ~/
                                  1000,
                              threshold: threshold,
                            );

                            Navigator.pop(context);

                            if (response == null) {
                              Snackbars.showTextSnackBar(
                                text: 'Recording started successfully.',
                                context: context,
                                type: "success",
                              );
                            } else {
                              Snackbars.showTextSnackBar(
                                text: 'Failed to start recording. Try again!!',
                                context: context,
                                type: "error",
                              );
                            }
                          }
                        : () {
                      context.showModal((context) {
                        return AppModal(
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Settings not found',
                                style: TextStyle(
                                  fontSize: 22,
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
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'No Settings Found!!',
                                style: TextStyle(fontSize: 20),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Please set the settings to start recording',
                                style: TextStyle(fontSize: 16),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              OutlinedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                style: ButtonStyle(
                                  backgroundColor:
                                  WidgetStateColor.resolveWith(
                                        (states) => const Color(0xFF006400),
                                  ),
                                  foregroundColor:
                                  WidgetStateColor.resolveWith(
                                        (states) => Colors.white,
                                  ),
                                  padding:
                                  WidgetStateProperty.all<EdgeInsets>(
                                    const EdgeInsets.symmetric(
                                      horizontal: 30,
                                      vertical: 13,
                                    ),
                                  ),
                                  shape: WidgetStateProperty.all<
                                      RoundedRectangleBorder>(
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
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        );
                      });
                    },
                    icon: const Icon(
                      Icons.power_settings_new,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: const Color(0xFF006400),
                  ),
                  margin: const EdgeInsets.only(right: 30),
                  child: IconButton(
                    onPressed: () async {
                      if (connectedDevice == '') {
                        Snackbars.showTextSnackBar(
                          text: 'Please connect to the device',
                          context: context,
                          type: "error",
                        );
                        return;
                      }
                      onLoading(context, 'Loading files...');
                      List<String> allFiles = await Repository().getFiles();
                      if (allFiles.length == 1 && allFiles[0] == '') {
                        Navigator.pop(context);
                        context.showModal((context) {
                          return AppModal(
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'No Files',
                                  style: TextStyle(
                                    fontSize: 22,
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
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'No files found.',
                                  style: TextStyle(fontSize: 20),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Please try again after some time',
                                  style: TextStyle(fontSize: 16),
                                ),
                                const SizedBox(height: 20),
                                OutlinedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  style: ButtonStyle(
                                    backgroundColor:
                                        WidgetStateColor.resolveWith(
                                      (states) => AppColor.buttonColor,
                                    ),
                                    foregroundColor:
                                        WidgetStateColor.resolveWith(
                                      (states) => Colors.white,
                                    ),
                                    padding:
                                        WidgetStateProperty.all<EdgeInsets>(
                                      const EdgeInsets.symmetric(
                                        horizontal: 30,
                                        vertical: 13,
                                      ),
                                    ),
                                    shape: WidgetStateProperty.all<
                                        RoundedRectangleBorder>(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                    side: WidgetStateProperty.all<BorderSide>(
                                      const BorderSide(
                                        color: AppColor.buttonColor,
                                      ),
                                    ),
                                  ),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          );
                        });
                        return;
                      }
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ViewDataScreen(
                            files: allFiles,
                            deviceId: connectedDevice,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.remove_red_eye_outlined,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomSheet: Container(
        color: Colors.white,
        width: double.infinity,
        margin: const EdgeInsets.only(
          top: 15,
          bottom: 15,
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Copyright © 2025, All Rights Reserved. Version 1.0.5',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 5),
            Text('Powered by Enmaz'),
          ],
        ),
      ),
    );
  }

  void _mapToDevice(BuildContext context) async {
    if (!context.mounted) return;
    var data = await context.showModal(
      (context) => const MapToDevice(),
    );

    if (data != null) {
      setState(() {
        connectedDevice = data['ssid'];
      });
    }
  }

  void _settingsModal(BuildContext context) async {
    if (!context.mounted) return;

    var data = await context.showModal(
      (context) => const SettingsModal(),
    );

    if (data != null) {
      setState(() {
        sr = int.parse(data['sr']);
        fileInterval = int.parse(data['fileInterval']);
        threshold = data['threshold'];
      });

      Snackbars.showTextSnackBar(
        text: 'Settings updated successfully.',
        context: context,
        type: "success",
      );
    }
  }
}
