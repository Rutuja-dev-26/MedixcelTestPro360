/// phrAddress : "rohit_1993c@abdm"
/// token : "Bearer eyJhbGciOiJSUzUxMiJ9.eyJpc0t5Y1ZlcmlmaWVkIjoiUEVORElORyIsInN1YiI6InJvaGl0XzE5OTNjQGFiZG0iLCJwaW5jb2RlIjoiNDEwMjE4IiwiY2xpZW50SWQiOiJQbFVTOTFfTUVESVhDRUxfMDAxIiwicmVxdWVzdGVySWQiOiJQSFItV0VCIiwiZ2VuZGVyIjoiTSIsImRpc3RyaWN0TmFtZSI6IiIsIm1vYmlsZSI6Ijk3MDI3MTMwNTciLCJmdWxsTmFtZSI6IlJvaGl0IENoYXZhbiIsInR5cCI6IlRyYW5zYWN0aW9uIiwiYWRkcmVzc0xpbmUiOiJUaGFuZSwgTXVtYmFpIiwiaGVhbHRoSWROdW1iZXIiOm51bGwsImFiaGFBZGRyZXNzIjoicm9oaXRfMTk5M2NAYWJkbSIsIm1vbnRoT2ZCaXJ0aCI6IjciLCJzeXN0ZW0iOiJBQkhBLUEiLCJzdGF0ZU5hbWUiOiIiLCJkYXlPZkJpcnRoIjoiMjYiLCJwaHJNb2JpbGUiOiI5NzAyNzEzMDU3IiwiZXhwIjoxNzI4OTc5OTU2LCJpYXQiOjE3Mjg5NzgxNTYsInBockFkZHJlc3MiOiJyb2hpdF8xOTkzY0BhYmRtIiwiZW1haWwiOiJjaGF2YW5yb2hpdDE5OUBnbWFpbC5jb20iLCJ5ZWFyT2ZCaXJ0aCI6IjE5OTMiLCJ0eG5JZCI6ImM4YThmZTExLTI0MjItNGRkYy1iYzdjLWM3OGMwMzgzN2NlMCJ9.nvSbWgG-pkHYvhpj3IK6b6oAUtn7UsDVnw275yWFZao7Glw12BAOgwG6WKVx9k229YaiOLePtatVzNaw8GsaAYdyGyX6k25t8xzsDdwKtRt0eZIyI81Q2F1ujICdQRkkEhT_OQOIwZCjnKXkzvOyZbns5zLH_vHDt4ERr3ZCYtmtBo2Rzk-QZQ2yffIBdj9yKebY5hoGqEN-YXZY8YNKpwZLLh3BO7M1k6TrRfwKzGrsjJLS_e9Nzj_lVGf7-w1BXVyBR1UNAicwkx65hfpisOX_A62AefPbyDtC07-2VikeFen_ZVVX3R1dPtDd142OU2vo_slH-K0wfOxnMddPFA"
/// expiresIn : "1800"
/// refreshToken : "Bearer eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiJyb2hpdF8xOTkzY0BhYmRtIiwiY2xpZW50SWQiOiJQbFVTOTFfTUVESVhDRUxfMDAxIiwic3lzdGVtIjoiQUJIQS1BRERSRVNTLU4iLCJ0eXAiOiJSZWZyZXNoIiwiZXhwIjoxNzMwMjc0MTU2LCJpYXQiOjE3Mjg5NzgxNTZ9.LeVAwJf9yOAglWxWooeMbnWVTTdAl4XN89dZpxLEs54Vcm-O-cNfYY_jcxGeAwsHwwvT53-lfPOTm9JFzV9RnSHT00a6TgqaJcl1uZhDAjIuYTSytpWjyJW64AuOpve4t00HojgbXYCBRNNem2aK9gYweFL7X4jPAY4XaHBqoWpV1GQ_dD6HivTYEaL1jqW8lbxlu4dOOScetCRRYRvI8x3vI6Hih_xUatRQMseclfEd5jFnlanRhCE53n5wNlFpQS6lYucs_ziIc-DkSkq14Tn4bGWWlvX2gYdccMSjebQJNG3_LdGhc1C3f2CbEKFdVD6sbkjuf2bmIv8ZZO8Yww"
/// refreshExpiresIn : "1296000"
/// status_code : 200

class CreateAbhaResposne {
  CreateAbhaResposne({
      String? phrAddress, 
      String? token, 
      String? expiresIn, 
      String? refreshToken, 
      String? refreshExpiresIn, 
      num? statusCode,}){
    _phrAddress = phrAddress;
    _token = token;
    _expiresIn = expiresIn;
    _refreshToken = refreshToken;
    _refreshExpiresIn = refreshExpiresIn;
    _statusCode = statusCode;
}

  CreateAbhaResposne.fromJson(dynamic json) {
    _phrAddress = json['phrAddress'];
    _token = json['token'];
    _expiresIn = json['expiresIn'];
    _refreshToken = json['refreshToken'];
    _refreshExpiresIn = json['refreshExpiresIn'];
    _statusCode = json['status_code'];
  }
  String? _phrAddress;
  String? _token;
  String? _expiresIn;
  String? _refreshToken;
  String? _refreshExpiresIn;
  num? _statusCode;
CreateAbhaResposne copyWith({  String? phrAddress,
  String? token,
  String? expiresIn,
  String? refreshToken,
  String? refreshExpiresIn,
  num? statusCode,
}) => CreateAbhaResposne(  phrAddress: phrAddress ?? _phrAddress,
  token: token ?? _token,
  expiresIn: expiresIn ?? _expiresIn,
  refreshToken: refreshToken ?? _refreshToken,
  refreshExpiresIn: refreshExpiresIn ?? _refreshExpiresIn,
  statusCode: statusCode ?? _statusCode,
);
  String? get phrAddress => _phrAddress;
  String? get token => _token;
  String? get expiresIn => _expiresIn;
  String? get refreshToken => _refreshToken;
  String? get refreshExpiresIn => _refreshExpiresIn;
  num? get statusCode => _statusCode;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['phrAddress'] = _phrAddress;
    map['token'] = _token;
    map['expiresIn'] = _expiresIn;
    map['refreshToken'] = _refreshToken;
    map['refreshExpiresIn'] = _refreshExpiresIn;
    map['status_code'] = _statusCode;
    return map;
  }

}