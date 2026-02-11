import '../DatabaseHelper.dart';

class WorkflowstagesdropdownTable {
  static const String tableName = 'WorkflowStagesDropdown';
  static const String tableSchema = '''
    WorkflowStagesDropdown_id INTEGER PRIMARY KEY AUTOINCREMENT,
    schedule_id TEXT NOT NULL,
    iTestID TEXT NOT NULL,
    key TEXT NOT NULL,
    value TEXT NOT NULL,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static Future<void> initializeDatabase() async {
    await DatabaseHelper.instance.createDatabase();
    final db = await DatabaseHelper.instance.database;
    await DatabaseHelper.instance.createTable(
        db, WorkflowstagesdropdownTable.tableName, WorkflowstagesdropdownTable.tableSchema);
  }

  static Future<int> insert(Map<String, dynamic> data) async {
    final db = await DatabaseHelper.instance.database;

    bool tableExists = await DatabaseHelper.instance.checkTableExists(
        tableName);

    print('tableExists $tableExists');

    if (!tableExists) {
      await DatabaseHelper.instance.createTable(
          db, WorkflowstagesdropdownTable.tableName, WorkflowstagesdropdownTable.tableSchema);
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
}
