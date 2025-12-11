import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:quds_yaghmour/Screens/edit_products_data/edit_products_data.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../LocalDB/DataBase/DataBase.dart';
import '../../../LocalDB/Models/CartModel.dart';
import '../../../LocalDB/Provider/CartProvider.dart';
import '../../../Server/server.dart';
import '../../add_product/add_product.dart';
import 'package:provider/provider.dart';

class ProductCard extends StatefulWidget {
  final image, name, desc, price_code, id;
  var qty, price, customer_id;

  ProductCard(
      {Key? key,
      this.image,
      required this.id,
      required this.customer_id,
      required this.qty,
      this.price_code,
      required this.price,
      required this.desc,
      this.name})
      : super(key: key);

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    return InkWell(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => AddProduct(
                      id: widget.id,
                      name: widget.name,
                      desc: widget.desc,
                      customer_id: widget.customer_id.toString(),
                      price: widget.price,
                      qty: widget.qty,
                    )));
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 30),
        child: Padding(
          padding: const EdgeInsets.only(right: 10, left: 10),
          child: Container(
            child: Wrap(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(4),
                        bottomRight: Radius.circular(4)),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 7,
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  // height: 30,
                  width: double.infinity,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 5),
                            child: Text(
                              widget.name.length > 23
                                  ? widget.name.substring(0, 23) + '...'
                                  : widget.name,
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Visibility(
                            visible: false,
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 5),
                                  child: Text(
                                    "الكميه الموجوده : ",
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: Text(
                                    '${widget.qty}',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Main_Color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 5),
                            child: Text(
                              '${widget.price} ₪',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Main_Color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () {
                    if (int.parse(widget.qty) < 1) {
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
                                      final newItem = CartItem(
                                        productId: widget.id,
                                        quantityexists:
                                            int.parse(widget.qty.toString()),
                                        name: widget.name,
                                        price: double.parse(
                                            widget.price.toString()),
                                        quantity: 1,
                                        ponus1: 0,
                                      );
                                      cartProvider.addToCart(newItem);
                                      Fluttertoast.showToast(
                                        msg:
                                            "تم اضافه هذا المنتج الى الفاتوره بنجاح",
                                      );
                                      Timer(Duration(milliseconds: 300), () {
                                        Fluttertoast
                                            .cancel(); // Dismiss the toast after the specified duration
                                      });
                                    },
                                    child: Container(
                                      width: 100,
                                      height: 40,
                                      decoration: BoxDecoration(
                                          color: Main_Color,
                                          borderRadius:
                                              BorderRadius.circular(10)),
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
                                      Navigator.pop(context);
                                    },
                                    child: Container(
                                      width: 100,
                                      height: 40,
                                      decoration: BoxDecoration(
                                          color: Main_Color,
                                          borderRadius:
                                              BorderRadius.circular(10)),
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
                    } else if (double.parse(widget.price.toString()) == 0.0) {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            content: Text(
                              'لا يمكن أن يكون السعر يساوي صفر , الرجاء اضافة سعر لهذا المنتج',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            actions: <Widget>[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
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
                                              BorderRadius.circular(10)),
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
                              ),
                            ],
                          );
                        },
                      );
                    } else {
                      final newItem = CartItem(
                        quantityexists: int.parse(widget.qty.toString()),
                        productId: widget.id,
                        name: widget.name,
                        price: double.parse(widget.price.toString()),
                        quantity: 1,
                        ponus1: 0,
                      );
                      cartProvider.addToCart(newItem);
                      Fluttertoast.showToast(
                        msg: "تم اضافه هذا المنتج الى الفاتوره بنجاح",
                      );
                      Timer(Duration(milliseconds: 300), () {
                        Fluttertoast
                            .cancel(); // Dismiss the toast after the specified duration
                      });
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                        color: Main_Color,
                        borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(10),
                            bottomRight: Radius.circular(10))),
                    height: 35,
                    width: double.infinity,
                    child: Center(
                      child: Text(
                        "اضافة الى الفاتورة",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
