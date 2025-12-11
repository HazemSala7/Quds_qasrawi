import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:quds_yaghmour/Server/server.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../customer_details/customer_details.dart';

class CustomerCard extends StatefulWidget {
  final name, phone, price_code, latt, long, l_active, cash, allowed_discount;
  int id, index;
  CustomerCard(
      {Key? key,
      required this.id,
      required this.index,
      required this.allowed_discount,
      this.name,
      this.l_active,
      this.latt,
      this.long,
      this.price_code,
      this.cash,
      this.phone})
      : super(key: key);

  @override
  State<CustomerCard> createState() => _CustomerCardState();
}

class _CustomerCardState extends State<CustomerCard> {
  @override
  addHistory() async {
    var url =
        'http://app.qasrawi.ps:8800/quds_qasrawi/api/add_history/${widget.id}/0';
    final response = await http.post(Uri.parse(url));
    var data = jsonDecode(response.body);
  }

  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        addHistory();
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('price_code', widget.price_code.toString());
        await prefs.setString('cash', widget.cash.toString());
        await prefs.setString(
            'allowed_discount', widget.allowed_discount.toString());
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => CustomerDetails(
                      id: widget.id,
                      name: widget.name,
                      l_active: widget.l_active,
                      priceCode: widget.price_code.toString(),
                      latt: widget.latt,
                      long: widget.long,
                      edit:
                          widget.name.toString() == "زبون جديد" ? true : false,
                    )));
      },
      child: Container(
        height: 40,
        color: widget.index % 2 == 0 ? Colors.white : Colors.white,
        child: Padding(
          padding: const EdgeInsets.only(right: 15, left: 15),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Color(0xffD6D3D3))),
                  child: Center(
                    child: Text(
                      "${widget.id}",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Container(
                  decoration: BoxDecoration(
                      color: Color(0xffDFDFDF),
                      border: Border.all(color: Color(0xffD6D3D3))),
                  child: Center(
                    child: Text(
                      widget.name,
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Color(0xffD6D3D3))),
                  child: Center(
                    child: Text(
                      widget.phone,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Main_Color),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
