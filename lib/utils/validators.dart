class Validators {
  static bool isValidPage(int page) => page >= 1 && page <= 604;

  static bool isValidAyahId(int id) => id >= 1 && id <= 6236;

  static bool isLastAyah(int id) => id == 6236;

  static bool isLastPage(int page) => page == 604;
}