class MonthlyInsight {
  final int? id;
  final int month;
  final int year;
  final String aiResponse;

  MonthlyInsight({
    this.id,
    required this.month,
    required this.year,
    required this.aiResponse,
  });

  factory MonthlyInsight.fromMap(Map<String, dynamic> map) {
    return MonthlyInsight(
      id: map['id'],
      month: map['month'],
      year: map['year'],
      aiResponse: map['ai_response'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'month': month,
      'year': year,
      'ai_response': aiResponse,
    };
  }
}
