import '../DatabaseHelper.dart';

class WorkorderdropdownTable {

  static const String tableName = 'Workorderdropdown';

  static const String tableSchema = '''
    Workorderdropdown_id INTEGER PRIMARY KEY AUTOINCREMENT,
    patient_response TEXT NOT NULL,
    refferal_dr_response TEXT NOT NULL,
    test_response TEXT NOT NULL,
    payment_response TEXT NOT NULL,
    Phlebotomist_response TEXT NOT NULL,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static Future<void> initializeDatabase() async {
    await DatabaseHelper.instance.createDatabase();
    final db = await DatabaseHelper.instance.database;
    await DatabaseHelper.instance.createTable(db,
        WorkorderdropdownTable.tableName, WorkorderdropdownTable.tableSchema);
  }

  static Future<int> insert(Map<String, dynamic> data) async {
    final db = await DatabaseHelper.instance.database;

    bool tableExists =
    await DatabaseHelper.instance.checkTableExists(tableName);

    print('tableExists $tableExists');

    if (!tableExists) {
      // If the table does not exist, create it
      await DatabaseHelper.instance.createTable(
          db,
          WorkorderdropdownTable.tableName,
          WorkorderdropdownTable.tableSchema);
    }

    return await DatabaseHelper.instance.insert(data, tableName);
  }

  static Future<List<Map<String, dynamic>>> selectAll() async {
    return await DatabaseHelper.instance.selectAll(tableName);
  }

  static Future<int> update(Map<String, dynamic> data, String whereClause,
      List<dynamic> whereArgs) async {
    return await DatabaseHelper.instance
        .update(tableName, data, whereClause, whereArgs);
  }

  static Future<bool> checkExistence(
      String whereClause, List<dynamic> whereArgs) async {
    return await DatabaseHelper.instance
        .exists(tableName, whereClause, whereArgs);
  }

  static Future<Map<String, dynamic>?> getRecord(
      String whereClause, List<dynamic> whereArgs) async {
    return await DatabaseHelper.instance
        .selectOne(tableName, whereClause, whereArgs);
  }

  static Future<List<Map<String, dynamic>>> fetchRecords(String whereClause, List<dynamic> whereArgs) async {

    return await DatabaseHelper.instance.fetchRecords(tableName,whereClause,whereArgs);
  }
}
