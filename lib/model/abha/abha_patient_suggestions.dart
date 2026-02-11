/// patient_id : "209"
/// patient_no : "P10000113"
/// jic_patient_no : ""
/// loyalty_no : ""
/// title : ""
/// patient_name : "Amey Kumar Damle"
/// patient_fname : "Amey"
/// patient_mname : "Kumar"
/// patient_lname : "Damle"
/// address : "C/O Shrikant Damle shrijicoloni badeurla ward 14 Abhanpur Abhanpur"
/// city : ""
/// state : ""
/// country : ""
/// residential_status : ""
/// pincode : ""
/// phone : ""
/// mobile : "9926134428"
/// email : ""
/// additional_id : null
/// date_of_birth : "1991-05-06"
/// age : "33"
/// age_in_total_no_of_days : "12218"
/// age_captured_date : "2024-10-17"
/// gender : "Male"
/// blood_group : ""
/// medical_condition : ""
/// office_address : ""
/// office_city : ""
/// office_state : ""
/// office_country : ""
/// office_pincode : "0"
/// office_phone : ""
/// office_mobile : ""
/// office_email : ""
/// emergency_contact_name : ""
/// emergency_contact_no : ""
/// emergency_contact_relation : ""
/// primary_clinic_id : "1"
/// image_name : ""
/// uid : ""
/// mrn : ""
/// is_vip : "0"
/// vip_remarks : ""
/// profession : "330"
/// membership_type_id : "3"
/// corporate_plan_id : "0"
/// corporate_retail_id : "0"
/// family_code : ""
/// is_child : "0"
/// age_in_months : "0"
/// age_in_days : "0"
/// added_by : "16"
/// added_on : "2024-10-17 14:39:47"
/// isFrozen : "0"
/// status : "1"

class AbhaPatientSuggestions {
  AbhaPatientSuggestions({
      String? patientId, 
      String? patientNo, 
      String? jicPatientNo, 
      String? loyaltyNo, 
      String? title, 
      String? patientName, 
      String? patientFname, 
      String? patientMname, 
      String? patientLname, 
      String? address, 
      String? city, 
      String? state, 
      String? country, 
      String? residentialStatus, 
      String? pincode, 
      String? phone, 
      String? mobile, 
      String? email, 
      dynamic additionalId, 
      String? dateOfBirth, 
      String? age, 
      String? ageInTotalNoOfDays, 
      String? ageCapturedDate, 
      String? gender, 
      String? bloodGroup, 
      String? medicalCondition, 
      String? officeAddress, 
      String? officeCity, 
      String? officeState, 
      String? officeCountry, 
      String? officePincode, 
      String? officePhone, 
      String? officeMobile, 
      String? officeEmail, 
      String? emergencyContactName, 
      String? emergencyContactNo, 
      String? emergencyContactRelation, 
      String? primaryClinicId, 
      String? imageName, 
      String? uid, 
      String? mrn, 
      String? isVip, 
      String? vipRemarks, 
      String? profession, 
      String? membershipTypeId, 
      String? corporatePlanId, 
      String? corporateRetailId, 
      String? familyCode, 
      String? isChild, 
      String? ageInMonths, 
      String? ageInDays, 
      String? addedBy, 
      String? addedOn, 
      String? isFrozen, 
      String? status,}){
    _patientId = patientId;
    _patientNo = patientNo;
    _jicPatientNo = jicPatientNo;
    _loyaltyNo = loyaltyNo;
    _title = title;
    _patientName = patientName;
    _patientFname = patientFname;
    _patientMname = patientMname;
    _patientLname = patientLname;
    _address = address;
    _city = city;
    _state = state;
    _country = country;
    _residentialStatus = residentialStatus;
    _pincode = pincode;
    _phone = phone;
    _mobile = mobile;
    _email = email;
    _additionalId = additionalId;
    _dateOfBirth = dateOfBirth;
    _age = age;
    _ageInTotalNoOfDays = ageInTotalNoOfDays;
    _ageCapturedDate = ageCapturedDate;
    _gender = gender;
    _bloodGroup = bloodGroup;
    _medicalCondition = medicalCondition;
    _officeAddress = officeAddress;
    _officeCity = officeCity;
    _officeState = officeState;
    _officeCountry = officeCountry;
    _officePincode = officePincode;
    _officePhone = officePhone;
    _officeMobile = officeMobile;
    _officeEmail = officeEmail;
    _emergencyContactName = emergencyContactName;
    _emergencyContactNo = emergencyContactNo;
    _emergencyContactRelation = emergencyContactRelation;
    _primaryClinicId = primaryClinicId;
    _imageName = imageName;
    _uid = uid;
    _mrn = mrn;
    _isVip = isVip;
    _vipRemarks = vipRemarks;
    _profession = profession;
    _membershipTypeId = membershipTypeId;
    _corporatePlanId = corporatePlanId;
    _corporateRetailId = corporateRetailId;
    _familyCode = familyCode;
    _isChild = isChild;
    _ageInMonths = ageInMonths;
    _ageInDays = ageInDays;
    _addedBy = addedBy;
    _addedOn = addedOn;
    _isFrozen = isFrozen;
    _status = status;
}

