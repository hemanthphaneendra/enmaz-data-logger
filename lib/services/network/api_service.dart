import 'package:dio/dio.dart';
import 'package:dio/dio.dart' as dio_api;
import 'package:flutter/cupertino.dart';

import 'api_endpoint.dart';

class ApiService {
  static late Dio _dio;

  static Future<dynamic> postRequest({
    required endpoint,
    param = const {"": ""},
  }) async {
    try {
      debugPrint("--------------------");
      debugPrint("REQUEST TYPE : GET ");
      debugPrint("REQUEST END POINT : $endpoint");
      debugPrint("REQUEST DATA : $param");

      _dio = Dio();

      _dio.options.receiveTimeout = const Duration(minutes: 10);

      dio_api.Response response = await _dio.post(
        endpoint,
        data: param,
        options: Options(
          headers: {
            "Content-Type": "application/json",
          },
        ),
      );
      return response;
    } on DioException catch (err) {
      return err.response;
    }
  }

  static Future<dynamic> startRecording({data}) async {
    final threshold = data['threshold'];
    var response = await postRequest(
      endpoint: threshold == null
          ? ApiEndpoint.startRecording
          : ApiEndpoint.sharpThreshold,
      param: data,
    );

    return response;
  }

  static Future<dynamic> downloadData({data}) async {
    var response = await postRequest(
      endpoint: ApiEndpoint.downloadData,
      param: data,
    );

    return response;
  }

  static Future<dynamic> getFiles() async {
    var response = await postRequest(
      endpoint: ApiEndpoint.files,
    );

    return response;
  }

  static Future<dynamic> deleteFile({data}) async {
    var response = await postRequest(
      endpoint: ApiEndpoint.deleteFile,
      param: data,
    );

    return response;
  }

  static Future<dynamic> getFftSeriesData({data}) async {
    var response = await postRequest(
      endpoint: ApiEndpoint.getFftSeriesData,
      param: data,
    );

    return response;
  }
}
