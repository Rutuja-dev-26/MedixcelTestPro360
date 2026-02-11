/// iUserType : "5"
/// sUserType : "Receptionist"
/// bottombarMenu : [{"menuid":1,"menuName":"Add Patient","iconUrl":"https://img.icons8.com/search"},{"menuid":2,"menuName":"My Profile","iconUrl":"https://img.icons8.com/search"},{"menuid":3,"menuName":"Contact Helpdesk","iconUrl":"https://img.icons8.com/search"},{"menuid":4,"menuName":"Create & Link ABHA","iconUrl":"https://img.icons8.com/search"},{"menuid":5,"menuName":"About","iconUrl":"https://img.icons8.com/search"},{"menuid":6,"menuName":"Reports","iconUrl":"https://img.icons8.com/search"},{"menuid":7,"menuName":"Logout","iconUrl":"https://img.icons8.com/search"}]

class DynamicMenu {
  DynamicMenu({
      String? iUserType, 
      String? sUserType, 
      List<BottombarMenu>? bottombarMenu,}){
    _iUserType = iUserType;
    _sUserType = sUserType;
    _bottombarMenu = bottombarMenu;
}

  DynamicMenu.fromJson(dynamic json) {
    _iUserType = json['iUserType'];
    _sUserType = json['sUserType'];
    if (json['bottombarMenu'] != null) {
      _bottombarMenu = [];
      json['bottombarMenu'].forEach((v) {
        _bottombarMenu?.add(BottombarMenu.fromJson(v));
      });
    }
  }
  String? _iUserType;
  String? _sUserType;
  List<BottombarMenu>? _bottombarMenu;
DynamicMenu copyWith({  String? iUserType,
  String? sUserType,
  List<BottombarMenu>? bottombarMenu,
}) => DynamicMenu(  iUserType: iUserType ?? _iUserType,
  sUserType: sUserType ?? _sUserType,
  bottombarMenu: bottombarMenu ?? _bottombarMenu,
);
  String? get iUserType => _iUserType;
  String? get sUserType => _sUserType;
  List<BottombarMenu>? get bottombarMenu => _bottombarMenu;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iUserType'] = _iUserType;
    map['sUserType'] = _sUserType;
    if (_bottombarMenu != null) {
      map['bottombarMenu'] = _bottombarMenu?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// menuid : 1
/// menuName : "Add Patient"
/// iconUrl : "https://img.icons8.com/search"

class BottombarMenu {
  BottombarMenu({
      num? menuid, 
      String? menuName, 
      String? iconUrl,}){
    _menuid = menuid;
    _menuName = menuName;
    _iconUrl = iconUrl;
}

  BottombarMenu.fromJson(dynamic json) {
    _menuid = json['menuid'];
    _menuName = json['menuName'];
    _iconUrl = json['iconUrl'];
  }
  num? _menuid;
  String? _menuName;
  String? _iconUrl;
BottombarMenu copyWith({  num? menuid,
  String? menuName,
  String? iconUrl,
}) => BottombarMenu(  menuid: menuid ?? _menuid,
  menuName: menuName ?? _menuName,
  iconUrl: iconUrl ?? _iconUrl,
);
  num? get menuid => _menuid;
  String? get menuName => _menuName;
  String? get iconUrl => _iconUrl;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['menuid'] = _menuid;
    map['menuName'] = _menuName;
    map['iconUrl'] = _iconUrl;
    return map;
  }

}