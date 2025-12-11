import 'package:flutter/material.dart';
import 'package:quds_yaghmour/Screens/settings/settings_card/setting_Card.dart';
import 'package:quds_yaghmour/Server/server.dart';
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
  @override
  void initState() {
    super.initState();
    setSettings();
  }

  setSettings() {
    setState(() {
      idController.text = store_id;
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
              child: Column(
            children: [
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
                          status: discount,
                          Status: () async {
                            setState(() {
                              discount = !discount;
                            });
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            await prefs.setBool('discount', discount);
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
                            await prefs.setBool('existed_qty', existed_qty);
                          },
                          name: "اظهار الكميه الموجوده",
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
                        // Padding(
                        //   padding: const EdgeInsets.only(top: 10),
                        //   child: Container(
                        //     width: double.infinity,
                        //     height: 1,
                        //     color: Colors.grey,
                        //   ),
                        // ),
                        // SettingsCard(
                        //   status: TAX,
                        //   Status: () async {
                        //     setState(() {
                        //       PRODUCTSESSTHAN1 = !PRODUCTSESSTHAN1;
                        //     });
                        //     SharedPreferences prefs =
                        //         await SharedPreferences.getInstance();
                        //     await prefs.setBool(
                        //         'products_less_than_1', PRODUCTSESSTHAN1);
                        //   },
                        //   name: "اظهار المنتجات التي كميتها اقل من 1",
                        // ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Container(
                            width: double.infinity,
                            height: 1,
                            color: Colors.grey,
                          ),
                        ),
                        SettingsCard(
                          status: print_catch,
                          Status: () async {
                            setState(() {
                              print_catch = !print_catch;
                            });
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            await prefs.setBool('print_catch', print_catch);
                          },
                          name: "طباعه سند قبض",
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
                          status: print_sales,
                          Status: () async {
                            setState(() {
                              print_sales = !print_sales;
                            });
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            await prefs.setBool('print_sales', print_sales);
                          },
                          name: "طباعه اجمالي المبيعات",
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
                          status: print_order,
                          Status: () async {
                            setState(() {
                              print_order = !print_order;
                            });
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            await prefs.setBool('print_order', print_order);
                          },
                          name: "طباعه الطلبيه",
                        ),
                        SizedBox(
                          height: 10,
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
