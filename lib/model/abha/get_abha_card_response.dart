/// content : "iVBORw0KGgoAAAANSUhEUgAABXgAAAMgCAYAAACZBgqXAAAAIGNIUk0AAHomAACAhAAA+gAAAIDoAAB1MAAA6mAAADqYAAAXcJy6UTwAAAAEZ0FNQQAAsY58+1GTAAAAAXNSR0IArs4c6QAAAAZiS0dEAP8A/wD/oL2nkwAAAAlwSFlzAAA9hAAAPYQB1ayvdAAAIABJREFUeNrsnQdcFFfXxh/pHQRBBMSOqNiwN"
/// format : "image/png"
/// status_code : 200

class GetAbhaCardResponse {
  GetAbhaCardResponse({
      String? content, 
      String? format, 
      num? statusCode,}){
    _content = content;
    _format = format;
    _statusCode = statusCode;
}

  GetAbhaCardResponse.fromJson(dynamic json) {
    _content = json['content'];
    _format = json['format'];
    _statusCode = json['status_code'];
  }
  String? _content;
  String? _format;
  num? _statusCode;
  GetAbhaCardResponse copyWith({  String? content,
  String? format,
  num? statusCode,
}) => GetAbhaCardResponse(  content: content ?? _content,
  format: format ?? _format,
  statusCode: statusCode ?? _statusCode,
);
  String? get content => _content;
  String? get format => _format;
  num? get statusCode => _statusCode;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['content'] = _content;
    map['format'] = _format;
    map['status_code'] = _statusCode;
    return map;
  }

}