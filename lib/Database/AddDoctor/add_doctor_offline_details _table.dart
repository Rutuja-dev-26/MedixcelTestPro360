

import 'package:medixcel_test_pro360/Database/DatabaseHelper.dart';

class AddDoctorOfflineDetailsTable {
  static const String tableName = 'AddDoctorOfflineDetailsTable';
  static const String tableSchema = '''
    AddDoctorOfflineDetailsTable_id INTEGER PRIMARY KEY AUTOINCREMENT, 
    user_id TEXT NOT NULL,
    doctor_id TEXT NOT NULL,
    doctor_no TEXT NOT NULL,
    request TEXT NOT NULL,
    data TEXT NOT NULL,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static Future<void> initializeDatabase() async {
    await DatabaseHelper.instance.createDatabase();
    final db = await DatabaseHelper.instance.database;
    await DatabaseHelper.instance.createTable(
        db, AddDoctorOfflineDetailsTable.tableName, AddDoctorOfflineDetailsTable.tableSchema);
  }

  static Future<int> insert(Map<String, dynamic> data) async {
    final db = await DatabaseHelper.instance.database;

    bool tableExists = await DatabaseHelper.instance.checkTableExists(
        tableName);

    print('tableExists $tableExists');

    if (!tableExists) {
      await DatabaseHelper.instance.createTable(
          db, AddDoctorOfflineDetailsTable.tableName, AddDoctorOfflineDetailsTable.tableSchema);
    }

    return await DatabaseHelper.instance.insert(data, tableName);
  }

  static Future<List<Map<String, dynamic>>> selectAll() async {
    return await DatabaseHelper.instance.selectAll(tableName);
  }

  static Future<int> update(Map<String, dynamic> data, String whereClause, List<dynamic> whereArgs) async {
    return await DatabaseHelper.instance.update(tableName, data, whereClause, whereArgs);
  }

  static Future<bool> checkExistence(String whereClause, List<dynamic> whereArgs) async {
    return await DatabaseHelper.instance.exists(tableName, whereClause, whereArgs);
  }

  static Future<Map<String, dynamic>?> getRecord(String whereClause, List<dynamic> whereArgs) async {
    return await DatabaseHelper.instance.selectOne(tableName, whereClause, whereArgs);
  }
  static Future<List<Map<String, dynamic>>> fetchRecords(String whereClause, List<dynamic> whereArgs) async {

    return await DatabaseHelper.instance.fetchRecords(tableName,whereClause,whereArgs);
  }
  static Future<int?> getLastPatientId() async {
    final db = await DatabaseHelper.instance.database;

    List<Map<String, dynamic>> result = await db.rawQuery(
        "SELECT AddDoctorOfflineDetailsTable_id FROM $tableName ORDER BY created_dt DESC LIMIT 1"
    );

    if (result.isNotEmpty) {
      return result.first['AddDoctorOfflineDetailsTable_id'];
    } else {
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchRecordsByOrder(
      String whereClause, List<dynamic> whereArgs,String orderParam) async {

    return await DatabaseHelper.instance.fetchRecordsByOrder(
        AddDoctorOfflineDetailsTable.tableName, // Replace this with your actual table name
        whereClause,
        whereArgs,
        orderParam
    );
  }


}
