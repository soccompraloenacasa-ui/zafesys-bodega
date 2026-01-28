enum OrderStatus {
  pendiente,
  preparado,
  entregado,
}

class OrderProduct {
  final int productId;
  final String productName;
  final String? productModel;
  final String? productSku;
  final String? productImageUrl;
  final int quantity;

  OrderProduct({
    required this.productId,
    required this.productName,
    this.productModel,
    this.productSku,
    this.productImageUrl,
    required this.quantity,
  });

  factory OrderProduct.fromJson(Map<String, dynamic> json) {
    return OrderProduct(
      productId: json['product_id'] ?? json['id'] ?? 0,
      productName: json['product_name'] ?? json['name'] ?? 'Producto',
      productModel: json['product_model'] ?? json['model'],
      productSku: json['product_sku'] ?? json['sku'],
      productImageUrl: json['product_image_url'] ?? json['image_url'],
      quantity: json['quantity'] ?? 1,
    );
  }
}

class Order {
  final int installationId;
  final String clientName;
  final String address;
  final String? city;
  final DateTime scheduledDate;
  final String? scheduledTime;
  final String? technicianName;
  final int? technicianId;
  final List<OrderProduct> products;
  final OrderStatus warehouseStatus;
  final String? preparedBy;
  final DateTime? preparedAt;
  final String? notes;

  Order({
    required this.installationId,
    required this.clientName,
    required this.address,
    this.city,
    required this.scheduledDate,
    this.scheduledTime,
    this.technicianName,
    this.technicianId,
    required this.products,
    required this.warehouseStatus,
    this.preparedBy,
    this.preparedAt,
    this.notes,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    // Parse status
    OrderStatus status = OrderStatus.pendiente;
    final statusStr = json['warehouse_status']?.toString().toLowerCase() ?? 'pendiente';
    if (statusStr == 'preparado') {
      status = OrderStatus.preparado;
    } else if (statusStr == 'entregado') {
      status = OrderStatus.entregado;
    }

    // Parse products
    List<OrderProduct> products = [];
    if (json['products'] != null && json['products'] is List) {
      products = (json['products'] as List)
          .map((p) => OrderProduct.fromJson(p as Map<String, dynamic>))
          .toList();
    } else if (json['product_name'] != null) {
      // Single product from installation
      products = [
        OrderProduct(
          productId: json['product_id'] ?? 0,
          productName: json['product_name'] ?? 'Producto',
          productModel: json['product_model'],
          productSku: json['product_sku'],
          productImageUrl: json['product_image_url'],
          quantity: json['quantity'] ?? 1,
        )
      ];
    }

    // Parse date
    DateTime scheduledDate;
    try {
      scheduledDate = DateTime.parse(json['scheduled_date'] ?? DateTime.now().toIso8601String());
    } catch (e) {
      scheduledDate = DateTime.now();
    }

    return Order(
      installationId: json['installation_id'] ?? json['id'] ?? 0,
      clientName: json['client_name'] ?? json['lead_name'] ?? 'Cliente',
      address: json['address'] ?? 'Sin dirección',
      city: json['city'],
      scheduledDate: scheduledDate,
      scheduledTime: json['scheduled_time'],
      technicianName: json['technician_name'],
      technicianId: json['technician_id'],
      products: products,
      warehouseStatus: status,
      preparedBy: json['prepared_by'],
      preparedAt: json['prepared_at'] != null ? DateTime.tryParse(json['prepared_at']) : null,
      notes: json['notes'] ?? json['customer_notes'],
    );
  }

  String get statusText {
    switch (warehouseStatus) {
      case OrderStatus.pendiente:
        return 'Pendiente';
      case OrderStatus.preparado:
        return 'Preparado';
      case OrderStatus.entregado:
        return 'Entregado';
    }
  }

  String get statusValue {
    switch (warehouseStatus) {
      case OrderStatus.pendiente:
        return 'pendiente';
      case OrderStatus.preparado:
        return 'preparado';
      case OrderStatus.entregado:
        return 'entregado';
    }
  }

  Order copyWith({
    OrderStatus? warehouseStatus,
    String? preparedBy,
    DateTime? preparedAt,
  }) {
    return Order(
      installationId: installationId,
      clientName: clientName,
      address: address,
      city: city,
      scheduledDate: scheduledDate,
      scheduledTime: scheduledTime,
      technicianName: technicianName,
      technicianId: technicianId,
      products: products,
      warehouseStatus: warehouseStatus ?? this.warehouseStatus,
      preparedBy: preparedBy ?? this.preparedBy,
      preparedAt: preparedAt ?? this.preparedAt,
      notes: notes,
    );
  }
}
