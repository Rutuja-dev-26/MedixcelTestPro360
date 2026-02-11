/// token : "eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiJyb2hpdDkwOTAxMUBhYmRtIiwiZ2VuZGVyIjoiTSIsInR5cCI6IlRyYW5zYWN0aW9uIiwiaGVhbHRoSWROdW1iZXIiOm51bGwsImFiaGFBZGRyZXNzIjoicm9oaXQ5MDkwMTFAYWJkbSIsIm1vbnRoT2ZCaXJ0aCI6IjciLCJzdGF0ZU5hbWUiOiIiLCJkYXlPZkJpcnRoIjoiMjYiLCJwaHJNb2JpbGUiOiI5NzAyNzEzMDU3IiwiZXhwIjoxNzM1MTkzNzE1LCJpYXQiOjE3MzUxOTE5MTUsInBockFkZHJlc3MiOiJyb2hpdDkwOTAxMUBhYmRtIiwiZW1haWwiOiJjaGF2YW5yb2hpdDE5OTNAZ21haWwuY29tIiwibG9naW5TdWJqZWN0IjoiTU9CSUxFX0xPR0lOIiwieWVhck9mQmlydGgiOiIxOTkzIiwiaXNLeWNWZXJpZmllZCI6IlBFTkRJTkciLCJwaW5jb2RlIjoiOTQ5NDY0IiwiY2xpZW50SWQiOiJQbFVTOTFfTUVESVhDRUxfMDAxIiwicmVxdWVzdGVySWQiOiJQSFItV0VCIiwiZGlzdHJpY3ROYW1lIjoiIiwibW9iaWxlIjoiOTcwMjcxMzA1NyIsImZ1bGxOYW1lIjoiUm9oaXQgbmZqZmhqZGpmIGpmamYiLCJhZGRyZXNzTGluZSI6ImhzaHNoIiwic3lzdGVtIjoiQUJIQS1BIiwidHhuSWQiOiJmOGYyZTcwYy1lYzEzLTQzMWMtOTdmNi0zMDM0ZGFhOTkxNmIifQ.3o7O7AiPgT2Eo71c40q0zcLRnU3VpcS2b90N0pDiMMLzhRHT6cX8Eoge3Jy8C9o9ELad01rVlWy6MIAdhwPjlBPixIzkeKAgUWNjmeAudA7UWQ1iIb2TH0AeZnBI6AkdPNvu3NQiW6eQFHWiyaoN8Wsb2-0j7_OWGHGYSuveXn6Tfn00Tw5gE5tUxx098uoI01EaTcx-OAJsGg9bOK64djLKH4BZBGIcGsl7yECI6dnT3oCaySCId8FLqLbuilfYJ3WkjvizI28R-37sWWzOYS-QA9CCplrzCzYz-uxpWIWla8XxWYXsclXabCddXpVTUafvEL0ig8ToKC15i5OCfA"
/// expiresIn : 1800
/// refreshToken : "eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiJyb2hpdDkwOTAxMUBhYmRtIiwiY2xpZW50SWQiOiJQbFVTOTFfTUVESVhDRUxfMDAxIiwic3lzdGVtIjoiQUJIQS1BIiwidHlwIjoiUmVmcmVzaCIsImV4cCI6MTczNjQ4NzkxNiwiaWF0IjoxNzM1MTkxOTE2LCJsb2dpblN1YmplY3QiOiJNT0JJTEVfTE9HSU4ifQ.0SiIh5F1Ed84F8VIijsLMKBpGZpThgFxU5-cztGeWiCr0_zB5XDTNQMbiKqSEhQmWqbcJzeSn35qkSm-VH1l1q2ybnYH-nwUMjh7kT7xGmEvkbiO6Zy76HYIkwy-J0xkkwlyHOHxtGG7g2y6sKSyeeu5Bfs6E5S8-Jvsun7nfYAAwr893FQuh0AbInIv4EGJrDnhSRGKL9adahzE_xB3FrqHHJd3KsKHNOqigW9TqvT4cEn8DhS-4YCAZcKxqvo4f-TTcg9ShVFvhLlILW3mf2YatfYMatK51oNN7r_EtdnY2qIQew_pjaXhvhxZq64XGjJTZXStYqS7ToM8n-BpwQ"
/// refreshExpiresIn : 1296000
/// switchProfileEnabled : true
/// status_code : 200
/// request-id : "10a5cbc8-32c0-4d7c-9883-22a19880c454"

class ProfileVerifyMobileResponse {
  ProfileVerifyMobileResponse({
      String? token, 
      num? expiresIn, 
      String? refreshToken, 
      num? refreshExpiresIn, 
      bool? switchProfileEnabled, 
      num? statusCode, 
      String? requestid,}){
    _token = token;
    _expiresIn = expiresIn;
    _refreshToken = refreshToken;
    _refreshExpiresIn = refreshExpiresIn;
    _switchProfileEnabled = switchProfileEnabled;
    _statusCode = statusCode;
    _requestid = requestid;
}

  ProfileVerifyMobileResponse.fromJson(dynamic json) {
    _token = json['token'];
    _expiresIn = json['expiresIn'];
    _refreshToken = json['refreshToken'];
    _refreshExpiresIn = json['refreshExpiresIn'];
    _switchProfileEnabled = json['switchProfileEnabled'];
    _statusCode = json['status_code'];
    _requestid = json['request-id'];
  }
  String? _token;
  num? _expiresIn;
  String? _refreshToken;
  num? _refreshExpiresIn;
  bool? _switchProfileEnabled;
  num? _statusCode;
  String? _requestid;
ProfileVerifyMobileResponse copyWith({  String? token,
  num? expiresIn,
  String? refreshToken,
  num? refreshExpiresIn,
  bool? switchProfileEnabled,
  num? statusCode,
  String? requestid,
}) => ProfileVerifyMobileResponse(  token: token ?? _token,
  expiresIn: expiresIn ?? _expiresIn,
  refreshToken: refreshToken ?? _refreshToken,
  refreshExpiresIn: refreshExpiresIn ?? _refreshExpiresIn,
  switchProfileEnabled: switchProfileEnabled ?? _switchProfileEnabled,
  statusCode: statusCode ?? _statusCode,
  requestid: requestid ?? _requestid,
);
  String? get token => _token;
  num? get expiresIn => _expiresIn;
  String? get refreshToken => _refreshToken;
  num? get refreshExpiresIn => _refreshExpiresIn;
  bool? get switchProfileEnabled => _switchProfileEnabled;
  num? get statusCode => _statusCode;
  String? get requestid => _requestid;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['token'] = _token;
    map['expiresIn'] = _expiresIn;
    map['refreshToken'] = _refreshToken;
    map['refreshExpiresIn'] = _refreshExpiresIn;
    map['switchProfileEnabled'] = _switchProfileEnabled;
    map['status_code'] = _statusCode;
    map['request-id'] = _requestid;
    return map;
  }

}