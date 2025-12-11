import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:local_auth/local_auth.dart';
import 'package:quds_yaghmour/Screens/customers/customers.dart';
import 'package:quds_yaghmour/Server/server.dart';
import 'package:quds_yaghmour/Services/AppBar/appbar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../LocalDB/Provider/CartProvider.dart';
import '../../Services/Drawer/drawer.dart';
import '../admin_screen/admin_screen.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscureText = true;
  toggle() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  Future<String?> _getId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      // import 'dart:io'
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor; // unique ID on iOS
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.androidId; // unique ID on Android
    }
  }

  TextEditingController idController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  CartProvider? cartProvider;
  loginFunction() async {
    if (idController.text == "99" && passwordController.text == "qasrawi") {
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => AdminScreen()));
    } else if (idController.text == "98" &&
        passwordController.text == "yagh2255") {
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => AdminScreen()));
    } else if (idController.text == '' || passwordController.text == '') {
      Navigator.of(context, rootNavigator: true).pop();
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
      String? deviceId = await _getId();
      var url = 'http://app.qasrawi.ps:8800/quds_qasrawi/api/login';
      var response = await http.post(Uri.parse(url), body: {
        "name": idController.text,
        "device_id": deviceId,
        "password": passwordController.text,
      });
      var data = jsonDecode(response.body.toString());
      if (data['status'] == 'true') {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        String token = data["data"]['access_token'] ?? "";
        int id = data["data"]['id'] ?? 0;
        int fawater_first_num = data["data"]['fawater_first_num'] ?? 0;
        int qabd_first_num = data["data"]['qabd_first_num'] ?? 0;
        String company_id = data["data"]['company_id'] ?? "0";
        String salesman_id = data["data"]['salesman_id'] ?? "0";
        String store_id = data["data"]['store_id'] ?? "0";
        String just = data["data"]['just'] ?? "no";
        String shop_no = data["data"]['shop_no'] ?? "0";
        if (just == "no") {
          setState(() {
            JUST = true;
          });
        } else {
          setState(() {
            JUST = false;
          });
        }
        await prefs.setString('access_token', token);
        await prefs.setInt('id', id);
        await prefs.setInt('company_id', int.parse(company_id));
        await prefs.setInt('salesman_id', int.parse(salesman_id));
        await prefs.setInt('fawater_first_num', fawater_first_num);
        await prefs.setInt('qabd_first_num', qabd_first_num);
        await prefs.setString('password', passwordController.text);
        await prefs.setString('store_id', store_id);
        await prefs.setString('just', just);
        await prefs.setString('shop_no', shop_no);
        await prefs.setBool('login', true);
        Navigator.of(context, rootNavigator: true).pop();
        cartProvider = Provider.of<CartProvider>(context, listen: false);
        cartProvider!.clearCart();
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (BuildContext context) => Customers(),
          ),
          (route) => false,
        );
        Fluttertoast.showToast(
          msg: 'تم تسجيل الدخول بنجاح',
        );
      } else if (data['message'] == 'Invalid login details') {
        Navigator.of(context, rootNavigator: true).pop();
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              content: Text('الرجاء التأكد من البيانات المدخله'),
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
        Navigator.of(context, rootNavigator: true).pop();
        print('sdfsd');
      }
    }
  }

  final LocalAuthentication auth = LocalAuthentication();
  bool _canCheckBiometrics = false;
  bool _isAuthenticating = false;
  String _authorized = 'Not Authorized';

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    bool canCheckBiometrics;
    try {
      canCheckBiometrics = await auth.canCheckBiometrics;
    } catch (e) {
      canCheckBiometrics = false;
    }
    setState(() {
      _canCheckBiometrics = canCheckBiometrics;
    });
  }

  Future<void> _authenticate() async {
    bool authenticated = false;
    try {
      setState(() {
        _isAuthenticating = true;
        _authorized = 'Authenticating';
      });
      authenticated = await auth.authenticate(
        localizedReason: 'Scan your fingerprint to authenticate',
        options: const AuthenticationOptions(
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
      setState(() {
        _isAuthenticating = false;
        _authorized = 'Authenticating';
      });
    } catch (e) {
      setState(() {
        _isAuthenticating = false;
        _authorized = 'Error - ${e}';
        print("e");
        print(e);
      });
      return;
    }
    setState(() {
      _authorized = authenticated ? 'Authorized' : 'Not Authorized';
    });
    if (authenticated) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      bool? login = await prefs.getBool('login') ?? false;
      String? id = prefs.getString('user_name');
      if (login) {
        String? id = prefs.getString('user_name');
        String? password = prefs.getString('password');
        setState(() {
          idController.text = id.toString();
          passwordController.text = password.toString();
        });
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              content: SizedBox(
                  height: 100,
                  width: 100,
                  child: Center(child: CircularProgressIndicator())),
            );
          },
        );
        loginFunction();
      } else {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              content: SizedBox(
                  height: 100,
                  width: 100,
                  child: Center(child: CircularProgressIndicator())),
            );
          },
        );
        loginFunction();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Main_Color,
      child: SafeArea(
        child: Stack(
          alignment: Alignment.bottomLeft,
          children: [
            Scaffold(
              appBar: AppBar(
                backgroundColor: Main_Color,
                title: Text(
                  'Qasrawi Vansale',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white),
                ),
                elevation: 0,
                centerTitle: true,
              ),
              body: SingleChildScrollView(
                child: Container(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          height: MediaQuery.of(context).size.height * 0.25,
                          width: MediaQuery.of(context).size.width - 80,
                          child: Image.network(
                            'https://logodix.com/logo/543684.jpg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Text(
                          AppLocalizations.of(context)!.login,
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Padding(
                        padding:
                            const EdgeInsets.only(top: 25, right: 15, left: 15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "أسم المستخدم",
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
                            controller: idController,
                            obscureText: false,
                            decoration: InputDecoration(
                              suffixIcon: Padding(
                                padding: const EdgeInsets.only(left: 7),
                                child: Container(
                                    alignment: Alignment.center,
                                    height: 50,
                                    width: 50,
                                    child: Icon(Icons.person, size: 25)),
                              ),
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
                              hintText: "أسم المستخدم",
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding:
                            const EdgeInsets.only(top: 25, right: 15, left: 15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "كلمه المرور",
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
                            controller: passwordController,
                            obscureText: _obscureText,
                            decoration: InputDecoration(
                              suffixIcon: Padding(
                                padding: const EdgeInsets.only(left: 7),
                                child: InkWell(
                                  onTap: () {
                                    toggle();
                                  },
                                  child: Container(
                                    alignment: Alignment.center,
                                    height: 50,
                                    width: 50,
                                    child: Image.asset(
                                      'assets/view.jpeg',
                                      height: 25,
                                      width: 25,
                                      fit: BoxFit.fitWidth,
                                      color: Color(0xffB1B1B1),
                                    ),
                                  ),
                                ),
                              ),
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
                              hintText: "كلمه المرور",
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding:
                            const EdgeInsets.only(right: 15, left: 15, top: 35),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: MaterialButton(
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10))),
                                height: 50,
                                minWidth: double.infinity,
                                color: Color(0xff34568B),
                                textColor: Colors.white,
                                child: Text(
                                  AppLocalizations.of(context)!.login,
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold),
                                ),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        content: SizedBox(
                                            height: 100,
                                            width: 100,
                                            child: Center(
                                                child:
                                                    CircularProgressIndicator())),
                                      );
                                    },
                                  );

                                  loginFunction();
                                },
                              ),
                            ),
                            // SizedBox(
                            //   width: 10,
                            // ),
                            // Expanded(
                            //     child: InkWell(
                            //   onTap: _authenticate,
                            //   child: Container(
                            //     height: 50,
                            //     decoration: BoxDecoration(
                            //         borderRadius: BorderRadius.circular(10),
                            //         gradient: LinearGradient(colors: [
                            //           Color.fromRGBO(83, 89, 219, 1),
                            //           Color.fromRGBO(32, 39, 160, 0.6),
                            //         ])),
                            //     child: Center(
                            //         child: Image.asset(
                            //       "assets/images/biometric.png",
                            //       height: 40,
                            //       width: 40,
                            //       color: Colors.white,
                            //     )),
                            //   ),
                            // ))
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Material(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  "6.0.0+2",
                  style: TextStyle(
                      color: Main_Color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
