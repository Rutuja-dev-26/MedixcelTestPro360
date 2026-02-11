// To parse this JSON data, do
//
//     final readyForVerification = readyForVerificationFromJson(jsonString);

import 'dart:convert';

ReadyForVerification readyForVerificationFromJson(String str) => ReadyForVerification.fromJson(json.decode(str));

String readyForVerificationToJson(ReadyForVerification data) => json.encode(data.toJson());

class ReadyForVerification {
  bool? success;
  String? message;
  Data? data;

  ReadyForVerification({
    this.success,
    this.message,
    this.data,
  });

  factory ReadyForVerification.fromJson(Map<String, dynamic> json) => ReadyForVerification(
    success: json["success"],
    message: json["message"],
    data: json["data"] == null ? null : Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class Data {
  String? id;
  String? clinicId;
  String? noOfLevels;
  String? allowDirectL2Verification;
  String? sampleCollectionConfiguration;
  String? emailOnWorkorderCreation;
  String? emailOnReportCreation;
  String? enableCustomisedDashboard;
  String? enaleBulkModeLpw;
  String? primaryStaffForDirectL2;
  String? signatureInReport;
  String? hideSignOrOnlySignImg;
  String? reportEntityHeading;
  String? bypassVerification;
  String? showQrInReport;
  DateTime? addedOn;
  String? addedBy;
  String? status;
  String? primaryUserIdForDirectL2;

  Data({
    this.id,
    this.clinicId,
    this.noOfLevels,
    this.allowDirectL2Verification,
    this.sampleCollectionConfiguration,
    this.emailOnWorkorderCreation,
    this.emailOnReportCreation,
    this.enableCustomisedDashboard,
    this.enaleBulkModeLpw,
    this.primaryStaffForDirectL2,
    this.signatureInReport,
    this.hideSignOrOnlySignImg,
    this.reportEntityHeading,
    this.bypassVerification,
    this.showQrInReport,
    this.addedOn,
    this.addedBy,
    this.status,
    this.primaryUserIdForDirectL2,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["id"],
    clinicId: json["clinic_id"],
    noOfLevels: json["no_of_levels"],
    allowDirectL2Verification: json["allow_direct_l2_verification"],
    sampleCollectionConfiguration: json["sample_collection_configuration"],
    emailOnWorkorderCreation: json["email_on_workorder_creation"],
    emailOnReportCreation: json["email_on_report_creation"],
    enableCustomisedDashboard: json["enable_customised_dashboard"],
    enaleBulkModeLpw: json["enale_bulk_mode_lpw"],
    primaryStaffForDirectL2: json["primary_staff_for_direct_l2"],
    signatureInReport: json["signature_in_report"],
    hideSignOrOnlySignImg: json["hide_sign_or_only_sign_img"],
    reportEntityHeading: json["report_entity_heading"],
    bypassVerification: json["bypass_verification"],
    showQrInReport: json["show_qr_in_report"],
    addedOn: json["added_on"] == null ? null : DateTime.parse(json["added_on"]),
    addedBy: json["added_by"],
    status: json["status"],
    primaryUserIdForDirectL2: json["primary_user_id_for_direct_l2"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "clinic_id": clinicId,
    "no_of_levels": noOfLevels,
    "allow_direct_l2_verification": allowDirectL2Verification,
    "sample_collection_configuration": sampleCollectionConfiguration,
    "email_on_workorder_creation": emailOnWorkorderCreation,
    "email_on_report_creation": emailOnReportCreation,
    "enable_customised_dashboard": enableCustomisedDashboard,
    "enale_bulk_mode_lpw": enaleBulkModeLpw,
    "primary_staff_for_direct_l2": primaryStaffForDirectL2,
    "signature_in_report": signatureInReport,
    "hide_sign_or_only_sign_img": hideSignOrOnlySignImg,
    "report_entity_heading": reportEntityHeading,
    "bypass_verification": bypassVerification,
    "show_qr_in_report": showQrInReport,
    "added_on": addedOn?.toIso8601String(),
    "added_by": addedBy,
    "status": status,
    "primary_user_id_for_direct_l2": primaryUserIdForDirectL2,
  };
}
