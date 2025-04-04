import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';

import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue/flutter_blue.dart' as flutterBlue;
import 'package:quds_yaghmour/Screens/catch_receipt/catch_receipt.dart';
import 'package:quds_yaghmour/Server/functions/functions.dart';
import 'package:quds_yaghmour/Server/server.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../customer_details/customer_details.dart';

class CatchCard extends StatefulWidget {
  final name,
      phone,
      chaks,
      discount,
      cash,
      id,
      notes,
      balance,
      printed,
      uniqueID,
      lattitude,
      longitude;

  CatchCard(
      {Key? key,
      required this.id,
      required this.uniqueID,
      this.name,
      this.notes,
      this.phone,
      required this.printed,
      required this.lattitude,
      required this.longitude,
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
  double parseValue(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return 0.0; // Default to 0.0 if value is null or empty
    }
    try {
      return double.parse(value.toString());
    } catch (e) {
      print('Error parsing value: $value');
      return 0.0; // Default to 0.0 on parse failure
    }
  }

  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('تأكيد', textAlign: TextAlign.right),
              content: Text(
                'هل تريد طباعة سند القبض؟',
                textAlign: TextAlign.right,
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    // Action for "No"
                    Navigator.of(context).pop();
                  },
                  child: Text('لا'),
                ),
                TextButton(
                  onPressed: () async {
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    String? macAddressPrinter =
                        prefs.getString('mac_address_printer');
                    String? invoiceHeader = prefs.getString('invoice_header');
                    int? company_id = prefs.getInt('company_id');
                    int? salesman_id = prefs.getInt('salesman_id');
                    String? shopNo = prefs.getString('shop_no');
                    String? type = prefs.getString('type');

                    var now = DateTime.now();
                    var formatterDate = DateFormat('yy-MM-dd');
                    var formatterTime = DateFormat('kk:mm:ss');
                    String? senderName = prefs.getString('sender_name');
                    String? customerPhone = prefs.getString('phone');
                    String actualDate = formatterDate.format(now);
                    String actualTime = formatterTime.format(now);
                    var totalValue = parseValue(widget.discount) +
                        parseValue(widget.chaks) +
                        parseValue(widget.cash);

                    _printInvoice(
                        macAddress: macAddressPrinter.toString(),
                        invoiceHeader: invoiceHeader.toString(),
                        time: actualTime.toString(),
                        cashTotal: widget.cash.toString(),
                        customerName: widget.name.toString(),
                        date: widget.phone.toString(),
                        discount: widget.discount.toString(),
                        finalTotal: totalValue.toString(),
                        invoiceNumber: widget.uniqueID.toString(),
                        salesManNumber: salesman_id.toString(),
                        shaksTotal: widget.chaks.toString(),
                        licensedOperator: shopNo.toString());
                    if (type != "quds") {
                      updateCatchReceiptPrintedValue(widget.uniqueID, "1");
                    }
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  },
                  child: Text('نعم'),
                ),
              ],
            );
          },
        );
      },
      child: Container(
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
                                lattitude: widget.lattitude,
                                longitude: widget.longitude,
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
      ),
    );
  }

  bool isProcessing = false;
  String platform = Platform.isIOS ? "iOS" : "Android";

  // iOS Variables
  flutterBlue.FlutterBlue flutterBlueInstance =
      flutterBlue.FlutterBlue.instance;
  flutterBlue.BluetoothDevice? connectedIOSDevice;

  // Android Variables
  BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;
  TextEditingController macController = TextEditingController();

  Future<void> _printInvoice({
    required String macAddress,
    required String invoiceNumber,
    required String licensedOperator,
    required String invoiceHeader,
    required String date,
    required String time,
    required String customerName,
    required String salesManNumber,
    required String discount,
    required String shaksTotal,
    required String cashTotal,
    required String finalTotal,
  }) async {
    if (platform == "iOS") {
      await _printInvoiceIOS(
          macAddress: macAddress,
          cashTotal: cashTotal,
          customerName: customerName,
          invoiceHeader: invoiceHeader,
          date: date,
          time: time,
          discount: discount,
          finalTotal: finalTotal,
          invoiceNumber: invoiceNumber,
          salesManNumber: salesManNumber,
          shaksTotal: shaksTotal,
          licensedOperator: licensedOperator);
    } else {
      await _printInvoiceAndroid(
          macAddress: macAddress,
          cashTotal: cashTotal,
          customerName: customerName,
          date: date,
          time: time,
          invoiceHeader: invoiceHeader,
          discount: discount,
          finalTotal: finalTotal,
          invoiceNumber: invoiceNumber,
          salesManNumber: salesManNumber,
          shaksTotal: shaksTotal,
          licensedOperator: licensedOperator);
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

  Future<void> _connectToAndroidDevice(String macAddress) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? macAddressPrinter = prefs.getString('mac_address_printer');

    if (!mounted) return; // Ensure the widget is still in the tree
    setState(() {
      isProcessing = true;
    });

    try {
      // If permissions are granted, proceed to get the bonded devices
      List<BluetoothDevice> devices = await bluetooth.getBondedDevices();

      // Look for the device with the matching MAC address
      BluetoothDevice? targetDevice = devices.firstWhere(
        (d) => d.address == macAddress,
        orElse: () => BluetoothDevice("hazem", macAddressPrinter),
      );
      if (targetDevice != null) {
        print("1");
        await bluetooth.connect(targetDevice);
        if (!mounted) return; // Ensure the widget is still in the tree
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(content: Text("Connected to ${targetDevice.name}")),
        // );
      } else {
        if (!mounted) return; // Ensure the widget is still in the tree
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(content: Text("No device with MAC address $macAddress")),
        // );
      }
    } catch (e) {
      if (mounted) {
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(content: Text("Error connecting to device: $e")),
        // );
      }
    } finally {
      if (!mounted) return; // Ensure the widget is still in the tree
      setState(() {
        isProcessing = false;
      });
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

  Future<void> _printInvoiceIOS({
    required String macAddress,
    required String invoiceNumber,
    required String invoiceHeader,
    required String licensedOperator,
    required String date,
    required String time,
    required String customerName,
    required String salesManNumber,
    required String discount,
    required String shaksTotal,
    required String cashTotal,
    required String finalTotal,
  }) async {
    if (connectedIOSDevice == null) {
      await _connectToIOSDevice(macAddress);
      if (connectedIOSDevice == null) return; // Stop if still not connected
    }

    final invoiceZPL = generateInvoiceZPL(
      invoiceNumber: invoiceNumber,
      printed: widget.printed.toString(),
      licensedOperator: licensedOperator,
      invoiceHeader: invoiceHeader,
      date: date,
      time: time,
      customerName: customerName,
      cashTotal: cashTotal,
      salesManNumber: salesManNumber,
      shaksTotal: shaksTotal,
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

  Future<void> _printInvoiceAndroid({
    required String macAddress,
    required String invoiceNumber,
    required String licensedOperator,
    required String date,
    required String time,
    required String customerName,
    required String invoiceHeader,
    required String salesManNumber,
    required String discount,
    required String shaksTotal,
    required String cashTotal,
    required String finalTotal,
  }) async {
    await _connectToAndroidDevice(macAddress);

    final invoiceZPL = generateInvoiceZPL(
      invoiceNumber: invoiceNumber,
      printed: widget.printed.toString(),
      licensedOperator: licensedOperator,
      invoiceHeader: invoiceHeader,
      date: date,
      time: time,
      customerName: customerName,
      cashTotal: cashTotal,
      salesManNumber: salesManNumber,
      shaksTotal: shaksTotal,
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
        SnackBar(content: Text("Error printing invoice: $e")),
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
}
