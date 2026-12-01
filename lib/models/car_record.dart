import 'dart:convert';

class CarPrediction {
  final String sinif;
  final String gorunenAd;
  final double guven;

  const CarPrediction({
    required this.sinif,
    required this.gorunenAd,
    required this.guven,
  });

  factory CarPrediction.fromJson(Map<String, dynamic> json) {
    return CarPrediction(
      sinif: json['sinif'].toString(),
      gorunenAd: json['gorunen_ad'].toString(),
      guven: (json['guven'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'sinif': sinif,
    'gorunen_ad': gorunenAd,
    'guven': guven,
  };
}

class CarRecord {
  final String id;
  final String imagePath;
  final String gorunenAd;
  final double guven;
  final List<CarPrediction> tahminler;
  final DateTime tarih;
  bool isLiked;
  String? note;

  CarRecord({
    required this.id,
    required this.imagePath,
    required this.gorunenAd,
    required this.guven,
    required this.tahminler,
    required this.tarih,
    this.isLiked = false,
    this.note,
  });

  CarRecord copyWith({
    String? imagePath,
    bool? isLiked,
    bool? isSaved,
    String? note,
  }) {
    return CarRecord(
      id: id,
      imagePath: imagePath ?? this.imagePath,
      gorunenAd: gorunenAd,
      guven: guven,
      tahminler: tahminler,
      tarih: tarih,
      isLiked: isLiked ?? this.isLiked,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'image_path': imagePath,
      'gorunen_ad': gorunenAd,
      'guven': guven,
      'tahminler': jsonEncode(tahminler.map((e) => e.toJson()).toList()),
      'tarih': tarih.toIso8601String(),
      'is_liked': isLiked ? 1 : 0,
      'note': note,
    };
  }

  factory CarRecord.fromMap(Map<String, dynamic> map) {
    final decodedList = jsonDecode(map['tahminler'] as String) as List<dynamic>;

    return CarRecord(
      id: map['id'] as String,
      imagePath: map['image_path'] as String,
      gorunenAd: map['gorunen_ad'] as String,
      guven: (map['guven'] as num).toDouble(),
      tahminler: decodedList
          .map(
            (e) => CarPrediction.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
      tarih: DateTime.parse(map['tarih'] as String),
      isLiked: (map['is_liked'] as int) == 1,
      note: map['note'] as String?,
    );
  }
}
