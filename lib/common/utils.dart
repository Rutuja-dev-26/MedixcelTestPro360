import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:flutter_file_dialog/flutter_file_dialog.dart';


class Utils {
  static showToastMessage(String message,
      {Toast toastLength = Toast.LENGTH_SHORT}) {
    Fluttertoast.cancel();
    Fluttertoast.showToast(
        msg: message,
        toastLength: toastLength,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        textColor: Colors.white,
        backgroundColor: Colors.black,
        fontSize: 16.0
    );
  }
  static String htmlToPlainText(String htmlString) {
    final document = html_parser.parse(htmlString);
    return document.body?.text.trim() ?? '';
  }
  static Future<bool> isConnected() async {
    try {
      List<InternetAddress> result = await InternetAddress.lookup('google.com')
      /*.timeout(Duration(seconds: 5))*/;

      //
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
      //
      else {
        return false;
      }
    } on SocketException catch (_) {
      return false;
    }
  }

  static void launchMap(String address) async {
    String query = Uri.encodeComponent(address);
    String googleUrl = "https://www.google.com/maps/search/?api=1&query=$query";

    if (await canLaunch(googleUrl)) {
      await launch(googleUrl);
    }
  }

  static void launchCaller(String telNumber) async {
    var url = "tel:$telNumber";
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }


  static String generateAbhaToken() {
    // Define your keys and values
    const secretKey = 'ef3091a0e170912f103c8f3cfea744fb3c3ce8830ca8bdd60799a600a524226f';
    const clientId = '77729c6843c000abeaa4';

    const clinicId = 1; // Replace with actual clinic ID or keep as zero
    const userId = 0; // Replace with actual staff ID if needed

    // Generate a random integer for the jti
    final jti = Random().nextInt(4294967296); // Max value for jti

    // Define the payload
    final payload = {
      'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000, // Current time in seconds
      'clinic_id': clinicId,
      'client_id': clientId,
      'user_id': userId,
      'jti': jti,
    };

    // Create the JWT
    final jwt = JWT(payload);

    // Sign the JWT with HS256 algorithm using the secret key
    final token = jwt.sign(SecretKey(secretKey), algorithm: JWTAlgorithm.HS256);

    // Print the token
    print('JWT: $token');
    return token;
  }

  static String generateAbhaTokenUAT() {
    // Define your keys and values

    const secretKey = 'a7f685e90e3c4080937d9856a260c619807471b3ad003c4599f625cb4f65fe07';
    const clientId = 'aa7f072795ee6cab2a13';

    const clinicId = 10; // Replace with actual clinic ID or keep as zero
    const userId = 0; // Replace with actual staff ID if needed

    // Generate a random integer for the jti
    final jti = Random().nextInt(4294967296); // Max value for jti

    // Define the payload
    final payload = {
      'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000, // Current time in seconds
      'clinic_id': clinicId,
      'client_id': clientId,
      'user_id': userId,
      'jti': jti,
    };

    // Create the JWT
    final jwt = JWT(payload);

    // Sign the JWT with HS256 algorithm using the secret key
    final token = jwt.sign(SecretKey(secretKey), algorithm: JWTAlgorithm.HS256);


    // Print the token
    print('JWT: $token');
    return token;
  }

  static Future<void> saveImageToDownloads(String base64, String filename) async {
    try {
      // Decode the base64 string
      List<int> imageBytes = base64Decode(base64);

      // Get the Downloads directory path
      Directory? downloadsDirectory = Directory('/storage/emulated/0/Download');
      if (!downloadsDirectory.existsSync()) {
        throw "Cannot access Downloads directory.";
      }

      // Create the file in the Downloads folder
      File file = File('${downloadsDirectory.path}/$filename');
      await file.writeAsBytes(imageBytes);

      // Notify the user
      Utils.showToastMessage("Image downloaded successfully at ${file.path}");
      print('File saved at ${file.path}');
    } catch (e) {
      print('Error saving file: $e');
    }
  }

