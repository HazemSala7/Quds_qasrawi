import 'dart:io';

import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:date_format/date_format.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quds_yaghmour/LocalDB/DataBase/DataBase.dart';
import 'package:quds_yaghmour/LocalDB/Models/invoice-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-archive-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-item-archive-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-item-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-item-vansale-archive-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-item-vansale-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-vansale-archive-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-vansale-model.dart';
import 'package:quds_yaghmour/Server/domains/domains.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_blue/flutter_blue.dart' as flutterBlue;
import 'package:http/http.dart' as http;
import 'package:quds_yaghmour/Server/functions/functions.dart';
import 'package:quds_yaghmour/Services/AppBar/appbar_back.dart';
import 'package:location/location.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:quds_yaghmour/Services/data_downloader/data_downloader.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../LocalDB/Models/CartModel.dart';
import '../../LocalDB/Provider/CartProvider.dart';
import '../../Server/server.dart';
import '../../Services/Drawer/drawer.dart';
import '../products/products.dart';
import 'package:pdf/widgets.dart' as pw;

class AddOrder extends StatefulWidget {
  final id, total, fatora_id, customer_name;
  const AddOrder(
      {Key? key, this.id, this.total, this.fatora_id, this.customer_name})
      : super(key: key);

  @override
  State<AddOrder> createState() => _AddOrderState();
}

class _AddOrderState extends State<AddOrder> {
  @override
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();
  String price_code = "";
  String CASH = "";
  String type = "";
  List<BluetoothDevice> discoveredDevices = [];
  BluetoothDevice? connectedDevice;
  bool isButtonDisabled = false;
  setContrllers() async {
    valueController.text = widget.total.toString();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? _price = prefs.getString('price_code');
    String? _type = prefs.getString('type') ?? "quds";
    String? cash = prefs.getString('cash');
    price_code = _price!;
    CASH = cash!;
    if (CASH == "yes") {
      orders = true;
    } else {
      orders = false;
    }
    type = _type;
    setState(() {});
  }

  bool orders = false;
  bool isZemSelected = true;

  @override
  void initState() {
    super.initState();
    setContrllers();
  }

