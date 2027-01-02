/// Lakh style, such as Rs. 1,23,456.00.
String rupees(double amount) {
  final parts = amount.toStringAsFixed(2).split('.');
  var whole = parts[0];
  if (whole.length > 3) {
    final head = whole
        .substring(0, whole.length - 3)
        .replaceAll(RegExp(r'\B(?=(\d{2})+$)'), ',');
    whole = '$head,${whole.substring(whole.length - 3)}';
  }
  return 'Rs. $whole.${parts[1]}';
}
