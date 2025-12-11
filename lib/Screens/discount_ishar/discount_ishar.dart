import 'package:flutter/material.dart';
import 'package:quds_yaghmour/Server/server.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class DiscountNotificationPage extends StatefulWidget {
  final name, customerID;

  const DiscountNotificationPage(
      {super.key, required this.name, required this.customerID});
  @override
  _DiscountNotificationPageState createState() =>
      _DiscountNotificationPageState();
}

class _DiscountNotificationPageState extends State<DiscountNotificationPage> {
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  void _sendDiscountNotification() async {
    final value = _valueController.text.trim();
    final notes = _notesController.text.trim();

    if (value.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('يرجى إدخال قيمة الخصم')),
      );
      return;
    }

    final url =
        Uri.parse('http://app.qasrawi.ps:8800/quds_qasrawi/api/ishar-discount');

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? company_id = prefs.getInt('company_id');
      int? salesman_id = prefs.getInt('salesman_id');
      final response = await http.post(
        url,
        headers: {'Accept': 'application/json'},
        body: {
          'customer_id': widget.customerID.toString(),
          'customer_name': widget.name.toString(),
          'money_amount': value,
          'salesman_id': salesman_id.toString(),
          'company_id': company_id.toString(),
          'notes': _notesController.text == "" ? "-" : _notesController.text,
        },
      );

      final data = json.decode(response.body);
      if (response.statusCode == 201 && data['status'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'تم إرسال إشعار الخصم')),
        );
        _valueController.clear();
        _notesController.clear();
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل في إرسال الإشعار')),
        );
      }
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء الاتصال بالخادم')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'إشعار خصم',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Main_Color,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _valueController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'قيمة الخصم',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'ملاحظات',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _sendDiscountNotification,
              style: ElevatedButton.styleFrom(
                backgroundColor: Main_Color,
                minimumSize: Size(double.infinity, 50),
              ),
              child: Text(
                'إرسال إشعار خصم',
                style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
