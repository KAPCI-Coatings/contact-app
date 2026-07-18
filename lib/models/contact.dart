class Contact {
  final String? id;
  final String name;
  final String department;
  final String division;
  final List<String> localNumbers;
  final List<String> mobileNumbers;
  final List<String> emails;
  final String? imageUrl;

  Contact({
    this.id,
    required this.name,
    this.department = '',
    this.division = '',
    this.localNumbers = const [],
    this.mobileNumbers = const [],
    this.emails = const [],
    this.imageUrl,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  Contact copyWith({
    String? id,
    String? name,
    String? department,
    String? division,
    List<String>? localNumbers,
    List<String>? mobileNumbers,
    List<String>? emails,
    String? imageUrl,
    bool clearImage = false,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      division: division ?? this.division,
      localNumbers: localNumbers ?? this.localNumbers,
      mobileNumbers: mobileNumbers ?? this.mobileNumbers,
      emails: emails ?? this.emails,
      imageUrl: clearImage ? null : (imageUrl ?? this.imageUrl),
    );
  }

  /// Data written to `users/{uid}/contacts/{id}`. Lists are stored as native
  /// Firestore arrays -- no more comma-joining needed now that we're off
  /// SQLite.
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'department': department,
      'division': division,
      'localNumbers': localNumbers,
      'mobileNumbers': mobileNumbers,
      'emails': emails,
      'imageUrl': imageUrl,
    };
  }

  static List<String> _asStringList(dynamic v) {
    if (v == null) return [];
    if (v is List) return v.map((e) => e.toString()).where((e) => e.trim().isNotEmpty).toList();
    return [];
  }

  factory Contact.fromFirestore(String id, Map<String, dynamic> data) {
    return Contact(
      id: id,
      name: data['name'] as String? ?? '',
      department: data['department'] as String? ?? '',
      division: data['division'] as String? ?? '',
      localNumbers: _asStringList(data['localNumbers']),
      mobileNumbers: _asStringList(data['mobileNumbers']),
      emails: _asStringList(data['emails']),
      imageUrl: data['imageUrl'] as String?,
    );
  }

  /// Whether this contact matches a search keyword across
  /// name, department, and division fields.
  bool matches(String keyword) {
    final k = keyword.trim().toLowerCase();
    if (k.isEmpty) return true;
    return name.toLowerCase().contains(k) ||
        department.toLowerCase().contains(k) ||
        division.toLowerCase().contains(k);
  }
}
