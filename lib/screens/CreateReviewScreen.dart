import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/ApiService.dart';

class CreateProductScreen extends StatefulWidget {
  @override
  _CreateProductScreenState createState() => _CreateProductScreenState();
}

class _CreateProductScreenState extends State<CreateProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService apiService = ApiService();

  TextEditingController nameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController stockController = TextEditingController();

  bool isLoading = false;

  Future<void> createProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      // ✅ Obtener el companyId desde el login guardado en SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final companyId = prefs.getString('userId');

      if (companyId == null || companyId.isEmpty) {
        throw Exception('No se encontró el ID de la empresa. Inicie sesión nuevamente.');
      }

      final productData = {
        'name': nameController.text.trim(),
        'description': descriptionController.text.trim(),
        'price': double.parse(priceController.text.trim()),
        'stock': int.parse(stockController.text.trim()),
        'companyId': companyId, // ✅ Este valor es clave
      };

      print('📦 Datos enviados al backend: $productData');

      await apiService.createProduct(productData);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ Producto creado correctamente')),
      );

      Navigator.pop(context); // Volver a la pantalla anterior (AdminHomeScreen)
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('❌ Error: ${e.toString()}')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Crear Producto'),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Nombre del Producto'),
                validator: (v) => v!.isEmpty ? 'Ingrese un nombre válido' : null,
              ),
              TextFormField(
                controller: descriptionController,
                decoration: InputDecoration(labelText: 'Descripción'),
                maxLines: 3,
              ),
              TextFormField(
                controller: priceController,
                decoration: InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Ingrese el precio' : null,
              ),
              TextFormField(
                controller: stockController,
                decoration: InputDecoration(labelText: 'Stock'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Ingrese el stock' : null,
              ),
              SizedBox(height: 24),
              isLoading
                  ? Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: createProduct,
                      child: Text('Crear Producto'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
