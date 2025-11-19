class ApiEndpoint {
  static const baseUrl = 'http://192.168.5.1:5000';

  static const startRecording = '$baseUrl/marvelLogger/start';

  static const downloadData = '$baseUrl/marvelLogger/download';

  static const files = '$baseUrl/marvelLogger/files';

  static const deleteFile = '$baseUrl/marvelLogger/delete';

  static const sharpThreshold = '$baseUrl/marvelLogger/shockDetection';

  static const getFftSeriesData = '$baseUrl/marvelLogger/fft';
}