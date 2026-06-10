class Report {
  final int? id;
  final String title;
  final String description;
  final String imagePath;
  final double latitude;
  final double longitude;

  Report({
    this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "title": title,
      "description": description,
      "imagePath": imagePath,
      "latitude": latitude,
      "longitude": longitude,
    };
  }

  factory Report.fromMap(
    Map<String, dynamic> map,
  ) {
    return Report(
      id: map["id"],
      title: map["title"],
      description: map["description"],
      imagePath: map["imagePath"],
      latitude:
          (map["latitude"] as num).toDouble(),
      longitude:
          (map["longitude"] as num).toDouble(),
    );
  }
}