/// patients : {"new":4,"old":109}
/// workorder : {"new":4,"referred":2,"updated":4}
/// tests : {"new":9,"completed":4,"delayed":3}
/// samples : {"collected":9,"rejected":0,"accession":2,"in_machine":0}
/// users : {"total":12,"active":1}
/// billed : {"total":15950,"paid":6420,"pending":9530}
/// machine : {"total":0,"active":0,"not_working":0}
/// common_tests : ["Lipid profile","Blood culture (aerobic)","Liver function test","CBC0001","Malaria (Slide test) "]

class LabTechnicianDetails {

  LabTechnicianDetails({
    Patients? patients,
    Workorder? workorder,
    Tests? tests,
    Samples? samples,
    Users? users,
    Billed? billed,
    Profiles? profiles,
    Machine? machine,
    List<String>? commonTests,}){
    _patients = patients;
    _workorder = workorder;
    _tests = tests;
    _samples = samples;
    _users = users;
    _billed = billed;
    _profiles=profiles;
    _machine = machine;
    _commonTests = commonTests;
  }

  LabTechnicianDetails.fromJson(dynamic json) {
    _patients = json['patients'] != null ? Patients.fromJson(json['patients']) : null;
    _workorder = json['workorder'] != null ? Workorder.fromJson(json['workorder']) : null;
    _tests = json['tests'] != null ? Tests.fromJson(json['tests']) : null;
    _samples = json['samples'] != null ? Samples.fromJson(json['samples']) : null;
    _users = json['users'] != null ? Users.fromJson(json['users']) : null;
    _billed = json['billed'] != null ? Billed.fromJson(json['billed']) : null;
    _machine = json['machine'] != null ? Machine.fromJson(json['machine']) : null;
    _profiles = json['profiles'] != null ? Profiles.fromJson(json['profiles']) : null;
    _commonTests = json['common_tests'] != null ? json['common_tests'].cast<String>() : [];
  }
  Patients? _patients;
  Workorder? _workorder;
  Tests? _tests;
  Samples? _samples;
  Users? _users;
  Billed? _billed;
  Machine? _machine;
  Profiles? _profiles;
  List<String>? _commonTests;
  LabTechnicianDetails copyWith({  Patients? patients,
    Workorder? workorder,
    Tests? tests,
    Samples? samples,
    Users? users,
    Billed? billed,
    Machine? machine,
    Profiles? profiles,
    List<String>? commonTests,
  }) => LabTechnicianDetails(  patients: patients ?? _patients,
    workorder: workorder ?? _workorder,
    tests: tests ?? _tests,
    samples: samples ?? _samples,
    users: users ?? _users,
    billed: billed ?? _billed,
    machine: machine ?? _machine,
    profiles: profiles ?? _profiles,
    commonTests: commonTests ?? _commonTests,
  );
  Patients? get patients => _patients;
  Workorder? get workorder => _workorder;
  Tests? get tests => _tests;
  Samples? get samples => _samples;
  Users? get users => _users;
  Billed? get billed => _billed;
  Machine? get machine => _machine;
  Profiles? get profiles => _profiles;
  List<String>? get commonTests => _commonTests;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_patients != null) {
      map['patients'] = _patients?.toJson();
    }
    if (_workorder != null) {
      map['workorder'] = _workorder?.toJson();
    }
    if (_tests != null) {
      map['tests'] = _tests?.toJson();
    }
    if (_samples != null) {
      map['samples'] = _samples?.toJson();
    }
    if (_users != null) {
      map['users'] = _users?.toJson();
    }
    if (_billed != null) {
      map['billed'] = _billed?.toJson();
    }
    if (_machine != null) {
      map['machine'] = _machine?.toJson();
    }
    if (_profiles != null) {
      map['profiles'] = _profiles?.toJson();
    }
    map['common_tests'] = _commonTests;
    return map;
  }

}

/// total : 0
/// active : 0
/// not_working : 0

class Machine {
  Machine({
    num? total,
    num? active,
    num? notWorking,}){
    _total = total;
    _active = active;
    _notWorking = notWorking;
  }

  Machine.fromJson(dynamic json) {
    _total = json['total'];
    _active = json['active'];
    _notWorking = json['not_working'];
  }
  num? _total;
  num? _active;
  num? _notWorking;
  Machine copyWith({  num? total,
    num? active,
    num? notWorking,
  }) => Machine(  total: total ?? _total,
    active: active ?? _active,
    notWorking: notWorking ?? _notWorking,
  );
  num? get total => _total;
  num? get active => _active;
  num? get notWorking => _notWorking;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['total'] = _total;
    map['active'] = _active;
    map['not_working'] = _notWorking;
    return map;
  }

}

