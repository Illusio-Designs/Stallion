import 'package:intl/intl.dart';

extension DateUtility on DateTime {
  // 2012-02-27
  String convertToStore() {
    var day = this.day >= 10 ? this.day : '0${this.day}';
    var month = this.month >= 10 ? this.month : '0${this.month}';
    return '$year-$month-$day';
  }

  // 27/02/2012
  String convertToDisplay() {
    var day = this.day >= 10 ? this.day : '0${this.day}';
    var month = this.month >= 10 ? this.month : '0${this.month}';
    return '$day/$month/$year';
  }

  // March 2026
  String convertToMonthYear() {
    return DateFormat('MMMM yyyy').format(this);
  }

  String convertToDayMonth() {
    var day = this.day >= 10 ? this.day : '0${this.day}';
    var month = this.month >= 10 ? this.month : '0${this.month}';
    return '$day/$month';
  }

  String convertToTime() {
    var hour = this.hour >= 10 ? this.hour : '0${this.hour}';
    var minute = this.minute >= 10 ? this.minute : '0${this.minute}';
    return '$hour:$minute';
  }

  String convertToDisplayWithTime() {
    var day = this.day >= 10 ? this.day : '0${this.day}';
    var month = this.month >= 10 ? this.month : '0${this.month}';
    return '$day/$month $hour:$minute';
  }

  String getMonthAndYear() {
    final formatted = DateFormat('MMMM yyyy').format(this);
    return formatted;
  }

  String getMonth() {
    final formatted = DateFormat('MMMM').format(this);
    return formatted;
  }

  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  bool isSameMonth(DateTime other) {
    return year == other.year && month == other.month;
  }

  bool isSameYear(DateTime other) {
    return year == other.year;
  }
}
