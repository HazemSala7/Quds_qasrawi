import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quds_yaghmour/Screens/kashf_hesab/kashf_card/kashf_card.dart';
import 'package:quds_yaghmour/Services/AppBar/appbar_back.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../Server/server.dart';
import '../../Services/Drawer/drawer.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class KashfHesab extends StatefulWidget {
  final customer_id;
  final name;
  const KashfHesab({Key? key, this.customer_id, this.name}) : super(key: key);

  @override
  State<KashfHesab> createState() => _KashfHesabState();
}

class _KashfHesabState extends State<KashfHesab> {
  @override
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();

  final customersBalances = [];

  getCustomerBalance(int index) {
    double sum = 0.0;
    for (var i = 0; i < index + 1; i++) {
      sum += double.parse(customersBalances[i]);
    }
    return sum;
  }

  Future<Uint8List> buildPdf() async {
    // Create the Pdf document
    final pw.Document doc = pw.Document();
    var arabicFont =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Hacen_Tunisia.ttf"));
    // Add one page with centered text "Hello World"
    doc.addPage(
      pw.Page(
        theme: pw.ThemeData.withFont(
          base: arabicFont,
        ),
        // pageFormat: format,
        build: (pw.Context context) {
          return pw.Column(children: [
            pw.Padding(
              padding: pw.EdgeInsets.only(right: 15, left: 15, top: 40),
              child: pw.Container(
                child: pw.Column(
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                      children: [
                        pw.Directionality(
                          textDirection: pw.TextDirection.rtl,
                          child: pw.Expanded(
                            flex: 1,
                            child: pw.Center(
                              child: pw.Text(
                                "الرصيد",
                                style: pw.TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                        ),
                        pw.Directionality(
                          textDirection: pw.TextDirection.rtl,
                          child: pw.Expanded(
                            flex: 1,
                            child: pw.Center(
                              child: pw.Text(
                                "منه",
                                style: pw.TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                        ),
                        pw.Directionality(
                          textDirection: pw.TextDirection.rtl,
                          child: pw.Expanded(
                            flex: 1,
                            child: pw.Center(
                              child: pw.Text(
                                "له",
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
                                "البيان",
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
                                "التاريخ",
                                style: pw.TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                        ),
                        pw.Directionality(
                          textDirection: pw.TextDirection.rtl,
                          child: pw.Expanded(
                            flex: 1,
                            child: pw.Center(
                              child: pw.Text(
                                "رقم السند",
                                style: pw.TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    pw.Padding(
                      padding: pw.EdgeInsets.only(top: 10),
                      child: pw.Container(
                        width: double.infinity,
                        height: 2,
                        color: PdfColors.grey,
                      ),
                    ),
                    pw.ListView.builder(
                      itemCount: listPDF.length,
                      itemBuilder: (context, index) {
                        customersBalances.clear();
                        for (var customer in listPDF) {
                          customersBalances.add(customer['money_amount']);
                        }
                        return pw.Padding(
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
                                        flex: 1,
                                        child: pw.Center(
                                          child: pw.Text(
                                            "${getCustomerBalance(index)}",
                                            style: pw.TextStyle(
                                                fontWeight: pw.FontWeight.bold,
                                                fontSize: 14),
                                          ),
                                        ),
                                      ),
                                    ),
                                    pw.Directionality(
                                      textDirection: pw.TextDirection.rtl,
                                      child: pw.Expanded(
                                        flex: 1,
                                        child: pw.Center(
                                          child: pw.Text(
                                            "${double.parse(listPDF[index]['money_amount']) > 0 ? listPDF[index]['money_amount'] : "0"}",
                                            style: pw.TextStyle(
                                                fontWeight: pw.FontWeight.bold,
                                                fontSize: 14),
                                          ),
                                        ),
                                      ),
                                    ),
                                    pw.Directionality(
                                      textDirection: pw.TextDirection.rtl,
                                      child: pw.Expanded(
                                        flex: 1,
                                        child: pw.Center(
                                          child: pw.Text(
                                            "${double.parse(listPDF[index]['money_amount']) < 0 ? double.parse(listPDF[index]['money_amount']) * -1 : "0"}",
                                            style: pw.TextStyle(
                                                fontWeight: pw.FontWeight.bold,
                                                fontSize: 14),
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
                                            "SDFSD",
                                            style: pw.TextStyle(
                                                fontWeight: pw.FontWeight.bold,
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
                                            "${listPDF[index]['action_date'] ?? ""}",
                                            style: pw.TextStyle(
                                                fontWeight: pw.FontWeight.bold,
                                                fontSize: 14),
                                          ),
                                        ),
                                      ),
                                    ),
                                    pw.Directionality(
                                      textDirection: pw.TextDirection.rtl,
                                      child: pw.Expanded(
                                        flex: 1,
                                        child: pw.Center(
                                          child: pw.Text(
                                            "${listPDF[index]['action_id'] ?? "-"}",
                                            style: pw.TextStyle(
                                                fontWeight: pw.FontWeight.bold,
                                                fontSize: 14),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                pw.Padding(
                                  padding: const pw.EdgeInsets.only(top: 10),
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
                      },
                    ),
                  ],
                ),
              ),
            ),
          ]);
        },
      ),
    );

    // Build and return the final Pdf file data
    return await doc.save();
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20, top: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    InkWell(
                        onTap: () async {
                          var arabicFont = pw.Font.ttf(await rootBundle
                              .load("assets/fonts/Hacen_Tunisia.ttf"));
                          List<pw.Widget> widgets = [];
                          final title = pw.Column(
                            children: [
                              pw.Center(
                                child: pw.Directionality(
                                  textDirection: pw.TextDirection.rtl,
                                  child: pw.Text(
                                    "كشف حساب",
                                    style: pw.TextStyle(fontSize: 20),
                                  ),
                                ),
                              ),
                              pw.Row(
                                mainAxisAlignment: pw.MainAxisAlignment.end,
                                children: [
                                  pw.Directionality(
                                      textDirection: pw.TextDirection.rtl,
                                      child: pw.Text(widget.name.toString())),
                                  pw.Directionality(
                                      textDirection: pw.TextDirection.rtl,
                                      child: pw.Text("السيد : ")),
                                ],
                              ),
                              pw.SizedBox(
                                height: 20,
                              ),
                            ],
                          );
                          widgets.add(title);
                          final firstrow = pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                            children: [
                              pw.Directionality(
                                textDirection: pw.TextDirection.rtl,
                                child: pw.Expanded(
                                  flex: 1,
                                  child: pw.Center(
                                    child: pw.Text(
                                      "رقم السند",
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
                                      "التاريخ",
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
                                      "البيان",
                                      style: pw.TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ),
                              ),
                              pw.Directionality(
                                textDirection: pw.TextDirection.rtl,
                                child: pw.Expanded(
                                  flex: 1,
                                  child: pw.Center(
                                    child: pw.Text(
                                      "له",
                                      style: pw.TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ),
                              ),
                              pw.Directionality(
                                textDirection: pw.TextDirection.rtl,
                                child: pw.Expanded(
                                  flex: 1,
                                  child: pw.Center(
                                    child: pw.Text(
                                      "منه",
                                      style: pw.TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ),
                              ),
                              pw.Directionality(
                                textDirection: pw.TextDirection.rtl,
                                child: pw.Expanded(
                                  flex: 1,
                                  child: pw.Center(
                                    child: pw.Text(
                                      "الرصيد",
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
                          final listview = pw.ListView.builder(
                            itemCount: listPDF.length,
                            itemBuilder: (context, index) {
                              customersBalances.clear();
                              for (var customer in listPDF) {
                                customersBalances.add(customer['money_amount']);
                              }
                              return pw.Padding(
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
                                              flex: 1,
                                              child: pw.Center(
                                                child: pw.Text(
                                                  "${listPDF[index]['action_id'] ?? "-"}",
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
                                                  "${listPDF[index]['action_date'] ?? ""}",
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
                                              flex: 3,
                                              child: pw.Center(
                                                child: pw.Text(
                                                  "${listPDF[index]['action_type'] ?? ""}",
                                                  style: pw.TextStyle(
                                                      fontSize: 14),
                                                ),
                                              ),
                                            ),
                                          ),
                                          pw.Directionality(
                                            textDirection: pw.TextDirection.rtl,
                                            child: pw.Expanded(
                                              flex: 1,
                                              child: pw.Center(
                                                child: pw.Text(
                                                  "${double.parse(listPDF[index]['money_amount']) < 0 ? double.parse(listPDF[index]['money_amount']) * -1 : "0"}",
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
                                              flex: 1,
                                              child: pw.Center(
                                                child: pw.Text(
                                                  "${double.parse(listPDF[index]['money_amount']) > 0 ? listPDF[index]['money_amount'] : "0"}",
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
                                              flex: 1,
                                              child: pw.Center(
                                                child: pw.Text(
                                                  "${getCustomerBalance(index)}",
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
                            },
                          );
                          widgets.add(listview);
                          final totals = pw.Column(
                            children: [
                              pw.SizedBox(
                                height: 20,
                              ),
                              pw.Row(
                                mainAxisAlignment: pw.MainAxisAlignment.end,
                                children: [
                                  pw.Directionality(
                                      textDirection: pw.TextDirection.rtl,
                                      child: pw.Text(total_mnh.toString(),
                                          style: pw.TextStyle(fontSize: 18))),
                                  pw.Directionality(
                                      textDirection: pw.TextDirection.rtl,
                                      child: pw.Text("الرصيد المدين : ",
                                          style: pw.TextStyle(fontSize: 18))),
                                ],
                              ),
                              pw.Row(
                                mainAxisAlignment: pw.MainAxisAlignment.end,
                                children: [
                                  pw.Directionality(
                                      textDirection: pw.TextDirection.rtl,
                                      child: pw.Text(total_lah.toString(),
                                          style: pw.TextStyle(fontSize: 18))),
                                  pw.Directionality(
                                      textDirection: pw.TextDirection.rtl,
                                      child: pw.Text("الرصيد الدائن : ",
                                          style: pw.TextStyle(fontSize: 18))),
                                ],
                              ),
                              pw.Row(
                                mainAxisAlignment: pw.MainAxisAlignment.end,
                                children: [
                                  pw.Directionality(
                                      textDirection: pw.TextDirection.rtl,
                                      child: pw.Text("${total_mnh - total_lah}",
                                          style: pw.TextStyle(fontSize: 18))),
                                  pw.Directionality(
                                      textDirection: pw.TextDirection.rtl,
                                      child: pw.Text("المجموع النهائي : ",
                                          style: pw.TextStyle(fontSize: 18))),
                                ],
                              ),
                            ],
                          );
                          widgets.add(totals);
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

                          // Printing.layoutPdf(
                          //   onLayout: (_) {
                          //     return buildPdf();
                          //   },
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
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(
                  "كشف حساب",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Container(
                  height: 40,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      right: 10,
                      left: 10,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Container(
                            decoration: BoxDecoration(
                                color: Main_Color,
                                border: Border.all(color: Color(0xffD6D3D3))),
                            child: Center(
                              child: Text(
                                "الرصيد",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Container(
                            decoration: BoxDecoration(
                                color: Main_Color,
                                border: Border.all(color: Color(0xffD6D3D3))),
                            child: Center(
                              child: Text(
                                "منه",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Container(
                            decoration: BoxDecoration(
                                color: Main_Color,
                                border: Border.all(color: Color(0xffD6D3D3))),
                            child: Center(
                              child: Text(
                                "له",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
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
                                "البيان",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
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
                                "التاريخ",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Container(
                            decoration: BoxDecoration(
                                color: Main_Color,
                                border: Border.all(color: Color(0xffD6D3D3))),
                            child: Center(
                              child: Text(
                                "رقم السند",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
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
              FutureBuilder(
                future: getCustomers(),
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
                      var Customers = snapshot.data["statments"];
                      customersBalances.clear();
                      for (var customer in Customers) {
                        customersBalances.add(customer['money_amount']);
                      }

                      return ListView.builder(
                        itemCount: Customers.length,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return KashfCard(
                            action_id: Customers[index]['action_id'] ?? "-",
                            balance: getCustomerBalance(index),
                            bayan: Customers[index]['action_type'] ?? "",
                            mnh:
                                double.parse(Customers[index]['money_amount']) >
                                        0
                                    ? Customers[index]['money_amount']
                                    : "0",
                            lah:
                                double.parse(Customers[index]['money_amount']) <
                                        0
                                    ? double.parse(
                                            Customers[index]['money_amount']) *
                                        -1
                                    : "0",
                            date: Customers[index]['action_date'] ?? "",
                          );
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

  getCustomers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');
    int? company_id = prefs.getInt('company_id');

    var headers = {
      'Authorization': 'Bearer $token',
      'ContentType': 'application/json'
    };

    var url =
        'http://app.qasrawi.ps:8800/quds_qasrawi/api/statments/${company_id.toString()}/${widget.customer_id.toString()}';

    var response = await http.get(Uri.parse(url), headers: headers);
    var res = jsonDecode(response.body);
    return res;
  }

  var listPDF = [];
  List array_mnh = [];
  double total_mnh = 0.0;

  List array_lah = [];
  double total_lah = 0.0;
  getCustome1rs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');
    int? company_id = prefs.getInt('company_id');

    var headers = {
      'Authorization': 'Bearer $token',
      'ContentType': 'application/json'
    };

    var url =
        'http://app.qasrawi.ps:8800/quds_qasrawi/api/statments/${company_id.toString()}/${widget.customer_id.toString()}';

    var response = await http.get(Uri.parse(url), headers: headers);
    var res = jsonDecode(response.body)["statments"];
    setState(() {
      listPDF = res;
    });

    for (int i = 0; i < listPDF.length; i++) {
      if (double.parse(listPDF[i]['money_amount']) > 0) {
        var money = listPDF[i]['money_amount'];
        setState(() {
          array_mnh.add(money);
        });
      } else {
        var money = double.parse(listPDF[i]['money_amount']) * -1;
        setState(() {
          array_lah.add(money);
        });
      }
    }
    for (int i = 0; i < array_mnh.length; i++) {
      setState(() {
        total_mnh = total_mnh + double.parse(array_mnh[i].toString());
      });
    }
    for (int i = 0; i < array_lah.length; i++) {
      setState(() {
        total_lah = total_lah + double.parse(array_lah[i].toString());
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getCustome1rs();
  }
}
