import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quds_yaghmour/LocalDB/DataBase/DataBase.dart';
import 'package:quds_yaghmour/Screens/show_order/show_order.dart';
import 'package:quds_yaghmour/Server/domains/domains.dart';
import 'package:quds_yaghmour/Server/server.dart';
import 'package:quds_yaghmour/Services/AppBar/appbar_back.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:quds_yaghmour/components/product-widget-quds/product-widget-quds.dart';
import 'package:quds_yaghmour/components/product-widget-vansale/product-widget-vansale.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Services/Drawer/drawer.dart';

class Products extends StatefulWidget {
  final id, name, category_id, type;
  Products({Key? key, this.id, this.name, this.category_id, required this.type})
      : super(key: key);

  @override
  State<Products> createState() => _ProductsState();
}

class _ProductsState extends State<Products> {
  @override
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();
  var categories;
  int selectedCategoryIndex = 0;
  int selectedCategoryId = 0;
  bool search = false;
  bool _hasMoreOfflineData = true;
  bool _isLoadingMoreOffline = false;
  bool isOnline = false;
  int _page = 1;
  String type = "";
  final int _limit = 20;
  bool _hasNextPage = true;
  bool _isFirstLoadRunning = false;
  bool _isLoadMoreRunning = false;
  List _posts = [];
  var PRODUCTS = [];
  List prices = [];
  TextEditingController idController = TextEditingController();
  var final_product = [];
  Widget build(BuildContext context) {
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
                  title: "المنتجات",
                ),
                preferredSize: Size.fromHeight(50)),
            body: _isFirstLoadRunning
                ? SingleChildScrollView(
                    child: Column(
                      children: [
                        topMethod(),
                        Container(
                          width: double.infinity,
                          height: MediaQuery.of(context).size.height * 0.4,
                          child: SpinKitPulse(
                            color: Main_Color,
                            size: 60,
                          ),
                        ),
                      ],
                    ),
                  )
                : isOnline
                    ? Column(
                        children: [
                          topMethod(),
                          categoriesMethod(),
                          SizedBox(
                            height: 10,
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GridView.builder(
                                  cacheExtent: 50,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisSpacing: 5,
                                    childAspectRatio: widget.type == "quds"
                                        ? productImage
                                            ? 0.8
                                            : 1.6
                                        : 1.6,
                                    mainAxisSpacing: 0,
                                    crossAxisCount: 2,
                                  ),
                                  controller: _controller,
                                  // ignore: unnecessary_null_comparison
                                  itemCount: _posts != null ? _posts.length : 0,
                                  itemBuilder: (_, int index) {
                                    return widget.type == "quds"
                                        ? ProductCardQuds(
                                            packingNumber: _posts[index]
                                                    ['Package_num'] ??
                                                "",
                                            packingPrice: _posts[index]
                                                    ['Package_price'] ??
                                                "",
                                            product_colors: _posts[index]
                                                    ['product_colors'] ??
                                                [],
                                            customer_id: widget.id.toString(),
                                            price:
                                                _posts[index]['price'] ?? "-",
                                            name:
                                                _posts[index]['p_name'] ?? "-",
                                            desc: _posts[index]
                                                    ['description'] ??
                                                "-",
                                            id: _posts[index]['id'],
                                            qty: _posts[index]['quantity'] ??
                                                "0",
                                            image:
                                                _posts[index]['images'] ?? "-",
                                          )
                                        : ProductCardVansale(
                                            customer_id: widget.id.toString(),
                                            price:
                                                _posts[index]['price'] ?? "-",
                                            name:
                                                _posts[index]['p_name'] ?? "-",
                                            desc: _posts[index]
                                                    ['description'] ??
                                                "-",
                                            id: _posts[index]['product_id'],
                                            qty: _posts[index]['quantity'] ??
                                                "0",
                                            image:
                                                _posts[index]['images'] ?? "-",
                                          );
                                  }),
                            ),
                          ),
                          if (_isLoadMoreRunning == true)
                            const Padding(
                              padding: EdgeInsets.only(top: 10, bottom: 100),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                        ],
                      )
                    : Column(
                        children: [
                          topMethod(),
                          categoriesMethod(),
                          SizedBox(
                            height: 10,
                          ),
                          Expanded(
                            child: GridView.builder(
                                cacheExtent: 50,
                                controller: _controller,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisSpacing: 5,
                                  childAspectRatio:
                                      widget.type == "quds" ? 0.8 : 1.6,
                                  mainAxisSpacing: 0,
                                  crossAxisCount: 2,
                                ),
                                itemCount: _posts != null ? _posts.length : 0,
                                itemBuilder: (_, int index) {
                                  return widget.type == "quds"
                                      ? ProductCardQuds(
                                          packingNumber: _posts[index]
                                                  ['Package_num'] ??
                                              "",
                                          packingPrice: _posts[index]
                                                  ['Package_price'] ??
                                              "",
                                          product_colors: _posts[index]
                                                  ['product_colors'] ??
                                              [],
                                          customer_id: widget.id.toString(),
                                          price: _posts[index]['price'] ?? "-",
                                          name: _posts[index]['p_name'] ?? "-",
                                          desc: _posts[index]['description'] ??
                                              "-",
                                          id: _posts[index]['id'],
                                          qty: _posts[index]['quantity'] ?? "0",
                                          image: _posts[index]['images'] ?? "-",
                                        )
                                      : ProductCardVansale(
                                          customer_id: widget.id.toString(),
                                          price: _posts[index]['price'] ?? "-",
                                          name: _posts[index]['p_name'] ?? "-",
                                          desc: _posts[index]['description'] ??
                                              "-",
                                          id: _posts[index]['id'],
                                          qty: _posts[index]['quantity'] ?? "0",
                                          image: _posts[index]['images'] ?? "-",
                                        );
                                }),
                          ),
                          if (_isLoadMoreRunning == true ||
                              _isLoadingMoreOffline)
                            const Padding(
                              padding: EdgeInsets.only(top: 10, bottom: 100),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                        ],
                      ),
          ),
          _showOrderWidget(),
        ],
      )),
    );
  }

  Widget _showOrderWidget() {
    return Material(
      child: Container(
        width: double.infinity,
        height: 100,
        decoration: BoxDecoration(
            border:
                Border.all(color: const Color.fromARGB(255, 199, 199, 199))),
        child: Padding(
          padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    "أسم الزبون : ",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  Text(
                    widget.name.length > 25
                        ? widget.name.substring(0, 25) + '...'
                        : widget.name,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: Main_Color),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ShowOrder(
                                  id: widget.id,
                                  name: widget.name,
                                )));
                  },
                  child: Container(
                    height: 50,
                    width: double.infinity,
                    child: Center(
                      child: Text(
                        type.toString() == "quds"
                            ? "عرض الطلبية"
                            : "عرض الفاتورة",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.white),
                      ),
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: LinearGradient(colors: [
                        Color.fromRGBO(83, 89, 219, 1),
                        Color.fromRGBO(32, 39, 160, 0.6),
                      ]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget categoriesMethod() {
    return Visibility(
      visible: type.toString() == "quds" &&
          categories != null &&
          categories.length != 0,
      child: Padding(
        padding: const EdgeInsets.only(top: 15, right: 10),
        child: Container(
          height: 35,
          width: double.infinity,
          child: ListView.builder(
            itemCount: categories?.length ?? 0,
            scrollDirection: Axis.horizontal,
            itemBuilder: (BuildContext context, int index) {
              return Padding(
                padding: const EdgeInsets.only(right: 5, left: 5),
                child: InkWell(
                  onTap: () async {
                    setState(() {
                      selectedCategoryId = categories[index]['id'];
                      selectedCategoryIndex = index;
                      _hasNextPage = true;
                    });

                    if (isOnline) {
                      if (index == 0) {
                        setState(() {
                          _posts = [];
                          _page = 1;
                          selectedCategoryIndex = 0;
                          selectedCategoryId = 0;
                        });
                        _firstLoad();
                      } else {
                        SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                        int? company_id = prefs.getInt('company_id');
                        int? salesman_id = prefs.getInt('salesman_id');
                        String? code_price = prefs.getString('price_code');

                        setState(() {
                          _posts = [];
                          _page = 1;
                        });

                        var url =
                            "${AppLink.productsByCategoryID}/${company_id.toString()}/${salesman_id.toString()}/${widget.id.toString()}/${code_price}/${selectedCategoryId}?page=$_page";

                        final res = await http.get(Uri.parse(url));
                        setState(() {
                          _posts = json.decode(res.body)["products"]["data"];
                        });
                      }
                    } else {
                      setState(() {
                        _posts = [];
                        _page = 1;
                      });
                      // Fetch products from local database
                      CartDatabaseHelper _dbHelper = CartDatabaseHelper();
                      List<Map<String, dynamic>> localProducts =
                          await _dbHelper.getProductsQuds();

                      // Filter only products of selected category when type is 'quds'
                      List<Map<String, dynamic>> filteredProducts =
                          localProducts.where((product) {
                        return product['category_id'] == selectedCategoryId;
                      }).toList();

                      setState(() {
                        _posts = filteredProducts;
                      });
                    }
                  },
                  child: Container(
                    height: 35,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        width: 2,
                        color: selectedCategoryIndex == index
                            ? Colors.red
                            : Colors.black,
                      ),
                      color: Colors.black,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          categories[index]["name"].toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget topMethod() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 10, left: 10, top: 15),
          child: Container(
            height: 50,
            width: double.infinity,
            child: TextField(
              controller: idController,
              textInputAction: TextInputAction.done,
              textAlign: TextAlign.start,
              onSubmitted: (_) async {
                if (isOnline) {
                  if (idController.text != "") {
                    searchProducts();
                  } else {
                    _firstLoad();
                  }
                } else {
                  if (_.toString().isEmpty) {
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    int? company_id = prefs.getInt('company_id');
                    CartDatabaseHelper _dbHelper = CartDatabaseHelper();
                    List<Map<String, dynamic>> localProducts =
                        type.toString() == "quds"
                            ? await _dbHelper.getProductsQuds()
                            : await _dbHelper.getProductsVansale();
                    List<Map<String, dynamic>> localPrices =
                        await _dbHelper.getPrices();
                    List<Map<String, dynamic>> localLastPrices =
                        await _dbHelper.getLastPrices();
                    List<Map<String, dynamic>> updatedProducts = [];
                    localProducts.forEach((product) {
                      Map<String, dynamic> mutableProduct = Map.from(product);
                      int product_id = int.parse(mutableProduct['id']);
                      int customer_id = int.parse(widget.id);
                      String price_code = prefs.getString('price_code') ?? '';
                      List<Map<String, dynamic>> prices =
                          localPrices.where((price) {
                        return price['product_id'].toString() ==
                                product_id.toString() &&
                            price['company_id'].toString() ==
                                company_id.toString();
                      }).toList();

                      List<Map<String, dynamic>> lastPriceCheck =
                          localLastPrices.where((lastPrice) {
                        return lastPrice['product_id'].toString() ==
                                product_id.toString() &&
                            lastPrice['company_id'].toString() ==
                                company_id.toString() &&
                            lastPrice['customer_id'].toString() ==
                                customer_id.toString();
                      }).toList();
                      if (lastPriceCheck.isEmpty) {
                        if (prices.isEmpty) {
                          mutableProduct['price'] = '0';
                        } else if (prices.length == 1) {
                          mutableProduct['price'] =
                              prices[0]['price'].toString();
                        } else {
                          var selectedPrice = prices.firstWhere(
                              (price) => price['price_code'] == price_code,
                              orElse: () => {'price': '0'});
                          mutableProduct['price'] =
                              selectedPrice['price'].toString();
                        }
                      } else {
                        mutableProduct['price'] =
                            lastPriceCheck[0]['price'].toString();
                      }

                      mutableProduct['price'] =
                          double.parse(mutableProduct['price'])
                              .toStringAsFixed(1);

                      if (mutableProduct['images'] != null &&
                          mutableProduct['images'].length > 7) {
                        mutableProduct['images'] =
                            "https:/${mutableProduct['images'].substring(7)}";
                      }
                      if (selectedCategoryId == 0 ||
                          mutableProduct['category_id'] == selectedCategoryId) {
                        updatedProducts.add(mutableProduct);
                      }
                    });

                    setState(() {
                      _posts = updatedProducts;
                    });
                  } else {
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    int? company_id = prefs.getInt('company_id');
                    CartDatabaseHelper _dbHelper = CartDatabaseHelper();
                    List<Map<String, dynamic>> localProducts =
                        type.toString() == "quds"
                            ? await _dbHelper.getProductsQuds()
                            : await _dbHelper.getProductsVansale();
                    List<Map<String, dynamic>> localPrices =
                        await _dbHelper.getPrices();
                    List<Map<String, dynamic>> localLastPrices =
                        await _dbHelper.getLastPrices();
                    List<Map<String, dynamic>> updatedProducts = [];
                    localProducts.forEach((product) {
                      Map<String, dynamic> mutableProduct = Map.from(product);
                      int product_id = int.parse(mutableProduct['id']);
                      int customer_id = int.parse(widget.id);
                      String price_code = prefs.getString('price_code') ?? '';
                      List<Map<String, dynamic>> prices =
                          localPrices.where((price) {
                        return price['product_id'].toString() ==
                                product_id.toString() &&
                            price['company_id'].toString() ==
                                company_id.toString();
                      }).toList();

                      List<Map<String, dynamic>> lastPriceCheck =
                          localLastPrices.where((lastPrice) {
                        return lastPrice['product_id'].toString() ==
                                product_id.toString() &&
                            lastPrice['company_id'].toString() ==
                                company_id.toString() &&
                            lastPrice['customer_id'].toString() ==
                                customer_id.toString();
                      }).toList();
                      if (lastPriceCheck.isEmpty) {
                        if (prices.isEmpty) {
                          mutableProduct['price'] = '0';
                        } else if (prices.length == 1) {
                          mutableProduct['price'] =
                              prices[0]['price'].toString();
                        } else {
                          var selectedPrice = prices.firstWhere(
                              (price) => price['price_code'] == price_code,
                              orElse: () => {'price': '0'});
                          mutableProduct['price'] =
                              selectedPrice['price'].toString();
                        }
                      } else {
                        mutableProduct['price'] =
                            lastPriceCheck[0]['price'].toString();
                      }

                      mutableProduct['price'] =
                          double.parse(mutableProduct['price'])
                              .toStringAsFixed(1);

                      if (mutableProduct['images'] != null &&
                          mutableProduct['images'].length > 7) {
                        mutableProduct['images'] =
                            "https:/${mutableProduct['images'].substring(7)}";
                      }
                      if (selectedCategoryId == 0 ||
                          mutableProduct['category_id'] == selectedCategoryId) {
                        updatedProducts.add(mutableProduct);
                      }
                    });

                    setState(() {
                      _posts = updatedProducts;
                    });
                    setState(() {
                      _posts = _posts
                          .where((customer) =>
                              customer['p_name']
                                  .toLowerCase()
                                  .contains(_.toLowerCase()) ||
                              customer['p_name'].contains(_))
                          .toList();
                    });
                  }
                }
              },
              obscureText: false,
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'بحث عن أسم الصنف',
                hintStyle: TextStyle(fontWeight: FontWeight.w400, fontSize: 14),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Main_Color, width: 2.0),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(width: 2.0, color: Color(0xffD6D3D3)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  searchProducts() async {
    _posts.clear();
    setState(() {
      _isFirstLoadRunning = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? company_id = prefs.getInt('company_id');
    int? salesman_id = prefs.getInt('salesman_id');
    String? code_price = prefs.getString('price_code');
    try {
      var url = type.toString() == "quds"
          ? 'https://yaghm.com/admin/api/search_products/${idController.text}/${company_id.toString()}/${salesman_id.toString()}/${widget.id.toString()}/${code_price}'
          : 'https://yaghm.com/admin/api/search_products_vansale_new/${company_id.toString()}/${salesman_id.toString()}/${widget.id.toString()}/${code_price}/${idController.text}';
      print("url");
      print(url);
      var response = await http.get(Uri.parse(url));
      var res = jsonDecode(response.body)["products"];
      setState(() {
        _posts = res;
      });
      setState(() {
        _isFirstLoadRunning = false;
      });
    } catch (err) {
      if (kDebugMode) {
        print('Something went wrong');
      }
    }
  }

  void _firstLoad() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? company_id = prefs.getInt('company_id');
    int? salesman_id = prefs.getInt('salesman_id');
    String? code_price = prefs.getString('price_code');
    String? type = prefs.getString('type');
    setState(() {
      _isFirstLoadRunning = true;
    });
    try {
      var url = type == "quds"
          ? "${AppLink.allProductsProducts}/${company_id.toString()}/${salesman_id.toString()}/${widget.id.toString()}/${code_price}?page=$_page"
          : "https://yaghm.com/admin/api/products_vansale/${company_id.toString()}/${salesman_id.toString()}/${widget.id.toString()}/${code_price}?page=$_page";
      final res = await http.get(Uri.parse(url));
      setState(() {
        _posts = type.toString() == "quds"
            ? json.decode(res.body)["products"]["data"]
            : json.decode(res.body)["products"];
      });
    } catch (err) {
      if (kDebugMode) {
        print('Something went wrong');
      }
    }

    setState(() {
      _isFirstLoadRunning = false;
    });
  }

  void _loadMore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? company_id = prefs.getInt('company_id');
    int? salesman_id = prefs.getInt('salesman_id');
    String? code_price = prefs.getString('price_code');
    if (_hasNextPage == true &&
        _isFirstLoadRunning == false &&
        _isLoadMoreRunning == false &&
        _controller!.position.extentAfter < 100) {
      setState(() {
        _isLoadMoreRunning = true;
      });
      _page += 1;
      try {
        var url = selectedCategoryIndex == 0
            ? type.toString() == "quds"
                ? "${AppLink.allProductsProducts}/${company_id.toString()}/${salesman_id.toString()}/${widget.id.toString()}/${code_price}?page=$_page"
                : "https://yaghm.com/admin/api/products_vansale/${company_id.toString()}/${salesman_id.toString()}/${widget.id.toString()}/${code_price}?page=$_page"
            : "${AppLink.productsByCategoryID}/${company_id.toString()}/${salesman_id.toString()}/${widget.id.toString()}/${code_price}/${selectedCategoryId}?page=$_page";
        final res = await http.get(Uri.parse(url));
        final List fetchedPosts = json.decode(res.body)["products"]["data"];
        if (fetchedPosts.isNotEmpty) {
          setState(() {
            _posts.addAll(fetchedPosts);
          });
        } else {
          setState(() {
            _hasNextPage = false;
          });
          Fluttertoast.showToast(
              msg: "جميع المنتجات تم تحميلها",
              backgroundColor: Colors.green,
              fontSize: 17);
        }
      } catch (err) {
        if (kDebugMode) {
          print('Something went wrong!');
        }
      }

      setState(() {
        _isLoadMoreRunning = false;
      });
    }
  }

  ScrollController? _controller;

  @override
  void dispose() {
    if (isOnline) {
      _controller
          ?.removeListener(_loadMore); // Remove online pagination listener
    } else {
      _controller?.removeListener(
          _loadMoreOffline); // Remove offline pagination listener
    }
    _controller?.dispose();
    super.dispose();
  }

  Future<void> getCategories() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? companyId = prefs.getInt('company_id');
    bool isOnline = prefs.getBool('isOnline') ?? true;
    if (isOnline) {
      var url =
          'https://yaghm.com/admin/api/categories/${companyId.toString()}';
      var response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        var res = jsonDecode(response.body);
        setState(() {
          categories = [
            {"id": 0, "name": "جميع الأصناف"},
            ...res["categories"]
          ];
          selectedCategoryIndex = 0;
          selectedCategoryId = 0;
        });
      } else {
        throw Exception('Failed to load categories from API');
      }
    } else {
      CartDatabaseHelper _dbHelper = CartDatabaseHelper();
      List<Map<String, dynamic>> localCategories =
          await _dbHelper.getCategories();

      setState(() {
        categories = [
          {"id": 0, "name": "جميع الأصناف"},
          ...localCategories
        ];
        selectedCategoryIndex = 0;
        selectedCategoryId = 0;
      });
    }
  }

  void _loadMoreOffline() async {
    if (_hasMoreOfflineData &&
        !_isLoadingMoreOffline &&
        _controller!.position.extentAfter < 100) {
      setState(() {
        _isLoadingMoreOffline = true;
      });

      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? company_id = prefs.getInt('company_id');
      CartDatabaseHelper _dbHelper = CartDatabaseHelper();
      List<Map<String, dynamic>> localProducts = type == "quds"
          ? await _dbHelper.getProductsQuds()
          : await _dbHelper.getProductsVansale();

      List<Map<String, dynamic>> localPrices = await _dbHelper.getPrices();
      List<Map<String, dynamic>> localLastPrices =
          await _dbHelper.getLastPrices();

      int startIndex = _page * _limit;
      int endIndex = startIndex + _limit;

      if (startIndex < localProducts.length) {
        List<Map<String, dynamic>> paginatedProducts = _processProducts(
            localProducts.sublist(
                startIndex, endIndex.clamp(0, localProducts.length)),
            localPrices,
            localLastPrices,
            company_id!,
            prefs);

        setState(() {
          _posts.addAll(paginatedProducts);
          _page++;
          if (endIndex >= localProducts.length) {
            _hasMoreOfflineData = false;
          }
        });
      } else {
        setState(() {
          _hasMoreOfflineData = false;
        });
      }

      setState(() {
        _isLoadingMoreOffline = false;
      });
    }
  }

  void setControllers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? company_id = prefs.getInt('company_id');
    String? _type = prefs.getString('type') ?? "";
    bool _isOnline = prefs.getBool('isOnline') ?? true;

    setState(() {
      type = _type;
      isOnline = _isOnline;
    });

    if (isOnline) {
      _firstLoad(); // Load products from API when online
    } else {
      // Load products from local database
      CartDatabaseHelper _dbHelper = CartDatabaseHelper();
      List<Map<String, dynamic>> localProducts = type == "quds"
          ? await _dbHelper.getProductsQuds()
          : await _dbHelper.getProductsVansale();

      List<Map<String, dynamic>> localPrices = await _dbHelper.getPrices();
      List<Map<String, dynamic>> localLastPrices =
          await _dbHelper.getLastPrices();

      int totalProducts = localProducts.length;
      _page = 1; // Reset pagination

      if (totalProducts > 50) {
        // If more than 50 products, load the first batch
        List<Map<String, dynamic>> initialProducts = _processProducts(
            localProducts.sublist(0, _limit),
            localPrices,
            localLastPrices,
            company_id!,
            prefs);

        setState(() {
          _posts = initialProducts;
          _hasMoreOfflineData = true; // Enable pagination
        });
      } else {
        // If 50 or fewer products, load all at once
        List<Map<String, dynamic>> allProducts = _processProducts(
            localProducts, localPrices, localLastPrices, company_id!, prefs);

        setState(() {
          _posts = allProducts;
          _hasMoreOfflineData = false; // No pagination needed
        });
      }
    }
  }

// Helper function to process products
  List<Map<String, dynamic>> _processProducts(
      List<Map<String, dynamic>> products,
      List<Map<String, dynamic>> localPrices,
      List<Map<String, dynamic>> localLastPrices,
      int company_id,
      SharedPreferences prefs) {
    List<Map<String, dynamic>> processedProducts = [];

    for (var product in products) {
      Map<String, dynamic> mutableProduct = Map.from(product);
      int product_id = int.tryParse(mutableProduct['id'].toString()) ?? 0;
      String customer_id = widget.id.toString();
      String price_code = prefs.getString('price_code') ?? '';

      // Get prices from local database
      List<Map<String, dynamic>> prices = localPrices.where((price) {
        return price['product_id'].toString() == product_id.toString() &&
            price['company_id'].toString() == company_id.toString();
      }).toList();

      List<Map<String, dynamic>> lastPriceCheck =
          localLastPrices.where((lastPrice) {
        return lastPrice['product_id'].toString() == product_id.toString() &&
            lastPrice['company_id'].toString() == company_id.toString() &&
            lastPrice['customer_id'].toString() == customer_id.toString();
      }).toList();

      // Determine the correct price
      if (lastPriceCheck.isEmpty) {
        if (prices.isEmpty) {
          mutableProduct['price'] = '0';
        } else if (prices.length == 1) {
          mutableProduct['price'] = prices[0]['price'].toString();
        } else {
          var selectedPrice = prices.firstWhere(
              (price) => price['price_code'] == price_code,
              orElse: () => {'price': '0'});
          mutableProduct['price'] = selectedPrice['price'].toString();
        }
      } else {
        mutableProduct['price'] = lastPriceCheck[0]['price'].toString();
      }

      // Format price to 1 decimal place
      mutableProduct['price'] =
          double.parse(mutableProduct['price']).toStringAsFixed(1);

      // Correct image URL format
      if (mutableProduct['images'] != null &&
          mutableProduct['images'].length > 7) {
        mutableProduct['images'] =
            "https:/${mutableProduct['images'].substring(7)}";
      }

      // Add product if category is selected or show all
      if (selectedCategoryId == 0 ||
          mutableProduct['category_id'] == selectedCategoryId) {
        processedProducts.add(mutableProduct);
      }
    }

    return processedProducts;
  }

  @override
  void initState() {
    super.initState();
    setControllers();
    getCategories();

    _controller = ScrollController();
    _controller!.addListener(_scrollListener); // Attach dynamic listener
  }

  void _scrollListener() {
    if (isOnline) {
      _loadMore();
    } else {
      _loadMoreOffline();
    }
  }
}
