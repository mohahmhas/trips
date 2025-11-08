import 'package:intl/intl.dart';

class DateFormatter {
  static String formatDateRange(String startDate, String endDate) {
    try {
      final start = DateFormat('dd-MM-yyyy').parse(startDate);
      final end = DateFormat('dd-MM-yyyy').parse(endDate);

      final startFormatted = DateFormat('MMM dd').format(start);
      final endFormatted = DateFormat('MMM dd, yyyy').format(end);

      return '$startFormatted - $endFormatted';
    } catch (e) {
      return '$startDate - $endDate';
    }
  }

  static String formatSingleDate(String date) {
    try {
      final parsedDate = DateFormat('dd-MM-yyyy').parse(date);
      return DateFormat('MMM dd, yyyy').format(parsedDate);
    } catch (e) {
      return date;
    }
  }

  static int getDaysDifference(String startDate, String endDate) {
    try {
      final start = DateFormat('dd-MM-yyyy').parse(startDate);
      final end = DateFormat('dd-MM-yyyy').parse(endDate);
      return end
          .difference(start)
          .inDays + 1;
    } catch (e) {
      return 0;
    }
  }
}