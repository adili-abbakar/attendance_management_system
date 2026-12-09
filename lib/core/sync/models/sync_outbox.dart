class SyncOutbox {
  const SyncOutbox({
    this.id,
    required this.tableName,
    required this.recordUuid,
    required this.operation,
    required this.createdAt,
  });

  final int? id;
  final String tableName;
  final String recordUuid;
  final String operation;
  final DateTime createdAt;

  static const String createOperation = 'create';
  static const String updateOperation = 'update';

  bool get isCreate => operation == createOperation;
  bool get isUpdate => operation == updateOperation;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'table_name': tableName,
      'record_uuid': recordUuid,
      'opertation': operation,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SyncOutbox.fromMap(Map<String, dynamic> map) {
    return SyncOutbox(
      id: map['id'] as int,
      tableName: map['table_name'] as String,
      recordUuid: map['record_uuid'] as String,
      operation: map['opertation'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
