import 'package:ball/src/core/data/enums/app_environment.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final environmentProvider = Provider<AppEnvironment>(
  (ref) => throw StateError('App environment is not configured'),
);
