/// challenge_txn_id : "dd84f071-a2f2-4c00-baa5-1fa64c22a959"
/// challenge_type : "MOBILEOTP"
/// challenge_message : "OTP Sent"
/// challenge_expires_in : 120

class LoginOtp {
  LoginOtp({
      String? challengeTxnId, 
      String? challengeType, 
      String? challengeMessage, 
      num? challengeExpiresIn,}){
    _challengeTxnId = challengeTxnId;
    _challengeType = challengeType;
    _challengeMessage = challengeMessage;
    _challengeExpiresIn = challengeExpiresIn;
}

  LoginOtp.fromJson(dynamic json) {
    _challengeTxnId = json['challenge_txn_id'];
    _challengeType = json['challenge_type'];
    _challengeMessage = json['challenge_message'];
    _challengeExpiresIn = json['challenge_expires_in'];
  }
  String? _challengeTxnId;
  String? _challengeType;
  String? _challengeMessage;
  num? _challengeExpiresIn;
LoginOtp copyWith({  String? challengeTxnId,
  String? challengeType,
  String? challengeMessage,
  num? challengeExpiresIn,
}) => LoginOtp(  challengeTxnId: challengeTxnId ?? _challengeTxnId,
  challengeType: challengeType ?? _challengeType,
  challengeMessage: challengeMessage ?? _challengeMessage,
  challengeExpiresIn: challengeExpiresIn ?? _challengeExpiresIn,
);
  String? get challengeTxnId => _challengeTxnId;
  String? get challengeType => _challengeType;
  String? get challengeMessage => _challengeMessage;
  num? get challengeExpiresIn => _challengeExpiresIn;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['challenge_txn_id'] = _challengeTxnId;
    map['challenge_type'] = _challengeType;
    map['challenge_message'] = _challengeMessage;
    map['challenge_expires_in'] = _challengeExpiresIn;
    return map;
  }

}