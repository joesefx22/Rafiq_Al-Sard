class Calculations {
  Calculations._();

  static int pagesCount(int endPage, int startPage) {
    return endPage - startPage + 1;
  }

  static double jozzCount(int pages) {
    return pages / 20.0;
  }

  static double minutesPerJozz(int durationSeconds, double jozz) {
    if (jozz == 0) return 0;
    final minutes = durationSeconds / 60.0;
    return minutes / jozz;
  }

  static double examPercentage(int correct, int total) {
    if (total == 0) return 0;
    return (correct / total) * 100;
  }
}