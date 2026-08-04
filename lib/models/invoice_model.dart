import 'dart:convert';
import 'dart:typed_data';

/// Rounds a monetary value to 2 decimals using banker-safe arithmetic.
double roundMoney(double value) => (value * 100).roundToDouble() / 100;

// ---------------------------------------------------------------------------
// Enums
// ---------------------------------------------------------------------------

enum DocumentType {
  quote('DEV', 'Quote', 'Devis'),
  invoice('FACT', 'Invoice', 'Facture');

  const DocumentType(this.prefix, this.label, this.labelFr);

  final String prefix;
  final String label;
  final String labelFr;

  static DocumentType fromName(String? name) =>
      DocumentType.values.firstWhere((e) => e.name == name,
          orElse: () => DocumentType.invoice);
}

enum InvoiceStatus {
  draft('Draft'),
  sent('Sent'),
  accepted('Accepted'),
  paid('Paid'),
  overdue('Overdue');

  const InvoiceStatus(this.label);

  final String label;

  static InvoiceStatus fromName(String? name) =>
      InvoiceStatus.values.firstWhere((e) => e.name == name,
          orElse: () => InvoiceStatus.draft);
}

/// French VAT rates. `rate` is expressed in percent (20.0 == 20 %).
enum VatRate {
  zero(0.0, '0 %'),
  reduced(5.5, '5,5 %'),
  intermediate(10.0, '10 %'),
  standard(20.0, '20 %');

  const VatRate(this.rate, this.label);

  final double rate;
  final String label;

  static VatRate fromRate(num? value) => VatRate.values.firstWhere(
        (e) => e.rate == (value?.toDouble() ?? 20.0),
        orElse: () => VatRate.standard,
      );
}

// ---------------------------------------------------------------------------
// Client
// ---------------------------------------------------------------------------

class Client {
  const Client({
    required this.id,
    required this.name,
    this.company = '',
    this.email = '',
    this.phone = '',
    this.address = '',
    this.vatNumber = '',
    this.notes = '',
  });

  final String id;
  final String name;
  final String company;
  final String email;
  final String phone;
  final String address;
  final String vatNumber;
  final String notes;

  String get displayName => company.trim().isNotEmpty ? company : name;

