import 'package:flutter/material.dart';
import 'package:quds_yaghmour/Server/server.dart';
import '../../customer_details/customer_details.dart';

class CatchCard extends StatefulWidget {
  final name, phone, chaks, discount, cash, id, notes, balance;

  CatchCard(
      {Key? key,
      required this.id,
      this.name,
      this.notes,
      this.phone,
      required this.balance,
      required this.chaks,
      required this.discount,
      required this.cash})
      : super(key: key);

  @override
  State<CatchCard> createState() => _CatchCardState();
}

class _CatchCardState extends State<CatchCard> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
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
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                  color: Color(0xffDFDFDF),
                  border: Border.all(color: Color(0xffD6D3D3))),
              child: Center(
                child: Text(
                  widget.name,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Color(0xffD6D3D3))),
              child: Center(
                child: Text(
                  "${widget.chaks}",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Color(0xffD6D3D3))),
              child: Center(
                child: Text(
                  "${widget.cash}",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Color(0xffD6D3D3))),
              child: Center(
                child: Text(
                  "${widget.discount}",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: InkWell(
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => CustomerDetails(
                              edit: false,
                              balance: widget.balance,
                            )));
              },
              child: Container(
                decoration: BoxDecoration(
                    color: Color(0xffDFDFDF),
                    border: Border.all(color: Color(0xffD6D3D3))),
                child: Center(
                  child: Text(
                    widget.phone,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Main_Color),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Color(0xffD6D3D3))),
              child: Center(
                child: Text(
                  widget.notes,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