/// total : 15950
/// paid : 6420
/// pending : 9530

class Billed {
  Billed({
    num? total,
    num? paid,
    num? pending,}){
    _total = total;
    _paid = paid;
    _pending = pending;
  }

  Billed.fromJson(dynamic json) {
    _total = json['total'];
    _paid = json['paid'];
    _pending = json['pending'];
  }
  num? _total;
  num? _paid;
  num? _pending;
  Billed copyWith({  num? total,
    num? paid,
    num? pending,
  }) => Billed(  total: total ?? _total,
    paid: paid ?? _paid,
    pending: pending ?? _pending,
  );
  num? get total => _total;
  num? get paid => _paid;
  num? get pending => _pending;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['total'] = _total;
    map['paid'] = _paid;
    map['pending'] = _pending;
    return map;
  }

}

/// total : 12
/// active : 1

class Users {
  Users({
    num? total,
    num? active,}){
    _total = total;
    _active = active;
  }

  Users.fromJson(dynamic json) {
    _total = json['total'];
    _active = json['active'];
  }
  num? _total;
  num? _active;
  Users copyWith({  num? total,
    num? active,
  }) => Users(  total: total ?? _total,
    active: active ?? _active,
  );
  num? get total => _total;
  num? get active => _active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['total'] = _total;
    map['active'] = _active;
    return map;
  }

}

/// collected : 9
/// rejected : 0
/// accession : 2
/// in_machine : 0

class Samples {
  Samples({
    num? collected,
    num? rejected,
    num? accession,
    num? iSamplesAssingedToCollect,
    num? iAvailableToAssign,
    num? inMachine,}){
    _collected = collected;
    _rejected = rejected;
    _accession = accession;
    _iSamplesAssingedToCollect=iSamplesAssingedToCollect;
    _inMachine = inMachine;
    _iAvailableToAssign = iAvailableToAssign;
  }

  Samples.fromJson(dynamic json) {
    _collected = json['collected'];
    _rejected = json['rejected'];
    _accession = json['accession'];
    _iSamplesAssingedToCollect=json['iSamplesAssingedToCollect'];
    _inMachine = json['in_machine'];
    _iAvailableToAssign = json['iAvailableToAssign'];
  }
  num? _collected;
  num? _rejected;
  num? _accession;
  num? _iSamplesAssingedToCollect;
  num? _inMachine;
  num? _iAvailableToAssign;
  Samples copyWith({  num? collected,
    num? rejected,
    num? accession,
    num? iSamplesAssingedToCollect,
    num? inMachine,
    num? iAvailableToAssign,
  }) => Samples(  collected: collected ?? _collected,
    rejected: rejected ?? _rejected,
    accession: accession ?? _accession,
    iSamplesAssingedToCollect : iSamplesAssingedToCollect ?? _iSamplesAssingedToCollect,
    inMachine: inMachine ?? _inMachine,
    iAvailableToAssign: iAvailableToAssign ?? _iAvailableToAssign,
  );
  num? get collected => _collected;
  num? get rejected => _rejected;
  num? get accession => _accession;
  num? get iSamplesAssingedToCollect => _iSamplesAssingedToCollect;
  num? get inMachine => _inMachine;
  num? get iAvailableToAssign => _iAvailableToAssign;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['collected'] = _collected;
    map['rejected'] = _rejected;
    map['accession'] = _accession;
    map['iSamplesAssingedToCollect']=_iSamplesAssingedToCollect;
    map['in_machine'] = _inMachine;
    map['iAvailableToAssign'] = _iAvailableToAssign;
    return map;
  }

}

/// new : 9
/// completed : 4
/// delayed : 3
class Tests {
  Tests({
    num? newt,
    num? completed,
    num? delayed,
    num? iTestForLevel1,
    num? iTestForLevel2,
    num? iTestReportsCreated,
    num? iTestInProgess,
    num? iTestVerificationForSuperUser,
    num? iTestForReadyForVerification,}){
    _newt = newt;
    _completed = completed;
    _delayed = delayed;
    _iTestForLevel1 = iTestForLevel1;
    _iTestForLevel2 = iTestForLevel2;
    _iTestReportsCreated = iTestReportsCreated;
    _iTestInProgess = iTestInProgess;
    _iTestForReadyForVerification = iTestForReadyForVerification;
    _iTestVerificationForSuperUser = iTestVerificationForSuperUser;
  }

