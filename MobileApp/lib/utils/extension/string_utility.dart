extension StringUtility on String {
  String toFirstUpperCase() {
    return this[0].toUpperCase() + substring(1);
  }

  String toFirstLowerCase() {
    return this[0].toLowerCase() + substring(1);
  }

  bool isSimilar(String other) {
    return toLowerCase().contains(other.toLowerCase());
  }
}
