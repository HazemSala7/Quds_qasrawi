import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:quds_yaghmour/Screens/catches/catch_card/catch_card.dart';
import 'package:quds_yaghmour/Screens/rest_products/rest_card/rest_card.dart';
import 'package:quds_yaghmour/Screens/total_receivables/total_card/total_card.dart';
import 'package:quds_yaghmour/Services/AppBar/appbar_back.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:pdf/pdf.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../Server/server.dart';
import '../../Services/Drawer/drawer.dart';

class RestProducts extends StatefulWidget {
  const RestProducts({Key? key}) : super(key: key);

  @override
  State<RestProducts> createState() => _RestProductsState();
}

class _RestProductsState extends State<RestProducts> {
  @override
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();
  Widget build(BuildContext context) {
    return Container(
      color: Main_Color,
      child: SafeArea(
          child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Scaffold(
            key: _scaffoldState,
            drawer: DrawerMain(),
            appBar: PreferredSize(
                child: AppBarBack(
                  title: "البضاعة المتبقية",
                ),
                preferredSize: Size.fromHeight(50)),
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
                                        "البضاعه المتبقيه",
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
                                      flex: 3,
                                      child: pw.Center(
                                        child: pw.Text(
                                          "الكميه المتبقيه",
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
                                          "الكميه المباعه",
                                          style: pw.TextStyle(fontSize: 14),
                                        ),
                                      ),
                                    ),
                                  ),
                                  pw.Directionality(
                                    textDirection: pw.TextDirection.rtl,
                                    child: pw.Expanded(
                                      child: pw.Center(
                                        child: pw.Text(
                                          "أسم الصنف",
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
                                          "#الصنف",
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
                                itemCount: RestProductArray.length,
                                itemBuilder: (context, index) {
                                  return pw.Padding(
                                    padding: const pw.EdgeInsets.only(
                                        right: 15, left: 15, top: 15),
                                    child: pw.Container(
                                      child: pw.Column(
                                        children: [
                                          pw.Row(
                                            mainAxisAlignment: pw
                                                .MainAxisAlignment.spaceAround,
                                            children: [
                                              pw.Directionality(
                                                textDirection:
                                                    pw.TextDirection.rtl,
                                                child: pw.Expanded(
                                                  flex: 3,
                                                  child: pw.Center(
                                                    child: pw.Text(
                                                      "${RestProductArray[index]['sold_quantity'] ?? ""}",
                                                      style: pw.TextStyle(
                                                          fontWeight: pw
                                                              .FontWeight.bold,
                                                          fontSize: 14),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              pw.Directionality(
                                                textDirection:
                                                    pw.TextDirection.rtl,
                                                child: pw.Expanded(
                                                  flex: 3,
                                                  child: pw.Center(
                                                    child: pw.Text(
                                                      "${RestProductArray[index]['rest_quantity'] ?? 0}",
                                                      style: pw.TextStyle(
                                                          fontSize: 12),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              pw.Directionality(
                                                textDirection:
                                                    pw.TextDirection.rtl,
                                                child: pw.Expanded(
                                                  child: pw.Container(
                                                    width: 100,
                                                    child: pw.Text(
                                                      "${RestProductArray[index]['p_name'] ?? ""}",
                                                      style: pw.TextStyle(
                                                          fontSize: 14),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              pw.Directionality(
                                                textDirection:
                                                    pw.TextDirection.rtl,
                                                child: pw.Expanded(
                                                  flex: 1,
                                                  child: pw.Center(
                                                    child: pw.Text(
                                                      "${RestProductArray[index]['id'] ?? 1}",
                                                      style: pw.TextStyle(
                                                          fontWeight: pw
                                                              .FontWeight.bold,
                                                          fontSize: 14),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          pw.Padding(
                                            padding: const pw.EdgeInsets.only(
                                                top: 10),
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
                    padding: const EdgeInsets.only(top: 40),
                    child: Container(
                      height: 40,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 15, right: 15),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Container(
                                decoration: BoxDecoration(
                                    color: Main_Color,
                                    border: Border.all(color: Colors.white)),
                                child: Center(
                                  child: Text(
                                    "#الصنف",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Container(
                                decoration: BoxDecoration(
                                    color: Main_Color,
                                    border:
                                        Border.all(color: Color(0xffD6D3D3))),
                                child: Center(
                                  child: Text(
                                    "أسم الصنف",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Container(
                                decoration: BoxDecoration(
                                    color: Main_Color,
                                    border:
                                        Border.all(color: Color(0xffD6D3D3))),
                                child: Center(
                                  child: Text(
                                    "الكميه المتبقيه",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Container(
                                decoration: BoxDecoration(
                                    color: Main_Color,
                                    border: Border.all(color: Colors.white)),
                                child: Center(
                                  child: Text(
                                    "الكميه المباعه",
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
                  loading
                      ? Container(
                          width: double.infinity,
                          height: MediaQuery.of(context).size.height,
                          child: Center(
                            child: SpinKitPulse(
                              color: Main_Color,
                              size: 60,
                            ),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.only(bottom: 80),
                          child: ListView.builder(
                            itemCount: RestProductArray.length,
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              return RestCard(
                                id: RestProductArray[index]['id'] ?? 1,
                                name: RestProductArray[index]['p_name'] ?? "",
                                rest_qty: RestProductArray[index]
                                        ['rest_quantity'] ??
                                    0,
                                sold_qty: RestProductArray[index]
                                        ['sold_quantity'] ??
                                    "",
                              );
                            },
                          ),
                        ),
                ],
              ),
            ),
          ),
          Container(
            height: 50,
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.white),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Material(
                    child: Text(
                      "مجموع الكميات المتبقيه : ${sumRestQuantity.toString()}",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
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

  @override
  void initState() {
    super.initState();
    setControllers();
    setRestProducts();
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
  TextEditingController searchController = TextEditingController();

  List RestProductArray = [];
  bool loading = true;
  int sumRestQuantity = 0;
  setRestProducts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');
    int? company_id = prefs.getInt('company_id');
    int? salesman_id = prefs.getInt('salesman_id');
    var headers = {
      'Authorization': 'Bearer $token',
      'ContentType': 'application/json'
    };
    var url =
        'http://yaghm.com/admin/api/rest_products/${company_id.toString()}/${salesman_id.toString()}';
    var response = await http.get(Uri.parse(url), headers: headers);
    var res = jsonDecode(response.body)["products"];
    for (int i = 0; i < res.length; i++) {
      if (res[i]["rest_quantity"] == 0) {
        print("object");
      } else {
        RestProductArray.add(res[i]);
        sumRestQuantity +=
            double.parse(res[i]['rest_quantity'].toString()).toInt();
      }
    }
    loading = false;
    setState(() {});
  }
}
