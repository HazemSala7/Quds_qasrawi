import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue/flutter_blue.dart' as flutterBlue;
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:quds_yaghmour/LocalDB/Models/invoice-model.dart';
import 'package:quds_yaghmour/Server/domains/domains.dart';
import 'package:quds_yaghmour/Server/functions/functions.dart';
import 'package:quds_yaghmour/Server/server.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:quds_yaghmour/components/button-widget/button-widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../Services/AppBar/appbar_back.dart';
import '../../Services/Drawer/drawer.dart';

class OrdersDetails extends StatefulWidget {
  final id, f_code, fatoraNumber;
  final String customer_id,
      orderNotes,
      customer_name,
      printed,
      deliveryDate,
      orderDiscount;
  final double order_total;

  OrdersDetails({
    Key? key,
    this.id,
    required this.deliveryDate,
    required this.orderNotes,
    required this.orderDiscount,
    required this.printed,
    required this.f_code,
    required this.fatoraNumber,
    required this.customer_id,
    required this.customer_name,
    required this.order_total,
  }) : super(key: key);

  @override
  State<OrdersDetails> createState() => _OrdersDetailsState();
}

class _OrdersDetailsState extends State<OrdersDetails> {
  @override
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();
  String type = "";
  List<InvoiceItem> fatoraItems = [];
  setControllers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? _type = prefs.getString('type') ?? "quds";
    type = _type;
    setState(() {});
  }

  @override
  void initState() {
    setControllers();
    super.initState();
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
              title: type.toString() == "quds"
                  ? "تفاصيل الطلبية"
                  : "تفاصيل الفاتورة",
            ),
            preferredSize: Size.fromHeight(50)),
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 15),
                    child: ButtonWidget(
                        name: "طباعة zebra",
                        height: 40,
                        width: 100,
                        BorderColor: Main_Color,
                        FontSize: 16,
                        OnClickFunction: () async {
                          SharedPreferences prefs =
                              await SharedPreferences.getInstance();
                          String? macAddressPrinter =
                              prefs.getString('mac_address_printer');
                          String? invoiceHeader =
                              prefs.getString('invoice_header');
                          String? shopNo = prefs.getString('shop_no');
                          String? type = prefs.getString('type');
                          int? salesman_id = prefs.getInt('salesman_id');
                          var now = DateTime.now();
                          var formatterDate = DateFormat('yy-MM-dd');
                          var formatterTime = DateFormat('kk:mm:ss');
                          String actualDate = formatterDate.format(now);
                          String actualTime = formatterTime.format(now);
                          _printInvoice(
                              userType: type.toString(),
                              macAddress: macAddressPrinter.toString(),
                              items: fatoraItems,
                              customerName: widget.customer_name.toString(),
                              date: actualDate.toString(),
                              time: actualTime.toString(),
                              invoiceHeader: invoiceHeader.toString(),
                              discount: "0",
                              finalTotal: widget.order_total.toString(),
                              invoiceNumber: widget.fatoraNumber.toString(),
                              salesManNumber: salesman_id.toString(),
                              licensedOperator: shopNo.toString());
                          if (type != "quds") {
                            updatePrintedValue(widget.id.toString(), "1");
                            Navigator.pop(context);
                            Navigator.pop(context);
                            Navigator.pop(context);
                          }
                        },
                        BorderRaduis: 10,
                        ButtonColor: Main_Color,
                        NameColor: Colors.white),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 15),
                    child: ButtonWidget(
                        name: "طباعة PDF",
                        height: 40,
                        width: 100,
                        BorderColor: Main_Color,
                        FontSize: 16,
                        OnClickFunction: () async {
                          pdfFatoraA4(fatoraItems);
                        },
                        BorderRaduis: 10,
                        ButtonColor: Main_Color,
                        NameColor: Colors.white),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 15.0, vertical: 10.0),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 7,
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'رقم الزبون :  ${widget.customer_id}',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'أسم الزبون : ${widget.customer_name}',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'مجموع الفاتورة :  ${widget.order_total.toStringAsFixed(2)}₪',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
              // The rest of your UI
              Padding(
                padding: const EdgeInsets.only(top: 15, left: 10, right: 10),
                child: Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 7,
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                          flex: 1,
                          child: Center(
                              child: Text(
                            "رقم الصنف",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ))),
                      Expanded(
                          flex: 1,
                          child: Center(
                              child: Text(
                            "أسم الصنف",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ))),
                      Expanded(
                          flex: 1,
                          child: Center(
                              child: Text(
                            "لون الصنف",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ))),
                      Expanded(
                          flex: 1,
                          child: Center(
                              child: Text(
                            "الكمية",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ))),
                      Expanded(
                          flex: 1,
                          child: Center(
                              child: Text(
                            "السعر",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ))),
                      Expanded(
                          flex: 1,
                          child: Center(
                              child: Text(
                            "المجموع الكلي",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ))),
                    ],
                  ),
                ),
              ),
              // The FutureBuilder and ListView remains unchanged
              FutureBuilder(
                future: widget.f_code == "1" ? getOrders() : getKashf(),
                builder: (BuildContext context, AsyncSnapshot snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Container(
                      width: double.infinity,
                      height: MediaQuery.of(context).size.height * 0.4,
                      child: SpinKitPulse(
                        color: Main_Color,
                        size: 60,
                      ),
                    );
                  } else {
                    if (snapshot.data != null) {
                      var orderDetails = snapshot.data["orders_details"];
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        scrollDirection: Axis.vertical,
                        itemCount: orderDetails.length,
                        itemBuilder: (BuildContext context, int index) {
                          var discount = orderDetails[index]['discount'] != null
                              ? double.parse(
                                  orderDetails[index]['discount'].toString())
                              : 0.0; // default value if discount is null

                          var init_total = (double.tryParse(orderDetails[index]
                                              ['p_quantity']
                                          ?.toString() ??
                                      '0') ??
                                  0) *
                              (double.tryParse(orderDetails[index]['p_price']
                                          ?.toString() ??
                                      '0') ??
                                  0) *
                              (1 - ((discount ?? 0) / 100));

                          if (orderDetails[index]['product'] == null) {
                            return order_card(
                              product_name:
                                  orderDetails[index]['product_name'] ?? "-",
                              color_name:
                                  orderDetails[index]['color_name'] ?? "-",
                              product_id:
                                  orderDetails[index]['product_id'] ?? "-",
                              qty: orderDetails[index]['p_quantity'] ?? "-",
                              price: orderDetails[index]['p_price'] ?? "-",
                              total: init_total.toString(),
                            );
                          } else {
                            return order_card(
                              product_name: orderDetails[index]['product']
                                      ["p_name"] ??
                                  "-",
                              product_id:
                                  orderDetails[index]['product_id'] ?? "-",
                              qty: orderDetails[index]['p_quantity'] ?? "-",
                              price: orderDetails[index]['p_price'] ?? "-",
                              color_name:
                                  orderDetails[index]['color_name'] ?? "-",
                              total: init_total.toString(),
                            );
                          }
                        },
                      );
                    } else {
                      return Center(
                          child: SizedBox(
                              height: 40,
                              width: 40,
                              child: CircularProgressIndicator()));
                    }
                  }
                },
              ),
            ],
          ),
        ),
      )),
    );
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
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text("Error printing invoice: $e")),
      // );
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
^FO160,230^A1N,30,30^FD رقم: ${widget.id.toString()}^FS
  """);
    } else {
      zpl.write("""
