import 'package:flutter/material.dart';
import 'package:quds_yaghmour/Services/AppBar/appbar_back.dart';
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../LocalDB/Models/CartModel.dart';
import '../../LocalDB/Provider/CartProvider.dart';
import '../../Server/server.dart';
import '../../Services/Drawer/drawer.dart';
import 'package:provider/provider.dart';

class AddProduct extends StatefulWidget {
  final id, name, qty, customer_id, desc;
  var price;
  AddProduct({
    Key? key,
    this.id,
    this.name,
    this.desc,
    this.customer_id,
    this.qty,
    required this.price,
  }) : super(key: key);

  @override
  State<AddProduct> createState() => _AddProductState();
}

class _AddProductState extends State<AddProduct> {
  @override
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();
  TextEditingController nameController = TextEditingController();
  TextEditingController invoiceID = TextEditingController();
  TextEditingController qty = TextEditingController();
  TextEditingController qtyController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController bonus1Controller = TextEditingController();
  TextEditingController bonus2Controller = TextEditingController();
  TextEditingController descController = TextEditingController();
  TextEditingController notesController = TextEditingController();
  TextEditingController discountContrller = TextEditingController();
  TextEditingController totalController = TextEditingController();
  var STORE;

  setContrllers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? store_id_order = prefs.getString('store_id');
    STORE = store_id_order ?? "";

