import 'package:quiz_master/core/error/error_message_mapper.dart';

String mapAuthErrorToMessage(Object error, {required bool isSignIn}) {
  return AppErrorMapper.toAuthMessage(error, isSignIn: isSignIn);
}
