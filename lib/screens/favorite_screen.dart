import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/meal.dart';

class FavoriteScreen extends StatelessWidget {
  final String username;

  const FavoriteScreen({super.key, required this.username});

  String _formatRupiah(int price) {
    return 'Rp ${price.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}';
  }

  Widget _buildMockBarcode() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < 28; i++)
          Container(
            width: (i % 3 == 0) ? 3 : ((i % 5 == 0) ? 1 : 2),
            height: 35,
            color: i % 2 == 0 ? Colors.black : Colors.white,
          ),
      ],
    );
  }

  void _showReceiptDialog(BuildContext context, List<Meal> meals, Box<int> qtyBox, int grandTotal, int cashPaid) {
    final int change = cashPaid - grandTotal;
    final String formattedDate = DateTime.now().toString().substring(0, 16);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: Colors.grey[100],
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(20),
                        spreadRadius: 1,
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: Text(
                          'POS CASHIER SYSTEM',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Center(
                        child: Text(
                          'Jl. Kaliurang KM 5, Yogyakarta',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Center(
                        child: Text(
                          'Telp: (0274) 555123',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '--------------------------------------------',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Tgl: $formattedDate', style: const TextStyle(fontSize: 11)),
                          Text('Cashier: $username', style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                      const Text(
                        '--------------------------------------------',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      // Items List
                      for (final meal in meals) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                meal.strMeal,
                                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${qtyBox.get(meal.idMeal)}x',
                              style: const TextStyle(fontSize: 13),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              _formatRupiah(meal.price * (qtyBox.get(meal.idMeal) ?? 0)),
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ],
                      const SizedBox(height: 8),
                      const Text(
                        '--------------------------------------------',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Grand Total:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            _formatRupiah(grandTotal),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Tunai / Cash:', style: TextStyle(fontSize: 13)),
                          Text(_formatRupiah(cashPaid), style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Kembalian:',
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                          ),
                          Text(
                            _formatRupiah(change),
                            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        '============================',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Center(
                        child: Text(
                          'TERIMA KASIH',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                      const Center(
                        child: Text(
                          'Silakan Datang Kembali!',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Barcode graphic
                      Center(child: _buildMockBarcode()),
                      const SizedBox(height: 4),
                      const Center(
                        child: Text(
                          '*123230145*',
                          style: TextStyle(fontSize: 10, letterSpacing: 3),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Selesai / Cetak Struk'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        onPressed: () {
                          // Clear the boxes
                          Hive.box<Meal>('cartMeals').clear();
                          Hive.box<int>('cartQuantities').clear();
                          Navigator.pop(dialogContext);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _checkout(BuildContext context, List<Meal> meals, Box<int> qtyBox) {
    int grandTotal = 0;
    for (final meal in meals) {
      final qty = qtyBox.get(meal.idMeal, defaultValue: 0) ?? 0;
      grandTotal += meal.price * qty;
    }

    final cashController = TextEditingController();
    int cashAmount = 0;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final change = cashAmount - grandTotal;
            final isSufficient = cashAmount >= grandTotal;

            void updateCash(int val) {
              setDialogState(() {
                cashAmount = val;
                cashController.text = val.toString();
              });
            }

            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.payment, color: Colors.orange),
                  SizedBox(width: 8),
                  Text('Proses Pembayaran'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Belanja:',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          _formatRupiah(grandTotal),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: cashController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Uang Tunai / Cash (Rp)',
                        border: OutlineInputBorder(),
                        prefixText: 'Rp ',
                      ),
                      onChanged: (val) {
                        setDialogState(() {
                          cashAmount = int.tryParse(val) ?? 0;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    // Quick cash chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ActionChip(
                          label: const Text('Uang Pas'),
                          onPressed: () => updateCash(grandTotal),
                        ),
                        if (grandTotal < 50000)
                          ActionChip(
                            label: const Text('Rp 50.000'),
                            onPressed: () => updateCash(50000),
                          ),
                        if (grandTotal < 100000)
                          ActionChip(
                            label: const Text('Rp 100.000'),
                            onPressed: () => updateCash(100000),
                          ),
                        if (grandTotal > 0)
                          ActionChip(
                            label: Text(_formatRupiah(((grandTotal / 10000).ceil() * 10000))),
                            onPressed: () => updateCash(((grandTotal / 10000).ceil() * 10000)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kembalian:',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          change >= 0 ? _formatRupiah(change) : 'Belum Cukup',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: change >= 0 ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: !isSufficient
                      ? null
                      : () {
                          // Close payment input dialog
                          Navigator.pop(dialogContext);
                          // Show receipt dialog
                          _showReceiptDialog(context, meals, qtyBox, grandTotal, cashAmount);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Bayar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mealsBox = Hive.box<Meal>('cartMeals');
    final qtyBox = Hive.box<int>('cartQuantities');

    return ValueListenableBuilder(
      valueListenable: mealsBox.listenable(),
      builder: (context, Box<Meal> box, _) {
        if (box.values.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Keranjang belanja kosong!',
                  style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        }

        final meals = box.values.toList();
        int grandTotal = 0;

        for (final meal in meals) {
          final qty = qtyBox.get(meal.idMeal, defaultValue: 0) ?? 0;
          grandTotal += meal.price * qty;
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: meals.length,
                itemBuilder: (context, index) {
                  final meal = meals[index];
                  final qty = qtyBox.get(meal.idMeal, defaultValue: 0) ?? 0;
                  final subtotal = meal.price * qty;

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              meal.strMealThumb,
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  meal.strMeal,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${meal.formattedPrice} x $qty',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Subtotal: ${_formatRupiah(subtotal)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange[800],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                onPressed: () {
                                  if (qty <= 1) {
                                    qtyBox.delete(meal.idMeal);
                                    mealsBox.delete(meal.idMeal);
                                  } else {
                                    qtyBox.put(meal.idMeal, qty - 1);
                                    mealsBox.put(meal.idMeal, meal); // touch to trigger listener
                                  }
                                },
                              ),
                              Text(
                                '$qty',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                onPressed: () {
                                  qtyBox.put(meal.idMeal, qty + 1);
                                  mealsBox.put(meal.idMeal, meal); // touch to trigger listener
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withAlpha(51),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pembayaran:',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          _formatRupiah(grandTotal),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.payment),
                        label: const Text('Checkout / Bayar', style: TextStyle(fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _checkout(context, meals, qtyBox),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
