import 'package:intl/intl.dart';

DateTime getISTTime(DateTime time) {
  return time.toUtc().add(const Duration(hours: 5, minutes: 30));
}

String formatIST(DateTime time, {String pattern = 'dd MMM yyyy, hh:mm a IST'}) {
  return DateFormat(pattern).format(getISTTime(time));
}