  Client copyWith({
    String? id,
    String? name,
    String? company,
    String? email,
    String? phone,
    String? address,
    String? vatNumber,
    String? notes,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      company: company ?? this.company,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      vatNumber: vatNumber ?? this.vatNumber,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'company': company,
        'email': email,
        'phone': phone,
        'address': address,
        'vatNumber': vatNumber,
        'notes': notes,
      };

  factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json['id'] as String,
        name: (json['name'] ?? '') as String,
        company: (json['company'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        phone: (json['phone'] ?? '') as String,
        address: (json['address'] ?? '') as String,
        vatNumber: (json['vatNumber'] ?? '') as String,
        notes: (json['notes'] ?? '') as String,
      );

  String encode() => jsonEncode(toJson());

  factory Client.decode(String raw) =>
      Client.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  @override
  bool operator ==(Object other) => other is Client && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

// ---------------------------------------------------------------------------
// Invoice item
// ---------------------------------------------------------------------------

class InvoiceItem {
  const InvoiceItem({
    required this.id,
    required this.description,
    this.quantity = 1,
    this.unitPrice = 0,
    this.vatRate = VatRate.standard,
  });

  final String id;
  final String description;
  final double quantity;
  final double unitPrice;
  final VatRate vatRate;

  /// Line total excluding tax.
  double get totalHT => roundMoney(quantity * unitPrice);

  /// VAT amount for this line.
  double get vatAmount => roundMoney(totalHT * vatRate.rate / 100);

  /// Line total including tax.
  double get totalTTC => roundMoney(totalHT + vatAmount);

  InvoiceItem copyWith({
    String? id,
    String? description,
    double? quantity,
    double? unitPrice,
    VatRate? vatRate,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      vatRate: vatRate ?? this.vatRate,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'description': description,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'vatRate': vatRate.rate,
      };

  factory InvoiceItem.fromJson(Map<String, dynamic> json) => InvoiceItem(
        id: json['id'] as String,
        description: (json['description'] ?? '') as String,
        quantity: (json['quantity'] as num?)?.toDouble() ?? 1,
        unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
        vatRate: VatRate.fromRate(json['vatRate'] as num?),
      );
}

// ---------------------------------------------------------------------------
// Invoice / Quote
// ---------------------------------------------------------------------------

class Invoice {
  const Invoice({
    required this.id,
    required this.number,
    required this.type,
    required this.clientId,
    required this.items,
    required this.issueDate,
    required this.dueDate,
    this.status = InvoiceStatus.draft,
    this.signaturePngBytes,
    this.notes = '',
    this.paymentTerms = 'Payment due within 30 days of the invoice date. '
        'Late payment triggers interest at three times the legal rate '
        'plus a EUR 40 recovery fee.',
    this.discount = 0,
  });

  final String id;
  final String number;
  final DocumentType type;
  final String clientId;
  final List<InvoiceItem> items;
  final DateTime issueDate;
  final DateTime dueDate;
  final InvoiceStatus status;
  final Uint8List? signaturePngBytes;
  final String notes;
  final String paymentTerms;

  /// Global discount applied on the pre-tax subtotal, in percent.
  final double discount;

  // -- Computed totals ------------------------------------------------------

  double get subtotalHT =>
      roundMoney(items.fold<double>(0, (sum, item) => sum + item.totalHT));

  double get discountAmount => roundMoney(subtotalHT * discount / 100);

  double get netHT => roundMoney(subtotalHT - discountAmount);

  double get _discountFactor => subtotalHT == 0 ? 1 : netHT / subtotalHT;

  /// VAT total per rate, e.g. `{20.0: 143.20, 5.5: 8.15}`.
  Map<double, double> get vatBreakdown {
    final map = <double, double>{};
    for (final item in items) {
      if (item.vatRate.rate == 0) continue;
      final amount = item.vatAmount * _discountFactor;
      map.update(item.vatRate.rate, (v) => roundMoney(v + amount),
          ifAbsent: () => roundMoney(amount));
    }
    return map;
  }

  /// Pre-tax base per rate, used for the legal VAT recap table.
  Map<double, double> get baseBreakdown {
    final map = <double, double>{};
    for (final item in items) {
      final base = item.totalHT * _discountFactor;
      map.update(item.vatRate.rate, (v) => roundMoney(v + base),
          ifAbsent: () => roundMoney(base));
    }
    return map;
  }

  double get totalVat =>
      roundMoney(vatBreakdown.values.fold<double>(0, (a, b) => a + b));

  double get totalTTC => roundMoney(netHT + totalVat);

  bool get isSigned => signaturePngBytes != null && signaturePngBytes!.isNotEmpty;

  /// A sent invoice past its due date is displayed as overdue without
  /// mutating the stored status.
  InvoiceStatus get effectiveStatus {
    if (type == DocumentType.invoice &&
        status == InvoiceStatus.sent &&
        DateTime.now().isAfter(DateTime(dueDate.year, dueDate.month, dueDate.day, 23, 59))) {
      return InvoiceStatus.overdue;
    }
    return status;
  }

  bool get isUnpaid =>
      type == DocumentType.invoice &&
      (status == InvoiceStatus.sent || status == InvoiceStatus.overdue);

  Invoice copyWith({
    String? id,
    String? number,
    DocumentType? type,
    String? clientId,
    List<InvoiceItem>? items,
    DateTime? issueDate,
    DateTime? dueDate,
    InvoiceStatus? status,
    Uint8List? signaturePngBytes,
    bool clearSignature = false,
    String? notes,
    String? paymentTerms,
    double? discount,
  }) {
    return Invoice(
      id: id ?? this.id,
      number: number ?? this.number,
      type: type ?? this.type,
      clientId: clientId ?? this.clientId,
      items: items ?? this.items,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      signaturePngBytes:
          clearSignature ? null : (signaturePngBytes ?? this.signaturePngBytes),
      notes: notes ?? this.notes,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      discount: discount ?? this.discount,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'type': type.name,
        'clientId': clientId,
        'items': items.map((e) => e.toJson()).toList(),
        'issueDate': issueDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'status': status.name,
        'signature':
            signaturePngBytes == null ? null : base64Encode(signaturePngBytes!),
        'notes': notes,
        'paymentTerms': paymentTerms,
        'discount': discount,
      };

  factory Invoice.fromJson(Map<String, dynamic> json) {
    final rawSignature = json['signature'] as String?;
    return Invoice(
      id: json['id'] as String,
      number: (json['number'] ?? '') as String,
      type: DocumentType.fromName(json['type'] as String?),
      clientId: (json['clientId'] ?? '') as String,
      items: ((json['items'] as List<dynamic>?) ?? const [])
          .map((e) => InvoiceItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      issueDate: DateTime.parse(json['issueDate'] as String),
      dueDate: DateTime.parse(json['dueDate'] as String),
      status: InvoiceStatus.fromName(json['status'] as String?),
      signaturePngBytes:
          rawSignature == null ? null : base64Decode(rawSignature),
      notes: (json['notes'] ?? '') as String,
      paymentTerms: (json['paymentTerms'] ?? '') as String,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
    );
  }

  String encode() => jsonEncode(toJson());

  factory Invoice.decode(String raw) =>
      Invoice.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  @override
  bool operator ==(Object other) => other is Invoice && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

// ---------------------------------------------------------------------------
// Company profile (issuer of the documents)
// ---------------------------------------------------------------------------

class CompanyProfile {
  const CompanyProfile({
    this.name = 'Your Company',
    this.address = '',
    this.email = '',
    this.phone = '',
    this.website = '',
    this.siret = '',
    this.vatNumber = '',
    this.iban = '',
    this.bic = '',
    this.bankName = '',
    this.logoBytes,
    this.legalFooter = '',
  });

  final String name;
  final String address;
  final String email;
  final String phone;
  final String website;
  final String siret;
  final String vatNumber;
  final String iban;
  final String bic;
  final String bankName;
  final Uint8List? logoBytes;
  final String legalFooter;

  bool get hasLogo => logoBytes != null && logoBytes!.isNotEmpty;

  CompanyProfile copyWith({
    String? name,
    String? address,
    String? email,
    String? phone,
    String? website,
    String? siret,
    String? vatNumber,
    String? iban,
    String? bic,
    String? bankName,
    Uint8List? logoBytes,
    bool clearLogo = false,
    String? legalFooter,
  }) {
    return CompanyProfile(
      name: name ?? this.name,
      address: address ?? this.address,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      siret: siret ?? this.siret,
      vatNumber: vatNumber ?? this.vatNumber,
      iban: iban ?? this.iban,
      bic: bic ?? this.bic,
      bankName: bankName ?? this.bankName,
      logoBytes: clearLogo ? null : (logoBytes ?? this.logoBytes),
      legalFooter: legalFooter ?? this.legalFooter,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'address': address,
        'email': email,
        'phone': phone,
        'website': website,
        'siret': siret,
        'vatNumber': vatNumber,
        'iban': iban,
        'bic': bic,
        'bankName': bankName,
        'logo': logoBytes == null ? null : base64Encode(logoBytes!),
        'legalFooter': legalFooter,
      };

  factory CompanyProfile.fromJson(Map<String, dynamic> json) {
    final rawLogo = json['logo'] as String?;
    return CompanyProfile(
      name: (json['name'] ?? 'Your Company') as String,
      address: (json['address'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      phone: (json['phone'] ?? '') as String,
      website: (json['website'] ?? '') as String,
      siret: (json['siret'] ?? '') as String,
      vatNumber: (json['vatNumber'] ?? '') as String,
      iban: (json['iban'] ?? '') as String,
      bic: (json['bic'] ?? '') as String,
      bankName: (json['bankName'] ?? '') as String,
      logoBytes: rawLogo == null ? null : base64Decode(rawLogo),
      legalFooter: (json['legalFooter'] ?? '') as String,
    );
  }

  String encode() => jsonEncode(toJson());

  factory CompanyProfile.decode(String raw) =>
      CompanyProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}
