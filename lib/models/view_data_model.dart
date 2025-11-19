class ViewDataModel {
  final String slNo;
  final int timeStamp;

  ViewDataModel({
    required this.slNo,
    required this.timeStamp,
  });

  factory ViewDataModel.fromJson(Map<String, dynamic> json) {
    return ViewDataModel(
      slNo: json['slNo'] as String,
      timeStamp: json['timeStamp'],
    );
  }
}
