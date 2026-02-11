/// success : true
/// data : [{"schedule_id":"369","schedule_date":"23-10-2024","schedule_time":"19:00:00","iTestID":"214","sTestCode":"","sTestName":"CBC0001","sTestNo":"TP2410100240","iPatientID":"1","sPatientNo":"M0000001","sPatientName":"Aarti Khristi","iSampleID":"2","iSampleInstanceID":"660","iSampleRequestID":"1088","iSampleNo":"24102310018","sSampleLabel":"Blood","sSampleLocation":"","dCollectionDatetime":"2024-10-23 05:30:00","sExternalAccessionNo":"","sCollectionNote":"","sStatusID":"1","aSampleImages":[{"sFileName":"REAL_SAMPLE_IMG_dfef003dfcb24c8775f68c9540f6f052.jpg","url":"https://testpro360.medixcel.in/viewFile.php?token=eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJtb2R1bGUiOiJFSFIiLCJzUGF0aCI6ImF0dGFjaG1lbnRzXC8yMzZfMjZfU0FNUExFX0lNR18yMzEwMjAyNDA0MTc1OV81NTYzNy5qcGciLCJmaWxlTmFtZSI6IlJFQUxfU0FNUExFX0lNR19kZmVmMDAzZGZjYjI0Yzg3NzVmNjhjOTU0MGY2ZjA1Mi5qcGciLCJpYXQiOjE3Mjk2ODU4MTYsIm5iZiI6MTcyOTY4NTgxNiwiZXhwIjoxNzI5Njg3NjE2fQ.glwZvg8_2fc1E99PRnHKGQzLkgjEFWA_zaSlxH73AVU&sOriginalFileName=REAL_SAMPLE_IMG_dfef003dfcb24c8775f68c9540f6f052.jpg"}],"sStatus":"Workorder Registration"}]
/// recordsTotal : 1

class AvailableSamples {
  AvailableSamples({
      bool? success, 
      List<DataAvailableSamples>? data,
      num? recordsTotal,}){
    _success = success;
    _data = data;
    _recordsTotal = recordsTotal;
}

  AvailableSamples.fromJson(dynamic json) {
    _success = json['success'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(DataAvailableSamples.fromJson(v));
      });
    }
    _recordsTotal = json['recordsTotal'];
  }
  bool? _success;
  List<DataAvailableSamples>? _data;
  num? _recordsTotal;
AvailableSamples copyWith({  bool? success,
  List<DataAvailableSamples>? data,
  num? recordsTotal,
}) => AvailableSamples(  success: success ?? _success,
  data: data ?? _data,
  recordsTotal: recordsTotal ?? _recordsTotal,
);
  bool? get success => _success;
  List<DataAvailableSamples>? get data => _data;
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

/// schedule_id : "369"
/// schedule_date : "23-10-2024"
/// schedule_time : "19:00:00"
/// iTestID : "214"
/// sTestCode : ""
/// sTestName : "CBC0001"
/// sTestNo : "TP2410100240"
/// iPatientID : "1"
/// sPatientNo : "M0000001"
/// sPatientName : "Aarti Khristi"
/// iSampleID : "2"
/// iSampleInstanceID : "660"
/// iSampleRequestID : "1088"
/// iSampleNo : "24102310018"
/// sSampleLabel : "Blood"
/// sSampleLocation : ""
/// dCollectionDatetime : "2024-10-23 05:30:00"
/// sExternalAccessionNo : ""
/// sCollectionNote : ""
/// sStatusID : "1"
/// aSampleImages : [{"sFileName":"REAL_SAMPLE_IMG_dfef003dfcb24c8775f68c9540f6f052.jpg","url":"https://testpro360.medixcel.in/viewFile.php?token=eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJtb2R1bGUiOiJFSFIiLCJzUGF0aCI6ImF0dGFjaG1lbnRzXC8yMzZfMjZfU0FNUExFX0lNR18yMzEwMjAyNDA0MTc1OV81NTYzNy5qcGciLCJmaWxlTmFtZSI6IlJFQUxfU0FNUExFX0lNR19kZmVmMDAzZGZjYjI0Yzg3NzVmNjhjOTU0MGY2ZjA1Mi5qcGciLCJpYXQiOjE3Mjk2ODU4MTYsIm5iZiI6MTcyOTY4NTgxNiwiZXhwIjoxNzI5Njg3NjE2fQ.glwZvg8_2fc1E99PRnHKGQzLkgjEFWA_zaSlxH73AVU&sOriginalFileName=REAL_SAMPLE_IMG_dfef003dfcb24c8775f68c9540f6f052.jpg"}]
/// sStatus : "Workorder Registration"