  Tests.fromJson(dynamic json) {
    _newt = json['new'];
    _completed = json['completed'];
    _delayed = json['delayed'];
    _iTestForLevel1 = json['iTestForLevel1'];
    _iTestForLevel2 = json['iTestForLevel2'];
    _iTestReportsCreated = json['iTestReportsCreated'];
    _iTestInProgess = json['iTestInProgess'];
    _iTestForReadyForVerification = json['iTestForReadyForVerification'];
    _iTestVerificationForSuperUser = json['iTestVerificationForSuperUser'];
  }
  num? _newt;
  num? _completed;
  num? _delayed;
  num? _iTestForLevel1;
  num? _iTestForLevel2;
  num? _iTestReportsCreated;
  num? _iTestInProgess;
  num? _iTestForReadyForVerification;
  num? _iTestVerificationForSuperUser;
  Tests copyWith({  num? newt,
    num? completed,
    num? delayed,
    num? iTestForLevel1,
    num? iTestForLevel2,
    num? iTestReportsCreated,
    num? iTestInProgess,
    num? iTestForReadyForVerification,
    num? iTestVerificationForSuperUser,
  }) => Tests(  newt: newt ?? _newt,
    completed: completed ?? _completed,
    delayed: delayed ?? _delayed,
    iTestForLevel1: iTestForLevel1 ?? _iTestForLevel1,
    iTestForLevel2: iTestForLevel2 ?? _iTestForLevel2,
    iTestReportsCreated: iTestReportsCreated ?? _iTestReportsCreated,
    iTestInProgess: iTestInProgess ?? _iTestInProgess,
    iTestForReadyForVerification: iTestForReadyForVerification ?? _iTestForReadyForVerification,
    iTestVerificationForSuperUser: iTestVerificationForSuperUser ?? _iTestVerificationForSuperUser,
  );
  num? get newt => _newt;
  num? get completed => _completed;
  num? get delayed => _delayed;
  num? get iTestForLevel1 => _iTestForLevel1;
  num? get iTestForLevel2 => _iTestForLevel2;
  num? get iTestReportsCreated => _iTestReportsCreated;
  num? get iTestInProgess => _iTestInProgess;
  num? get iTestForReadyForVerification => _iTestForReadyForVerification;
  num? get iTestVerificationForSuperUser => _iTestVerificationForSuperUser;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['new'] = _newt;
    map['completed'] = _completed;
    map['delayed'] = _delayed;
    map['iTestForLevel1'] = _iTestForLevel1;
    map['iTestForLevel2'] = _iTestForLevel2;
    map['iTestReportsCreated'] = _iTestReportsCreated;
    map['iTestInProgess'] = _iTestInProgess;
    map['iTestForReadyForVerification'] = _iTestForReadyForVerification;
    return map;
  }

}
/// new : 4
/// referred : 2
/// updated : 4

class Workorder {
  Workorder({
    num? neww,
    num? referred,
    num? updated,}){
    _new = neww;
    _referred = referred;
    _updated = updated;
  }

  Workorder.fromJson(dynamic json) {
    _new = json['new'];
    _referred = json['referred'];
    _updated = json['updated'];
  }
  num? _new;
  num? _referred;
  num? _updated;
  Workorder copyWith({  num? neww,
    num? referred,
    num? updated,
  }) => Workorder(  neww: neww ?? _new,
    referred: referred ?? _referred,
    updated: updated ?? _updated,
  );
  num? get neww => _new;
  num? get referred => _referred;
  num? get updated => _updated;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['new'] = _new;
    map['referred'] = _referred;
    map['updated'] = _updated;
    return map;
  }

}

/// new : 4
/// old : 109

class Patients {
  Patients({
    num? newp,
    num? old,}){
    _new = newp;
    _old = old;
  }

  Patients.fromJson(dynamic json) {
    _new = json['new'];
    _old = json['old'];
  }
  num? _new;
  num? _old;
  Patients copyWith({  num? newp,
    num? old,
  }) => Patients(  newp: newp ?? _new,
    old: old ?? _old,
  );
  num? get newp => _new;
  num? get old => _old;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['new'] = _new;
    map['old'] = _old;
    return map;
  }

}


/// new : 4


class Profiles {
  Profiles({
    String? newpr,
    }){
    _newpr = newpr;
  }

  Profiles.fromJson(dynamic json) {
    _newpr = json['new'];
  }
  String? _newpr;
  Profiles copyWith({  String? newpr,
  }) => Profiles(  newpr: newpr ?? _newpr,
  );
  String? get newpr => _newpr;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['new'] = _newpr;
    return map;
  }

}