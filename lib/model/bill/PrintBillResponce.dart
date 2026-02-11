/// success : true
/// iBillID : "30728"
/// print_bill_file : "https://testpro360.medixcel.in/viewFile.php?token=eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJtb2R1bGUiOiJFSFIiLCJzUGF0aCI6InBkZlwvYmlsbF9wZGZcL1AxMDAwMTAyOV9DQi0zMDcyOF85MjUyNTFkOTllZWZlN2EwMjRjZjU4Mjk4OWM0NzQ1OC5wZGYiLCJmaWxlTmFtZSI6IlAxMDAwMTAyOV9DQi0zMDcyOF85MjUyNTFkOTllZWZlN2EwMjRjZjU4Mjk4OWM0NzQ1OC5wZGYiLCJpYXQiOjE3NTM4NjYxMDUsIm5iZiI6MTc1Mzg2NjEwNSwiZXhwIjoxNzUzODY2NDA1fQ.pIb1CyS6A4wsDf8zYOcLrdsgQjgFeBubhjhw5r0c4p8&sOriginalFileName=P10001029_CB-30728_925251d99eefe7a024cf582989c47458.pdf"

class PrintBillResponce {
  PrintBillResponce({
      bool? success, 
      String? iBillID, 
      String? printBillFile,}){
    _success = success;
    _iBillID = iBillID;
    _printBillFile = printBillFile;
}

  PrintBillResponce.fromJson(dynamic json) {
    _success = json['success'];
    _iBillID = json['iBillID'];
    _printBillFile = json['print_bill_file'];
  }
  bool? _success;
  String? _iBillID;
  String? _printBillFile;
PrintBillResponce copyWith({  bool? success,
  String? iBillID,
  String? printBillFile,
}) => PrintBillResponce(  success: success ?? _success,
  iBillID: iBillID ?? _iBillID,
  printBillFile: printBillFile ?? _printBillFile,
);
  bool? get success => _success;
  String? get iBillID => _iBillID;
  String? get printBillFile => _printBillFile;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['iBillID'] = _iBillID;
    map['print_bill_file'] = _printBillFile;
    return map;
  }

}