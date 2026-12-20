import 'package:flutter/material.dart';
import '../database/database.dart';
import '../models/offer.dart';


class AdminOffersPage extends StatefulWidget {
  const AdminOffersPage({super.key});

  @override
  State<AdminOffersPage> createState() => _AdminOffersPageState();
}

class _AdminOffersPageState extends State<AdminOffersPage> {
  late Future<List<Offer>> _offersFuture;

  @override
  void initState() {
    super.initState();
    _loadOffers();
  }

  void _loadOffers() {
    _offersFuture = AppDatabase.instance.getOffers();
  }

  void _refreshOffers() {
    setState(_loadOffers);
  }

  Future<void> _showOfferForm({Offer? existingOffer}) async {
    final formKey = GlobalKey<FormState>();
    final titleController =
    TextEditingController(text: existingOffer?.title ?? '');
    final descriptionController =
    TextEditingController(text: existingOffer?.description ?? '');
    final priceController = TextEditingController(
      text: existingOffer == null ? '' : existingOffer.price.toString(),
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(existingOffer == null ? 'Add Offer' : 'Edit Offer'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a title';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: descriptionController,
                    decoration:
                    const InputDecoration(labelText: 'Description'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a description';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: priceController,
                    decoration: const InputDecoration(labelText: 'Price'),
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      final price = double.tryParse(value?.trim() ?? '');
                      if (price == null || price <= 0) {
                        return 'Enter a valid price';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final offer = Offer(
                  id: existingOffer?.id,
                  title: titleController.text.trim(),
                  description: descriptionController.text.trim(),
                  price: double.parse(priceController.text.trim()),
                );

                if (existingOffer == null) {
                  await AppDatabase.instance.insertOffer(offer);
                } else {
                  await AppDatabase.instance.updateOffer(offer);
                }

                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    await Future<void>.delayed(const Duration(milliseconds: 300));

    if (saved == true && mounted) {
      _refreshOffers();
    }

    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
  }

  Future<void> _deleteOffer(Offer offer) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Offer'),
          content: Text('Delete "${offer.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true && offer.id != null) {
      await AppDatabase.instance.deleteOffer(offer.id!);

      if (mounted) {
        _refreshOffers();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Offers')),
      body: FutureBuilder<List<Offer>>(
        future: _offersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Could not load offers.'));
          }

          final offers = snapshot.data ?? [];

          if (offers.isEmpty) {
            return const Center(child: Text('No offers available.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final offer = offers[index];

              return Card(
                child: ListTile(
                  title: Text(offer.title),
                  subtitle: Text(
                    '${offer.description}\n'
                        'EGP ${offer.price.toStringAsFixed(2)}',
                  ),
                  isThreeLine: true,
                  trailing: Wrap(
                    children: [
                      IconButton(
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit),
                        onPressed: () =>
                            _showOfferForm(existingOffer: offer),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteOffer(offer),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showOfferForm(),
        child: const Icon(Icons.add),
        backgroundColor: const Color(0xFFD84315),
        foregroundColor: Colors.white
      ),
    );
  }
}