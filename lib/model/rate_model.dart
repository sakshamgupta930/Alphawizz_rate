class Rate {
  final String id;
  final String milkType;
  final String collection;
  final double startingAmount;
  final List<Map<String, dynamic>> fatSteps;
  final List<Map<String, dynamic>> snfSteps;

  Rate({
    required this.id,
    required this.milkType,
    required this.collection,
    required this.startingAmount,
    required this.fatSteps,
    required this.snfSteps,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'milkType': milkType,
      'collection': collection,
      'startingAmount': startingAmount,
      'fatSteps': fatSteps,
      'snfSteps': snfSteps,
    };
  }

  factory Rate.fromJson(Map<String, dynamic> json) {
    return Rate(
      id: json['id'] as String,
      milkType: json['milkType'] as String,
      collection: json['collection'] as String,
      startingAmount: (json['startingAmount'] as num).toDouble(),
      fatSteps: List<Map<String, dynamic>>.from(
        (json['fatSteps'] as List<dynamic>).map(
          (e) => Map<String, dynamic>.from(e as Map),
        ),
      ),
      snfSteps: List<Map<String, dynamic>>.from(
        (json['snfSteps'] as List<dynamic>).map(
          (e) => Map<String, dynamic>.from(e as Map),
        ),
      ),
    );
  }
}
