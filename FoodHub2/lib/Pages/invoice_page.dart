import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/invoice.dart';
import 'invoice_details_page.dart';

class InvoicePage extends StatelessWidget {
  final String ordersJson;
  final String customerName;

  const InvoicePage({
    super.key,
    required this.ordersJson,
    required this.customerName,
  });

  List<Invoice> _parseInvoices() {
    if (ordersJson.trim().isEmpty) {
      return [];
    }

    final decodedOrders = jsonDecode(ordersJson) as List<dynamic>;

    return decodedOrders.map((order) {
      return Invoice.fromMap(
        Map<String, dynamic>.from(order as Map),
        customerName: customerName,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    late final List<Invoice> invoices;

    try {
      invoices = _parseInvoices();
    } catch (_) {
      return Scaffold(
        appBar: AppBar(title: const Text('Invoices')),
        body: const Center(child: Text('Could not load invoices.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Invoices')),
      body: invoices.isEmpty
          ? const Center(child: Text('No invoices available.'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: invoices.length,
        itemBuilder: (context, index) {
          final invoice = invoices[index];

          return Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long),
              title: Text('Order #${invoice.orderId}'),
              subtitle: Text(
                '${invoice.items.length} item(s) • ${invoice.status}',
              ),
              trailing: Text(
                'EGP ${invoice.totalAmount.toStringAsFixed(2)}',
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => InvoiceDetailsPage(invoice: invoice),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}