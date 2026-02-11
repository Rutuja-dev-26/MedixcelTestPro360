/// success : true
/// release_date : "2024-11-25"
/// version_notes : "<h1>Critical update: bug fixes and improvements.</h1><ul><li>Fixed bugs and improved API responses,</li><li>Added functionalities</li></ul>"
/// released : true

class UpdateApp {
  UpdateApp({
      bool? success, 
      String? releaseDate, 
      String? versionNotes, 
      bool? released,}){
    _success = success;
    _releaseDate = releaseDate;
    _versionNotes = versionNotes;
    _released = released;
}

  UpdateApp.fromJson(dynamic json) {
    _success = json['success'];
    _releaseDate = json['release_date'];
    _versionNotes = json['version_notes'];
    _released = json['released'];
  }
  bool? _success;
  String? _releaseDate;
  String? _versionNotes;
  bool? _released;
UpdateApp copyWith({  bool? success,
  String? releaseDate,
  String? versionNotes,
  bool? released,
}) => UpdateApp(  success: success ?? _success,
  releaseDate: releaseDate ?? _releaseDate,
  versionNotes: versionNotes ?? _versionNotes,
  released: released ?? _released,
);
  bool? get success => _success;
  String? get releaseDate => _releaseDate;
  String? get versionNotes => _versionNotes;
  bool? get released => _released;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['release_date'] = _releaseDate;
    map['version_notes'] = _versionNotes;
    map['released'] = _released;
    return map;
  }

}