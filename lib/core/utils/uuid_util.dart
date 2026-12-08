import 'package:uuid/uuid.dart';

class UuidUtil {
  static const _uuid = Uuid();

  static String generate() => _uuid.v4();
}
