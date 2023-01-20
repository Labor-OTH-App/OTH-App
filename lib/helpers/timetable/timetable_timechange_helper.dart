DateTime changeDaysSecure(DateTime time, int days) {
  // Use negative days for subtraction
  final DateTime newTime = time.add(Duration(days: days));

  // Corrects the twice yearly time change
  int hoursDiff = time.hour - newTime.hour;
  if (hoursDiff == 23) {
    hoursDiff = -1;
  }
  if (hoursDiff == -23) {
    hoursDiff = 1;
  }
  return newTime.add(Duration(hours: hoursDiff));
}
