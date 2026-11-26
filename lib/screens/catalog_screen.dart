import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/product.dart';
import 'detail_screen.dart';
import 'cart_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  // Fungsi untuk membaca dan mengonversi file JSON ke List<Product>
  Future<List<Product>> loadProductsFromAssets() async {
    // Membaca string isi file JSON dari assets
    final String jsonString = await rootBundle.loadString('assets/products.json');
    // Jika diletakkan di folder android app:
    // final String jsonString = await rootBundle.loadString('android/app/src/main/assets/products.json');

    // Decode string JSON menjadi List dynamic
    final List<dynamic> jsonList = jsonDecode(jsonString);

    // Memetakan setiap objek JSON ke instansiasi class Product
    return jsonList.map((json) => Product.fromJson(json)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Toko'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (ctx) => const CartScreen()),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: loadProductsFromAssets(),
        builder: (context, snapshot) {
          // 1. Tampilkan indikator loading saat data sedang dibaca
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Tampilkan pesan error jika terjadi masalah saat membaca data
          if (snapshot.hasError) {
            return Center(
              child: Text('Gagal memuat data: ${snapshot.error}'),
            );
          }

          // 3. Jika data tidak ada atau kosong
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada produk tersedia.'));
          }

          final products = snapshot.data!;

          // 4. Tampilkan daftar produk menggunakan GridView
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 1,
              childAspectRatio: 4 / 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (ctx, i) {
              final product = products[i];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (ctx) => DetailScreen(product: product)),
                ),
                child: Card(
                  elevation: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.title,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Rp ${product.price.toStringAsFixed(0)}',
                              style: const TextStyle(color: Colors.green),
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
        },
      ),
    );
  }
}