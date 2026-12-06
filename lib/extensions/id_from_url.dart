extension IdFromUrl on String {
  int get idFromUrl =>
      int.parse(split('/').where((part) => part.isNotEmpty).last);
}