  static String format_yyyymmdd_ddmmyyyy(String date) {
    DateTime tempDate = new DateFormat("yyyy-MM-dd").parse(date);
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(tempDate);
  }



  //calculate age
  static int calculateAge(String dateString) {
    // Define the date format (dd/MM/yyyy)
    DateFormat dateFormat = DateFormat('dd/MM/yyyy');

    // Parse the dateString to DateTime
    DateTime birthDate = dateFormat.parse(dateString);
    // Get the current date
    DateTime currentDate = DateTime.now();
    // Calculate the difference in years
    int age = currentDate.year - birthDate.year;

    // Adjust age if the current date hasn't passed the birthday yet this year
    if (currentDate.month < birthDate.month || (currentDate.month == birthDate.month && currentDate.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  // function to get the differnce of dates in days
  static int daysBetween(String dateString) {
    // Define the date format (dd/MM/yyyy)
    DateFormat dateFormat = DateFormat('dd/MM/yyyy');

    // Parse the dateString to DateTime
    DateTime birthDate = dateFormat.parse(dateString);

    DateTime from = DateTime(birthDate.year, birthDate.month, birthDate.day);
    DateTime to = DateTime.now();
    return (to.difference(from).inHours / 24).round();
  }

  static String getDynamicReportFileName(String extension) {
    final now = DateTime.now();
    final timestamp =
        "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}";

    return "report_$timestamp.$extension";
  }

  static Future<void> downloadFile(String url, String filename) async {
    try {
      Directory downloadsDirectory = Directory('/storage/emulated/0/Download');
      if (!downloadsDirectory.existsSync()) {
        throw "Cannot access Downloads directory.";
      }
      // Create file name dynamically
      String file_Name = getDynamicReportFileName("pdf");
      //String downloadPath = '${downloadsDirectory.path}/$file_Name';
      final savedPath;
      // Download the file
      try {
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          //File file = File(downloadPath);
          //await file.writeAsBytes(response.bodyBytes);
          // Use the SAF/MediaStore compatible method
          final params = SaveFileDialogParams(
            fileName: file_Name,
            data: response.bodyBytes,  // <-- No temporary file needed
          );
          // Save directly into Downloads folder
          savedPath = await FlutterFileDialog.saveFile(params: params);
          if (savedPath == null) {
            throw "File not saved (dialog cancelled or failed).";
          }
          print('File saved at $savedPath');
          Fluttertoast.showToast(
            msg: "File saved in Downloads: $savedPath",
            toastLength: Toast.LENGTH_LONG,
          );
          /* await Fluttertoast.showToast(
          msg: 'File downloaded successfully at $downloadPath',
          toastLength: Toast.LENGTH_LONG,
          timeInSecForIosWeb: 5,
        );*/
        } else {
          throw 'Failed to download file: HTTP ${response.statusCode}';
        }
      } catch (e) {
        throw 'Error downloading file: $e';
      }

      // Open the downloaded file
      /*try {
      OpenResult result = await OpenFile.open(savedPath);
      if (result.type == ResultType.done) {
        await Fluttertoast.showToast(
          msg: 'File opened successfully',
          toastLength: Toast.LENGTH_LONG,
          timeInSecForIosWeb: 5,
        );
      } else {
        await Fluttertoast.showToast(
          msg: 'Could not open the file: ${result.message}',
          toastLength: Toast.LENGTH_LONG,
          timeInSecForIosWeb: 5,
        );
      }
    } catch (e) {
      print('Error opening file: $e');
      await Fluttertoast.showToast(
        msg: 'Error opening file: $e',
        toastLength: Toast.LENGTH_LONG,
        timeInSecForIosWeb: 5,
      );
    }*/
    } catch (e) {
      print('Error downloading file: $e');
      await Fluttertoast.showToast(
        msg: 'Error downloading file: $e',
        toastLength: Toast.LENGTH_LONG,
        timeInSecForIosWeb: 5,
      );
    }
  }}