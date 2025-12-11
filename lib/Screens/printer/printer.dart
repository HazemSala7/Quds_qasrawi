// import 'package:flutter/material.dart';
// import 'package:blue_print_pos/blue_print_pos.dart';
// import 'package:blue_print_pos/models/models.dart';
// import 'package:blue_print_pos/receipt/receipt.dart';

// class PrinterPage extends StatefulWidget {
//   const PrinterPage({Key? key}) : super(key: key);

//   @override
//   State<PrinterPage> createState() => _PrinterPageState();
// }

// class _PrinterPageState extends State<PrinterPage> {
//   @override
//   final BluePrintPos _bluePrintPos = BluePrintPos.instance;
//   List<BlueDevice> _blueDevices = <BlueDevice>[];
//   BlueDevice? _selectedDevice;
//   bool _isLoading = false;
//   int _loadingAtIndex = -1;
//   Widget build(BuildContext context) {
//     return Scaffold(
//       floatingActionButton: FloatingActionButton(
//         onPressed: _isLoading ? null : _onScanPressed,
//         child: const Icon(Icons.search),
//         backgroundColor: _isLoading ? Colors.grey : Colors.blue,
//       ),
//       appBar: AppBar(),
//       body: SingleChildScrollView(
//         child: _isLoading && _blueDevices.isEmpty
//             ? const Center(
//                 child: CircularProgressIndicator(
//                   valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
//                 ),
//               )
//             : _blueDevices.isNotEmpty
//                 ? SingleChildScrollView(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: <Widget>[
//                         Column(
//                           children: List<Widget>.generate(_blueDevices.length,
//                               (int index) {
//                             return Row(
//                               children: <Widget>[
//                                 Expanded(
//                                   child: GestureDetector(
//                                     onTap: _blueDevices[index].address ==
//                                             (_selectedDevice?.address ?? '')
//                                         ? _onDisconnectDevice
//                                         : () => _onSelectDevice(index),
//                                     child: Padding(
//                                       padding: const EdgeInsets.all(8.0),
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: <Widget>[
//                                           Text(
//                                             _blueDevices[index].name,
//                                             style: TextStyle(
//                                               color: _selectedDevice?.address ==
//                                                       _blueDevices[index]
//                                                           .address
//                                                   ? Colors.blue
//                                                   : Colors.black,
//                                               fontSize: 20,
//                                               fontWeight: FontWeight.w500,
//                                             ),
//                                           ),
//                                           Text(
//                                             _blueDevices[index].address,
//                                             style: TextStyle(
//                                               color: _selectedDevice?.address ==
//                                                       _blueDevices[index]
//                                                           .address
//                                                   ? Colors.blueGrey
//                                                   : Colors.grey,
//                                               fontSize: 14,
//                                               fontWeight: FontWeight.w500,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 if (_loadingAtIndex == index && _isLoading)
//                                   Container(
//                                     height: 24.0,
//                                     width: 24.0,
//                                     margin: const EdgeInsets.only(right: 8.0),
//                                     child: const CircularProgressIndicator(
//                                       valueColor: AlwaysStoppedAnimation<Color>(
//                                         Colors.blue,
//                                       ),
//                                     ),
//                                   ),
//                                 if (!_isLoading &&
//                                     _blueDevices[index].address ==
//                                         (_selectedDevice?.address ?? ''))
//                                   TextButton(
//                                     onPressed: () async {
//                                       // final doc = pw.Document();

//                                       // await Printing.sharePdf(
//                                       //     bytes: await doc.save(),
//                                       //     filename: 'my-document.pdf');

//                                       await _onPrintReceipt();
//                                     },
//                                     child: Container(
//                                       color: _selectedDevice == null
//                                           ? Colors.grey
//                                           : Colors.blue,
//                                       padding: const EdgeInsets.all(8.0),
//                                       child: const Text(
//                                         'Test Print',
//                                         style: TextStyle(color: Colors.white),
//                                       ),
//                                     ),
//                                     style: ButtonStyle(
//                                       backgroundColor: MaterialStateProperty
//                                           .resolveWith<Color>(
//                                         (Set<MaterialState> states) {
//                                           if (states.contains(
//                                               MaterialState.pressed)) {
//                                             return Theme.of(context)
//                                                 .colorScheme
//                                                 .primary
//                                                 .withOpacity(0.5);
//                                           }
//                                           return Theme.of(context).primaryColor;
//                                         },
//                                       ),
//                                     ),
//                                   ),
//                               ],
//                             );
//                           }),
//                         ),
//                       ],
//                     ),
//                   )
//                 : Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: const <Widget>[
//                         Text(
//                           'Scan bluetooth device',
//                           style: TextStyle(fontSize: 24, color: Colors.blue),
//                         ),
//                         Text(
//                           'Press button scan',
//                           style: TextStyle(fontSize: 14, color: Colors.grey),
//                         ),
//                       ],
//                     ),
//                   ),
//       ),
//     );
//   }

//   _onScanPressed() async {
//     setState(() => _isLoading = true);
//     _bluePrintPos.scan().then((List<BlueDevice> devices) {
//       if (devices.isNotEmpty) {
//         setState(() {
//           _blueDevices = devices;
//           _isLoading = false;
//         });
//       } else {
//         setState(() => _isLoading = false);
//       }
//     });
//   }

//   void _onDisconnectDevice() {
//     _bluePrintPos.disconnect().then((ConnectionStatus status) {
//       if (status == ConnectionStatus.disconnect) {
//         setState(() {
//           _selectedDevice = null;
//         });
//       }
//     });
//   }

//   void _onSelectDevice(int index) {
//     setState(() {
//       _isLoading = true;
//       _loadingAtIndex = index;
//     });
//     final BlueDevice blueDevice = _blueDevices[index];
//     _bluePrintPos.connect(blueDevice).then((ConnectionStatus status) {
//       if (status == ConnectionStatus.connected) {
//         setState(() => _selectedDevice = blueDevice);
//       } else if (status == ConnectionStatus.timeout) {
//         _onDisconnectDevice();
//       } else {
//         print('$runtimeType - something wrong');
//       }
//       setState(() => _isLoading = false);
//     });
//   }

//   Future<void> _onPrintReceipt() async {
//     /// Example for Print Image

//     /// Example for Print Text
//     final ReceiptSectionText receiptText = ReceiptSectionText();

//     // receiptText.addImage(
//     //   base64.encode(Uint8List.view(logoBytes.buffer)),
//     //   width: 150,
//     // );

//     // receiptText.addLeftRightText('Time', '04/06/21, 10:00',
//     //     leftStyle: ReceiptTextStyleType.bold);
//     // receiptText.addText('هذا مثال للغه العربيه',
//     //     size: ReceiptTextSizeType.extraLarge,
//     //     alignment: ReceiptAlignment.center);
//     String pname = "جل سليكون مثبت للشعر 500مل زهر";
//     receiptText.addText("أسم الزبون : حازم صلاح");
//     receiptText.addText(
//         "المنتج  &nbsp;&nbsp; الكميه &nbsp;&nbsp; السعر  &nbsp; &nbsp; المبلغ",
//         size: ReceiptTextSizeType.medium,
//         alignment: ReceiptAlignment.center);
//     receiptText.addText(
//         "ــــــــــــــــــــــــــــــــــــــــــــــــــــــــــ",
//         size: ReceiptTextSizeType.medium,
//         alignment: ReceiptAlignment.center);

//     for (int i = 0; i < 5; i++) {
//       receiptText.addText(
//           "${pname.length > 7 ? pname.substring(
//                 0,
//                 7,
//               ) + '..' : pname} &nbsp;&nbsp;&nbsp; 5 &nbsp;&nbsp;&nbsp; &nbsp; 150  &nbsp;&nbsp;&nbsp;&nbsp; 1500",
//           size: ReceiptTextSizeType.medium,
//           alignment: ReceiptAlignment.center);
//       receiptText.addText(pname.length > 7 ? pname.substring(7) : pname);
//       receiptText.addText(
//           "ــــــــــــــــــــــــــــــــــــــــــــــــــــــــــ",
//           size: ReceiptTextSizeType.medium,
//           alignment: ReceiptAlignment.center);
//     }

//     receiptText.addText(
//       'المجموع النهائي : 4550',
//       alignment: ReceiptAlignment.right,
//       size: ReceiptTextSizeType.medium,
//       // style: ReceiptTextStyleType.bold,
//     );
//     await _bluePrintPos.printReceiptText(receiptText);

//     // Text after QR
//     final ReceiptSectionText receiptSecondText = ReceiptSectionText();
//     receiptSecondText.addText('Powered By Hazem Salah',
//         size: ReceiptTextSizeType.large);
//     // receiptSecondText.addSpacer();
//     await _bluePrintPos.printReceiptText(receiptSecondText, feedCount: 1);
//   }
// }
