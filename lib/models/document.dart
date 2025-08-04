class Document {
  final String id;
  final String name;
  final String path;
  final String type;
  final int size;
  final DateTime dateAdded;
  final DateTime dateModified;
  final List<String> tags;
  final String? description;
  final bool isFavorite;

  Document({
    required this.id,
    required this.name,
    required this.path,
    required this.type,
    required this.size,
    required this.dateAdded,
    required this.dateModified,
    this.tags = const [],
    this.description,
    this.isFavorite = false,
  });

  Document copyWith({
    String? id,
    String? name,
    String? path,
    String? type,
    int? size,
    DateTime? dateAdded,
    DateTime? dateModified,
    List<String>? tags,
    String? description,
    bool? isFavorite,
  }) {
    return Document(
      id: id ?? this.id,
      name: name ?? this.name,
      path: path ?? this.path,
      type: type ?? this.type,
      size: size ?? this.size,
      dateAdded: dateAdded ?? this.dateAdded,
      dateModified: dateModified ?? this.dateModified,
      tags: tags ?? this.tags,
      description: description ?? this.description,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'type': type,
      'size': size,
      'dateAdded': dateAdded.millisecondsSinceEpoch,
      'dateModified': dateModified.millisecondsSinceEpoch,
      'tags': tags,
      'description': description,
      'isFavorite': isFavorite,
    };
  }

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'],
      name: json['name'],
      path: json['path'],
      type: json['type'],
      size: json['size'],
      dateAdded: DateTime.fromMillisecondsSinceEpoch(json['dateAdded']),
      dateModified: DateTime.fromMillisecondsSinceEpoch(json['dateModified']),
      tags: List<String>.from(json['tags'] ?? []),
      description: json['description'],
      isFavorite: json['isFavorite'] ?? false,
    );
  }

  String get formattedSize {
    if (size < 1024) return '${size}B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)}KB';
    if (size < 1024 * 1024 * 1024) return '${(size / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }

  String get fileExtension {
    return path.split('.').last.toLowerCase();
  }
}