    nameController.text = widget.name;
    descController.text = widget.desc;
    priceController.text = widget.price.toString();
    qtyController.text = widget.qty.toString();
    discountContrller.text = "0";
    qty.text = "1";
    var init_total = double.parse(qty.text) *
        double.parse(priceController.text) *
        (1 - (double.parse(discountContrller.text) / 100));
    totalController.text = init_total.toString();
  }

  CartProvider? cartProvider;

  @override
  void initState() {
    super.initState();
    cartProvider = Provider.of<CartProvider>(context, listen: false);
    setContrllers();
    setPrice();
  }

  var basic_price;
  var price4;
  var price3;
  var price20;

  setPrice() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? price_code = prefs.getString('price_code');

    var url =
        'http://app.qasrawi.ps:8800/quds_qasrawi/api/get_price_by_product_id/$price_code/${widget.id}';

    var response = await http.get(Uri.parse(url));
    var res = jsonDecode(response.body);
    setState(() {
      basic_price = res["basic_price"];
      price4 = res["price4"];
      price3 = res["price3"];
      price20 = res["price20"];
    });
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
                      "اضافة صنف",
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                  ),
                  // Padding(
                  //   padding:
                  //       const EdgeInsets.only(top: 20, right: 15, left: 15),
                  //   child: Row(
                  //     mainAxisAlignment: MainAxisAlignment.start,
                  //     children: [
                  //       Text(
                  //         "رقم الفاتوره",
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
                  //       controller: invoiceID,
                  //       obscureText: false,
                  //       decoration: InputDecoration(
                  //         focusedBorder: OutlineInputBorder(
                  //           borderSide: BorderSide(
                  //               color: Color(0xff34568B), width: 2.0),
                  //         ),
                  //         enabledBorder: OutlineInputBorder(
                  //           borderSide: BorderSide(
                  //               width: 2.0, color: Color(0xffD6D3D3)),
                  //         ),
                  //         hintText: "رقم الفاتوره",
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
                          "أسم المنتج",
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
                          hintText: "أسم الصنف",
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          flex: 1,
                          child: Text(
                            "الكمية",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Visibility(
                          visible: false,
                          child: SizedBox(
                            width: 15,
                          ),
                        ),
                        Visibility(
                          visible: false,
                          child: Expanded(
                            flex: 1,
                            child: Text(
                              "الكمية الموجوده",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Container(
                            height: 50,
                            child: TextField(
                              keyboardType: TextInputType.numberWithOptions(
                                  signed: true, decimal: true),
                              controller: qty,
                              onChanged: (hazem) {
                                setState(() {
                                  var init_total = double.parse(qty.text) *
                                      double.parse(priceController.text) *
                                      (1 -
                                          (double.parse(
                                                  discountContrller.text) /
                                              100));
                                  totalController.text = init_total.toString();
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
                                hintText: "الكمية",
                              ),
                            ),
                          ),
                        ),
                        Visibility(
                          visible: false,
                          child: SizedBox(
                            width: 15,
                          ),
                        ),
                        Visibility(
                          visible: false,
                          child: Expanded(
                            flex: 1,
                            child: Container(
                              height: 50,
                              child: TextField(
                                keyboardType: TextInputType.numberWithOptions(
                                    signed: true, decimal: true),
                                readOnly: true,
                                controller: qtyController,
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
                                  hintText: "الكمية الموجوده",
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Visibility(
                    visible: ponus1 == false && ponus2 == false ? false : true,
                    child: Padding(
                      padding:
                          const EdgeInsets.only(top: 20, right: 15, left: 15),
                      child: Row(
                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Visibility(
                            visible: ponus1,
                            child: Expanded(
                              flex: 1,
                              child: Text(
                                "بونص 1",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 15,
                          ),
                          Visibility(
                            visible: ponus2,
                            child: Expanded(
                              flex: 1,
                              child: Text(
                                "بونص 2",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Row(
                      children: [
                        Visibility(
                          visible: ponus1,
                          child: Expanded(
                            flex: 1,
                            child: Container(
                              height: 50,
                              width: double.infinity,
                              child: TextField(
                                keyboardType: TextInputType.numberWithOptions(
                                    signed: true, decimal: true),
                                controller: bonus1Controller,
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
                                  hintText: "بونص 1",
                                ),
                              ),
                            ),
                          ),
                        ),
                        Visibility(
                          visible: ponus2,
                          child: SizedBox(
                            width: 15,
                          ),
                        ),
                        Visibility(
                          visible: ponus2,
                          child: Expanded(
                            flex: 1,
                            child: Container(
                              height: 50,
                              width: double.infinity,
                              child: TextField(
                                keyboardType: TextInputType.numberWithOptions(
                                    signed: true, decimal: true),
                                controller: bonus2Controller,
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
                                  hintText: "بونص 2",
                                ),
                              ),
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
                          "وصف المنتج",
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
                        controller: descController,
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
                          hintText: "وصف المنتج",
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
                          "سعر المنتج",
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
                        onChanged: (_) async {
                          // if (STORE.toString() == "30" ||
                          //     STORE.toString() == "31" ||
                          //     STORE.toString() == "33" ||
                          //     STORE.toString() == "79" ||
                          //     STORE.toString() == "83" ||
                          //     STORE.toString() == "88") {
                          //   if (double.parse(priceController.text) <
                          //       double.parse(price20.toString())) {
                          //     priceController.text = price20.toString();
                          //   } else if (double.parse(priceController.text) >
                          //       double.parse(price3.toString())) {
                          //     priceController.text = price3.toString();
                          //   }
                          // } else {
                          //   if (double.parse(priceController.text) <
                          //       double.parse(price4.toString())) {
                          //     priceController.text = price4.toString();
                          //   }
                          // }

                          // setState(() {});
                          setState(() {
                            var init_total = double.parse(qty.text) *
                                double.parse(priceController.text) *
                                (1 -
                                    (double.parse(discountContrller.text) /
                                        100));
                            totalController.text = init_total.toString();
                          });
                        },
                        keyboardType: TextInputType.numberWithOptions(
                            signed: true, decimal: true),
                        controller: priceController,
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
                          hintText: "السعر",
                        ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: discount,
                    child: Padding(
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
                  ),
                  Visibility(
                    visible: discount,
                    child: Padding(
                      padding:
                          const EdgeInsets.only(right: 15, left: 15, top: 5),
                      child: Container(
                        height: 50,
                        width: double.infinity,
                        child: TextField(
                          keyboardType: TextInputType.numberWithOptions(
                              signed: true, decimal: true),
                          onChanged: (hazem) {
                            setState(() {
                              var init_total = double.parse(qty.text) *
                                  double.parse(priceController.text) *
                                  (1 -
                                      (double.parse(discountContrller.text) /
                                          100));
                              totalController.text = init_total.toString();
                            });
                          },
                          controller: discountContrller,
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
                            hintText: "الخصم",
                          ),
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
                          "المجموع",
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
                        controller: totalController,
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
                          hintText: "المجموع",
                        ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: notes,
                    child: Padding(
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
                  ),
                  Visibility(
                    visible: notes,
                    child: Padding(
                      padding:
                          const EdgeInsets.only(right: 15, left: 15, top: 5),
                      child: Container(
                        height: 100,
                        width: double.infinity,
                        child: TextField(
                          controller: notesController,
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
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                        right: 25, left: 25, top: 35, bottom: 30),
                    child: MaterialButton(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10))),
                      height: 50,
                      minWidth: double.infinity,
                      color: Color(0xff34568B),
                      textColor: Colors.white,
                      child: Text(
                        "اضافة صنف",
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      onPressed: isButtonDisabled
                          ? null
                          : () {
                              if (int.parse(qty.text) >
                                  int.parse(qtyController.text)) {
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      content: Text(
                                          'الكميه المطلوبه اكبر من الكميه الموجوده , هل تريد الاستمرار ؟ '),
                                      actions: <Widget>[
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceAround,
                                          children: [
                                            InkWell(
                                              onTap: () {
                                                Navigator.pop(context);
                                                send();
                                              },
                                              child: Container(
                                                width: 100,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                    color: Main_Color,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10)),
                                                child: Center(
                                                  child: Text(
                                                    "نعم",
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.white),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () {
                                                Navigator.pop(context);
                                              },
                                              child: Container(
                                                width: 100,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                    color: Main_Color,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10)),
                                                child: Center(
                                                  child: Text(
                                                    "لا",
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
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
                              } else {
                                send();
                              }
                              setState(() {
                                isButtonDisabled =
                                    true; // Disable the button after being pressed
                              });
                              _disableButtonForDuration(Duration(seconds: 3));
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

  void _disableButtonForDuration(Duration duration) {
    setState(() {
      isButtonDisabled = true;
    });

    Future.delayed(duration, () {
      setState(() {
        isButtonDisabled = false;
      });
    });
  }

  bool isButtonDisabled = false;

  send() async {
    if (int.parse(qtyController.text) > 0 &&
        double.parse(priceController.text.toString()) == 0.0) {
      // Navigator.of(context, rootNavigator: true).pop();
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            content: Text(
              'الكمية أكبر من 1 و السعر يساوي صفر , لا يمكن',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: <Widget>[
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: 100,
                  height: 40,
                  decoration: BoxDecoration(
                      color: Main_Color,
                      borderRadius: BorderRadius.circular(10)),
                  child: Center(
                    child: Text(
                      "حسنا",
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    } else if (nameController.text == '' || qtyController.text == '') {
      // Navigator.of(context, rootNavigator: true).pop();
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            content: Text('الرجاء تعبئه جميع الفراغات'),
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
      final newItem = CartItem(
        productId: widget.id,
        quantityexists: int.parse(widget.qty.toString()),
        name: widget.name,
        price: double.parse(priceController.text),
        quantity: int.parse(qty.text),
        ponus1: int.parse(
            bonus1Controller.text == "" ? "0" : bonus1Controller.text),
      );
      cartProvider!.addToCart(newItem);
      Fluttertoast.showToast(msg: "تم اضافه هذا المنتج الى الفاتوره بنجاح");
      Navigator.pop(context);
    }
  }
}