class DataAvailableSamples {
  DataAvailableSamples({
      String? scheduleId, 
      String? scheduleDate, 
      String? scheduleTime, 
      String? iTestID, 
      String? sTestCode, 
      String? sTestName, 
      String? sTestNo, 
      String? iPatientID, 
      String? sPatientNo, 
      String? sPatientName, 
      String? iSampleID, 
      String? iSampleInstanceID, 
      String? iSampleRequestID, 
      String? iSampleNo, 
      String? sSampleLabel, 
      String? sSampleLocation, 
      String? dCollectionDatetime, 
      String? sExternalAccessionNo, 
      String? sCollectionNote, 
      String? sStatusID, 
      List<ASampleImages>? aSampleImages, 
      String? sStatus,}){
    _scheduleId = scheduleId;
    _scheduleDate = scheduleDate;
    _scheduleTime = scheduleTime;
    _iTestID = iTestID;
    _sTestCode = sTestCode;
    _sTestName = sTestName;
    _sTestNo = sTestNo;
    _iPatientID = iPatientID;
    _sPatientNo = sPatientNo;
    _sPatientName = sPatientName;
    _iSampleID = iSampleID;
    _iSampleInstanceID = iSampleInstanceID;
    _iSampleRequestID = iSampleRequestID;
    _iSampleNo = iSampleNo;
    _sSampleLabel = sSampleLabel;
    _sSampleLocation = sSampleLocation;
    _dCollectionDatetime = dCollectionDatetime;
    _sExternalAccessionNo = sExternalAccessionNo;
    _sCollectionNote = sCollectionNote;
    _sStatusID = sStatusID;
    _aSampleImages = aSampleImages;
    _sStatus = sStatus;
}

  DataAvailableSamples.fromJson(dynamic json) {
    _scheduleId = json['schedule_id'];
    _scheduleDate = json['schedule_date'];
    _scheduleTime = json['schedule_time'];
    _iTestID = json['iTestID'];
    _sTestCode = json['sTestCode'];
    _sTestName = json['sTestName'];
    _sTestNo = json['sTestNo'];
    _iPatientID = json['iPatientID'];
    _sPatientNo = json['sPatientNo'];
    _sPatientName = json['sPatientName'];
    _iSampleID = json['iSampleID'];
    _iSampleInstanceID = json['iSampleInstanceID'];
    _iSampleRequestID = json['iSampleRequestID'];
    _iSampleNo = json['iSampleNo'];
    _sSampleLabel = json['sSampleLabel'];
    _sSampleLocation = json['sSampleLocation'];
    _dCollectionDatetime = json['dCollectionDatetime'];
    _sExternalAccessionNo = json['sExternalAccessionNo'];
    _sCollectionNote = json['sCollectionNote'];
    _sStatusID = json['sStatusID'];
    if (json['aSampleImages'] != null) {
      _aSampleImages = [];
      json['aSampleImages'].forEach((v) {
        _aSampleImages?.add(ASampleImages.fromJson(v));
      });
    }
    _sStatus = json['sStatus'];
  }
  String? _scheduleId;
  String? _scheduleDate;
  String? _scheduleTime;
  String? _iTestID;
  String? _sTestCode;
  String? _sTestName;
  String? _sTestNo;
  String? _iPatientID;
  String? _sPatientNo;
  String? _sPatientName;
  String? _iSampleID;
  String? _iSampleInstanceID;
  String? _iSampleRequestID;
  String? _iSampleNo;
  String? _sSampleLabel;
  String? _sSampleLocation;
  String? _dCollectionDatetime;
  String? _sExternalAccessionNo;
  String? _sCollectionNote;
  String? _sStatusID;
  List<ASampleImages>? _aSampleImages;
  String? _sStatus;
  DataAvailableSamples copyWith({  String? scheduleId,
  String? scheduleDate,
  String? scheduleTime,
  String? iTestID,
  String? sTestCode,
  String? sTestName,
  String? sTestNo,
  String? iPatientID,
  String? sPatientNo,
  String? sPatientName,
  String? iSampleID,
  String? iSampleInstanceID,
  String? iSampleRequestID,
  String? iSampleNo,
  String? sSampleLabel,
  String? sSampleLocation,
  String? dCollectionDatetime,
  String? sExternalAccessionNo,
  String? sCollectionNote,
  String? sStatusID,
  List<ASampleImages>? aSampleImages,
  String? sStatus,
}) => DataAvailableSamples(  scheduleId: scheduleId ?? _scheduleId,
  scheduleDate: scheduleDate ?? _scheduleDate,
  scheduleTime: scheduleTime ?? _scheduleTime,
  iTestID: iTestID ?? _iTestID,
  sTestCode: sTestCode ?? _sTestCode,
  sTestName: sTestName ?? _sTestName,
  sTestNo: sTestNo ?? _sTestNo,
  iPatientID: iPatientID ?? _iPatientID,
  sPatientNo: sPatientNo ?? _sPatientNo,
  sPatientName: sPatientName ?? _sPatientName,
  iSampleID: iSampleID ?? _iSampleID,
  iSampleInstanceID: iSampleInstanceID ?? _iSampleInstanceID,
  iSampleRequestID: iSampleRequestID ?? _iSampleRequestID,
  iSampleNo: iSampleNo ?? _iSampleNo,
  sSampleLabel: sSampleLabel ?? _sSampleLabel,
  sSampleLocation: sSampleLocation ?? _sSampleLocation,
  dCollectionDatetime: dCollectionDatetime ?? _dCollectionDatetime,
  sExternalAccessionNo: sExternalAccessionNo ?? _sExternalAccessionNo,
  sCollectionNote: sCollectionNote ?? _sCollectionNote,
  sStatusID: sStatusID ?? _sStatusID,
  aSampleImages: aSampleImages ?? _aSampleImages,
  sStatus: sStatus ?? _sStatus,
);
  String? get scheduleId => _scheduleId;
  String? get scheduleDate => _scheduleDate;
  String? get scheduleTime => _scheduleTime;
  String? get iTestID => _iTestID;
  String? get sTestCode => _sTestCode;
  String? get sTestName => _sTestName;
  String? get sTestNo => _sTestNo;
  String? get iPatientID => _iPatientID;
  String? get sPatientNo => _sPatientNo;
  String? get sPatientName => _sPatientName;
  String? get iSampleID => _iSampleID;
  String? get iSampleInstanceID => _iSampleInstanceID;
  String? get iSampleRequestID => _iSampleRequestID;
  String? get iSampleNo => _iSampleNo;
  String? get sSampleLabel => _sSampleLabel;
  String? get sSampleLocation => _sSampleLocation;
  String? get dCollectionDatetime => _dCollectionDatetime;
  String? get sExternalAccessionNo => _sExternalAccessionNo;
  String? get sCollectionNote => _sCollectionNote;
  String? get sStatusID => _sStatusID;
  List<ASampleImages>? get aSampleImages => _aSampleImages;
  String? get sStatus => _sStatus;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['schedule_id'] = _scheduleId;
    map['schedule_date'] = _scheduleDate;
    map['schedule_time'] = _scheduleTime;
    map['iTestID'] = _iTestID;
    map['sTestCode'] = _sTestCode;
    map['sTestName'] = _sTestName;
    map['sTestNo'] = _sTestNo;
    map['iPatientID'] = _iPatientID;
    map['sPatientNo'] = _sPatientNo;
    map['sPatientName'] = _sPatientName;
    map['iSampleID'] = _iSampleID;
    map['iSampleInstanceID'] = _iSampleInstanceID;
    map['iSampleRequestID'] = _iSampleRequestID;
    map['iSampleNo'] = _iSampleNo;
    map['sSampleLabel'] = _sSampleLabel;
    map['sSampleLocation'] = _sSampleLocation;
    map['dCollectionDatetime'] = _dCollectionDatetime;
    map['sExternalAccessionNo'] = _sExternalAccessionNo;
    map['sCollectionNote'] = _sCollectionNote;
    map['sStatusID'] = _sStatusID;
    if (_aSampleImages != null) {
      map['aSampleImages'] = _aSampleImages?.map((v) => v.toJson()).toList();
    }
    map['sStatus'] = _sStatus;
    return map;
  }

}

