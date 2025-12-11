import 'dart:io';

import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:quds_yaghmour/Services/AppBar/appbar_back.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Server/server.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../../Services/Drawer/drawer.dart';

class CatchReceipt extends StatefulWidget {
  final id, name;
  const CatchReceipt({Key? key, this.id, this.name}) : super(key: key);

  @override
  State<CatchReceipt> createState() => _CatchReceiptState();
}

class _CatchReceiptState extends State<CatchReceipt> {
  @override
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();
  initval() {
    print(widget.name.toString());
    setState(() {
      nameController.text = widget.name.toString();
    });
  }

  @override
  void initState() {
    super.initState();
    initval();
  }

  double _toNum(String? s) {
    if (s == null || s.trim().isEmpty) return 0.0;
    // in case user types comma as decimal
    return double.tryParse(s.replaceAll(',', '.')) ?? 0.0;
  }

  void _recalcMainTotal() {
    final cash = _toNum(CashController.text);
    final visa = _toNum(visaController.text);
    final checks = _toNum(TOTAL.text); // مجموع الشيكات
    MAINTOTAL.text = (cash + visa + checks).toStringAsFixed(2);
  }

  Widget build(BuildContext context) {
    return Container(
      color: Main_Color,
      child: SafeArea(
        child: Scaffold(
          key: _scaffoldState,
          drawer: DrawerMain(),
          appBar: PreferredSize(
              child: AppBarBack(), preferredSize: Size.fromHeight(50)),
          body: SingleChildScrollView(
            child: Container(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "اضافه سند قبض",
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "أسم الزبون",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Container(
                      height: 50,
                      width: double.infinity,
                      child: TextField(
                        controller: nameController,
                        obscureText: false,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff34568B), width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                width: 2.0, color: Color(0xffD6D3D3)),
                          ),
                          hintText: "أسم الزبون",
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "المجموع النقدي",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Container(
                      height: 50,
                      width: double.infinity,
                      child: TextField(
                        controller: CashController,
                        obscureText: false,
                        keyboardType: TextInputType.numberWithOptions(
                            signed: true, decimal: true),
                        onChanged: (hazem) {
                          setState(_recalcMainTotal);
                        },
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff34568B), width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                width: 2.0, color: Color(0xffD6D3D3)),
                          ),
                          hintText: "المجموع النقدي",
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "مجموع الفيزا",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Container(
                      height: 50,
                      width: double.infinity,
                      child: TextField(
                        controller: visaController,
                        obscureText: false,
                        keyboardType: TextInputType.numberWithOptions(
                            signed: true, decimal: true),
                        onChanged: (hazem) {
                          setState(_recalcMainTotal);
                        },
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff34568B), width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                width: 2.0, color: Color(0xffD6D3D3)),
                          ),
                          hintText: "مجموع الفيزا",
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "رقم الفيزا",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Container(
                      height: 50,
                      width: double.infinity,
                      child: TextField(
                        controller: visaNumberController,
                        obscureText: false,
                        keyboardType: TextInputType.numberWithOptions(
                            signed: true, decimal: true),
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff34568B), width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                width: 2.0, color: Color(0xffD6D3D3)),
                          ),
                          hintText: "رقم الفيزا",
                        ),
                      ),
                    ),
                  ),
                  // Padding(
                  //   padding:
                  //       const EdgeInsets.only(top: 20, right: 15, left: 15),
                  //   child: Row(
                  //     mainAxisAlignment: MainAxisAlignment.start,
                  //     children: [
                  //       Text(
                  //         "الخصم",
                  //         style: TextStyle(
                  //             fontSize: 16, fontWeight: FontWeight.bold),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  // Padding(
                  //   padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                  //   child: Container(
                  //     height: 50,
                  //     width: double.infinity,
                  //     child: TextField(
                  //       controller: DiscountController,
                  //       obscureText: false,
                  //       keyboardType: TextInputType.numberWithOptions(
                  //           signed: true, decimal: true),
                  //       onChanged: (hazem) {
                  //         setState(() {
                  //           var init_value = double.parse(
                  //                   DiscountController.text == ""
                  //                       ? "0"
                  //                       : DiscountController.text) +
                  //               double.parse(CashController.text == ""
                  //                   ? "0"
                  //                   : CashController.text) +
                  //               double.parse(
                  //                   TOTAL.text == "" ? "0" : TOTAL.text);

                  //           MAINTOTAL.text = init_value.toString();
                  //         });
                  //       },
                  //       decoration: InputDecoration(
                  //         focusedBorder: OutlineInputBorder(
                  //           borderSide: BorderSide(
                  //               color: Color(0xff34568B), width: 2.0),
                  //         ),
                  //         enabledBorder: OutlineInputBorder(
                  //           borderSide: BorderSide(
                  //               width: 2.0, color: Color(0xffD6D3D3)),
                  //         ),
                  //         hintText: "الخصم",
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "مجموع الشيكات",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Container(
                            height: 50,
                            child: TextField(
                              controller: TOTAL,
                              readOnly: true,
                              onChanged: (hazem) {
                                setState(() {
                                  var init_value = double.parse(
                                          DiscountController.text == ""
                                              ? "0"
                                              : DiscountController.text) +
                                      double.parse(CashController.text == ""
                                          ? "0"
                                          : CashController.text) +
                                      double.parse(
                                          TOTAL.text == "" ? "0" : TOTAL.text);

                                  MAINTOTAL.text = init_value.toString();
                                });
                              },
                              obscureText: false,
                              decoration: InputDecoration(
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Color(0xff34568B), width: 2.0),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      width: 2.0, color: Color(0xffD6D3D3)),
                                ),
                                hintText: "مجموع الشيكات",
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                            flex: 1,
                            child: InkWell(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return SingleChildScrollView(
                                      child: AlertDialog(
                                        actions: <Widget>[
                                          Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 10,
                                                    right: 15,
                                                    left: 15),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "قيمه الشيك",
                                                      style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 5, left: 5, top: 5),
                                                child: Container(
                                                  height: 50,
                                                  width: double.infinity,
                                                  child: TextField(
                                                    keyboardType: TextInputType
                                                        .numberWithOptions(
                                                            signed: true,
                                                            decimal: true),
                                                    controller: valueController,
                                                    obscureText: false,
                                                    decoration: InputDecoration(
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                            color: Color(
                                                                0xff34568B),
                                                            width: 2.0),
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                            width: 2.0,
                                                            color: Color(
                                                                0xffD6D3D3)),
                                                      ),
                                                      hintText: "قيمه الشيك",
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 10,
                                                    right: 15,
                                                    left: 15),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "تاريخ الاستحقاق",
                                                      style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 5, left: 5, top: 5),
                                                child: Container(
                                                  height: 50,
                                                  width: double.infinity,
                                                  child: TextField(
                                                    onTap: _pickDate,
                                                    controller:
                                                        datechekController,
                                                    obscureText: false,
                                                    decoration: InputDecoration(
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                            color: Color(
                                                                0xff34568B),
                                                            width: 2.0),
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                            width: 2.0,
                                                            color: Color(
                                                                0xffD6D3D3)),
                                                      ),
                                                      hintText:
                                                          "تاريخ الاستحقاق",
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 10,
                                                    right: 15,
                                                    left: 15),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "رقم الشك",
                                                      style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 5, left: 5, top: 5),
                                                child: Container(
                                                  height: 50,
                                                  width: double.infinity,
                                                  child: TextField(
                                                    controller:
                                                        cheknumController,
                                                    obscureText: false,
                                                    decoration: InputDecoration(
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                            color: Color(
                                                                0xff34568B),
                                                            width: 2.0),
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                            width: 2.0,
                                                            color: Color(
                                                                0xffD6D3D3)),
                                                      ),
                                                      hintText: "رقم الشك",
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 10,
                                                    right: 15,
                                                    left: 15),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "رقم البنك",
                                                      style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 5, left: 5, top: 5),
                                                child: Container(
                                                  height: 50,
                                                  width: double.infinity,
                                                  child: TextField(
                                                    controller:
                                                        bank_numController,
                                                    obscureText: false,
                                                    decoration: InputDecoration(
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                            color: Color(
                                                                0xff34568B),
                                                            width: 2.0),
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                            width: 2.0,
                                                            color: Color(
                                                                0xffD6D3D3)),
                                                      ),
                                                      hintText: "رقم البنك",
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 10,
                                                    right: 15,
                                                    left: 15),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "رقم الحساب",
                                                      style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 5, left: 5, top: 5),
                                                child: Container(
                                                  height: 50,
                                                  width: double.infinity,
                                                  child: TextField(
                                                    controller:
                                                        accountnumController,
                                                    obscureText: false,
                                                    decoration: InputDecoration(
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                            color: Color(
                                                                0xff34568B),
                                                            width: 2.0),
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                            width: 2.0,
                                                            color: Color(
                                                                0xffD6D3D3)),
                                                      ),
                                                      hintText: "رقم الحساب",
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 25,
                                                    left: 25,
                                                    top: 25),
                                                child: MaterialButton(
                                                  shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(
                                                                  10))),
                                                  height: 50,
                                                  minWidth: double.infinity,
                                                  color: Color(0xff34568B),
                                                  textColor: Colors.white,
                                                  child: Text(
                                                    "اضافه شيك",
                                                    style: TextStyle(
                                                        fontSize: 22,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                  onPressed: () {
                                                    if (valueController.text ==
                                                            "" ||
                                                        datechekController
                                                                .text ==
                                                            "") {
                                                      showDialog(
                                                        context: context,
                                                        builder: (BuildContext
                                                            context) {
                                                          return AlertDialog(
                                                            content: Text(
                                                                'الرجاء تعبئه جميع الفراغات'),
                                                            actions: <Widget>[
                                                              InkWell(
                                                                onTap: () {
                                                                  Navigator.of(
                                                                          context)
                                                                      .pop();
                                                                },
                                                                child: Text(
                                                                  'حسنا',
                                                                  style: TextStyle(
                                                                      color: Color(
                                                                          0xff34568B)),
                                                                ),
                                                              ),
                                                            ],
                                                          );
                                                        },
                                                      );
                                                    } else {
                                                      cheks_array.add(
                                                          valueController.text);
                                                      setState(() {
                                                        chk_no_array.add(
                                                            cheknumController
                                                                .text);
                                                        value_array.add(
                                                            valueController
                                                                .text);
                                                        date_array.add(
                                                            datechekController
                                                                .text);
                                                        account_num_array.add(
                                                            accountnumController
                                                                .text);
                                                        bank_num_array.add(
                                                            bank_numController
                                                                .text);

                                                        check_total +=
                                                            double.parse(
                                                                valueController
                                                                    .text);
                                                        TOTAL.text = check_total
                                                            .toString();

                                                        var init_value = double.parse(
                                                                DiscountController
                                                                            .text ==
                                                                        ""
                                                                    ? "0"
                                                                    : DiscountController
                                                                        .text) +
                                                            double.parse(CashController
                                                                        .text ==
                                                                    ""
                                                                ? "0"
                                                                : CashController
                                                                    .text) +
                                                            double.parse(
                                                                TOTAL.text == ""
                                                                    ? "0"
                                                                    : TOTAL
                                                                        .text);

                                                        MAINTOTAL.text =
                                                            init_value
                                                                .toString();
                                                      });
                                                      Navigator.pop(context);
                                                      setState(() {
                                                        cheknumController.text =
                                                            "";
                                                        valueController.text =
                                                            "";
                                                        datechekController
                                                            .text = "";
                                                        accountnumController
                                                            .text = "";
                                                        bank_numController
                                                            .text = "";
                                                      });
                                                    }
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle, color: Main_Color),
                                height: 50,
                                width: 50,
                                child: Center(
                                    child: Image.asset("assets/plus.jpeg")),
                              ),
                            ))
                      ],
                    ),
                  ),
                  Visibility(
                    visible: cheks_array.length > 0 ? true : false,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 15),
                      child: Container(
                        height: 80,
                        width: double.infinity,
                        child: ListView.builder(
                            itemCount: cheks_array.length,
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, int index) {
                              return Padding(
                                padding:
                                    const EdgeInsets.only(right: 15, left: 15),
                                child: Stack(
                                  alignment: Alignment.topLeft,
                                  children: [
                                    Container(
                                      height: 60,
                                      width: 100,
                                      child: Center(
                                        child: Text(
                                          "${cheks_array[index]}",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: Colors.white),
                                        ),
                                      ),
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          color: Main_Color),
                                    ),
                                    IconButton(
                                        padding: EdgeInsets.all(2),
                                        onPressed: () {
                                          check_total = check_total -
                                              int.parse(cheks_array[index]
                                                  .toString());
                                          TOTAL.text = check_total.toString();
                                          cheks_array.removeAt(index);

                                          var init_value = double.parse(
                                                  DiscountController.text == ""
                                                      ? "0"
                                                      : DiscountController
                                                          .text) +
                                              double.parse(
                                                  CashController.text == ""
                                                      ? "0"
                                                      : CashController.text) +
                                              double.parse(TOTAL.text == ""
                                                  ? "0"
                                                  : TOTAL.text);

                                          MAINTOTAL.text =
                                              init_value.toString();

                                          setState(() {});
                                        },
                                        icon: Icon(
                                          Icons.delete,
                                          size: 20,
                                          color: Colors.white,
                                        ))
                                  ],
                                ),
                              );
                            }),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "المجموع الكلي",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Container(
                      height: 50,
                      width: double.infinity,
                      child: TextField(
                        readOnly: true,
                        controller: MAINTOTAL,
                        obscureText: false,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff34568B), width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                width: 2.0, color: Color(0xffD6D3D3)),
                          ),
                          hintText: "المجموع الكلي",
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "ملاحظات",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Container(
                      height: 100,
                      width: double.infinity,
                      child: TextField(
                        controller: NotesController,
                        obscureText: false,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff34568B), width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                width: 2.0, color: Color(0xffD6D3D3)),
                          ),
                          hintText: "ملاحظات",
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                        right: 25, left: 25, top: 35, bottom: 20),
                    child: MaterialButton(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10))),
                      height: 50,
                      minWidth: double.infinity,
                      color: Color(0xff34568B),
                      textColor: Colors.white,
                      child: Text(
                        "اضافه سند قبض",
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              content: SizedBox(
                                  height: 100,
                                  width: 100,
                                  child: Center(
                                      child: CircularProgressIndicator())),
                            );
                          },
                        );
                        send();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  pdfFatora(company_id, saleamsn_id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? shop_no = prefs.getString('shop_no');
    var arabicFont =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Hacen_Tunisia.ttf"));
    var headers = {'ContentType': 'application/json'};
    var urlMax =
        'http://app.qasrawi.ps:8800/quds_qasrawi/api/max_variables/$company_id/$saleamsn_id';
    var responseMax = await http.get(Uri.parse(urlMax), headers: headers);
    var MaxQabd = jsonDecode(responseMax.body)['max_qabd'] ?? 1;
    List<pw.Widget> widgets = [];
    final title = pw.Column(
      children: [
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
          pw.Row(children: [
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text("شركه القصراوي للمواد الغذائية",
                  style: pw.TextStyle(fontSize: 12)),
            ),
          ]),
        ]),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
          pw.Row(children: [
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text("الخليل  - دوار التحرير",
                  style: pw.TextStyle(fontSize: 12)),
            ),
          ]),
        ]),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
          pw.Row(children: [
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text("02222595687", style: pw.TextStyle(fontSize: 12)),
            ),
          ]),
        ]),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text(
                  "ــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــ",
                  style: pw.TextStyle(fontSize: 10))),
        ]),
        pw.SizedBox(
          height: 5,
        ),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(MaxQabd.toString(),
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
          ),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text("رقم القبض",
                  style: pw.TextStyle(
                    fontSize: 11,
                  ))),
        ]),
        pw.SizedBox(
          height: 5,
        ),
        shop_no == "999999999"
            ? pw.Container()
            : pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.SizedBox(height: 2),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Container(
                          width: 130,
                          height: 15,
                          child: pw.Center(
                              child: pw.Directionality(
                            textDirection: pw.TextDirection.rtl,
                            child: pw.Text("Original",
                                style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold,
                                    fontSize: 10)),
                          ))),
                      pw.Row(children: [
                        pw.Directionality(
                            textDirection: pw.TextDirection.rtl,
                            child: pw.Padding(
                              padding: pw.EdgeInsets.all(12.0),
                              child: pw.Column(
                                children: [
                                  pw.Text("مشتغل مرخص",
                                      style: pw.TextStyle(fontSize: 10)),
                                  pw.Text(shop_no.toString(),
                                      style: pw.TextStyle(fontSize: 10)),
                                ],
                              ),
                            )),
                      ]),
                    ],
                  ),
                ],
              ),
        pw.SizedBox(
          height: 2,
        ),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Center(
                child: pw.Text("سند قبض", style: pw.TextStyle(fontSize: 14)),
              ),
            )
          ],
        ),
        pw.SizedBox(height: 2),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text(
                  "ـــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــ",
                  style: pw.TextStyle(fontSize: 10))),
        ]),
        pw.SizedBox(height: 5),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(widget.name.toString(),
                style: pw.TextStyle(fontSize: 11)),
          ),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text(" السيد: ", style: pw.TextStyle(fontSize: 11))),
        ]),
        pw.SizedBox(
          height: 5,
        ),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(CashController.text,
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
          ),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text("المجموع النقدي : ",
                  style: pw.TextStyle(fontSize: 11))),
        ]),
        pw.SizedBox(
          height: 5,
        ),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(TOTAL.text,
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
          ),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text("مجموع الشيكات : ",
                  style: pw.TextStyle(
                    fontSize: 11,
                  ))),
        ]),
        pw.SizedBox(
          height: 5,
        ),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(DiscountController.text,
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
          ),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text("الخصم : ", style: pw.TextStyle(fontSize: 11))),
        ]),
        pw.SizedBox(
          height: 5,
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
              pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text(MAINTOTAL.text,
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 11)),
              ),
              pw.SizedBox(width: 5),
              pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Text("المجوع الكلي : ",
                      style: pw.TextStyle(fontSize: 11))),
            ]),
          ],
        ),
        pw.SizedBox(
          height: 4,
        ),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.start,
          children: [
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Container(
                child: pw.Text(
                  "برنامج القدس للمحاسبة",
                  style: pw.TextStyle(
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
    widgets.add(title);
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(
          base: arabicFont,
        ),
        pageFormat: PdfPageFormat(
          7 * PdfPageFormat.cm,
          20 * PdfPageFormat.cm,
        ),
        build: (context) => widgets, //here goes the widgets list
      ),
    );
    // Printing.layoutPdf(
    //   onLayout: (PdfPageFormat format) async => pdf.save(),
    // );
    // if (await Permission.storage.request().isGranted) {
    final Uint8List pdfBytes = await pdf.save();
    if (!await FlutterFileDialog.isPickDirectorySupported()) {
      print("Picking directory not supported");
      return;
    }

    final pickedDirectory = await FlutterFileDialog.pickDirectory();
    if (pickedDirectory != null) {
      final filePath = await FlutterFileDialog.saveFileToDirectory(
        directory: pickedDirectory!,
        data: pdfBytes,
        mimeType: "pdf",
        fileName: "qabd${MaxQabd.toString()}.pdf",
        replace: false,
      );
    }
    Fluttertoast.showToast(
      msg: "تم تنزيل الملف بنجاح",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
    // } else {
    //   Fluttertoast.showToast(
    //     msg: "فشلت عمليه التنزيل , الرجاء المحاوله فيما بعد",
    //     toastLength: Toast.LENGTH_SHORT,
    //     gravity: ToastGravity.BOTTOM,
    //   );
    // }
  }

  var check_total = 0.0;

  List cheks_array = [];

  List chk_no_array = [];
  List value_array = [];
  List date_array = [];
  List account_num_array = [];
  List bank_num_array = [];

  TextEditingController dateinput = TextEditingController();
  _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(
            2000), //DateTime.now() - not to allow to choose before today.
        lastDate: DateTime(2101));

    if (pickedDate != null) {
      // print(pickedDate); //pickedDate output format => 2021-03-10 00:00:00.000
      String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
      // print(
      //     formattedDate); //formatted date output using intl package =>  2021-03-16
      //you can implement different kind of Date Format here according to your requirement

      setState(() {
        datechekController.text =
            formattedDate; //set output date to TextField value.
      });
    } else {
      // print("Date is not selected");
    }
  }

  TextEditingController MAINTOTAL = TextEditingController();
  TextEditingController cheknumController = TextEditingController();
  TextEditingController valueController = TextEditingController();
  TextEditingController datechekController = TextEditingController();
  TextEditingController accountnumController = TextEditingController();
  TextEditingController bank_numController = TextEditingController();

  TextEditingController TOTAL = TextEditingController();

  TextEditingController nameController = TextEditingController();
  TextEditingController CashController = TextEditingController();
  TextEditingController visaController = TextEditingController();
  TextEditingController visaNumberController = TextEditingController();
  TextEditingController DiscountController = TextEditingController();
  TextEditingController ChksController = TextEditingController();
  TextEditingController NotesController = TextEditingController();
  Future<String?> _getId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      // import 'dart:io'
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor; // unique ID on iOS
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.androidId; // unique ID on Android
    }
  }

  send() async {
    if (MAINTOTAL.text == '') {
      Navigator.of(context, rootNavigator: true).pop();
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            content: Text('الرجاء اضافه المجموع النقدي او شيك'),
            actions: <Widget>[
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  'حسنا',
                  style: TextStyle(color: Color(0xff34568B)),
                ),
              ),
            ],
          );
        },
      );
    } else {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      if (cheks_array.length == 0) {
        setState(() {
          chk_no_array.add(1);
          value_array.add(0);
          date_array.add("2022-02-22");
          account_num_array.add(1);
          bank_num_array.add(1);
        });
      }
      String? deviceId = await _getId();
      var now = DateTime.now();
      var formatterDate = DateFormat('yy-MM-dd');
      var formatterTime = DateFormat('kk:mm:ss');
      String actualDate = formatterDate.format(now);
      String actualTime = formatterTime.format(now);
      int? company_id = prefs.getInt('company_id');
      int? salesman_id = prefs.getInt('salesman_id');
      String? store_id_order = prefs.getString('store_id');
      var url = 'http://app.qasrawi.ps:8800/quds_qasrawi/api/add_catch_receipt';
      var request = new http.MultipartRequest("POST", Uri.parse(url));
      request.fields['store_id'] = store_id_order!;
      request.fields['customer_id'] = widget.id.toString();
      request.fields['company_id'] = company_id.toString();
      request.fields['salesman_id'] = salesman_id.toString();
      request.fields['device_id'] = deviceId!;
      request.fields['q_type'] = "qabd";
      request.fields['cash'] =
          CashController.text == "" ? "0" : CashController.text;
      request.fields['visa'] =
          visaController.text == "" ? "0" : visaController.text;
      request.fields['visa_number'] =
          visaNumberController.text == "" ? "0" : visaNumberController.text;
      request.fields['discount'] =
          DiscountController.text == "" ? "0" : DiscountController.text;
      request.fields['notes'] =
          NotesController.text == "" ? "-" : NotesController.text;
      request.fields['q_date'] = actualDate.toString();
      request.fields['q_time'] = actualTime.toString();
      for (int i = 0; i < chk_no_array.length; i++) {
        request.fields['chk_no[$i]'] = chk_no_array[i].toString();
      }
      for (int i = 0; i < value_array.length; i++) {
        request.fields['chk_value[$i]'] = value_array[i].toString();
      }
      for (int i = 0; i < date_array.length; i++) {
        request.fields['chk_date[$i]'] = date_array[i].toString();
      }
      for (int i = 0; i < bank_num_array.length; i++) {
        request.fields['bank_no[$i]'] = bank_num_array[i].toString();
      }
      for (int i = 0; i < bank_num_array.length; i++) {
        request.fields['bank_branch[$i]'] = bank_num_array[i].toString();
      }
      for (int i = 0; i < account_num_array.length; i++) {
        request.fields['account_no[$i]'] = account_num_array[i].toString();
      }
      var response = await request.send();
      response.stream.transform(utf8.decoder).listen((value) async {
        Map valueMap = json.decode(value);
        if (valueMap['message'].toString() ==
            'Catch Receipt created successfully') {
          Navigator.of(context, rootNavigator: true).pop();
          Fluttertoast.showToast(
            msg: "تم اضافه سند القبض بنجاح",
          );
          if (print_catch) {
            pdfFatora(company_id.toString(), salesman_id.toString());
          }

          Navigator.pop(context);
        } else {
          Navigator.of(context, rootNavigator: true).pop();
          print('failed');
        }
      });
    }
  }
}
