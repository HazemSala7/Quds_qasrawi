import 'dart:convert';
// import 'package:blue_print_pos/blue_print_pos.dart';
// import 'package:blue_print_pos/models/models.dart';
// import 'package:blue_print_pos/receipt/receipt.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:quds_yaghmour/Screens/total_sales/total_sales_card/total_sales_card.dart';
import 'package:quds_yaghmour/Services/AppBar/appbar_back.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:pdf/pdf.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import 'dart:io';
import '../../Server/server.dart';
import '../../Services/Drawer/drawer.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class TotalSales extends StatefulWidget {
  const TotalSales({Key? key}) : super(key: key);

  @override
  State<TotalSales> createState() => _TotalSalesState();
}

class _TotalSalesState extends State<TotalSales> {
  @override
  // final BluePrintPos _bluePrintPos = BluePrintPos.instance;
  // List<BlueDevice> _blueDevices = <BlueDevice>[];
  // BlueDevice? _selectedDevice;
  // bool _isLoading = false;
  // int _loadingAtIndex = -1;

  // Future<void> _onPrintReceipt() async {
  //   final ReceiptSectionText receiptText = ReceiptSectionText();
  //   String pname = "جل سليكون مثبت للشعر 500مل زهر";
  //   receiptText.addText("أسم الزبون : حازم صلاح");
  //   receiptText.addText(
  //       "المنتج  &nbsp;&nbsp; الكميه &nbsp;&nbsp; السعر  &nbsp; &nbsp; المبلغ",
  //       size: ReceiptTextSizeType.medium,
  //       alignment: ReceiptAlignment.center);
  //   receiptText.addText(
  //       "ــــــــــــــــــــــــــــــــــــــــــــــــــــــــــ",
  //       size: ReceiptTextSizeType.medium,
  //       alignment: ReceiptAlignment.center);

  //   for (int i = 0; i < 5; i++) {
  //     receiptText.addText(
  //         "${pname.length > 7 ? pname.substring(
  //               0,
  //               7,
  //             ) + '..' : pname} &nbsp;&nbsp;&nbsp; 5 &nbsp;&nbsp;&nbsp; &nbsp; 150  &nbsp;&nbsp;&nbsp;&nbsp; 1500",
  //         size: ReceiptTextSizeType.medium,
  //         alignment: ReceiptAlignment.center);
  //     receiptText.addText(pname.length > 7 ? pname.substring(7) : pname);
  //     receiptText.addText(
  //         "ــــــــــــــــــــــــــــــــــــــــــــــــــــــــــ",
  //         size: ReceiptTextSizeType.medium,
  //         alignment: ReceiptAlignment.center);
  //   }

  //   receiptText.addText(
  //     'المجموع النهائي : 4550',
  //     alignment: ReceiptAlignment.right,
  //     size: ReceiptTextSizeType.medium,
  //     // style: ReceiptTextStyleType.bold,
  //   );
  //   await _bluePrintPos.printReceiptText(receiptText);

  //   // Text after QR
  //   final ReceiptSectionText receiptSecondText = ReceiptSectionText();
  //   receiptSecondText.addText('Powered By Hazem Salah',
  //       size: ReceiptTextSizeType.large);
  //   // receiptSecondText.addSpacer();
  //   await _bluePrintPos.printReceiptText(receiptSecondText, feedCount: 1);
  // }

  // void _onDisconnectDevice() {
  //   _bluePrintPos.disconnect().then((ConnectionStatus status) {
  //     if (status == ConnectionStatus.disconnect) {
  //       setState(() {
  //         _selectedDevice = null;
  //       });
  //     }
  //   });
  // }

