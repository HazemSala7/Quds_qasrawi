import 'package:flutter/material.dart';
import 'package:quds_yaghmour/main.dart';
import 'package:quds_yaghmour/Server/server.dart';

class AppBarBack extends StatefulWidget {
  const AppBarBack({Key? key}) : super(key: key);

  @override
  State<AppBarBack> createState() => _AppBarBackState();
}

class _AppBarBackState extends State<AppBarBack> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Main_Color,
      title: Text(
        'Qasrawi Vansale',
        style: TextStyle(
            fontWeight: FontWeight.bold, fontSize: 17, color: Colors.white),
      ),
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        onPressed: () {
          Navigator.pop(context);
          setState(() {
            scanBarcode = '';
          });
        },
        icon: Icon(Icons.arrow_back, color: Colors.white),
        iconSize: 25,
      ),
    );
  }
}
