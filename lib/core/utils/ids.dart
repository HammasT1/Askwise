import 'package:uuid/uuid.dart';

typedef Clock = DateTime Function();
typedef IdGenerator = String Function();

const Uuid _uuid = Uuid();

String generateId() => _uuid.v4();

DateTime systemClock() => DateTime.now();
