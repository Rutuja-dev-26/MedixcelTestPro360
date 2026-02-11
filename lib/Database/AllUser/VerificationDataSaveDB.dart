import '../DatabaseHelper.dart';

class VerificationdatasaveTable {
  static const String tableName = 'VerificationdatasaveTable';

  static const String tableSchema = '''
    Verificationdatasave_id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    schedule_id TEXT NOT NULL,
    requestLabParameter TEXT NOT NULL,
    requestRFV TEXT NOT NULL,
    requestLevelOne TEXT NOT NULL,
    requestLevelTwo TEXT NOT NULL,
    data TEXT NOT NULL,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static Future<void> initializeDatabase() async {
    await DatabaseHelper.instance.createDatabase();
    final db = await DatabaseHelper.instance.database;
    await DatabaseHelper.instance.createTable(db,
        VerificationdatasaveTable.tableName, VerificationdatasaveTable.tableSchema);
  }

  // Insert data into the table with table existence check
  static Future<int> insert(Map<String, dynamic> data) async {
    final db = await DatabaseHelper.instance.database;

    // Check if the table exists
    bool tableExists =
    await DatabaseHelper.instance.checkTableExists(tableName);

    print('tableExists $tableExists');

    if (!tableExists) {
      // If the table does not exist, create it
      await DatabaseHelper.instance.createTable(
          db,
          VerificationdatasaveTable.tableName,
          VerificationdatasaveTable.tableSchema);
    }

    // Insert the data into the table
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

  // Check if a record exists
  static Future<bool> checkExistence(
      String whereClause, List<dynamic> whereArgs) async {
    return await DatabaseHelper.instance
        .exists(tableName, whereClause, whereArgs);
  }

  // Retrieve a single record
  static Future<Map<String, dynamic>?> getRecord(
      String whereClause, List<dynamic> whereArgs) async {
    return await DatabaseHelper.instance
        .selectOne(tableName, whereClause, whereArgs);
  }

  // Retrieve records based on a condition and print them to the console
  static Future<List<Map<String, dynamic>>> fetchRecords(String whereClause, List<dynamic> whereArgs) async {

    return await DatabaseHelper.instance.fetchRecords(tableName,whereClause,whereArgs);
  }

  static Future<List<Map<String, dynamic>>> fetchRecordsByOrder(
      String whereClause, List<dynamic> whereArgs,String orderParam) async {

    return await DatabaseHelper.instance.fetchRecordsByOrder(
        VerificationdatasaveTable.tableName,
        whereClause,
        whereArgs,
        orderParam
    );
  }
}
