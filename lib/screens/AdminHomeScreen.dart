import 'package:flutter/material.dart';
import '../Services/ApiService.dart';
import '../models/product.dart';
import 'CreateProductScreen.dart';
import 'EditProductScreen.dart';
import 'LoginScreen.dart';

class AdminHomeScreen extends StatefulWidget {
  @override
  _AdminHomeScreenState createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final ApiService apiService = ApiService();
  List<Product> products = [];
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

  void navigateToCreate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CreateProductScreen()),
    );
    fetchProducts();
  }

  void navigateToEdit(Product product) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditProductScreen(product: product)),
    );
    fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Productos (Empresa)'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            tooltip: 'Crear producto',
            onPressed: navigateToCreate,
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
                        final product = products[index];
                        return Card(
                          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: ListTile(
                            title: Text(product.name),
                            subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                            trailing: IconButton(
                              icon: Icon(Icons.edit),
                              tooltip: 'Editar producto',
                              onPressed: () => navigateToEdit(product),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

