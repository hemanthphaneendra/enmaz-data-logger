import 'package:flutter/cupertino.dart';

import '../models/time_series_and_fft_model.dart';
import 'network/api_service.dart';

class Repository {
  startRecording({
    context,
    required int sr,
    required int fileInterval,
    required int timestamp,
    required String threshold,
  }) async {
    try {
      var data = {};
      if(threshold.isNotEmpty) {
        data = {
          "SR": sr,
          "fileInterval": fileInterval,
          "timestamp": timestamp,
          "threshold": threshold,
        };
      } else {
        data = {
          "SR": sr,
          "fileInterval": fileInterval,
          "timestamp": timestamp,
        };
      }
      var response = await ApiService.startRecording(data: data);
      return response;
    } catch (e) {
      return '';
    }
  }

  getFiles() async {
    try {
      var response = await ApiService.getFiles();

      if (response != null) {
        List<String> files = [];
        List data = response.data;
        for (int i = 0; i < data.length; i++) {
          files.add(data[i].toString());
        }
        return files;
      }
      return [''];
    } catch (e) {
      return [''];
    }
  }

  downloadData({
    required BuildContext context,
    required int timestamp,
  }) async {
    try {
      var data = {
        "timestamp": timestamp.toString(),
      };

      var response = await ApiService.downloadData(data: data);

      if(response != null) {
        return response.data;
      }
    } catch (e) {
      return '';
    }
  }

  deleteFile({
    required BuildContext context,
    required List<String> timestamps,
  }) async {
    try {
      var data = {
        "timestamp": timestamps,
      };

      var response = await ApiService.deleteFile(data: data);

      if (response != null) {
        return response.data;
      }
    } catch (e) {
      return '';
    }
  }

  getFftSeriesData({
    required BuildContext context,
    required String timestamp,
    required String axis,
    String? cf,
    String? floorNoiseAttenuationFactor,
    String? floorNoiseThresholdPercentage,
    required String type,
    required bool isFreqSeparationEnabled,
    required bool isMaximizeScreen,
  }) async {
    try {
      final Map<String, dynamic> data = {
        "timestamp": timestamp,
        "axis": axis,
        "Type": type,
      };

      if (isFreqSeparationEnabled) {
        data["freqSeparation"] = 1;
      }

      if (isMaximizeScreen) {
        data["floorNoiseAttenuationFactor"] = floorNoiseAttenuationFactor;
        data["floorNoiseThresholdPercentage"] = floorNoiseThresholdPercentage;
        data["cf"] = cf;
      }

      var response = await ApiService.getFftSeriesData(data: data);

      print(response);
      if (response != null) {
        if (response == 'Data not Found') {
          return TimeSeriesAndFFTModel(
            fftMax: 0.0,
            fftMin: 0.0,
            fftValues: [],
            twfMax: 0.0,
            twfMin: 0.0,
            timeSeriesValues: [],
            peaks: [],
            rms: 0.0,
          );
        } else {
          final Map<String, dynamic> data = response.data;
          List fftList = data['FFT'];
          List timeSeriesList = data['Timeseries'];
          List peaks = data['Peaks'] ?? [];

          final Map<String, dynamic> rms = data['rms'];

          return TimeSeriesAndFFTModel.fromJson({
            'fftMax': data['fft_max'],
            'fftMin': data['fft_min'],
            'fftValues': fftList,
            'twfMax': data['twf_max'],
            'twfMin': data['twf_min'],
            'timeSeriesValues': timeSeriesList,
            'peaks': peaks,
            'rms': rms[type],
          });
        }
      }
      return TimeSeriesAndFFTModel(
        fftMax: 0.0,
        fftMin: 0.0,
        fftValues: [],
        twfMax: 0.0,
        twfMin: 0.0,
        timeSeriesValues: [],
        peaks: [],
        rms: 0.0,
      );
    } catch (e) {
      return TimeSeriesAndFFTModel(
        fftMax: 0.0,
        fftMin: 0.0,
        fftValues: [],
        twfMax: 0.0,
        twfMin: 0.0,
        timeSeriesValues: [],
        peaks: [],
        rms: 0.0,
      );
    }
  }
}