/// sFileName : "REAL_SAMPLE_IMG_dfef003dfcb24c8775f68c9540f6f052.jpg"
/// url : "https://testpro360.medixcel.in/viewFile.php?token=eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJtb2R1bGUiOiJFSFIiLCJzUGF0aCI6ImF0dGFjaG1lbnRzXC8yMzZfMjZfU0FNUExFX0lNR18yMzEwMjAyNDA0MTc1OV81NTYzNy5qcGciLCJmaWxlTmFtZSI6IlJFQUxfU0FNUExFX0lNR19kZmVmMDAzZGZjYjI0Yzg3NzVmNjhjOTU0MGY2ZjA1Mi5qcGciLCJpYXQiOjE3Mjk2ODU4MTYsIm5iZiI6MTcyOTY4NTgxNiwiZXhwIjoxNzI5Njg3NjE2fQ.glwZvg8_2fc1E99PRnHKGQzLkgjEFWA_zaSlxH73AVU&sOriginalFileName=REAL_SAMPLE_IMG_dfef003dfcb24c8775f68c9540f6f052.jpg"

class ASampleImages {
  ASampleImages({
      String? sFileName, 
      String? url,}){
    _sFileName = sFileName;
    _url = url;
}

  ASampleImages.fromJson(dynamic json) {
    _sFileName = json['sFileName'];
    _url = json['url'];
  }
  String? _sFileName;
  String? _url;
ASampleImages copyWith({  String? sFileName,
  String? url,
}) => ASampleImages(  sFileName: sFileName ?? _sFileName,
  url: url ?? _url,
);
  String? get sFileName => _sFileName;
  String? get url => _url;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sFileName'] = _sFileName;
    map['url'] = _url;
    return map;
  }

}