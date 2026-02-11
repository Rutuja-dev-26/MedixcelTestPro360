import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import 'common/utils.dart';

class Demo extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<Demo> {
  String _base64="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";
  bool _isPermissionRequested = false;

  Future<void> _requestMediaPermissions() async {
    try {
      var statuses = await [
        Permission.storage, // For older Android versions
        Permission.photos,  // For media storage access
        Permission.videos,
      ].request();

      if (statuses.values.any((status) => status.isDenied)) {
        throw "Media permission is required to save the file.";
      }

      print("Permissions granted.");
    } catch (e) {
      print("Permission error: $e");
    }
  }

  /*@override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => _viewImage(_base64),
          child: Text('Open Dialog'),
        ),
      ),
    );
  }*/

  // Display the base64 image inside a dialog
  void _viewImage(String base64) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Icon(Icons.close),
                  ),
                ),
              ),
              Container(
                height: 250,
                width: 250,
                child: ClipRect(
                  child: Image.memory(
                    base64Decode(_base64),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: 125.w,
                height: 40.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    try {
                      await _requestMediaPermissions();
                      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
                      await Utils.saveImageToDownloads(base64, 'ABHACard_$timestamp.png');
                    } catch (e) {
                      print('Error: $e');
                    }
                  },
                  child: Text(
                    'Download',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  List<String> items = ["1", "2", "3", "4", "5", "6", "7", "8"];
  RefreshController _refreshController = RefreshController(initialRefresh: false);

  void _onRefresh() async{
    // monitor network fetch
    await Future.delayed(Duration(milliseconds: 1000));
    // if failed,use refreshFailed()
    _refreshController.refreshCompleted();
  }

  void _onLoading() async{
    // monitor network fetch
    await Future.delayed(Duration(milliseconds: 1000));
    // if failed,use loadFailed(),if no data return,use LoadNodata()
    items.add((items.length+1).toString());
    if(mounted)
      setState(() {

      });
    _refreshController.loadComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SmartRefresher(
        enablePullDown: true,
        //enablePullUp: true,
        header: ClassicHeader(
          textStyle: TextStyle(fontSize: 15.sp, color: Colors.green),
         // refreshingText: 'aa',
         // completeText: 'ee',
        ),
        controller: _refreshController,
        onRefresh: _onRefresh,
      //  onLoading: _onLoading,
        child:Container() /*ListView.builder(
          itemBuilder: (c, i) => Card(child: Center(child: Text(items[i]))),
          itemExtent: 100.0,
          itemCount: items.length,
        )*/,
      ),
    );
  }
}
