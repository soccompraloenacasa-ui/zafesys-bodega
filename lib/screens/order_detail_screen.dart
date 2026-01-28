import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/order.dart';
import '../widgets/status_badge.dart';
import '../utils/helpers.dart';

class OrderDetailScreen extends StatefulWidget {
  final int installationId;

  const OrderDetailScreen({super.key, required this.installationId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    await context.read<AppProvider>().loadOrderDetail(widget.installationId);
  }

  Future<void> _handlePrepare() async {
    final provider = context.read<AppProvider>();
    final success = await provider.markAsPrepared(widget.installationId);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? 'Pedido marcado como preparado' : provider.error ?? 'Error',
          ),
          backgroundColor: success ? const Color(0xFF059669) : Colors.red,
        ),
      );
    }
  }

  Future<void> _handleDeliver() async {
    final provider = context.read<AppProvider>();
    final success = await provider.markAsDelivered(widget.installationId);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? 'Pedido marcado como entregado' : provider.error ?? 'Error',
          ),
          backgroundColor: success ? const Color(0xFF2563EB) : Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final order = provider.selectedOrder;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Pedido #${widget.installationId}'),
        backgroundColor: const Color(0xFFF97316),
        foregroundColor: Colors.white,
      ),
      body: provider.isLoading && order == null
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFF97316),
              ),
            )
          : order == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No se pudo cargar el pedido',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadOrder,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadOrder,
                  color: const Color(0xFFF97316),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status and date
                        _buildSection(
                          title: 'Estado del Pedido',
                          child: Row(
                            children: [
                              StatusBadge(status: order.warehouseStatus),
                              const Spacer(),
                              Icon(
                                Icons.calendar_today,
                                size: 16,
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                Helpers.formatDate(order.scheduledDate),
                                style: TextStyle(
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Installation info
                        _buildSection(
                          title: 'Información de Instalación',
                          child: Column(
                            children: [
                              _buildInfoRow(Icons.access_time, 'Hora', Helpers.formatTime(order.scheduledTime)),
                              _buildInfoRow(Icons.engineering, 'Técnico', order.technicianName ?? 'Sin asignar'),
                              _buildInfoRow(Icons.person, 'Cliente', order.clientName),
                              _buildInfoRow(Icons.location_on, 'Dirección', order.address),
                              if (order.city != null)
                                _buildInfoRow(Icons.location_city, 'Ciudad', order.city!),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Products
                        _buildSection(
                          title: 'Productos a Preparar',
                          child: Column(
                            children: order.products.map((product) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Row(
                                  children: [
                                    // Product image placeholder
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF97316).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: product.productImageUrl != null
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(8),
                                              child: Image.network(
                                                product.productImageUrl!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => const Icon(
                                                  Icons.inventory_2,
                                                  color: Color(0xFFF97316),
                                                ),
                                              ),
                                            )
                                          : const Icon(
                                              Icons.inventory_2,
                                              color: Color(0xFFF97316),
                                            ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product.productName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 15,
                                            ),
                                          ),
                                          if (product.productModel != null)
                                            Text(
                                              product.productModel!,
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                          if (product.productSku != null)
                                            Text(
                                              'SKU: ${product.productSku}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade500,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    // Quantity
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF97316),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '${product.quantity}x',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        // Notes
                        if (order.notes != null && order.notes!.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          _buildSection(
                            title: 'Notas',
                            child: Text(
                              order.notes!,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ],

                        // Prepared info
                        if (order.warehouseStatus != OrderStatus.pendiente) ...[
                          const SizedBox(height: 16),
                          _buildSection(
                            title: 'Información de Preparación',
                            child: Column(
                              children: [
                                if (order.preparedBy != null)
                                  _buildInfoRow(Icons.person, 'Preparado por', order.preparedBy!),
                                if (order.preparedAt != null)
                                  _buildInfoRow(
                                    Icons.check_circle,
                                    'Preparado a las',
                                    '${Helpers.formatTime('${order.preparedAt!.hour}:${order.preparedAt!.minute}')} - ${Helpers.formatDateShort(order.preparedAt!)}',
                                  ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 100), // Space for button
                      ],
                    ),
                  ),
                ),
      bottomNavigationBar: order != null
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: _buildActionButton(order),
              ),
            )
          : null,
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFFF97316),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.grey.shade500,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(Order order) {
    final isLoading = context.watch<AppProvider>().isLoading;

    switch (order.warehouseStatus) {
      case OrderStatus.pendiente:
        return ElevatedButton.icon(
          onPressed: isLoading ? null : _handlePrepare,
          icon: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.check),
          label: const Text('Marcar como Preparado'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF97316),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      case OrderStatus.preparado:
        return ElevatedButton.icon(
          onPressed: isLoading ? null : _handleDeliver,
          icon: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.local_shipping),
          label: const Text('Marcar como Entregado'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      case OrderStatus.entregado:
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFDBEAFE),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: Color(0xFF2563EB)),
              SizedBox(width: 8),
              Text(
                'Pedido Entregado',
                style: TextStyle(
                  color: Color(0xFF2563EB),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
    }
  }
}
