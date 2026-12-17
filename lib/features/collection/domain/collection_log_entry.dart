class CollectionLogEntry {
  const CollectionLogEntry({
    required this.farmer,
    required this.animal,
    required this.detail,
    required this.session,
    required this.payable,
    required this.status,
  });

  final String farmer;
  final String animal;
  final String detail;
  final String session;
  final int payable;
  final String status;
}
