import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:quds_yaghmour/Screens/show_order/order_card/order_card.dart';
import 'package:quds_yaghmour/Server/server.dart';
import 'package:quds_yaghmour/Services/AppBar/appbar_back.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../LocalDB/Models/CartModel.dart';
import '../../LocalDB/Provider/CartProvider.dart';
import '../../Services/Drawer/drawer.dart';
import '../add_order/add_order.dart';

class ShowOrder extends StatefulWidget {
  const ShowOrder({Key? key, this.id, this.name}) : super(key: key);

  final id, name;

  @override
  State<ShowOrder> createState() => _ShowOrderState();
}

class _ShowOrderState extends State<ShowOrder> {
  @override
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();
  String type = "";
  setControllers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? _type = prefs.getString('type') ?? "";
    setState(() {
      type = _type;
    });
  }

  @override
  void initState() {
    setControllers();
    super.initState();
  }

  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    return Container(
      color: Main_Color,
      child: SafeArea(
          child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Scaffold(
            key: _scaffoldState,
            drawer: DrawerMain(),
            appBar: PreferredSize(
                child: AppBarBack(
                  title: "عرض الطلبية",
                ),
                preferredSize: Size.fromHeight(50)),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                        right: 15, left: 15, top: 15, bottom: 15),
                    child: Row(
                      children: [
                        Text(
                          "أسم الزبون : ",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Text(
                          widget.name,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: Main_Color),
                        ),
                      ],
                    ),
                  ),
                  Consumer<CartProvider>(
                    builder: (context, cartProvider, _) {
                      List<CartItem> cartItems = cartProvider.cartItems;

                      return ListView.builder(
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: cartItems.length,
                        itemBuilder: (context, index) {
                          CartItem item = cartItems[index];

                          double total = 0.0;
                          if (item.discount == 0.0) {
                            total = item.price * item.quantity;
                          } else {
                            total = double.parse(item.quantity.toString()) *
                                double.parse(item.price.toString()) *
                                (1 -
                                    (double.parse(item.discount.toString()) /
                                        100));
                          }

                          return OrderCard(
                            ponus_one: item.ponus1,
                            color: item.color,
                            editProduct: () {
                              _editCartItem(cartProvider, item);
                            },
                            notes: item.notes,
                            product_id: item.productId,
                            id: 2,
                            ItemCart: item,
                            invoice_id: 0,
                            ponus_two: item.ponus2,
                            discount: item.discount,
                            total: total,
                            price: item.price,
                            name: item.name,
                            qty: item.quantity,
                            removeProduct: () {
                              cartProvider.removeFromCart(item);
                              setState(() {});
                            },
                            image: item.image,
                          );
                        },
                      );
                    },
                  ),
                  SizedBox(
                    height: 100,
                  )
                ],
              ),
            ),
          ),
          BottomContainer(
              total: calculateTotal(cartProvider.cartItems),
              fatora_id: "0",
              cartItems: cartProvider.cartItems),
        ],
      )),
    );
  }

  double calculateTotal(List<CartItem> cartItems) {
    double total = 0;
    for (CartItem item in cartItems) {
      double subTotal = 0.0;
      if (item.discount == 0.0) {
        subTotal = item.price * item.quantity;
      } else {
        subTotal = double.parse(item.quantity.toString()) *
            double.parse(item.price.toString()) *
            (1 - (double.parse(item.discount.toString()) / 100));
      }
      total += subTotal;
    }
    return total;
  }

  double calculateTotalQuantityExist(List<CartItem> cartItems) {
    double total = 0;
    for (CartItem item in cartItems) {
      total += double.parse(item.quantityexists.toString());
    }

    return total;
  }

  Widget BottomContainer(
      {var total, var fatora_id, List<CartItem>? cartItems}) {
    return Container(
      height: 50,
      width: double.infinity,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.only(left: 10, right: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  "المجموع : ",
                  style: GoogleFonts.cairo(
                      fontSize: 17,
                      color: Colors.black,
                      decoration: TextDecoration.none),
                ),
                Text(
                  "₪${total % 1 == 0 ? total.toStringAsFixed(0) : total.toStringAsFixed(2)}",
                  style: GoogleFonts.cairo(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Main_Color,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
            Card(
              child: InkWell(
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => AddOrder(
                                total:
                                    "${total % 1 == 0 ? total.toStringAsFixed(0) : total.toStringAsFixed(2)}",
                                id: widget.id,
                                fatora_id: fatora_id,
                                customer_name: widget.name,
                              )));
                },
                child: Container(
                  width: 120,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(colors: [
                      Color.fromRGBO(83, 89, 219, 1),
                      Color.fromRGBO(32, 39, 160, 0.6),
                    ]),
                  ),
                  child: Center(
                    child: Text(
                      type.toString() == "quds"
                          ? "حفظ الطلبية"
                          : "حفظ الفاتورة",
                      style: GoogleFonts.cairo(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.white,
                          decoration: TextDecoration.none),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  _editCartItem(
    CartProvider cartProvider,
    CartItem item,
  ) {
    // Check if there is an ongoing navigation or dialog operation
    // if (Navigator.of(context).canPop()) {
    //   return;
    // }
    final TextEditingController nameController =
        TextEditingController(text: item.name);
    final TextEditingController colorController =
        TextEditingController(text: item.color);
    final TextEditingController priceController =
        TextEditingController(text: item.price.toString());
    final TextEditingController ponus1Controller =
        TextEditingController(text: item.ponus1.toString());
    final TextEditingController ponus2Controller =
        TextEditingController(text: item.ponus2.toString());
    final TextEditingController discontController =
        TextEditingController(text: item.discount.toString());
    final TextEditingController qtyController =
        TextEditingController(text: item.quantity.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('تعديل بيانات المنتج'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'أسم المنتج'),
              ),
              TextField(
                controller: priceController,
                decoration: InputDecoration(labelText: 'سعر المنتج'),
                keyboardType: TextInputType.number,
              ),
              Visibility(
                visible: ponus1,
                child: TextField(
                  controller: ponus1Controller,
                  decoration: InputDecoration(labelText: 'بونص 1'),
                  keyboardType: TextInputType.number,
                ),
              ),
              Visibility(
                visible: ponus2,
                child: TextField(
                  controller: ponus2Controller,
                  decoration: InputDecoration(labelText: 'بونص 2'),
                  keyboardType: TextInputType.number,
                ),
              ),
              Visibility(
                visible: discountSetting,
                child: TextField(
                  controller: discontController,
                  decoration: InputDecoration(labelText: 'الخصم'),
                  keyboardType: TextInputType.number,
                ),
              ),
              TextField(
                controller: qtyController,
                decoration: InputDecoration(labelText: 'الكميه'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('خروج'),
            ),
            TextButton(
              onPressed: () {
                // print("priceController.text");
                // print(priceController.text);
                if (double.parse(qtyController.text) > 0.0 &&
                    double.parse(priceController.text) == 0.0) {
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
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                } else {
                  double price = double.parse(priceController.text);
                  double quantity = double.parse(qtyController.text);
                  double discount = double.parse(discontController.text);
                  int ponus1filnal = int.parse(ponus1Controller.text);
                  // Call the updateCartItem function in CartProvider
                  cartProvider.updateCartItem(
                    item.copyWith(
                      discount: discount,
                      name: nameController.text,
                      price: price,
                      quantity: quantity,
                      ponus1: ponus1filnal,
                    ),
                  );
                  setState(() {});

                  Navigator.of(context).pop();
                }
              },
              child: Text('حفظ البيانات'),
            ),
          ],
        );
      },
    );
  }
}
