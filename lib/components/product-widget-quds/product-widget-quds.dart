import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:quds_yaghmour/Screens/add_product/add_product.dart';
import 'package:quds_yaghmour/Screens/edit_product_data/edit_product_data.dart';
import 'package:quds_yaghmour/Screens/products/product_view/product_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../LocalDB/Models/CartModel.dart';
import '../../../LocalDB/Provider/CartProvider.dart';
import '../../../Server/server.dart';

class ProductCardQuds extends StatefulWidget {
  final image, name, desc, price_code, id;
  var qty, price, customer_id, product_colors, packingPrice, packingNumber;

  ProductCardQuds(
      {Key? key,
      this.image,
      required this.id,
      required this.product_colors,
      required this.packingPrice,
      required this.packingNumber,
      required this.customer_id,
      required this.qty,
      this.price_code,
      required this.price,
      required this.desc,
      this.name})
      : super(key: key);

  @override
  State<ProductCardQuds> createState() => _ProductCardQudsState();
}

class _ProductCardQudsState extends State<ProductCardQuds> {
  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    return InkWell(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => AddProduct(
                      isOnline: isOnline,
                      checkProductBarcode20or13: false,
                      checkProductBarcode: true,
                      productBarcode: "",
                      packingNumber: widget.packingNumber,
                      packingPrice: widget.packingPrice,
                      id: widget.id,
                      name: widget.name,
                      productColors: widget.product_colors,
                      image: widget.image,
                      customer_id: widget.customer_id.toString(),
                      price: widget.price,
                      qty: widget.qty,
                      qtyExist: widget.qty,
                      desc: widget.desc,
                    )));
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 30),
        child: Padding(
          padding: const EdgeInsets.only(right: 10, left: 10),
          child: Container(
            child: Wrap(
              children: [
                Visibility(
                  visible: productImage,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              spreadRadius: 7,
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        // decoration:
                        // BoxDecoration(borderRadius: BorderRadius.circular(40)),
                        height: 140,
                        width: double.infinity,
                        child: Center(
                          child: SizedBox(
                            height: 200,
                            width: 250,
                            // decoration: BoxDecoration(
                            //     borderRadius: BorderRadius.circular(40)),
                            child: ClipRRect(
                              borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(4),
                                  topRight: Radius.circular(4)),
                              child: Image.network(widget.image,
                                  fit: BoxFit.cover,
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;

                                    return Center(
                                        child: CircularProgressIndicator(
                                      backgroundColor: Main_Color,
                                    ));
                                    // You can use LinearProgressIndicator or CircularProgressIndicator instead
                                  },
                                  errorBuilder: (context, error, stackTrace) =>
                                      Image.asset(
                                        "assets/quds_logo.jpeg",
                                        fit: BoxFit.cover,
                                      )),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                              onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => EditProductData(
                                              id: widget.id,
                                              name: widget.name,
                                              price: widget.price,
                                              qty: widget.qty,
                                            )));
                              },
                              icon: Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 30,
                              )),
                          IconButton(
                              onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => ProductView(
                                              image: widget.image,
                                            )));
                              },
                              icon: Icon(
                                Icons.image,
                                color: Colors.white,
                                size: 30,
                              )),
                        ],
                      )
                    ],
                  ),
                ),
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
                  height: 45,
                  width: double.infinity,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 5),
                            child: Text(
                              widget.name.length > 25
                                  ? widget.name.substring(0, 25) + '...'
                                  : widget.name,
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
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
                      )
                    ],
                  ),
                ),
                InkWell(
                  onTap: () {
                    if (widget.product_colors.length == 0) {
                      final newItem = CartItem(
                        productBarcode: "",
                        quantityexists: 0,
                        productId: widget.id.toString(),
                        color: "",
                        colorsNames: [],
                        name: widget.name,
                        image: widget.image,
                        notes: "-",
                        price: double.parse(widget.price.toString()),
                        discount: 0.0,
                        quantity: 1,
                        ponus1: 0,
                        ponus2: 0,
                      );
                      cartProvider.addToCart(newItem);
                      Fluttertoast.showToast(
                        msg: "تم اضافة هذا المنتج الى الطلبية بنجاح",
                      );
                      Timer(Duration(milliseconds: 300), () {
                        Fluttertoast.cancel();
                      });
                    } else {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => AddProduct(
                                    isOnline: isOnline,
                                    checkProductBarcode20or13: false,
                                    checkProductBarcode: true,
                                    productBarcode: "",
                                    packingNumber: widget.packingNumber,
                                    packingPrice: widget.packingPrice,
                                    id: widget.id,
                                    name: widget.name,
                                    productColors: widget.product_colors,
                                    image: widget.image,
                                    customer_id: widget.customer_id.toString(),
                                    price: widget.price,
                                    qty: widget.qty,
                                    desc: widget.desc,
                                  )));
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          Color.fromRGBO(83, 89, 219, 1),
                          Color.fromRGBO(32, 39, 160, 0.6),
                        ]),
                        borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(10),
                            bottomRight: Radius.circular(10))),
                    height: 35,
                    width: double.infinity,
                    child: Center(
                      child: Text(
                        "اضافة الى الطلبية",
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
