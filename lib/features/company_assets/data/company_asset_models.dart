class CompanyAsset {
  const CompanyAsset({
    required this.id,
    required this.type,
    required this.name,
    required this.identifier,
    required this.status,
    this.notes,
    this.responseNote,
    this.returnNote,
    this.createdAt,
    this.respondedAt,
    this.returnedAt,
  });

  final String id;
  final String type;
  final String name;
  final String identifier;
  final String status;
  final String? notes;
  final String? responseNote;
  final String? returnNote;
  final DateTime? createdAt;
  final DateTime? respondedAt;
  final DateTime? returnedAt;

  bool get isPending => status == 'PENDING';
  bool get isHeld => status == 'ACCEPTED';

  factory CompanyAsset.fromJson(Map<String, dynamic> json) {
    return CompanyAsset(
      id: json['id'] as String,
      type: json['type'] as String? ?? 'OTHER',
      name: json['name'] as String? ?? '',
      identifier: json['identifier'] as String? ?? '',
      status: json['status'] as String? ?? 'PENDING',
      notes: json['notes'] as String?,
      responseNote: json['responseNote'] as String?,
      returnNote: json['returnNote'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      respondedAt: DateTime.tryParse(json['respondedAt'] as String? ?? ''),
      returnedAt: DateTime.tryParse(json['returnedAt'] as String? ?? ''),
    );
  }
}

String assetTypeLabel(String type, {required bool amharic}) {
  return switch (type) {
    'LAPTOP' => amharic ? 'ላፕቶፕ' : 'Laptop',
    'DESKTOP' => amharic ? 'ዴስክቶፕ' : 'Desktop',
    'CAR' => amharic ? 'መኪና' : 'Car',
    _ => amharic ? 'ሌላ' : 'Other',
  };
}
