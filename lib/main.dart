import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: BillingApp(), debugShowCheckedModeBanner: false));

class BillingApp extends StatefulWidget {
  const BillingApp({super.key});
  @override
  State<BillingApp> createState() => _BillingAppState();
}

class _BillingAppState extends State<BillingApp> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _quantity = TextEditingController();
  List<Map<String, dynamic>> products = [];
  double total = 0, gst = 0;

  void _addProduct() {
    if (_formKey.currentState!.validate()) {
      final name = _name.text;
      final price = double.parse(_price.text);
      final quantity = int.parse(_quantity.text);
      final subtotal = price * quantity;

      setState(() {
        products.add({"name": name, "price": price, "qty": quantity, "subtotal": subtotal});
        total = products.fold(0, (s, p) => s + p["subtotal"]);
        gst = total > 1000 ? total * 0.05 : 0;
        _name.clear(); _price.clear(); _quantity.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Product Billing System"), backgroundColor: Colors.blue),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Form(
            key: _formKey,
            child: Column(children: [
              _field(_name, "Product Name"),
              _field(_price, "Product Price", num: true),
              _field(_quantity, "Quantity", num: true),
              ElevatedButton(onPressed: _addProduct, child: const Text("Add Product"))
            ]),
          ),
          Expanded(
            child: ListView(
              children: products.map((p) => ListTile(
                title: Text(p["name"]),
                subtitle: Text("₹${p["price"]} × ${p["qty"]} = ₹${p["subtotal"]}"),
              )).toList(),
            ),
          ),
          Divider(),
          Text("Total Before GST: ₹$total"),
          Text("GST: ₹$gst"),
          Text("Total After GST: ₹${total + gst}", style: const TextStyle(color: Colors.green)),
        ]),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, {bool num = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: TextFormField(
      controller: c,
      keyboardType: num ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: (v) {
        if (v == null || v.isEmpty) return "Enter $label";
        if (num && (double.tryParse(v) ?? 0) <= 0) return "Enter valid $label";
        return null;
      },
    ),
  );
}
