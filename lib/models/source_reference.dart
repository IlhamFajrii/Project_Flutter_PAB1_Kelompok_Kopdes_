class SourceReference {
  final String title;
  final String? publisher;
  final String? url;
  final String? accessDate;
  final String? license;

  const SourceReference({
    required this.title,
    this.publisher,
    this.url,
    this.accessDate,
    this.license,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      if (publisher != null) 'publisher': publisher,
      if (url != null) 'url': url,
      if (accessDate != null) 'accessDate': accessDate,
      if (license != null) 'license': license,
    };
  }

  factory SourceReference.fromJson(Map<String, dynamic> json) {
    return SourceReference(
      title: json['title'] as String? ?? '',
      publisher: json['publisher'] as String?,
      url: json['url'] as String?,
      accessDate: json['accessDate'] as String?,
      license: json['license'] as String?,
    );
  }
}

