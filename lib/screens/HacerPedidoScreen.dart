import 'package:flutter/material.dart';
import '../models/product.dart';
import '../Services/ApiService.dart';

class HacerPedidoScreen extends StatefulWidget {
  final List<Product> carrito;

  HacerPedidoScreen({required this.carrito});

  @override
  _HacerPedidoScreenState createState() => _HacerPedidoScreenState();
}

class _HacerPedidoScreenState extends State<HacerPedidoScreen> {
  final ApiService apiService = ApiService();
  bool isProcessing = false;

  double get totalPrice =>
      widget.carrito.fold(0, (sum, item) => sum + item.price);

  void confirmarPedido() async {
    if (widget.carrito.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('El carrito está vacío')));
      return;
    }

    setState(() => isProcessing = true);

    try {
      // Itera sobre los productos del carrito y crea un pedido por cada uno
      for (var product in widget.carrito) {
        await apiService.createOrder({
          'productId': product.id,
          'quantity': 1, // puedes agregar input para cantidad si quieres
        });
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Pedido confirmado')));
      Navigator.pop(context); // vuelve al carrito
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al confirmar pedido: ${e.toString()}')));
    } finally {
      setState(() => isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Confirmar Pedido')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: widget.carrito.isEmpty
                  ? Center(child: Text('El carrito está vacío'))
                  : ListView.builder(
                      itemCount: widget.carrito.length,
                      itemBuilder: (context, index) {
                        final product = widget.carrito[index];
                        return ListTile(
                          title: Text(product.name),
                          subtitle:
                              Text('\$${product.price.toStringAsFixed(2)}'),
                        );
                      },
                    ),
            ),
            Text('Total: \$${totalPrice.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: isProcessing ? null : confirmarPedido,
              child: isProcessing
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text('Confirmar Pedido'),
            ),
          ],
        ),
      ),
    );
  }
}
