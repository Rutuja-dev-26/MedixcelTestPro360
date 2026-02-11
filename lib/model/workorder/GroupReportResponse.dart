/// success : true
/// iScheduleID : "2345"
/// group_report_file : "https://testpro360.medixcel.in/viewFile.php?token=eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJtb2R1bGUiOiJFSFIiLCJzUGF0aCI6InJlcG9ydHNcL1JFUE9SVF85M2RjYzhlYzk4MTIzYzNhZjBkMmU2YWI5YzE4NGIzNi5wZGYiLCJmaWxlTmFtZSI6IlJFUE9SVF85M2RjYzhlYzk4MTIzYzNhZjBkMmU2YWI5YzE4NGIzNi5wZGYiLCJpYXQiOjE3MzgxNTUwMzAsIm5iZiI6MTczODE1NTAzMCwiZXhwIjoxNzM4MTU1MzMwfQ.L6RW2afCyA3Rc7TbTHBJViliPxcsGju7SjcLLKzOXZw"

class GroupReportResponse {
  GroupReportResponse({
      bool? success, 
      String? iScheduleID, 
      String? groupReportFile,}){
    _success = success;
    _iScheduleID = iScheduleID;
    _groupReportFile = groupReportFile;
}

  GroupReportResponse.fromJson(dynamic json) {
    _success = json['success'];
    _iScheduleID = json['iScheduleID'];
    _groupReportFile = json['group_report_file'];
  }
  bool? _success;
  String? _iScheduleID;
  String? _groupReportFile;
GroupReportResponse copyWith({  bool? success,
  String? iScheduleID,
  String? groupReportFile,
}) => GroupReportResponse(  success: success ?? _success,
  iScheduleID: iScheduleID ?? _iScheduleID,
  groupReportFile: groupReportFile ?? _groupReportFile,
);
  bool? get success => _success;
  String? get iScheduleID => _iScheduleID;
  String? get groupReportFile => _groupReportFile;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['iScheduleID'] = _iScheduleID;
    map['group_report_file'] = _groupReportFile;
    return map;
  }

}