import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medixcel_test_pro360/screen/patient/add_patient_screen.dart';
import 'Database/AddPatient/add_patient_offline_details_table.dart';
import 'Database/AllUser/AllUserDashboardCountDB.dart';
import 'Database/AllUser/AllUserRFVDB.dart';
import 'Database/AllUser/LevelVerificationDataSaveDB.dart';
import 'Database/AllUser/SaveLabParameterDB.dart';
import 'Database/AllUser/VerificationDataSaveDB.dart';
import 'Database/AllUser/VerificationListDB.dart';
import 'Database/AllUser/WorkflowStagesDB.dart';
import 'Database/LabTechnician/Level1ReviewDB.dart';
import 'Database/LabTechnician/LevelOneRequestSaveData.dart';
import 'Database/LabTechnician/SaveRFVData.dart';
import 'Database/LabTechnician/TestForVerificationDB.dart';
import 'Database/LabTechnician/WorkflowStagesDropdown.dart';
import 'Database/LabTechnician/sample_accession_list_table.dart';
import 'Database/LabTechnician/sample_accession_viewdetails_table.dart';
import 'Database/Phlebotomist/TestDetailsRequestDB.dart';
import 'Database/Profile/ProfileDB.dart';
import 'Database/Workorder/AcceptRejectWorkorder.dart';
import 'Database/Workorder/AssignPhlebotomistToRejectedWO.dart';
import 'Database/Workorder/PhlebotomistAssignWorkorderList.dart';
import 'Database/Workorder/PhlebotomistRejectedWOList.dart';
import 'Database/Workorder/ProfileMasterWorkOrder.dart';
import 'Database/Workorder/SaveWorkorderRequestDB.dart';
import 'Database/Workorder/WorkorderDropdown.dart';
import 'Database/labManager/LabManagerDashboardCount.dart';
import 'Database/labManager/Pathologist_offline_details.dart';
import 'Database/labManager/Pathologist_review_offline_details.dart';
import 'Database/labManager/pathologist_stage_dropdown.dart';
import 'SplashScreen.dart';
import 'common/constant.dart';
import 'common/utils.dart';
import 'controller/sample_collection_controller.dart';
import 'Database/DatabaseHelper.dart';
import 'Database/Phlebotomist/TestSamplelistDB.dart';
import 'model/abha/link/abha_profile.dart';

Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();


  await GetStorage.init();


  // Initialize the database (without creating any tables)
  await DatabaseHelper.instance.createDatabase();

  await AddPatientOfflineDetailsTable.initializeDatabase();
  await LabManagerDashboardCountlistTable.initializeDatabase();
  await PathologistDetailsTable.initializeDatabase();
  await PathologistReviewDetailsRequestTable.initializeDatabase();
  await PathologistStageDropdownTable.initializeDatabase();
  await LevelOneReviewTable.initializeDatabase();
  await LevelOneSaveRequestTable.initializeDatabase();
  await SampleAccessionListTable.initializeDatabase();
  await SampleAccessionViewdetailsTable.initializeDatabase();
  await WorkflowstagesdropdownTable.initializeDatabase();

  await TestDetailsRequestTable.initializeDatabase();
  await TestSamplelistTable.initializeDatabase();
  await WorkorderRequestTable.initializeDatabase();
  await WorkorderdropdownTable.initializeDatabase();
  await ProfileTable.initializeDatabase();
  await PhlebotomistAssignWorkorderListTable.initializeDatabase();
  await AcceptRejectWorkorderTable.initializeDatabase();
  await AssignPhlebotomistToRejectedWOTable.initializeDatabase();
  await PhlebotomistRejectedWOListTable.initializeDatabase();
  await TestforverificationTable.initializeDatabase();

  await VerificationlistTable.initializeDatabase();
  await AlluserdashboardcountTable.initializeDatabase();
  await AlluserrfvTable.initializeDatabase();

  await WorkflowstagesTable.initializeDatabase();
  await SavelabparameterTable.initializeDatabase();
  await VerificationdatasaveTable.initializeDatabase();
  await LevelverificationdatasaveTable.initializeDatabase();
  await ProfilemasterworkorderTable.initializeDatabase();


  await SaverfvdataTable.initializeDatabase();


  runApp(MyApp());
}
AbhaProfile abhaProfile = new AbhaProfile();
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Medixcel TestPro360',
          debugShowCheckedModeBanner: false,
          //theme: ThemeData(fontFamily: 'OpenSans'),
          theme: ThemeData(
            primaryColor: Colors.blue,
            indicatorColor: Colors.blue,
            fontFamily: 'ABeeZee',
          ),
          home: SplashScreen()/*AddPatientScreen(abhaflag: false, abhaProfile: abhaProfile, accessToken: '',)*/,
        );
      },
    );
  }
}