  // void _onSelectDevice(int index) {
  //   setState(() {
  //     _isLoading = true;
  //     _loadingAtIndex = index;
  //   });
  //   final BlueDevice blueDevice = _blueDevices[index];
  //   _bluePrintPos.connect(blueDevice).then((ConnectionStatus status) {
  //     if (status == ConnectionStatus.connected) {
  //       setState(() => _selectedDevice = blueDevice);
  //     } else if (status == ConnectionStatus.timeout) {
  //       _onDisconnectDevice();
  //     } else {
  //       print('$runtimeType - something wrong');
  //     }
  //     setState(() => _isLoading = false);
  //   });
  // }

  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();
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
          child: Column(
            children: [
              Visibility(
                visible: print_sales,
                child: Padding(
                  padding: const EdgeInsets.only(left: 20, top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                          onTap: () async {
                            // if (await Permission.storage.request().isGranted) {
                            var arabicFont = pw.Font.ttf(await rootBundle
                                .load("assets/fonts/Hacen_Tunisia.ttf"));
                            List<pw.Widget> widgets = [];
                            final title = pw.Column(
                              children: [
                                pw.Center(
                                  child: pw.Directionality(
                                    textDirection: pw.TextDirection.rtl,
                                    child: pw.Text(
                                      "احمالي المبيعات",
                                      style: pw.TextStyle(fontSize: 20),
                                    ),
                                  ),
                                ),
                                pw.SizedBox(
                                  height: 20,
                                ),
                              ],
                            );
                            widgets.add(title);
                            final firstrow = pw.Row(
                              mainAxisAlignment:
                                  pw.MainAxisAlignment.spaceAround,
                              children: [
                                pw.Directionality(
                                  textDirection: pw.TextDirection.rtl,
                                  child: pw.Expanded(
                                    flex: 2,
                                    child: pw.Center(
                                      child: pw.Text(
                                        "الخصم",
                                        style: pw.TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ),
                                ),
                                pw.Directionality(
                                  textDirection: pw.TextDirection.rtl,
                                  child: pw.Expanded(
                                    flex: 2,
                                    child: pw.Center(
                                      child: pw.Text(
                                        "الذمم",
                                        style: pw.TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ),
                                ),
                                pw.Directionality(
                                  textDirection: pw.TextDirection.rtl,
                                  child: pw.Expanded(
                                    flex: 2,
                                    child: pw.Center(
                                      child: pw.Text(
                                        "نقدا",
                                        style: pw.TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ),
                                ),
                                pw.Directionality(
                                  textDirection: pw.TextDirection.rtl,
                                  child: pw.Expanded(
                                    flex: 3,
                                    child: pw.Center(
                                      child: pw.Text(
                                        "اجمالي المبيعات",
                                        style: pw.TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                            widgets.add(firstrow);
                            final firstpadding = pw.Padding(
                              padding: pw.EdgeInsets.only(top: 10),
                              child: pw.Container(
                                width: double.infinity,
                                height: 2,
                                color: PdfColors.grey,
                              ),
                            );
                            widgets.add(firstpadding);
                            final listview = pw.Padding(
                              padding: const pw.EdgeInsets.only(
                                  right: 15, left: 15, top: 15),
                              child: pw.Container(
                                child: pw.Column(
                                  children: [
                                    pw.Row(
                                      mainAxisAlignment:
                                          pw.MainAxisAlignment.spaceAround,
                                      children: [
                                        pw.Directionality(
                                          textDirection: pw.TextDirection.rtl,
                                          child: pw.Expanded(
                                            flex: 2,
                                            child: pw.Center(
                                              child: pw.Text(
                                                "$discount",
                                                style: pw.TextStyle(
                                                    fontWeight:
                                                        pw.FontWeight.bold,
                                                    fontSize: 14),
                                              ),
                                            ),
                                          ),
                                        ),
                                        pw.Directionality(
                                          textDirection: pw.TextDirection.rtl,
                                          child: pw.Expanded(
                                            flex: 2,
                                            child: pw.Center(
                                              child: pw.Text(
                                                "$rece",
                                                style: pw.TextStyle(
                                                    fontWeight:
                                                        pw.FontWeight.bold,
                                                    fontSize: 14),
                                              ),
                                            ),
                                          ),
                                        ),
                                        pw.Directionality(
                                          textDirection: pw.TextDirection.rtl,
                                          child: pw.Expanded(
                                            flex: 2,
                                            child: pw.Center(
                                              child: pw.Text(
                                                "$cash",
                                                style:
                                                    pw.TextStyle(fontSize: 14),
                                              ),
                                            ),
                                          ),
                                        ),
                                        pw.Directionality(
                                          textDirection: pw.TextDirection.rtl,
                                          child: pw.Expanded(
                                            flex: 3,
                                            child: pw.Center(
                                              child: pw.Text(
                                                "$total",
                                                style: pw.TextStyle(
                                                    fontWeight:
                                                        pw.FontWeight.bold,
                                                    fontSize: 14),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    pw.Padding(
                                      padding:
                                          const pw.EdgeInsets.only(top: 10),
                                      child: pw.Container(
                                        width: double.infinity,
                                        height: 2,
                                        color: PdfColors.grey,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            );
                            widgets.add(listview);

                            final pdf = pw.Document();
                            pdf.addPage(
                              pw.MultiPage(
                                theme: pw.ThemeData.withFont(
                                  base: arabicFont,
                                ),
                                pageFormat: PdfPageFormat.a4,
                                build: (context) =>
                                    widgets, //here goes the widgets list
                              ),
                            );
                            Printing.layoutPdf(
                              onLayout: (PdfPageFormat format) async =>
                                  pdf.save(),
                            );

                            // } else {
                            //   Fluttertoast.showToast(
                            //     msg:
                            //         "فشلت عمليه التنزيل , الرجاء المحاوله فيما بعد",
                            //     toastLength: Toast.LENGTH_SHORT,
                            //     gravity: ToastGravity.BOTTOM,
                            //   );
                            // }
                            // _generatePdf();
                            // ZebraPrinter zebraPrinter =
                            //     await Zebrautility.getPrinterInstance(
                            //         onPrinterFound: onPrinterFound(
                            //             'hoid-connect', '192.168.43.80', true),
                            //         onPrinterDiscoveryDone:
                            //             onPrinterDiscoveryDone,
                            //         onChangePrinterStatus: onChangePrinterStatus,
                            //         onPermissionDenied: onPermissionDenied);
                            //                          // Fluttertoast.showToast(
                            //   msg: "PDF downloaded successfully!",
                            //   toastLength: Toast.LENGTH_SHORT,
                            //   gravity: ToastGravity.BOTTOM,
                            // );
                          },
                          child: Container(
                              height: 40,
                              width: 70,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Main_Color),
                              child: Center(
                                  child: Text(
                                "PDF",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              )))),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(
                  "اجمالي المبيعات",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Container(
                  height: 40,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 15, right: 15),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Container(
                            decoration: BoxDecoration(
                                color: Main_Color,
                                border: Border.all(color: Colors.white)),
                            child: Center(
                              child: Text(
                                "اجمالي المبيعات",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Container(
                            decoration: BoxDecoration(
                                color: Main_Color,
                                border: Border.all(color: Color(0xffD6D3D3))),
                            child: Center(
                              child: Text(
                                "نقدا",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Container(
                            decoration: BoxDecoration(
                                color: Main_Color,
                                border: Border.all(color: Color(0xffD6D3D3))),
                            child: Center(
                              child: Text(
                                "الذمم",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Container(
                            decoration: BoxDecoration(
                                color: Main_Color,
                                border: Border.all(color: Colors.white)),
                            child: Center(
                              child: Text(
                                "الخصم",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              TotalSalesCard(
                total: total,
                rece: rece,
                discount: discount,
                cash: cash,
              ),
            ],
          ),
        ),
      )),
    );
  }

  TextEditingController start_date = TextEditingController();
  TextEditingController end_date = TextEditingController();
  setControllers() {
    var now = DateTime.now();
    var formatterDate = DateFormat('yyyy-MM-dd');
    String actualDate = formatterDate.format(now);
    setState(() {
      end_date.text = actualDate;
    });
  }

  setStart() async {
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
        start_date.text = formattedDate; //set output date to TextField value.
      });
    } else {
      // print("Date is not selected");
    }
  }

  setEnd() async {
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
        end_date.text = formattedDate; //set output date to TextField value.
      });
    } else {
      // print("Date is not selected");
    }
  }

  bool fun = false;

  var total, discount, rece, cash;
  setTotalSales() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');
    int? company_id = prefs.getInt('company_id');
    int? salesman_id = prefs.getInt('salesman_id');
    var now = new DateTime.now();
    var formatter = new DateFormat('yyyy-MM-dd');
    String formattedDate = formatter.format(now);
    // print(formattedDate);
    var headers = {
      'Authorization': 'Bearer $token',
      'ContentType': 'application/json'
    };
    var url =
        'http://app.qasrawi.ps:8800/quds_qasrawi/api/total_sales/${company_id.toString()}/${salesman_id.toString()}/${formattedDate}';

    var response = await http.get(Uri.parse(url), headers: headers);
    var res = jsonDecode(response.body);
    setState(() {
      total = res["total"] ?? 0;
      rece = res["rece"] ?? 0;
      discount = res["discount"] ?? 0;
      cash = res["cash"] ?? 0;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setTotalSales();
  }
}
