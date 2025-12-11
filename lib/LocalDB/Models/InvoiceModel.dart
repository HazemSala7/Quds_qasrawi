class InvoiceItem {
  final int? id;
  final int fatora_no; // Unique identifier for the product
  final int customer_id;
  final int salesman_id;
  final int company_id;
  final int f_discount;
  final int store_id;
  final String f_date;
  final String f_time;
  final String notes;
  final String lattiude;
  final String longitude;
  final String downloaded;
  final String f_code;
  final String cash;
  final String printed;
  final String readed;
  final String f_value;

  InvoiceItem({
    this.id,
    required this.fatora_no,
    required this.customer_id,
    required this.salesman_id,
    required this.company_id,
    required this.f_discount,
    required this.store_id,
    required this.f_date,
    required this.f_time,
    required this.notes,
    required this.lattiude,
    required this.longitude,
    required this.downloaded,
    required this.f_code,
    required this.cash,
    required this.printed,
    required this.readed,
    required this.f_value,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fatora_no': fatora_no,
      'customer_id': customer_id,
      'salesman_id': salesman_id,
      'company_id': company_id,
      'f_discount': f_discount,
      'store_id': store_id,
      'f_date': f_date,
      'f_time': f_time,
      'notes': notes,
      'lattiude': lattiude,
      'longitude': longitude,
      'downloaded': downloaded,
      'f_code': f_code,
      'cash': cash,
      'printed': printed,
      'readed': readed,
      'f_value': f_value,
    };
  }

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      id: json['id'],
      fatora_no: json['fatora_no'],
      customer_id: json['customer_id'],
      salesman_id: json['salesman_id'],
      company_id: json['company_id'],
      f_discount: json['f_discount'],
      store_id: json['store_id'],
      f_date: json['f_date'],
      f_time: json['f_time'],
      notes: json['notes'],
      lattiude: json['lattiude'],
      longitude: json['longitude'],
      downloaded: json['downloaded'],
      f_code: json['f_code'],
      cash: json['cash'],
      printed: json['printed'],
      readed: json['readed'],
      f_value: json['f_value'],
    );
  }

  InvoiceItem copyWith({
    int? id,
    int? fatora_no,
    int? customer_id,
    int? salesman_id,
    int? company_id,
    int? f_discount,
    int? store_id,
    String? f_date,
    String? f_time,
    String? notes,
    String? lattiude,
    String? longitude,
    String? downloaded,
    String? f_code,
    String? cash,
    String? printed,
    String? readed,
    String? f_value,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      fatora_no: fatora_no ?? this.fatora_no,
      customer_id: customer_id ?? this.customer_id,
      salesman_id: salesman_id ?? this.salesman_id,
      company_id: company_id ?? this.company_id,
      f_discount: f_discount ?? this.f_discount,
      store_id: store_id ?? this.store_id,
      f_date: f_date ?? this.f_date,
      f_time: f_time ?? this.f_time,
      notes: notes ?? this.notes,
      lattiude: lattiude ?? this.lattiude,
      longitude: longitude ?? this.longitude,
      downloaded: downloaded ?? this.downloaded,
      f_code: f_code ?? this.f_code,
      cash: cash ?? this.cash,
      printed: printed ?? this.printed,
      readed: readed ?? this.readed,
      f_value: f_value ?? this.f_value,
    );
  }
}