  Widget build(BuildContext context) {
    return Container(
      color: Main_Color,
      child: SafeArea(
        child: Scaffold(
          key: _scaffoldState,
          drawer: DrawerMain(),
          appBar: PreferredSize(
              child: AppBarBack(
                title:
                    type.toString() == "quds" ? "اضافة طلبية" : "اضافة فاتورة",
              ),
              preferredSize: Size.fromHeight(50)),
          body: SingleChildScrollView(
            child: Container(
              child: Column(
                children: [
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          type.toString() == "quds"
                              ? "قيمة الطلبية"
                              : "قيمه الفاتوره",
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
                        controller: valueController,
                        obscureText: false,
                        readOnly: true,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff34568B), width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                width: 2.0, color: Color(0xffD6D3D3)),
                          ),
                          hintText: type.toString() == "quds"
                              ? "قيمة الطلبية"
                              : "قيمه الفاتوره",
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
                          "الخصم",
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
                        keyboardType: TextInputType.numberWithOptions(
                            signed: true, decimal: true),
                        controller: DiscountController,
                        obscureText: false,
                        onChanged: (_) {
                          if (DiscountController.text == "") {
                            setState(() {
                              discountPercentageController.text = "0";
                              valueafterController.text = valueController.text;
                            });
                          } else {
                            setState(() {
                              var discountAmount =
                                  double.parse(DiscountController.text);
                              var total = double.parse(valueController.text);
                              var discountPercent =
                                  (discountAmount / total) * 100;
                              discountPercentageController.text =
                                  discountPercent.toStringAsFixed(2);
                              var totalAfterDiscount = total - discountAmount;
                              valueafterController.text =
                                  totalAfterDiscount.toString();
                            });
                          }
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
                          hintText: "الخصم",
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
                          "نسبة الخصم",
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
                        keyboardType: TextInputType.numberWithOptions(
                            signed: true, decimal: true),
                        controller: discountPercentageController,
                        obscureText: false,
                        onChanged: (_) {
                          if (discountPercentageController.text == "") {
                            setState(() {
                              DiscountController.text = "0";
                              valueafterController.text = valueController.text;
                            });
                          } else {
                            setState(() {
                              var discountPercent = double.parse(
                                  discountPercentageController.text);
                              var total = double.parse(valueController.text);
                              var discountAmount =
                                  (discountPercent / 100) * total;
                              DiscountController.text =
                                  discountAmount.toString();
                              var totalAfterDiscount = total - discountAmount;
                              valueafterController.text =
                                  totalAfterDiscount.toString();
                            });
                          }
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
                          hintText: "نسبة الخصم",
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
                          "المجموع بعد الخصم",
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
                        controller: valueafterController,
                        obscureText: false,
                        readOnly: true,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff34568B), width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                width: 2.0, color: Color(0xffD6D3D3)),
                          ),
                          hintText: "المجموع بعد الخصم",
                        ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: deliveryDate,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                              top: 20, right: 15, left: 15),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "تاريخ التسليم",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                              right: 15, left: 15, top: 5),
                          child: Container(
                            height: 50,
                            width: double.infinity,
                            child: TextField(
                              controller: deliveryDateController,
                              readOnly: true,
                              decoration: InputDecoration(
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Color(0xff34568B), width: 2.0),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      width: 2.0, color: Color(0xffD6D3D3)),
                                ),
                                hintText: "تاريخ التسليم",
                              ),
                              onTap: () async {
                                DateTime? selectedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                  locale: Locale('ar', ''),
                                );
                                if (selectedDate != null) {
                                  deliveryDateController.text =
                                      "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "الملاحظات",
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
                  Visibility(
                    visible: type.toString() == "vansale",
                    child: Padding(
                      padding:
                          const EdgeInsets.only(top: 5, right: 15, left: 15),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                spreadRadius: 7,
                                blurRadius: 5,
                              ),
                            ],
                            borderRadius: BorderRadius.circular(4),
                            color: Colors.white),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                    right: 15, left: 15, top: 10),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "نقدا",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14),
                                    ),
                                    FlutterSwitch(
                                      activeColor: Colors.green,
                                      width: 60.0,
                                      height: 30.0,
                                      valueFontSize: 25.0,
                                      toggleSize: 27.0,
                                      value: orders,
                                      borderRadius: 30.0,
                                      padding: 3.0,
                                      onToggle: (val) {
                                        if (CASH == "no") {
                                          setState(() {
                                            orders = true;
                                            isZemSelected =
                                                false; // Set the other switch to false
                                          });
                                        } else {
                                          setState(() {
                                            orders = true;
                                            isZemSelected = false;
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Container(
                                  width: double.infinity,
                                  height: 1,
                                  color:
                                      const Color.fromARGB(255, 218, 218, 218),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                    right: 15, left: 15, top: 10),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "ذمم",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14),
                                    ),
                                    FlutterSwitch(
                                      activeColor: Colors.green,
                                      width: 60.0,
                                      height: 30.0,
                                      valueFontSize: 25.0,
                                      toggleSize: 27.0,
                                      value: isZemSelected,
                                      borderRadius: 30.0,
                                      padding: 3.0,
                                      onToggle: (val) {
                                        if (CASH == "no") {
                                          setState(() {
                                            orders =
                                                false; // Set the other switch to false
                                            isZemSelected = true;
                                          });
                                        } else {
                                          setState(() {
                                            orders = false;
                                            isZemSelected = true;
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                        right: 25, left: 25, top: 35, bottom: 20),
                    child: MaterialButton(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      height: 50,
                      minWidth: double.infinity,
                      color: Color(0xff34568B),
                      textColor: Colors.white,
                      child: Text(
                        type.toString() == "quds"
                            ? "حفظ الطلبية"
                            : "حفظ الفاتورة",
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      onPressed: isSaveButtonDisabled
                          ? () {
                              showToastMessage(); // Show toast when button is disabled
                            }
                          : () {
                              setState(() {
                                isSaveButtonDisabled = true;
                              });

                              // Start the timer to enable the button after 1 minute
                              enableButton();

                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    actions: <Widget>[
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 5.0),
                                        child: InkWell(
                                          onTap: () {
                                            final cartProvider =
                                                Provider.of<CartProvider>(
                                                    context,
                                                    listen: false);
                                            List<CartItem> cartItems =
                                                cartProvider.cartItems;
                                            Navigator.pop(context);
                                            showDialog(
                                              context: context,
                                              builder: (BuildContext context) {
                                                return AlertDialog(
                                                  content: SizedBox(
                                                      height: 100,
                                                      width: 100,
                                                      child: Center(
                                                          child:
                                                              CircularProgressIndicator())),
                                                );
                                              },
                                            );
                                            send(pdfFatora5CM(cartItems));
                                          },
                                          child: Container(
                                            height: 40,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              color: Main_Color,
                                            ),
                                            width: double.infinity,
                                            child: Center(
                                              child: Text(
                                                "طباعه 5سم",
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 5.0),
                                        child: InkWell(
                                          onTap: () {
                                            final cartProvider =
                                                Provider.of<CartProvider>(
                                                    context,
                                                    listen: false);
                                            List<CartItem> cartItems =
                                                cartProvider.cartItems;
                                            Navigator.pop(context);
                                            showDialog(
                                              context: context,
                                              builder: (BuildContext context) {
                                                return AlertDialog(
                                                  content: SizedBox(
                                                      height: 100,
                                                      width: 100,
                                                      child: Center(
                                                          child:
                                                              CircularProgressIndicator())),
                                                );
                                              },
                                            );
                                            send(pdfFatora8CM(cartItems));
                                          },
                                          child: Container(
                                            height: 40,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              color: Main_Color,
                                            ),
                                            width: double.infinity,
                                            child: Center(
                                              child: Text(
                                                "طباعه 8سم",
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 5.0),
                                        child: InkWell(
                                          onTap: () {
                                            final cartProvider =
                                                Provider.of<CartProvider>(
                                                    context,
                                                    listen: false);
                                            List<CartItem> cartItems =
                                                cartProvider.cartItems;
                                            Navigator.pop(context);

                                            showDialog(
                                              context: context,
                                              builder: (BuildContext context) {
                                                return AlertDialog(
                                                  content: SizedBox(
                                                      height: 100,
                                                      width: 100,
                                                      child: Center(
                                                          child:
                                                              CircularProgressIndicator())),
                                                );
                                              },
                                            );
                                            send(pdfFatoraA4(cartItems));
                                          },
                                          child: Container(
                                            height: 40,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              color: Main_Color,
                                            ),
                                            width: double.infinity,
                                            child: Center(
                                              child: Text(
                                                "طباعه A4",
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 5.0),
                                        child: InkWell(
                                          onTap: () {
                                            Navigator.pop(context);
                                            showDialog(
                                              context: context,
                                              builder: (BuildContext context) {
                                                return AlertDialog(
                                                  content: SizedBox(
                                                      height: 100,
                                                      width: 100,
                                                      child: Center(
                                                          child:
                                                              CircularProgressIndicator())),
                                                );
                                              },
                                            );
                                            send("nothing");
                                          },
                                          child: Container(
                                            height: 40,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              color: Main_Color,
                                            ),
                                            width: double.infinity,
                                            child: Center(
                                              child: Text(
                                                "طباعة مباشرة",
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 5.0),
                                        child: InkWell(
                                          onTap: () {
                                            Navigator.pop(context);
                                            showDialog(
                                              context: context,
                                              builder: (BuildContext context) {
                                                return AlertDialog(
                                                  content: SizedBox(
                                                      height: 100,
                                                      width: 100,
                                                      child: Center(
                                                          child:
                                                              CircularProgressIndicator())),
                                                );
                                              },
                                            );
                                            send(nothing());
                                          },
                                          child: Container(
                                            height: 40,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              color: Main_Color,
                                            ),
                                            width: double.infinity,
                                            child: Center(
                                              child: Text(
                                                "لا أريد الطباعة",
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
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

  TimeOfDay selectedTime = TimeOfDay(hour: 00, minute: 00);
  String setTimet = '';
  bool isScanning = false;
  TextEditingController Controller = TextEditingController();

  String _hour = '', _minute = '', _time = '';

  // Common Variables
  bool isProcessing = false;
  String platform = Platform.isIOS ? "iOS" : "Android";

  // iOS Variables
  flutterBlue.FlutterBlue flutterBlueInstance =
      flutterBlue.FlutterBlue.instance;
  flutterBlue.BluetoothDevice? connectedIOSDevice;

  // Android Variables
  BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;
  TextEditingController macController = TextEditingController();

  final String invoiceNumber = 'INV123456';
  final String licensedOperator = '123456789';
  final String date = '2024-12-04';
  final String shopName = 'My Shop';
  final double discount = 10.0;
  final double finalTotal = 75.0;

  Future<void> _connectToDevice(String macAddress) async {
    if (platform == "iOS") {
      await _connectToIOSDevice(macAddress);
    } else {
      await _connectToAndroidDevice(macAddress);
    }
  }

  // Fetch iOS Devices and Connect
  Future<void> _connectToIOSDevice(String macAddress) async {
    setState(() {
      isProcessing = true;
    });

    try {
      flutterBlueInstance.startScan(timeout: Duration(seconds: 5));
      await for (var result in flutterBlueInstance.scanResults) {
        for (var device in result) {
          if (device.device.id.id == macAddress) {
            await device.device.connect();
            setState(() {
              connectedIOSDevice = device.device;
            });
            flutterBlueInstance.stopScan();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Connected to ${device.device.name}")),
            );
            return;
          }
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Device with MAC address $macAddress not found")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error connecting to device: $e")),
      );
    } finally {
      setState(() {
        isProcessing = false;
      });
    }
  }

  bool isSaveButtonDisabled = false;

  void enableButton() {
    Future.delayed(Duration(minutes: 1), () {
      setState(() {
        isSaveButtonDisabled = false;
      });
    });
  }

  void showToastMessage() {
    Fluttertoast.showToast(
      msg: "يرجى الانتظار لمدة دقيقة قبل المحاولة مرة أخرى",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.black,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  Future<void> _connectToAndroidDevice(String macAddress) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? macAddressPrinter = prefs.getString('mac_address_printer');
    if (!mounted) return;
    setState(() {
      isProcessing = true;
    });
    try {
      List<BluetoothDevice> devices = await bluetooth.getBondedDevices();
      BluetoothDevice? targetDevice = devices.firstWhere(
        (d) => d.address == macAddress,
        orElse: () => BluetoothDevice("hazem", macAddressPrinter),
      );

      if (targetDevice != null) {
        await bluetooth.connect(targetDevice);
        if (!mounted) return;
      } else {
        if (!mounted) return;
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
            msg: "أنت لا تمتلك طابعة zebra",
            backgroundColor: Colors.green,
            fontSize: 18);
      }
    } finally {
      if (!mounted) return;
      setState(() {
        isProcessing = false;
      });
    }
  }

  Future<void> _printInvoice({
    required String macAddress,
    required String invoiceNumber,
    required String userType,
    required String licensedOperator,
    required String invoiceHeader,
    required String date,
    required String time,
    required List<InvoiceItem> items,
    required String customerName,
    required String salesManNumber,
    required String discount,
    required String finalTotal,
  }) async {
    if (platform == "iOS") {
      await _printInvoiceIOS(
          macAddress: macAddress,
          userType: userType,
          items: items,
          customerName: customerName,
          invoiceHeader: invoiceHeader,
          date: date,
          time: time,
          discount: discount,
          finalTotal: finalTotal,
          invoiceNumber: invoiceNumber,
          salesManNumber: salesManNumber,
          licensedOperator: licensedOperator);
    } else {
      await _printInvoiceAndroid(
          macAddress: macAddress,
          invoiceHeader: invoiceHeader,
          userType: userType,
          items: items,
          customerName: customerName,
          date: date,
          time: time,
          discount: discount,
          finalTotal: finalTotal,
          invoiceNumber: invoiceNumber,
          salesManNumber: salesManNumber,
          licensedOperator: licensedOperator);
    }
  }

  Future<void> _printInvoiceIOS({
    required String macAddress,
    required String invoiceHeader,
    required String invoiceNumber,
    required String licensedOperator,
    required String date,
    required String time,
    required String userType,
    required List<InvoiceItem> items,
    required String customerName,
    required String salesManNumber,
    required String discount,
    required String finalTotal,
  }) async {
    if (connectedIOSDevice == null) {
      await _connectToIOSDevice(macAddress);
      if (connectedIOSDevice == null) return; // Stop if still not connected
    }

    final invoiceZPL = generateInvoiceZPL(
      items: items,
      userType: userType,
      invoiceNumber: invoiceNumber,
      invoiceHeader: invoiceHeader,
      licensedOperator: licensedOperator,
      date: date,
      time: time,
      customerName: customerName,
      salesManNumber: salesManNumber,
      discount: discount,
      finalTotal: finalTotal,
    );

    try {
      List<flutterBlue.BluetoothService> services =
          await connectedIOSDevice!.discoverServices();
      for (var service in services) {
        for (var characteristic in service.characteristics) {
          if (characteristic.properties.write) {
            for (String chunk in _chunkZPL(invoiceZPL, 200)) {
              await characteristic
                  .write(Uint8List.fromList(utf8.encode(chunk)));
              await Future.delayed(Duration(milliseconds: 200));
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Invoice printed successfully!")),
            );
            return;
          }
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No writable characteristic found")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error printing invoice: $e")),
      );
    }
  }

  Future<void> _disconnectFromAndroidDevice() async {
    if (!mounted) return; // Ensure the widget is still in the tree
    setState(() {
      isProcessing = true;
    });

    try {
      // Explicitly check if the device is connected
      bool? isConnected = await bluetooth.isConnected;
      if (isConnected!) {
        await bluetooth.disconnect();
        if (!mounted) return; // Ensure the widget is still in the tree
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Device disconnected successfully")),
        );
      } else {
        if (!mounted) return; // Ensure the widget is still in the tree
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("No device is currently connected")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error disconnecting from device: $e")),
        );
      }
    } finally {
      if (!mounted) return; // Ensure the widget is still in the tree
      setState(() {
        isProcessing = false;
      });
    }
  }

  Future<void> _printInvoiceAndroid({
    required String macAddress,
    required String invoiceNumber,
    required String invoiceHeader,
    required String licensedOperator,
    required String userType,
    required String date,
    required String time,
    required List<InvoiceItem> items,
    required String customerName,
    required String salesManNumber,
    required String discount,
    required String finalTotal,
  }) async {
    await _connectToAndroidDevice(macAddress);

    final invoiceZPL = generateInvoiceZPL(
      invoiceHeader: invoiceHeader,
      userType: userType,
      items: items,
      invoiceNumber: invoiceNumber,
      licensedOperator: licensedOperator,
      date: date,
      time: time,
      customerName: customerName,
      salesManNumber: salesManNumber,
      discount: discount,
      finalTotal: finalTotal,
    );

    try {
      bluetooth.write(invoiceZPL); // Pass the string directly
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text("Invoice printed successfully!")),
      // );
      await _disconnectFromAndroidDevice();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error printing *: $e")),
      );
      await _disconnectFromAndroidDevice();
    }
  }

  List<String> _chunkZPL(String zpl, int chunkSize) {
    List<String> chunks = [];
    for (int i = 0; i < zpl.length; i += chunkSize) {
      chunks.add(zpl.substring(
          i, i + chunkSize > zpl.length ? zpl.length : i + chunkSize));
    }
    return chunks;
  }

  String generateInvoiceZPL({
    required String invoiceNumber,
    required String invoiceHeader,
    required String licensedOperator,
    required String userType,
    required String date,
    required String time,
    required String customerName,
    required String salesManNumber,
    required List<InvoiceItem> items,
    required String discount,
    required String finalTotal,
  }) {
    final int baseHeight = 510; // Starting height of the items
    final int rowHeight = 30; // Height for each row
    final int footerHeight = 160; // Space for footer
    int punusCount = 0;
    for (int i = 0; i < items.length; i++) {
      if (int.parse(items[i].bonus.toString()) != 0) {
        punusCount++;
      }
    }
    final int itemSectionHeight = (items.length + punusCount) * rowHeight;
    final int paperHeight = baseHeight + itemSectionHeight + footerHeight;

    final StringBuffer zpl = StringBuffer();

    // Header with Company Name, Invoice Details, and Shop Name
    zpl.write("""
^XA
^CI28
^CW1,E:TT0003M_.FNT
^LL${paperHeight} // Dynamically replace paper height
^PA0,1,1,1
$invoiceHeader
^FO1,218^GB569,0,8^FS

// Invoice Details

^FO20,310^A1N,30,30^FDالتاريخ: $date^FS
^FO20,350^A1N,30,30^FDالوقت: $time^FS
^FO160,390^A1N,30,30^FD${customerName.toString()}^FS
  """);

    if (userType == "quds" ||
        licensedOperator == "999999999" ||
        licensedOperator.isEmpty) {
      zpl.write("""
^FO160,230^A1N,30,30^FD رقم: $invoiceNumber^FS
  """);
    } else {
      zpl.write("""
^FO160,230^A1N,30,30^FDفاتورة ضريبية رقم: $invoiceNumber^FS
^FO20,270^A1N,30,30^FDOriginal^FS
^FO360,270^A1N,30,30^FDمشغل مرخص^FS
^FO360,310^A1N,30,30^FD$licensedOperator^FS
  """);
    }

    // Table Header
    zpl.write("""
^FO5,445^GB500,3,3^FS
^FO5,445^A1N,27,27^FDالاسم               الكمية       السعر   المجموع^FS
^FO5,475^GB500,3,3^FS
  """);

    // Dynamic Vertical Lines for Columns
    int tableStartY = 480;
    zpl.write("""
^FO200,${tableStartY}^GB3,${itemSectionHeight},3^FS // Vertical line for 'الكمية'
^FO100,${tableStartY}^GB3,${itemSectionHeight},3^FS // Vertical line for 'السعر'

^FO310,${tableStartY}^GB3,${itemSectionHeight},3^FS // Vertical line for 'الاسم'
  """);

    // Items Rows
    int yPosition = tableStartY;
    for (var item in items) {
      String name = item.name.length > 30
          ? item.name.substring(0, 30)
          : item.name.padLeft(20);
      String quantity = item.quantity.toStringAsFixed(1).padLeft(6);
      String price = item.price.toStringAsFixed(1).padLeft(6);
      String total = item.total.toStringAsFixed(1).padLeft(6);

      zpl.write("""
^FO330,$yPosition^A1N,21,21^FD$name^FS   // Aligned under 'الاسم'
^FO210,$yPosition^A1N,28,28^FD$quantity^FS // Aligned under 'الكمية'
^FO110,$yPosition^A1N,28,28^FD$price^FS   // Aligned under 'السعر'
^FO10,$yPosition^A1N,28,28^FD$total^FS    // Aligned under 'المجموع'
    """);
      yPosition += rowHeight;
      if (int.parse(item.bonus.toString()) != 0 &&
          item.bonus.toString() != "null") {
        zpl.write("""
^FO330,$yPosition^A1N,21,21^FD$name^FS   
^FO210,$yPosition^A1N,28,28^FD${item.bonus.toString()}^FS 
^FO110,$yPosition^A1N,28,28^FD0^FS   
^FO10,$yPosition^A1N,28,28^FD0^FS    
    """);
        yPosition += rowHeight;
      }
    }

    // Footer with Total, Discount, and Final Total
    final double computedTotal =
        items.fold<double>(0, (sum, item) => sum + item.total);

    zpl.write("""
^FO20,$yPosition^GB550,3,3^FS
^FO20,${yPosition + 20}^A1N,30,30^FDالمجموع:        ${computedTotal.toStringAsFixed(1)}^FS
^FO330,${yPosition + 20}^A1N,30,30^FDرقم المندوب^FS
^FO20,${yPosition + 60}^A1N,30,30^FDالخصم:          ${discount}^FS
^FO330,${yPosition + 60}^A1N,30,30^FD${salesManNumber.toString()}^FS
^FO20,${yPosition + 100}^GB550,3,3^FS
^FO20,${yPosition + 130}^A1N,30,30^FDالمجموع النهائي:       ${finalTotal}^FS
^XZ
  """);

    return zpl.toString();
  }

  Future<Null> sat_start(BuildContext context) async {
    TimeOfDay? picked1 = await showTimePicker(
        context: context,
        initialTime: selectedTime,
        initialEntryMode: TimePickerEntryMode.dial,
        builder: (BuildContext context, Widget? child) {
          return MediaQuery(
              data:
                  MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
              child: child!);
        });

    if (picked1 != null)
      setState(() {
        selectedTime = picked1;
        _hour = selectedTime.hour.toString();
        _minute = selectedTime.minute.toString();
        _time = _hour + ' : ' + _minute;
        Controller.text = _time;
        Controller.text = formatDate(
            DateTime(2019, 08, 1, selectedTime.hour, selectedTime.minute),
            [HH, ':', nn, ":", "00"]).toString();
      });
  }

  TextEditingController dateinput = TextEditingController();
  _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2101));
    if (pickedDate != null) {
      String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
      setState(() {
        dateinput.text = formattedDate;
      });
    } else {
      // print("Date is not selected");
    }
  }

  TextEditingController DiscountController = TextEditingController();
  TextEditingController discountPercentageController = TextEditingController();
  TextEditingController valueController = TextEditingController();
  TextEditingController valueafterController = TextEditingController();
  TextEditingController deliveryDateController = TextEditingController();
  TextEditingController NotesController = TextEditingController();
  send(pdf) async {
    if (isOnline) {
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var now = DateTime.now();
      var formatterDate = DateFormat('yy-MM-dd');
      var formatterTime = DateFormat('kk:mm:ss');
      String actualDate = formatterDate.format(now);
      String actualTime = formatterTime.format(now);
      int? company_id = prefs.getInt('company_id');
      int? salesman_id = prefs.getInt('salesman_id');
      String? customerPhone = prefs.getString('phone');
      String? macAddressPrinter = prefs.getString('mac_address_printer');
      String? invoiceHeader = prefs.getString('invoice_header');
      String? shopNo = prefs.getString('shop_no');
      String? type = prefs.getString('type');
      String? senderName = prefs.getString('sender_name');
      String? store_id_order = prefs.getString('store_id') ?? "1";
      String? cash = prefs.getString('cash') ?? "no";
      String? _deviceId = prefs.getString('device_id') ?? "";
      List<Map<String, dynamic>> productsArray =
          cartProvider.getProductsArray();
      String jsonData = jsonEncode(productsArray);
      List<dynamic> parsedData = jsonDecode(jsonData);
      List ProductsIDarray = [];
      List ProductsNamearray = [];
      List qtyArray = [];
      List priceArray = [];
      List productBarcodeArray = [];
      List ponus1Array = [];
      List ponus2Array = [];
      List discountArray = [];
      List totalArray = [];
      List notesArray = [];
      List colorArray = [];
      List<InvoiceItem> fatoraItems = [];
      for (int i = 0; i < parsedData.length; i++) {
        ProductsIDarray.add(parsedData[i]["product_id"]);
        ProductsNamearray.add(parsedData[i]["name"]);
        priceArray.add(parsedData[i]["price"]);
        colorArray.add(parsedData[i]["color"].toString());
        qtyArray.add(parsedData[i]["quantity"]);
        productBarcodeArray.add(parsedData[i]["productBarcode"]);
        ponus1Array.add(parsedData[i]["ponus1"]);
        ponus2Array.add(0);
        discountArray.add(parsedData[i]["discount"]);
        totalArray.add(0);
        notesArray.add(parsedData[i]["notes"]);
        fatoraItems.add(
          InvoiceItem(
            name: parsedData[i]["name"],
            bonus: parsedData[i]["ponus1"].toString(),
            quantity: parsedData[i]["quantity"],
            discount: double.parse(parsedData[i]["discount"].toString()),
            price: parsedData[i]["price"],
            total: parsedData[i]["quantity"] * parsedData[i]["price"],
          ),
        );
      }
      var url = type == "quds" ? AppLink.addOrderQuds : AppLink.addOrderVansale;
      var request = new http.MultipartRequest("POST", Uri.parse(url));
      for (int i = 0; i < ProductsIDarray.length; i++) {
        request.fields['product_id[$i]'] = ProductsIDarray[i].toString();
      }
      for (int i = 0; i < colorArray.length; i++) {
        request.fields['color_name[$i]'] = colorArray[i].toString();
      }
      for (int i = 0; i < ProductsNamearray.length; i++) {
        request.fields['product_name[$i]'] = ProductsNamearray[i].toString();
      }
      for (int i = 0; i < priceArray.length; i++) {
        request.fields['p_price[$i]'] = priceArray[i].toString();
      }
      for (int i = 0; i < qtyArray.length; i++) {
        request.fields['p_quantity[$i]'] = qtyArray[i].toString();
      }
      for (int i = 0; i < productBarcodeArray.length; i++) {
        request.fields['product_barcode[$i]'] =
            productBarcodeArray[i].toString();
      }
      for (int i = 0; i < ponus1Array.length; i++) {
        request.fields['bonus1[$i]'] = ponus1Array[i].toString();
      }
      for (int i = 0; i < ponus2Array.length; i++) {
        request.fields['bonus2[$i]'] = ponus2Array[i].toString();
      }
      for (int i = 0; i < discountArray.length; i++) {
        request.fields['discount[$i]'] = discountArray[i].toString();
      }
      for (int i = 0; i < notesArray.length; i++) {
        request.fields['notes[$i]'] = notesArray[i].toString();
      }
      request.fields['f_date'] = actualDate.toString();
      request.fields['f_value'] = valueafterController.text == ""
          ? valueController.text
          : valueafterController.text;
      request.fields['device_id'] = _deviceId.toString();
      request.fields['customer_id'] = widget.id.toString();
      request.fields['company_id'] = company_id.toString();
      request.fields['salesman_id'] = salesman_id.toString();
      if (type == "vansale") {
        LocationData? currentLocation;
        var location = new Location();
        try {
          currentLocation = await location.getLocation();
        } on Exception {
          currentLocation = null;
        }
        request.fields['lattiude'] = currentLocation!.latitude.toString();
        request.fields['longitude'] = currentLocation.longitude.toString();
      } else {
        request.fields['lattiude'] = "0.0";
        request.fields['longitude'] = "0.0";
      }
      request.fields['cash'] = orders.toString() == "true" ? "true" : "false";
      request.fields['f_code'] = "1";
      request.fields['f_discount'] =
          DiscountController.text == "" ? "0" : DiscountController.text;
      request.fields['store_id'] = store_id_order.toString();
      request.fields['delivery_date'] =
          deliveryDateController.text == "" ? "" : deliveryDateController.text;
      request.fields['f_time'] = actualTime.toString();
      request.fields['note'] = NotesController.text;
      if (store_id_order == "") {
        Navigator.of(context, rootNavigator: true).pop();
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              content: Text("الرجاء اضافة رقم المخزن في صفحه تعريفات أوليه"),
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
        var headers = {'ContentType': 'application/json'};
        request.headers.addAll(headers);
        var response = await request.send();
        response.stream.transform(utf8.decoder).listen((value) async {
          Map valueMap = json.decode(value);
          if (valueMap['status'].toString() == 'true') {
            if (senderName.toString() != "") {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    content: Text('هل تريد ارسال رسالة SMS ?'),
                    actions: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.of(context, rootNavigator: true).pop();
                              Fluttertoast.showToast(
                                  msg: "تم اضافة الفاتوره بنجاح",
                                  backgroundColor: Colors.green,
                                  fontSize: 18);
                              cartProvider.clearCart();
                              Navigator.pop(context);
                              sendSMS(
                                  message:
                                      "شكرا لشرائك بمبلغ ${valueafterController.text == "" ? valueController.text : valueafterController.text}",
                                  phoneNumber: customerPhone.toString(),
                                  senderName: senderName.toString());
                              pdf;
                              Navigator.pop(context);
                              Navigator.pop(context);
                              Navigator.pop(context);
                            },
                            child: Container(
                              width: 100,
                              height: 40,
                              decoration: BoxDecoration(
                                  color: Main_Color,
                                  borderRadius: BorderRadius.circular(10)),
                              child: Center(
                                child: Text(
                                  "نعم",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Navigator.of(context, rootNavigator: true).pop();
                              Fluttertoast.showToast(
                                  msg: "تم اضافة الفاتوره بنجاح",
                                  backgroundColor: Colors.green,
                                  fontSize: 18);
                              cartProvider.clearCart();

                              Navigator.pop(context);
                              pdf;
                              Navigator.pop(context);
                              Navigator.pop(context);
                              Navigator.pop(context);
                              Navigator.pop(context);
                            },
                            child: Container(
                              width: 100,
                              height: 40,
                              decoration: BoxDecoration(
                                  color: Main_Color,
                                  borderRadius: BorderRadius.circular(10)),
                              child: Center(
                                child: Text(
                                  "لا",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              );
              if (pdf.toString() == "nothing") {
                await _printInvoice(
                    userType: type.toString(),
                    macAddress: macAddressPrinter.toString(),
                    items: fatoraItems,
                    customerName: widget.customer_name.toString(),
                    date: actualDate.toString(),
                    time: actualTime.toString(),
                    invoiceHeader: invoiceHeader.toString(),
                    discount: DiscountController.text == ""
                        ? "0"
                        : DiscountController.text,
                    finalTotal: valueafterController.text == ""
                        ? valueController.text
                        : valueafterController.text,
                    invoiceNumber: type.toString() == "quds"
                        ? valueMap["fatora"]["id"].toString()
                        : valueMap["fatora"]["fatora_no"].toString(),
                    salesManNumber: salesman_id.toString(),
                    licensedOperator: shopNo.toString());
                if (type != "quds") {
                  updatePrintedValue(valueMap["fatora"]["id"].toString(), "1");
                }
              }
            } else {
              Navigator.of(context, rootNavigator: true).pop();
              type.toString() == "quds"
                  ? Fluttertoast.showToast(
                      msg: "تم اضافة الطلبية بنجاح",
                      backgroundColor: Colors.green,
                      fontSize: 18)
                  : Fluttertoast.showToast(
                      msg: "تم اضافة الفاتوره بنجاح",
                      backgroundColor: Colors.green,
                      fontSize: 18);
              cartProvider.clearCart();
              pdf;
              Navigator.pop(context);
              Navigator.pop(context);
              Navigator.pop(context);
              Navigator.pop(context);
              if (pdf.toString() == "nothing") {
                await _printInvoice(
                    userType: type.toString(),
                    macAddress: macAddressPrinter.toString(),
                    items: fatoraItems,
                    customerName: widget.customer_name.toString(),
                    date: actualDate.toString(),
                    time: actualTime.toString(),
                    invoiceHeader: invoiceHeader.toString(),
                    discount: DiscountController.text == ""
                        ? "0"
                        : DiscountController.text,
                    finalTotal: valueafterController.text == ""
                        ? valueController.text
                        : valueafterController.text,
                    invoiceNumber: type.toString() == "quds"
                        ? valueMap["fatora"]["id"].toString()
                        : valueMap["fatora"]["fatora_no"].toString(),
                    salesManNumber: salesman_id.toString(),
                    licensedOperator: shopNo.toString());
                if (type != "quds") {
                  updatePrintedValue(valueMap["fatora"]["id"].toString(), "1");
                }
              }
            }
            addHistory(widget.id, "1");
            if (!isOnline) {
              final cartProvider =
                  Provider.of<CartProvider>(context, listen: false);
              for (int i = 0; i < qtyArray.length; i++) {
                double quantity = 0.0;
                if (qtyArray[i].toString().isNotEmpty) {
                  quantity = double.parse(qtyArray[i].toString()) +
                      double.parse(ponus1Array[i].toString());
                } else {
                  quantity = 0.0;
                }
                cartProvider.updateCartItemQuantity(
                    int.parse(ProductsIDarray[i].toString()), quantity);
                print("success");
              }
            }
          } else {
            Navigator.of(context, rootNavigator: true).pop();
            print('failed');
          }
        });
      }
    } else {
      final dbHelper = CartDatabaseHelper();
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      List<CartItem> cartItems = cartProvider.cartItems;
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? customerId = prefs.getInt('customer_id');
      String storeId = prefs.getString('store_id') ?? "1";

      var now = DateTime.now();
      String orderDate = DateFormat('yyyy-MM-dd').format(now);
      String orderTime = DateFormat('HH:mm:ss').format(now);
      if (type == "quds") {
        OrderModel order = OrderModel(
          deliveryDate: deliveryDateController.text,
          customerId: widget.id.toString(),
          storeId: storeId,
          totalAmount: double.parse(valueafterController.text == ""
              ? valueController.text
              : valueafterController.text),
          discount: double.parse(
              DiscountController.text == "" ? "0" : DiscountController.text),
          cashPaid: double.parse(valueafterController.text == ""
              ? valueController.text
              : valueafterController.text),
          orderDate: orderDate,
          orderTime: orderTime,
          status: "pending",
        );
        int orderId = await dbHelper.insertOrder(order);
        List<OrderItemModel> orderItems = cartItems.map((cartItem) {
          return OrderItemModel(
            bonus1: cartItem.ponus1.toString(),
            bonus2: cartItem.ponus2.toString(),
            orderId: orderId,
            productId: cartItem.productId.toString(),
            productName: cartItem.name,
            quantity: cartItem.quantity,
            price: cartItem.price,
            discount: cartItem.discount,
            total: cartItem.quantity * cartItem.price,
            color: cartItem.color.toString(),
            barcode: cartItem.productBarcode.toString(),
          );
        }).toList();
        await dbHelper.insertOrderItems(orderId, orderItems);
        OrderArchiveModel orderArchive = OrderArchiveModel(
          deliveryDate: deliveryDateController.text,
          customerId: widget.id.toString(),
          storeId: storeId,
          totalAmount: double.parse(valueafterController.text == ""
              ? valueController.text
              : valueafterController.text),
          discount: double.parse(
              DiscountController.text == "" ? "0" : DiscountController.text),
          cashPaid: double.parse(valueafterController.text == ""
              ? valueController.text
              : valueafterController.text),
          orderDate: orderDate,
          orderTime: orderTime,
          status: "pending",
        );
        int orderIdArchive = await dbHelper.insertOrderArchive(orderArchive);

        List<OrderItemArchiveModel> orderItemsArchive =
            cartItems.map((cartItem) {
          return OrderItemArchiveModel(
            orderId: orderId,
            bonus1: cartItem.ponus1.toString(),
            bonus2: cartItem.ponus2.toString(),
            productId: cartItem.productId.toString(),
            productName: cartItem.name,
            quantity: cartItem.quantity,
            price: cartItem.price,
            discount: cartItem.discount,
            total: cartItem.quantity * cartItem.price,
            color: cartItem.color.toString(),
            barcode: cartItem.productBarcode.toString(),
          );
        }).toList();
        await dbHelper.insertOrderItemsArchive(
            orderIdArchive, orderItemsArchive);
        print("Done");
      } else {
        LocationData? currentLocation;
        var location = new Location();
        try {
          currentLocation = await location.getLocation();
        } on Exception {
          currentLocation = null;
        }

        OrderVansaleModel order = OrderVansaleModel(
          deliveryDate: deliveryDateController.text,
          latitude: currentLocation!.latitude.toString(),
          longitude: currentLocation.longitude.toString(),
          customerId: widget.id.toString(),
          storeId: storeId,
          totalAmount: double.parse(valueafterController.text == ""
              ? valueController.text
              : valueafterController.text),
          discount: double.parse(
              DiscountController.text == "" ? "0" : DiscountController.text),
          cashPaid: double.parse(valueafterController.text == ""
              ? valueController.text
              : valueafterController.text),
          orderDate: orderDate,
          orderTime: orderTime,
          status: "pending",
        );
        int orderId = await dbHelper.insertOrderVansale(order);
        List<OrderItemVansaleModel> orderItems = cartItems.map((cartItem) {
          return OrderItemVansaleModel(
            orderId: orderId,
            bonus1: cartItem.ponus1.toString(),
            bonus2: cartItem.ponus2.toString(),
            productId: cartItem.productId.toString(),
            productName: cartItem.name,
            quantity: cartItem.quantity,
            price: cartItem.price,
            discount: cartItem.discount,
            total: cartItem.quantity * cartItem.price,
            color: cartItem.color.toString(),
            barcode: cartItem.productBarcode.toString(),
          );
        }).toList();
        await dbHelper.insertOrderItemsVansale(orderId, orderItems);
        OrderVansaleArchiveModel orderVansaleArchive = OrderVansaleArchiveModel(
          deliveryDate: deliveryDateController.text,
          latitude: currentLocation!.latitude.toString(),
          longitude: currentLocation.longitude.toString(),
          customerId: widget.id.toString(),
          storeId: storeId,
          totalAmount: double.parse(valueafterController.text == ""
              ? valueController.text
              : valueafterController.text),
          discount: double.parse(
              DiscountController.text == "" ? "0" : DiscountController.text),
          cashPaid: double.parse(valueafterController.text == ""
              ? valueController.text
              : valueafterController.text),
          orderDate: orderDate,
          orderTime: orderTime,
          status: "pending",
        );
        int orderIdVansaleArchive =
            await dbHelper.insertOrderVansaleArchive(orderVansaleArchive);
        List<OrderItemVansaleArchiveModel> orderItemsVansaleArchive =
            cartItems.map((cartItem) {
          return OrderItemVansaleArchiveModel(
            orderId: orderId,
            bonus1: cartItem.ponus1.toString(),
            bonus2: cartItem.ponus2.toString(),
            productId: cartItem.productId.toString(),
            productName: cartItem.name,
            quantity: cartItem.quantity,
            price: cartItem.price,
            discount: cartItem.discount,
            total: cartItem.quantity * cartItem.price,
            color: cartItem.color.toString(),
            barcode: cartItem.productBarcode.toString(),
          );
        }).toList();
        await dbHelper.insertOrderItemsVansaleArchive(
            orderId, orderItemsVansaleArchive);
      }

      Navigator.of(context, rootNavigator: true).pop();
      type.toString() == "quds"
          ? Fluttertoast.showToast(
              msg: "تم اضافة الطلبية بنجاح",
              backgroundColor: Colors.green,
              fontSize: 18)
          : Fluttertoast.showToast(
              msg: "تم اضافة الفاتوره بنجاح",
              backgroundColor: Colors.green,
              fontSize: 18);
      cartProvider.clearCart();
      pdf;
      Navigator.pop(context);
      Navigator.pop(context);
      Navigator.pop(context);
      Navigator.pop(context);
    }
  }

  final DataDownloader dataDownloader = DataDownloader();

  void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            alignment: Alignment.center,
            height: 100.0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 15),
                Text(
                  "Loading...",
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  nothing() {}

  pdfFatoraA4(var cartItems) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? shop_no = prefs.getString('shop_no');
    var now = DateTime.now();
    var formatterDate = DateFormat('yyyy-MM-dd');
    var formatterTime = DateFormat('kk:mm:ss');
    String actualDate = formatterDate.format(now);
    String actualTime = formatterTime.format(now);

    var arabicFont =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Hacen_Tunisia.ttf"));

    List<pw.Widget> widgets = [];

    // Title Section
    final title = pw.Column(
      children: [
        pw.Center(
          child: pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(
              "تسعيرة",
              style: pw.TextStyle(fontSize: 20),
            ),
          ),
        ),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Row(children: [
            pw.Text(actualDate.toString(), style: pw.TextStyle(fontSize: 17)),
            pw.SizedBox(width: 5),
            pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child:
                    pw.Text("التاريخ : ", style: pw.TextStyle(fontSize: 17))),
          ]),
        ]),
        pw.SizedBox(height: 5),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(widget.customer_name.toString(),
                style: pw.TextStyle(fontSize: 17)),
          ),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child:
                  pw.Text("اسم الزبون : ", style: pw.TextStyle(fontSize: 17))),
        ]),
        if (deliveryDate)
          pw.Column(
            children: [
              pw.SizedBox(height: 5),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Text(deliveryDateController.text,
                      style: pw.TextStyle(fontSize: 17)),
                ),
                pw.SizedBox(width: 5),
                pw.Directionality(
                    textDirection: pw.TextDirection.rtl,
                    child: pw.Text("تاريخ الاستلام : ",
                        style: pw.TextStyle(fontSize: 17))),
              ]),
            ],
          )
      ],
    );
    widgets.add(title);

    // Header Row
    final firstrow = pw.Container(
      height: 40,
      decoration: pw.BoxDecoration(
        color: PdfColors.grey300, // Grey background for the header row
        border: pw.Border.all(color: PdfColors.grey400),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            flex: 1,
            child: pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  left:
                      pw.BorderSide(color: PdfColors.grey400), // Vertical line
                ),
              ),
              child: pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Center(
                  child: pw.Text(
                    "المبلغ",
                    style: pw.TextStyle(fontSize: 17),
                  ),
                ),
              ),
            ),
          ),
          if (discountSetting)
            pw.Expanded(
              flex: 1,
              child: pw.Container(
                decoration: pw.BoxDecoration(
                  border: pw.Border(
                    left: pw.BorderSide(color: PdfColors.grey400),
                  ),
                ),
                child: pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Center(
                    child: pw.Text(
                      "الخصم",
                      style: pw.TextStyle(fontSize: 17),
                    ),
                  ),
                ),
              ),
            ),
          pw.Expanded(
            flex: 1,
            child: pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  left: pw.BorderSide(color: PdfColors.grey400),
                ),
              ),
              child: pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Center(
                  child: pw.Text(
                    "السعر",
                    style: pw.TextStyle(fontSize: 17),
                  ),
                ),
              ),
            ),
          ),
          if (ponus1)
            pw.Expanded(
              flex: 1,
              child: pw.Container(
                decoration: pw.BoxDecoration(
                  border: pw.Border(
                    left: pw.BorderSide(color: PdfColors.grey400),
                  ),
                ),
                child: pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Center(
                    child: pw.Text(
                      "بونص",
                      style: pw.TextStyle(fontSize: 17),
                    ),
                  ),
                ),
              ),
            ),
          pw.Expanded(
            flex: 1,
            child: pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  left: pw.BorderSide(color: PdfColors.grey400),
                ),
              ),
              child: pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Center(
                  child: pw.Text(
                    "الكمية",
                    style: pw.TextStyle(fontSize: 17),
                  ),
                ),
              ),
            ),
          ),
          pw.Expanded(
            flex: 2,
            child: pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  left: pw.BorderSide(color: PdfColors.grey400),
                ),
              ),
              child: pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Center(
                  child: pw.Text(
                    "الصنف",
                    style: pw.TextStyle(fontSize: 17),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    widgets.add(firstrow);

    // ListView for Items
    final listview = pw.ListView.builder(
      itemCount: cartItems.length,
      itemBuilder: (context, index) {
        var item = cartItems[index];
        bool hasLength = false;

        double total = 0.0;
        if (item.discount == 0.0) {
          total = item.price * item.quantity;
        } else {
          total = double.parse(item.quantity.toString()) *
              double.parse(item.price.toString()) *
              (1 - (double.parse(item.discount.toString()) / 100));
        }

        // Word wrap logic for Arabic names (avoids cutting words)
        List<String> nameLines = [];
        String remainingName = item.name;
        int maxCharsPerLine = 15; // Adjust based on font size

        List<String> words = remainingName.split(' '); // Split by spaces
        String currentLine = "";

        for (var word in words) {
          if ((currentLine.length + word.length) <= maxCharsPerLine) {
            currentLine += (currentLine.isEmpty ? "" : " ") + word;
          } else {
            nameLines.add(currentLine);
            currentLine = word;
          }
        }
        if (currentLine.isNotEmpty) {
          nameLines.add(currentLine);
        }

        double rowHeight = 25.0 + (nameLines.length * 25.0);

        return pw.Container(
          height: rowHeight,
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey400),
          ),
          child: pw.Row(
            children: [
              pw.Expanded(
                flex: 1,
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border(
                        left: pw.BorderSide(color: PdfColors.grey400)),
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      "${total.toString()}",
                      style: pw.TextStyle(fontSize: 17),
                    ),
                  ),
                ),
              ),
              if (discountSetting)
                pw.Expanded(
                  flex: 1,
                  child: pw.Container(
                    decoration: pw.BoxDecoration(
                      border: pw.Border(
                          left: pw.BorderSide(color: PdfColors.grey400)),
                    ),
                    child: pw.Center(
                      child: pw.Text(
                        "${item.discount}",
                        style: pw.TextStyle(fontSize: 17),
                      ),
                    ),
                  ),
                ),
              pw.Expanded(
                flex: 1,
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border(
                        left: pw.BorderSide(color: PdfColors.grey400)),
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      item.price.toStringAsFixed(2), // ✅ Two decimal places
                      style: pw.TextStyle(fontSize: 17),
                    ),
                  ),
                ),
              ),
              if (ponus1)
                pw.Expanded(
                  flex: 1,
                  child: pw.Container(
                    decoration: pw.BoxDecoration(
                      border: pw.Border(
                          left: pw.BorderSide(color: PdfColors.grey400)),
                    ),
                    child: pw.Center(
                      child: pw.Text(
                        "${item.ponus1}",
                        style: pw.TextStyle(fontSize: 17),
                      ),
                    ),
                  ),
                ),
              pw.Expanded(
                flex: 1,
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border(
                        left: pw.BorderSide(color: PdfColors.grey400)),
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      item.quantity.toStringAsFixed(2), // ✅ Two decimal places
                      style: pw.TextStyle(fontSize: 17),
                    ),
                  ),
                ),
              ),
              pw.Expanded(
                flex: 2,
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border(
                        left: pw.BorderSide(color: PdfColors.grey400)),
                  ),
                  child: pw.Directionality(
                    textDirection: pw.TextDirection.rtl,
                    child: pw.Center(
                      child: pw.Column(
                        mainAxisSize: pw.MainAxisSize.min,
                        children: nameLines.map((line) {
                          return pw.Text(
                            line,
                            style: pw.TextStyle(
                                fontSize: 14), // Adjusted for multiline
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    widgets.add(listview);

    final total =
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
      if (NotesController.text != "")
        pw.Column(
          children: [
            pw.SizedBox(height: 10),
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
              pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text(NotesController.text,
                    style: pw.TextStyle(fontSize: 17)),
              ),
              pw.SizedBox(width: 5),
              pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Text("الملاحظات : ",
                      style: pw.TextStyle(fontSize: 17))),
            ]),
          ],
        ),
      pw.SizedBox(height: 10),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(widget.total.toString(),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 17)),
        pw.SizedBox(width: 5),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("المجموع قبل الخصم : ",
                style: pw.TextStyle(fontSize: 17))),
      ]),
      pw.SizedBox(height: 10),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(DiscountController.text == "" ? "0" : DiscountController.text,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 17)),
        pw.SizedBox(width: 5),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(" الخصم : ", style: pw.TextStyle(fontSize: 17))),
      ]),
      pw.SizedBox(height: 10),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(
            valueafterController.text == ""
                ? widget.total.toString()
                : valueafterController.text,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 17)),
        pw.SizedBox(width: 5),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("المجموع النهائي : ",
                style: pw.TextStyle(fontSize: 17))),
      ]),
    ]);
    widgets.add(total);

    // PDF Document Creation
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(
          base: arabicFont,
        ),
        pageFormat: PdfPageFormat.a4,
        build: (context) => widgets,
      ),
    );
    Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  pdfFatora8CM(var cartItems) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? shop_no = prefs.getString('shop_no');
    var now = DateTime.now();
    var formatterDate = DateFormat('yyyy-MM-dd');
    var formatterTime = DateFormat('kk:mm:ss');
    String actualDate = formatterDate.format(now);
    String actualTime = formatterTime.format(now);
    var arabicFont =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Hacen_Tunisia.ttf"));
    // var imagelogo = pw.MemoryImage(
    //   (await rootBundle.load('assets/quds_logo.jpeg')).buffer.asUint8List(),
    // );
    List<pw.Widget> widgets = [];
    final title = pw.Column(
      children: [
        // pw.Container(
        //     height: 70,
        //     width: double.infinity,
        //     child: pw.Image(imagelogo, fit: pw.BoxFit.cover)),
        // pw.SizedBox(
        //   height: 5,
        // ),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Row(children: [
            pw.Text(actualDate.toString(),
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
            pw.SizedBox(width: 5),
            pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text("التاريخ : ", style: pw.TextStyle(fontSize: 9))),
          ]),
        ]),
        pw.SizedBox(height: 2),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(widget.customer_name.toString(),
                style: pw.TextStyle(fontSize: 8)),
          ),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child:
                  pw.Text("أسم الزبون : ", style: pw.TextStyle(fontSize: 9))),
        ]),
        pw.SizedBox(
          height: 5,
        ),
      ],
    );
    widgets.add(title);
    final firstrow = pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Expanded(
              flex: 1,
              child: pw.Container(
                // decoration: pw.BoxDecoration(
                //   border: pw.Border.all(color: PdfColors.grey400),
                // ),
                child: pw.Center(
                  child: pw.Text(
                    "المبلغ",
                    style: pw.TextStyle(fontSize: 8),
                  ),
                ),
              ),
            ),
          ),
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Expanded(
              flex: 1,
              child: pw.Container(
                child: pw.Center(
                  child: pw.Text(
                    "السعر",
                    style: pw.TextStyle(fontSize: 8),
                  ),
                ),
              ),
            ),
          ),
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Expanded(
              flex: 1,
              child: pw.Container(
                child: pw.Center(
                  child: pw.Text(
                    "الكمية",
                    style: pw.TextStyle(fontSize: 8),
                  ),
                ),
              ),
            ),
          ),
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Expanded(
              flex: 2,
              child: pw.Container(
                child: pw.Center(
                  child: pw.Text(
                    "الصنف",
                    style: pw.TextStyle(fontSize: 8),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    widgets.add(firstrow);

    final listview = pw.ListView.builder(
      itemCount: cartItems.length,
      itemBuilder: (context, index) {
        CartItem item = cartItems[index];
        double total = item.price * item.quantity;
        return pw.Container(
          height: 30,
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey400),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(right: 5, left: 5),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${total.toString()}",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 8,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${item.price}",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 8,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${item.quantity}",
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 2,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${item.name}",
                          style: pw.TextStyle(
                            fontSize: 8,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    widgets.add(listview);
    final total =
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
      pw.SizedBox(height: 5),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(widget.total.toString(),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
        pw.SizedBox(width: 5),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("المجوع قبل الخصم : ",
                style: pw.TextStyle(fontSize: 9))),
      ]),
      pw.SizedBox(height: 5),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(DiscountController.text,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
        pw.SizedBox(width: 5),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(" الخصم : ", style: pw.TextStyle(fontSize: 9))),
      ]),
      pw.SizedBox(height: 5),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(valueController.text,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
        pw.SizedBox(width: 5),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("المجموع النهائي : ",
                style: pw.TextStyle(fontSize: 9))),
      ]),
    ]);
    widgets.add(total);
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(
          base: arabicFont,
        ),
        pageFormat: PdfPageFormat(
          4 * PdfPageFormat.cm,
          20 * PdfPageFormat.cm,
        ),

        build: (context) => widgets, //here goes the widgets list
      ),
    );
    Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  pdfFatora5CM(var cartItems) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? shop_no = prefs.getString('shop_no');
    var now = DateTime.now();
    var formatterDate = DateFormat('yyyy-MM-dd');
    var formatterTime = DateFormat('kk:mm:ss');
    String actualDate = formatterDate.format(now);
    String actualTime = formatterTime.format(now);
    var arabicFont =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Hacen_Tunisia.ttf"));
    // var imagelogo = pw.MemoryImage(
    //   (await rootBundle.load('assets/quds_logo.jpeg')).buffer.asUint8List(),
    // );
    List<pw.Widget> widgets = [];
    final title = pw.Column(
      children: [
        // pw.Container(
        //     height: 70,
        //     width: double.infinity,
        //     child: pw.Image(imagelogo, fit: pw.BoxFit.cover)),
        pw.SizedBox(
          height: 5,
        ),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Row(children: [
            pw.Text(actualDate.toString(),
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 6)),
            pw.SizedBox(width: 2),
            pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text("التاريخ : ", style: pw.TextStyle(fontSize: 6))),
          ]),
        ]),
        pw.SizedBox(height: 2),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(widget.customer_name.toString(),
                style: pw.TextStyle(fontSize: 6)),
          ),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child:
                  pw.Text("أسم الزبون : ", style: pw.TextStyle(fontSize: 6))),
        ]),
        pw.SizedBox(
          height: 5,
        ),
      ],
    );
    widgets.add(title);
    final firstrow = pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Expanded(
              flex: 1,
              child: pw.Container(
                // decoration: pw.BoxDecoration(
                //   border: pw.Border.all(color: PdfColors.grey400),
                // ),
                child: pw.Center(
                  child: pw.Text(
                    "المبلغ",
                    style: pw.TextStyle(fontSize: 6),
                  ),
                ),
              ),
            ),
          ),
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Expanded(
              flex: 1,
              child: pw.Container(
                child: pw.Center(
                  child: pw.Text(
                    "السعر",
                    style: pw.TextStyle(fontSize: 6),
                  ),
                ),
              ),
            ),
          ),
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Expanded(
              flex: 1,
              child: pw.Container(
                child: pw.Center(
                  child: pw.Text(
                    "الكمية",
                    style: pw.TextStyle(fontSize: 6),
                  ),
                ),
              ),
            ),
          ),
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Expanded(
              flex: 2,
              child: pw.Container(
                child: pw.Center(
                  child: pw.Text(
                    "الصنف",
                    style: pw.TextStyle(fontSize: 6),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    widgets.add(firstrow);

    final listview = pw.ListView.builder(
      itemCount: cartItems.length,
      itemBuilder: (context, index) {
        CartItem item = cartItems[index];
        double total = item.price * item.quantity;
        return pw.Container(
          height: 40,
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey400),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(right: 5, left: 5),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${total.toString()}",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 6,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${item.price}",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 6,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${item.quantity}",
                          style: pw.TextStyle(
                            fontSize: 6,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 2,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${item.name}",
                          style: pw.TextStyle(
                            fontSize: 6,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    widgets.add(listview);
    final total =
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
      pw.SizedBox(height: 5),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(widget.total.toString(),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 6)),
        pw.SizedBox(width: 2),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("المجوع قبل الخصم : ",
                style: pw.TextStyle(fontSize: 6))),
      ]),
      pw.SizedBox(height: 5),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(DiscountController.text,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 6)),
        pw.SizedBox(width: 2),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(" الخصم : ", style: pw.TextStyle(fontSize: 6))),
      ]),
      pw.SizedBox(height: 5),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(valueController.text,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 6)),
        pw.SizedBox(width: 2),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("المجموع النهائي : ",
                style: pw.TextStyle(fontSize: 6))),
      ]),
    ]);
    widgets.add(total);
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(
          base: arabicFont,
        ),
        pageFormat: PdfPageFormat(
          4 * PdfPageFormat.cm,
          20 * PdfPageFormat.cm,
        ),

        build: (context) => widgets, //here goes the widgets list
      ),
    );
    Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}
