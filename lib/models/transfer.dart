class Transfer {
  final String no;
  final String date;
  final String destination;
  final int qty;
  final String status;

  Transfer({
    required this.no,
    required this.date,
    required this.destination,
    required this.qty,
    required this.status,
  });
  
  // Factory constructor to create a Transfer from JSON
  factory Transfer.fromJson(Map<String, dynamic> json) {
    return Transfer(
      no: json['no'] as String,
      date: json['date'] as String,
      destination: json['destination'] as String,
      qty: json['qty'] as int,
      status: json['status'] as String,
    );
  }
  
  // Convert a Transfer instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'no': no,
      'date': date,
      'destination': destination,
      'qty': qty,
      'status': status,
    };
  }
  
  // Create a copy of this Transfer with the given fields replaced with new values
  Transfer copyWith({
    String? no,
    String? date,
    String? destination,
    int? qty,
    String? status,
  }) {
    return Transfer(
      no: no ?? this.no,
      date: date ?? this.date,
      destination: destination ?? this.destination,
      qty: qty ?? this.qty,
      status: status ?? this.status,
    );
  }
  
  @override
  String toString() {
    return 'Transfer{no: $no, date: $date, destination: $destination, qty: $qty, status: $status}';
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is Transfer &&
        other.no == no &&
        other.date == date &&
        other.destination == destination &&
        other.qty == qty &&
        other.status == status;
  }
  
  @override
  int get hashCode {
    return no.hashCode ^
        date.hashCode ^
        destination.hashCode ^
        qty.hashCode ^
        status.hashCode;
  }
}