^FO160,230^A1N,30,30^FDفاتورة ضريبية رقم: $invoiceNumber^FS
^FO20,270^A1N,30,30^FD${widget.printed.toString() == "1" ? "Copy" : "Original"}^FS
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

  getOrders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? company_id = prefs.getInt('company_id');
    int? salesman_id = prefs.getInt('salesman_id');
    String? type = prefs.getString('type');
    var url = type.toString() == "quds"
        ? "${AppLink.ordersDetails}/${widget.id.toString()}/${company_id.toString()}/${salesman_id.toString()}"
        : 'https://yaghm.com/admin/api/orders_details_vansale/${widget.fatoraNumber.toString()}/$company_id/$salesman_id';
    var response = await http.get(Uri.parse(url));
    var res = jsonDecode(response.body);
    fatoraItems.clear();
    for (int i = 0; i < res["orders_details"].length; i++) {
      var discountValue = double.tryParse(
              res["orders_details"][i]["discount"]?.toString() ?? '0') ??
          0;

      var init_total = (double.tryParse(
                  res["orders_details"][i]["p_quantity"]?.toString() ?? '0') ??
              0) *
          (double.tryParse(
                  res["orders_details"][i]["p_price"]?.toString() ?? '0') ??
              0) *
          (1 - (discountValue / 100));

      fatoraItems.add(
        InvoiceItem(
          name: res["orders_details"][i]['product'] != null
              ? res["orders_details"][i]['product']["p_name"]
              : "-",
          quantity:
              double.parse(res["orders_details"][i]["p_quantity"].toString()),
          price: double.parse(res["orders_details"][i]["p_price"].toString()),
          bonus: res["orders_details"][i]["bonus1"].toString(),
          discount: discountValue,
          total: init_total,
        ),
      );
    }

    return res;
  }

  getKashf() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');
    int? company_id = prefs.getInt('company_id');
    int? salesman_id = prefs.getInt('salesman_id');
    var headers = {
      'Authorization': 'Bearer $token',
      'ContentType': 'application/json'
    };
    var url =
        'https://yaghm.com/admin/api/getkashfs/${widget.fatoraNumber.toString()}/$company_id/$salesman_id/2';
    var response = await http.get(Uri.parse(url), headers: headers);

    var res = jsonDecode(response.body);
    return res;
  }

  Widget order_card(
      {String product_id = "",
      String product_name = "",
      String color_name = "",
      String name = "",
      String qty = "",
      String price = "",
      String total = ""}) {
    return Padding(
      padding: const EdgeInsets.only(top: 15, left: 10, right: 10),
      child: Container(
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 7,
              blurRadius: 5,
            ),
          ],
        ),
        child: Row(
          children: [
            // Expanded(flex: 1, child: Center(child: Text(product_id))),
            Expanded(flex: 1, child: Center(child: Text(product_id))),
            Expanded(flex: 1, child: Center(child: Text(product_name))),
            Expanded(
              flex: 1,
              child: Container(
                width: 40,
                height: 40,
                margin: EdgeInsets.symmetric(horizontal: 5.0),
                decoration: BoxDecoration(
                  color: _parseHexColor(color_name),
                  border: Border.all(
                    color: Colors.transparent,
                    width: 2.0,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Expanded(flex: 1, child: Center(child: Text(qty))),
            Expanded(flex: 1, child: Center(child: Text("₪$price"))),
            Expanded(flex: 1, child: Center(child: Text("₪$total"))),
          ],
        ),
      ),
    );
  }

  Color _parseHexColor(String colorName) {
    try {
      // Check if color_name is a valid hex string
      if (colorName.isNotEmpty &&
          RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(colorName)) {
        return Color(int.parse('0xFF$colorName'));
      } else {
        return Colors.transparent; // Default color if invalid or empty
      }
    } catch (e) {
      return Colors.transparent; // Fallback color on error
    }
  }

  pdfFatoraA4(var cartItems) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? shop_no = prefs.getString('shop_no');
    var now = DateTime.now();
    var formatterDate = DateFormat('yyyy-MM-dd');
    var formatterTime = DateFormat('kk:mm:ss');
    String actualDate = formatterDate.format(now);
    String actualTime = formatterTime.format(now);
    final double computedTotal =
        fatoraItems.fold<double>(0, (sum, item) => sum + item.total);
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
                  child: pw.Text(widget.deliveryDate.toString(),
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
      itemCount: fatoraItems.length,
      itemBuilder: (context, index) {
        var item = fatoraItems[index];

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
                      item.total.toStringAsFixed(2),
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
                        "0.00",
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
                      item.price.toStringAsFixed(2),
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
                        double.parse(item.bonus).toStringAsFixed(2),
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
                      item.quantity.toStringAsFixed(2),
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
      if (widget.orderNotes.toString() != "")
        pw.Column(
          children: [
            pw.SizedBox(height: 10),
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
              pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text(widget.orderNotes.toString(),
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
        pw.Text(computedTotal.toString(),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 17)),
        pw.SizedBox(width: 5),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("المجموع قبل الخصم : ",
                style: pw.TextStyle(fontSize: 17))),
      ]),
      pw.SizedBox(height: 10),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(widget.orderDiscount.toString(),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 17)),
        pw.SizedBox(width: 5),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(" الخصم : ", style: pw.TextStyle(fontSize: 17))),
      ]),
      pw.SizedBox(height: 10),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(widget.order_total.toString(),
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
}
