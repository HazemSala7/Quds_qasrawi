import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:quds_yaghmour/Screens/settings/settings_card/setting_Card.dart';
import 'package:quds_yaghmour/Server/server.dart';
import 'package:quds_yaghmour/Services/data_downloader/data_downloader.dart';
import 'package:quds_yaghmour/components/button-widget/button-widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Services/AppBar/appbar_back.dart';
import '../../Services/Drawer/drawer.dart';

class Settings extends StatefulWidget {
  const Settings({Key? key}) : super(key: key);

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  @override
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();
  TextEditingController idController = TextEditingController();
  TextEditingController companyNameController1 = TextEditingController();
  TextEditingController companyNameController2 = TextEditingController();
  TextEditingController companyNameController3 = TextEditingController();
  final DataDownloader dataDownloader = DataDownloader();
  List<String>? companies = [];
  @override
  void initState() {
    super.initState();
    setSettings();
  }

  setSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? store_id_order = prefs.getString('store_id');
    String? store_name = prefs.getString('store_name_1');
    String? store_name_2 = prefs.getString('store_name_2');
    String? store_name_3 = prefs.getString('store_name_3');
    List<String>? _companies =
        await prefs.getStringList("companiesList") ?? [""];
    isOnline = prefs.getBool('isOnline') ?? true;
    productImage = prefs.getBool('productImage') ?? true;
    if (store_id_order.toString() == "null") {
      idController.text = "1";
      await prefs.setString('store_id', idController.text);
    } else {
      idController.text = store_id_order.toString();
    }
    if (store_name.toString() == "null") {
      companyNameController1.text = "";
      await prefs.setString('store_name_1', companyNameController1.text);
    } else {
      companyNameController1.text = store_name.toString();
    }
    if (store_name_2.toString() == "null") {
      companyNameController2.text = "";
      await prefs.setString('store_name_2', companyNameController2.text);
    } else {
      companyNameController2.text = store_name_2.toString();
    }
    if (store_name_3.toString() == "null") {
      companyNameController3.text = "";
      await prefs.setString('store_name_3', companyNameController3.text);
    } else {
      companyNameController3.text = store_name_3.toString();
    }
    companies = _companies;
    setState(() {});
  }

  void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            alignment: Alignment.center,
            height: 100.0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 15),
                Text(
                  "Loading...",
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        );
      },
    );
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
                title: "الاعدادات",
              ),
              preferredSize: Size.fromHeight(50)),
          body: SingleChildScrollView(
              child: Column(
            children: [
              Visibility(
                visible: JUST,
                child: Padding(
                  padding: const EdgeInsets.only(top: 25, right: 15, left: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        "رقم المخزن",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              Visibility(
                visible: JUST,
                child: Padding(
                  padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                  child: Container(
                    height: 50,
                    width: double.infinity,
                    child: TextField(
                      controller: idController,
                      obscureText: false,
                      onChanged: (_) async {
                        SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                        await prefs.setString('store_id', idController.text);
                      },
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              BorderSide(color: Color(0xff34568B), width: 2.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              BorderSide(width: 2.0, color: Color(0xffD6D3D3)),
                        ),
                        hintText: "رقم المخزن",
                      ),
                    ),
                  ),
                ),
              ),
              Visibility(
                visible: JUST,
                child: Padding(
                  padding: const EdgeInsets.only(top: 25, right: 15, left: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        "أسم الشركة",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              Visibility(
                visible: JUST,
                child: Padding(
                  padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                  child: Container(
                    height: 50,
                    width: double.infinity,
                    child: TextField(
                      controller: companyNameController1,
                      obscureText: false,
                      onChanged: (_) async {
                        SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                        await prefs.setString(
                            'store_name_1', companyNameController1.text);
                      },
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              BorderSide(color: Color(0xff34568B), width: 2.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              BorderSide(width: 2.0, color: Color(0xffD6D3D3)),
                        ),
                        hintText: "أسم الشركة",
                      ),
                    ),
                  ),
                ),
              ),
              Visibility(
                visible: JUST
                    ? companies!.length == 2 || companies!.length == 3
                        ? true
                        : false
                    : false,
                child: Column(
                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.only(top: 25, right: 15, left: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            "أسم الشركة الثانية",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding:
                          const EdgeInsets.only(right: 15, left: 15, top: 5),
                      child: Container(
                        height: 50,
                        width: double.infinity,
                        child: TextField(
                          controller: companyNameController2,
                          obscureText: false,
                          onChanged: (_) async {
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            await prefs.setString(
                                'store_name_2', companyNameController2.text);
                          },
                          decoration: InputDecoration(
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                  color: Color(0xff34568B), width: 2.0),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                  width: 2.0, color: Color(0xffD6D3D3)),
                            ),
                            hintText: "أسم الشركة الثانية",
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Visibility(
                visible: JUST
                    ? companies!.length == 3
                        ? true
                        : false
                    : false,
                child: Column(
                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.only(top: 25, right: 15, left: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            "أسم الشركة الثالثة",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding:
                          const EdgeInsets.only(right: 15, left: 15, top: 5),
                      child: Container(
                        height: 50,
                        width: double.infinity,
                        child: TextField(
                          controller: companyNameController3,
                          obscureText: false,
                          onChanged: (_) async {
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            await prefs.setString(
                                'store_name_3', companyNameController3.text);
                          },
                          decoration: InputDecoration(
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                  color: Color(0xff34568B), width: 2.0),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                  width: 2.0, color: Color(0xffD6D3D3)),
                            ),
                            hintText: "أسم الشركة الثالثة",
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Visibility(
                visible: !isOnline,
                child: Padding(
                  padding: const EdgeInsets.only(right: 15, left: 15, top: 15),
                  child: ButtonWidget(
                      name: "تحديث البيانات",
                      height: 50,
                      width: double.infinity,
                      BorderColor: Main_Color,
                      FontSize: 18,
                      OnClickFunction: () async {
                        showLoadingDialog(context);

                        try {
                          // Download and save data when switching to online mode
                          await dataDownloader.downloadAndSaveData();
                        } catch (e) {
                          Fluttertoast.showToast(
                              msg: 'Failed to download data');
                        } finally {
                          // Close the loading dialog
                          Navigator.of(context, rootNavigator: true).pop();
                        }
                      },
                      BorderRaduis: 10,
                      ButtonColor: Main_Color,
                      NameColor: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 20, right: 25, left: 25),
                child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            spreadRadius: 7,
                            blurRadius: 5,
                          ),
                        ],
                        borderRadius: BorderRadius.circular(4),
                        color: Colors.white),
                    child: Column(
                      children: [
                        Visibility(
                          visible: JUST,
                          child: Column(
                            children: [
                              SettingsCard(
                                status: isOnline,
                                Status: () async {
                                  setState(() {
                                    isOnline = !isOnline;
                                  });

                                  SharedPreferences prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setBool('isOnline', isOnline);

                                  if (!isOnline) {
                                    // Show loading dialog
                                    showLoadingDialog(context);

                                    try {
                                      // Download and save data when switching to online mode
                                      await dataDownloader
                                          .downloadAndSaveData();
                                    } catch (e) {
                                      print("e");
                                      print(e);
                                      Fluttertoast.showToast(
                                          msg: 'Failed to download data');
                                    } finally {
                                      // Close the loading dialog
                                      Navigator.of(context, rootNavigator: true)
                                          .pop();
                                    }
                                  }
                                },
                                name: "العمل اونلاين",
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Container(
                                  width: double.infinity,
                                  height: 1,
                                  color: Colors.grey,
                                ),
                              ),
                              SettingsCard(
                                status: productImage,
                                Status: () async {
                                  setState(() {
                                    productImage = !productImage;
                                  });
                                  SharedPreferences prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setBool(
                                      'productImage', productImage);
                                },
                                name: "اظهار صورة المنتج",
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Container(
                                  width: double.infinity,
                                  height: 1,
                                  color: Colors.grey,
                                ),
                              ),
                              SettingsCard(
                                status: ponus1,
                                Status: () async {
                                  setState(() {
                                    ponus1 = !ponus1;
                                  });
                                  SharedPreferences prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setBool('ponus1', ponus1);
                                },
                                name: "اظهار بونص 1",
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Container(
                                  width: double.infinity,
                                  height: 1,
                                  color: Colors.grey,
                                ),
                              ),
                              SettingsCard(
                                status: ponus2,
                                name: "اظهار بونص 2",
                                Status: () async {
                                  setState(() {
                                    ponus2 = !ponus2;
                                  });
                                  SharedPreferences prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setBool('ponus2', ponus2);
                                },
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Container(
                                  width: double.infinity,
                                  height: 1,
                                  color: Colors.grey,
                                ),
                              ),
                              SettingsCard(
                                status: discountSetting,
                                Status: () async {
                                  setState(() {
                                    discountSetting = !discountSetting;
                                  });
                                  SharedPreferences prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setBool(
                                      'discount', discountSetting);
                                },
                                name: "اظهار الخصم",
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Container(
                                  width: double.infinity,
                                  height: 1,
                                  color: Colors.grey,
                                ),
                              ),
                              SettingsCard(
                                status: notes,
                                Status: () async {
                                  setState(() {
                                    notes = !notes;
                                  });
                                  SharedPreferences prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setBool('notes', notes);
                                },
                                name: "اظهار الملاحظات",
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Container(
                                  width: double.infinity,
                                  height: 1,
                                  color: Colors.grey,
                                ),
                              ),
                              SettingsCard(
                                status: existed_qty,
                                Status: () async {
                                  setState(() {
                                    existed_qty = !existed_qty;
                                  });
                                  SharedPreferences prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setBool(
                                      'existed_qty', existed_qty);
                                },
                                name: "اظهار الكمية الموجودة",
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Container(
                                  width: double.infinity,
                                  height: 1,
                                  color: Colors.grey,
                                ),
                              ),
                              SettingsCard(
                                status: deliveryDate,
                                Status: () async {
                                  setState(() {
                                    deliveryDate = !deliveryDate;
                                  });
                                  SharedPreferences prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setBool(
                                      'deliveryDate', deliveryDate);
                                },
                                name: "اظهار تاريخ التسليم",
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Container(
                                  width: double.infinity,
                                  height: 1,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SettingsCard(
                          status: order_kashf_from_new_to_old,
                          Status: () async {
                            setState(() {
                              order_kashf_from_new_to_old =
                                  !order_kashf_from_new_to_old;
                            });
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            await prefs.setBool('order_kashf_from_new_to_old',
                                order_kashf_from_new_to_old);
                          },
                          name: "ترتيب كشف الحساب من الأحدث الى الأقدم",
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Container(
                            width: double.infinity,
                            height: 1,
                            color: Colors.grey,
                          ),
                        ),
                        Visibility(
                          visible: JUST,
                          child: Column(
                            children: [
                              SettingsCard(
                                status: desc,
                                Status: () async {
                                  setState(() {
                                    desc = !desc;
                                  });
                                  SharedPreferences prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setBool('desc', desc);
                                },
                                name: "اظهار الوصف",
                              ),
                              SizedBox(
                                height: 10,
                              ),
                            ],
                          ),
                        )
                      ],
                    )),
              ),
            ],
          )),
        ),
      ),
    );
  }
}