  AbhaPatientSuggestions.fromJson(dynamic json) {
    _patientId = json['patient_id'];
    _patientNo = json['patient_no'];
    _jicPatientNo = json['jic_patient_no'];
    _loyaltyNo = json['loyalty_no'];
    _title = json['title'];
    _patientName = json['patient_name'];
    _patientFname = json['patient_fname'];
    _patientMname = json['patient_mname'];
    _patientLname = json['patient_lname'];
    _address = json['address'];
    _city = json['city'];
    _state = json['state'];
    _country = json['country'];
    _residentialStatus = json['residential_status'];
    _pincode = json['pincode'];
    _phone = json['phone'];
    _mobile = json['mobile'];
    _email = json['email'];
    _additionalId = json['additional_id'];
    _dateOfBirth = json['date_of_birth'];
    _age = json['age'];
    _ageInTotalNoOfDays = json['age_in_total_no_of_days'];
    _ageCapturedDate = json['age_captured_date'];
    _gender = json['gender'];
    _bloodGroup = json['blood_group'];
    _medicalCondition = json['medical_condition'];
    _officeAddress = json['office_address'];
    _officeCity = json['office_city'];
    _officeState = json['office_state'];
    _officeCountry = json['office_country'];
    _officePincode = json['office_pincode'];
    _officePhone = json['office_phone'];
    _officeMobile = json['office_mobile'];
    _officeEmail = json['office_email'];
    _emergencyContactName = json['emergency_contact_name'];
    _emergencyContactNo = json['emergency_contact_no'];
    _emergencyContactRelation = json['emergency_contact_relation'];
    _primaryClinicId = json['primary_clinic_id'];
    _imageName = json['image_name'];
    _uid = json['uid'];
    _mrn = json['mrn'];
    _isVip = json['is_vip'];
    _vipRemarks = json['vip_remarks'];
    _profession = json['profession'];
    _membershipTypeId = json['membership_type_id'];
    _corporatePlanId = json['corporate_plan_id'];
    _corporateRetailId = json['corporate_retail_id'];
    _familyCode = json['family_code'];
    _isChild = json['is_child'];
    _ageInMonths = json['age_in_months'];
    _ageInDays = json['age_in_days'];
    _addedBy = json['added_by'];
    _addedOn = json['added_on'];
    _isFrozen = json['isFrozen'];
    _status = json['status'];
  }
  String? _patientId;
  String? _patientNo;
  String? _jicPatientNo;
  String? _loyaltyNo;
  String? _title;
  String? _patientName;
  String? _patientFname;
  String? _patientMname;
  String? _patientLname;
  String? _address;
  String? _city;
  String? _state;
  String? _country;
  String? _residentialStatus;
  String? _pincode;
  String? _phone;
  String? _mobile;
  String? _email;
  dynamic _additionalId;
  String? _dateOfBirth;
  String? _age;
  String? _ageInTotalNoOfDays;
  String? _ageCapturedDate;
  String? _gender;
  String? _bloodGroup;
  String? _medicalCondition;
  String? _officeAddress;
  String? _officeCity;
  String? _officeState;
  String? _officeCountry;
  String? _officePincode;
  String? _officePhone;
  String? _officeMobile;
  String? _officeEmail;
  String? _emergencyContactName;
  String? _emergencyContactNo;
  String? _emergencyContactRelation;
  String? _primaryClinicId;
  String? _imageName;
  String? _uid;
  String? _mrn;
  String? _isVip;
  String? _vipRemarks;
  String? _profession;
  String? _membershipTypeId;
  String? _corporatePlanId;
  String? _corporateRetailId;
  String? _familyCode;
  String? _isChild;
  String? _ageInMonths;
  String? _ageInDays;
  String? _addedBy;
  String? _addedOn;
  String? _isFrozen;
  String? _status;
AbhaPatientSuggestions copyWith({  String? patientId,
  String? patientNo,
  String? jicPatientNo,
  String? loyaltyNo,
  String? title,
  String? patientName,
  String? patientFname,
  String? patientMname,
  String? patientLname,
  String? address,
  String? city,
  String? state,
  String? country,
  String? residentialStatus,
  String? pincode,
  String? phone,
  String? mobile,
  String? email,
  dynamic additionalId,
  String? dateOfBirth,
  String? age,
  String? ageInTotalNoOfDays,
  String? ageCapturedDate,
  String? gender,
  String? bloodGroup,
  String? medicalCondition,
  String? officeAddress,
  String? officeCity,
  String? officeState,
  String? officeCountry,
  String? officePincode,
  String? officePhone,
  String? officeMobile,
  String? officeEmail,
  String? emergencyContactName,
  String? emergencyContactNo,
  String? emergencyContactRelation,
  String? primaryClinicId,
  String? imageName,
  String? uid,
  String? mrn,
  String? isVip,
  String? vipRemarks,
  String? profession,
  String? membershipTypeId,
  String? corporatePlanId,
  String? corporateRetailId,
  String? familyCode,
  String? isChild,
  String? ageInMonths,
  String? ageInDays,
  String? addedBy,
  String? addedOn,
  String? isFrozen,
  String? status,
}) => AbhaPatientSuggestions(  patientId: patientId ?? _patientId,
  patientNo: patientNo ?? _patientNo,
  jicPatientNo: jicPatientNo ?? _jicPatientNo,
  loyaltyNo: loyaltyNo ?? _loyaltyNo,
  title: title ?? _title,
  patientName: patientName ?? _patientName,
  patientFname: patientFname ?? _patientFname,
  patientMname: patientMname ?? _patientMname,
  patientLname: patientLname ?? _patientLname,
  address: address ?? _address,
  city: city ?? _city,
  state: state ?? _state,
  country: country ?? _country,
  residentialStatus: residentialStatus ?? _residentialStatus,
  pincode: pincode ?? _pincode,
  phone: phone ?? _phone,
  mobile: mobile ?? _mobile,
  email: email ?? _email,
  additionalId: additionalId ?? _additionalId,
  dateOfBirth: dateOfBirth ?? _dateOfBirth,
  age: age ?? _age,
  ageInTotalNoOfDays: ageInTotalNoOfDays ?? _ageInTotalNoOfDays,
  ageCapturedDate: ageCapturedDate ?? _ageCapturedDate,
  gender: gender ?? _gender,
  bloodGroup: bloodGroup ?? _bloodGroup,
  medicalCondition: medicalCondition ?? _medicalCondition,
  officeAddress: officeAddress ?? _officeAddress,
  officeCity: officeCity ?? _officeCity,
  officeState: officeState ?? _officeState,
  officeCountry: officeCountry ?? _officeCountry,
  officePincode: officePincode ?? _officePincode,
  officePhone: officePhone ?? _officePhone,
  officeMobile: officeMobile ?? _officeMobile,
  officeEmail: officeEmail ?? _officeEmail,
  emergencyContactName: emergencyContactName ?? _emergencyContactName,
  emergencyContactNo: emergencyContactNo ?? _emergencyContactNo,
  emergencyContactRelation: emergencyContactRelation ?? _emergencyContactRelation,
  primaryClinicId: primaryClinicId ?? _primaryClinicId,
  imageName: imageName ?? _imageName,
  uid: uid ?? _uid,
  mrn: mrn ?? _mrn,
  isVip: isVip ?? _isVip,
  vipRemarks: vipRemarks ?? _vipRemarks,
  profession: profession ?? _profession,
  membershipTypeId: membershipTypeId ?? _membershipTypeId,
  corporatePlanId: corporatePlanId ?? _corporatePlanId,
  corporateRetailId: corporateRetailId ?? _corporateRetailId,
  familyCode: familyCode ?? _familyCode,
  isChild: isChild ?? _isChild,
  ageInMonths: ageInMonths ?? _ageInMonths,
  ageInDays: ageInDays ?? _ageInDays,
  addedBy: addedBy ?? _addedBy,
  addedOn: addedOn ?? _addedOn,
  isFrozen: isFrozen ?? _isFrozen,
  status: status ?? _status,
);
  String? get patientId => _patientId;
  String? get patientNo => _patientNo;
  String? get jicPatientNo => _jicPatientNo;
  String? get loyaltyNo => _loyaltyNo;
  String? get title => _title;
  String? get patientName => _patientName;
  String? get patientFname => _patientFname;
  String? get patientMname => _patientMname;
  String? get patientLname => _patientLname;
  String? get address => _address;
  String? get city => _city;
  String? get state => _state;
  String? get country => _country;
  String? get residentialStatus => _residentialStatus;
  String? get pincode => _pincode;
  String? get phone => _phone;
  String? get mobile => _mobile;
  String? get email => _email;
  dynamic get additionalId => _additionalId;
  String? get dateOfBirth => _dateOfBirth;
  String? get age => _age;
  String? get ageInTotalNoOfDays => _ageInTotalNoOfDays;
  String? get ageCapturedDate => _ageCapturedDate;
  String? get gender => _gender;
  String? get bloodGroup => _bloodGroup;
  String? get medicalCondition => _medicalCondition;
  String? get officeAddress => _officeAddress;
  String? get officeCity => _officeCity;
  String? get officeState => _officeState;
  String? get officeCountry => _officeCountry;
  String? get officePincode => _officePincode;
  String? get officePhone => _officePhone;
  String? get officeMobile => _officeMobile;
  String? get officeEmail => _officeEmail;
  String? get emergencyContactName => _emergencyContactName;
  String? get emergencyContactNo => _emergencyContactNo;
  String? get emergencyContactRelation => _emergencyContactRelation;
  String? get primaryClinicId => _primaryClinicId;
  String? get imageName => _imageName;
  String? get uid => _uid;
  String? get mrn => _mrn;
  String? get isVip => _isVip;
  String? get vipRemarks => _vipRemarks;
  String? get profession => _profession;
  String? get membershipTypeId => _membershipTypeId;
  String? get corporatePlanId => _corporatePlanId;
  String? get corporateRetailId => _corporateRetailId;
  String? get familyCode => _familyCode;
  String? get isChild => _isChild;
  String? get ageInMonths => _ageInMonths;
  String? get ageInDays => _ageInDays;
  String? get addedBy => _addedBy;
  String? get addedOn => _addedOn;
  String? get isFrozen => _isFrozen;
  String? get status => _status;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['patient_id'] = _patientId;
    map['patient_no'] = _patientNo;
    map['jic_patient_no'] = _jicPatientNo;
    map['loyalty_no'] = _loyaltyNo;
    map['title'] = _title;
    map['patient_name'] = _patientName;
    map['patient_fname'] = _patientFname;
    map['patient_mname'] = _patientMname;
    map['patient_lname'] = _patientLname;
    map['address'] = _address;
    map['city'] = _city;
    map['state'] = _state;
    map['country'] = _country;
    map['residential_status'] = _residentialStatus;
    map['pincode'] = _pincode;
    map['phone'] = _phone;
    map['mobile'] = _mobile;
    map['email'] = _email;
    map['additional_id'] = _additionalId;
    map['date_of_birth'] = _dateOfBirth;
    map['age'] = _age;
    map['age_in_total_no_of_days'] = _ageInTotalNoOfDays;
    map['age_captured_date'] = _ageCapturedDate;
    map['gender'] = _gender;
    map['blood_group'] = _bloodGroup;
    map['medical_condition'] = _medicalCondition;
    map['office_address'] = _officeAddress;
    map['office_city'] = _officeCity;
    map['office_state'] = _officeState;
    map['office_country'] = _officeCountry;
    map['office_pincode'] = _officePincode;
    map['office_phone'] = _officePhone;
    map['office_mobile'] = _officeMobile;
    map['office_email'] = _officeEmail;
    map['emergency_contact_name'] = _emergencyContactName;
    map['emergency_contact_no'] = _emergencyContactNo;
    map['emergency_contact_relation'] = _emergencyContactRelation;
    map['primary_clinic_id'] = _primaryClinicId;
    map['image_name'] = _imageName;
    map['uid'] = _uid;
    map['mrn'] = _mrn;
    map['is_vip'] = _isVip;
    map['vip_remarks'] = _vipRemarks;
    map['profession'] = _profession;
    map['membership_type_id'] = _membershipTypeId;
    map['corporate_plan_id'] = _corporatePlanId;
    map['corporate_retail_id'] = _corporateRetailId;
    map['family_code'] = _familyCode;
    map['is_child'] = _isChild;
    map['age_in_months'] = _ageInMonths;
    map['age_in_days'] = _ageInDays;
    map['added_by'] = _addedBy;
    map['added_on'] = _addedOn;
    map['isFrozen'] = _isFrozen;
    map['status'] = _status;
    return map;
  }

}