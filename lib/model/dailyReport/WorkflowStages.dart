// To parse this JSON data, do
//
//     final workflowStages = workflowStagesFromJson(jsonString);

import 'dart:convert';

WorkflowStages workflowStagesFromJson(String str) => WorkflowStages.fromJson(json.decode(str));

String workflowStagesToJson(WorkflowStages data) => json.encode(data.toJson());

class WorkflowStages {
  bool? success;
  List<Datum>? data;

  WorkflowStages({
    this.success,
    this.data,
  });

  factory WorkflowStages.fromJson(Map<String, dynamic> json) => WorkflowStages(
    success: json["success"],
    data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class Datum {
  String? stageId;
  String? stageName;

  Datum({
    this.stageId,
    this.stageName,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    stageId: json["stage_id"],
    stageName: json["stage_name"],
  );

  Map<String, dynamic> toJson() => {
    "stage_id": stageId,
    "stage_name": stageName,
  };
}
