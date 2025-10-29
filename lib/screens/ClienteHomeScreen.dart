import 'package:flutter/material.dart';
import '../Services/ApiService.dart';
import '../models/product.dart';
import 'ProductDetailScreen.dart';
import 'CarritoScreen.dart';
import 'LoginScreen.dart';

class ClienteHomeScreen extends StatefulWidget {
  @override
  _ClienteHomeScreenState createState() => _ClienteHomeScreenState();
}

class _ClienteHomeScreenState extends State<ClienteHomeScreen> {
  final ApiService apiService = ApiService();
  List<Product> products = [];
  List<Product> carrito = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    setState(() => isLoading = true);
    try {
      final fetched = await apiService.getProducts();
      setState(() {
        products = fetched;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  void agregarAlCarrito(Product product) {
    setState(() {
      carrito.add(product);
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('${product.name} agregado al carrito')));
  }

  void abrirCarrito() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CarritoScreen(carrito: carrito)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Productos'),
        actions: [
          IconButton(
            icon: Icon(Icons.shopping_cart),
            tooltip: 'Ver carrito',
            onPressed: abrirCarrito,
          ),
          IconButton(
            icon: Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () => LoginScreen.logout(context),
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchProducts,
              child: products.isEmpty
                  ? Center(child: Text('No hay productos disponibles'))
                  : ListView.builder(
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final p = products[index];
                        return Card(
                          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: ListTile(
                            title: Text(p.name),
                            subtitle: Text('\$${p.price.toStringAsFixed(2)}'),
                            trailing: IconButton(
                              icon: Icon(Icons.add_shopping_cart),
                              tooltip: 'Agregar al carrito',
                              onPressed: () => agregarAlCarrito(p),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => ProductDetailScreen(product: p)),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}