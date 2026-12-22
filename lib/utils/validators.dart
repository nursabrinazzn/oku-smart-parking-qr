bool isValidEmail(String value) {
  return RegExp(r'^[^@\s]+@[^@\s.]+(?:\.[^@\s.]+)+$').hasMatch(value.trim());
}

bool isValidOkuId(String value) {
  return RegExp(r'^[A-Z]{2}\d{12}$').hasMatch(value.toUpperCase());
}
