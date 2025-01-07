import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:quds_yaghmour/Server/domains/domains.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FunctionsAPI {
  String customJsonEncode(Map<String, dynamic> data) {
    return json.encode(data, toEncodable: (value) {
      if (value == null) {
        return null;
      }
      return value;
    });
  }

  Future<Map<String, dynamic>> getRequest(String API_URL,
      {Map<String, dynamic>? jsonData, int? page}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    // Clone headers to add conditional token
    var requestHeaders = {
      'Content-Type': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      requestHeaders['Authorization'] = 'Bearer $token';
    }

    // Append page parameter to the URL if provided
    if (page != null) {
      API_URL = '$API_URL?page=$page';
    }

    var response;
    try {
      if (jsonData != null) {
        final request = http.Request('GET', Uri.parse(API_URL));
        request.headers.addAll(requestHeaders);
        request.body = customJsonEncode(jsonData);

        // Apply timeout to the send and stream operations
        var streamedResponse =
            await request.send().timeout(Duration(milliseconds: 150000000));
        response = await http.Response.fromStream(streamedResponse);
      } else {
        // Apply timeout to the get operation
        response = await http
            .get(Uri.parse(API_URL), headers: requestHeaders)
            .timeout(Duration(milliseconds: 150000000));
      }

      // Decode the response body
      var res = jsonDecode(response.body);
      return res;
    } catch (e) {
      // Handle timeout and other errors
      print("Error during getRequest: $e");
      throw Exception('Request failed: $e');
    }
  }
}

sendSMS(
    {String senderName = "",
    String phoneNumber = "",
    String message = ""}) async {
  final response = await http.get(
    Uri.parse(
        'http://sms.htd.ps/API/SendSMS.aspx?id=604076732bb8dd6b6af738d27669d773&sender=$senderName&to=$phoneNumber&msg=$message'),
  );

  if (response.statusCode == 200) {
    // SMS sent successfully
    print('SMS sent successfully');
  } else {
    // Error occurred while sending SMS
    print('Failed to send SMS');
  }
}

addHistory(
  customerID,
  fCode,
) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  int? company_id = prefs.getInt('company_id');
  int? salesman_id = prefs.getInt('salesman_id');
  var url =
      '${AppLink.addHistory}/${customerID}/${fCode}/${company_id.toString()}/${salesman_id.toString()}';
  final response = await http.post(Uri.parse(url));
  jsonDecode(response.body);
}

updatePrintedValue(
  vansaleFatoraID,
  printed,
) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  int? company_id = prefs.getInt('company_id');
  var url =
      '${AppLink.updatePrintedValue}/${vansaleFatoraID}/${printed}/${company_id.toString()}';
  final response = await http.get(Uri.parse(url));
  jsonDecode(response.body);
}

updateCatchReceiptPrintedValue(
  catchReceiptID,
  printed,
) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  int? company_id = prefs.getInt('company_id');
  var url =
      '${AppLink.updateCatchReceiptPrintedValue}/${catchReceiptID}/${printed}/${company_id.toString()}';
  final response = await http.get(Uri.parse(url));
  jsonDecode(response.body);
}

NavigatorFunction(BuildContext context, Widget Widget) {
  Navigator.push(context, MaterialPageRoute(builder: (context) => Widget));
}
