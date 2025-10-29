import 'package:flutter/material.dart';
import '../models/product.dart';
import '../Services/ApiService.dart';
import 'ProductDetailScreen.dart';

class VerProductosScreen extends StatefulWidget {
  @override
  _VerProductosScreenState createState() => _VerProductosScreenState();
}

class _VerProductosScreenState extends State<VerProductosScreen> {
  final ApiService apiService = ApiService();
  List<Product> productos = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProductos();
  }

  void _fetchProductos() async {
    try {
      final fetched = await apiService.getProducts();
      setState(() {
        productos = fetched;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Productos')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: productos.length,
              itemBuilder: (context, index) {
                final p = productos[index];
                return ListTile(
                  title: Text(p.name),
                  subtitle: Text('\$${p.price.toStringAsFixed(2)}'),
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(product: p)));
                  },
                );
              },
            ),
    );
  }
}
