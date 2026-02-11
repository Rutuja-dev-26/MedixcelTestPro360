/// success : true
/// data : [{"notification_id":"","notification_title":"","notification_description":"","notification_dateTime":""}]
/// recordsTotal : 1

class NotificationDetails {
  NotificationDetails({
      bool? success, 
      List<NotificationData>? data,
      num? recordsTotal,}){
    _success = success;
    _data = data;
    _recordsTotal = recordsTotal;
}

  NotificationDetails.fromJson(dynamic json) {
    _success = json['success'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(NotificationData.fromJson(v));
      });
    }
    _recordsTotal = json['recordsTotal'];
  }
  bool? _success;
  List<NotificationData>? _data;
  num? _recordsTotal;
NotificationDetails copyWith({  bool? success,
  List<NotificationData>? data,
  num? recordsTotal,
}) => NotificationDetails(  success: success ?? _success,
  data: data ?? _data,
  recordsTotal: recordsTotal ?? _recordsTotal,
);
  bool? get success => _success;
  List<NotificationData>? get data => _data;
  num? get recordsTotal => _recordsTotal;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    map['recordsTotal'] = _recordsTotal;
    return map;
  }

}

/// notification_id : ""
/// notification_title : ""
/// notification_description : ""
/// notification_dateTime : ""

class NotificationData {
  Data({
      String? notificationId, 
      String? notificationTitle, 
      String? notificationDescription, 
      String? notificationDateTime,}){
    _notificationId = notificationId;
    _notificationTitle = notificationTitle;
    _notificationDescription = notificationDescription;
    _notificationDateTime = notificationDateTime;
}

  NotificationData.fromJson(dynamic json) {
    _notificationId = json['notification_id'];
    _notificationTitle = json['notification_title'];
    _notificationDescription = json['notification_description'];
    _notificationDateTime = json['notification_dateTime'];
  }
  String? _notificationId;
  String? _notificationTitle;
  String? _notificationDescription;
  String? _notificationDateTime;
  NotificationData copyWith({  String? notificationId,
  String? notificationTitle,
  String? notificationDescription,
  String? notificationDateTime,
}) => Data(  notificationId: notificationId ?? _notificationId,
  notificationTitle: notificationTitle ?? _notificationTitle,
  notificationDescription: notificationDescription ?? _notificationDescription,
  notificationDateTime: notificationDateTime ?? _notificationDateTime,
);
  String? get notificationId => _notificationId;
  String? get notificationTitle => _notificationTitle;
  String? get notificationDescription => _notificationDescription;
  String? get notificationDateTime => _notificationDateTime;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['notification_id'] = _notificationId;
    map['notification_title'] = _notificationTitle;
    map['notification_description'] = _notificationDescription;
    map['notification_dateTime'] = _notificationDateTime;
    return map;
  }

}