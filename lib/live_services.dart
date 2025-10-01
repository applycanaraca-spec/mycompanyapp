import 'package:flutter/material.dart';
import 'package:telephony/telephony.dart';
import 'package:call_log/call_log.dart';

class LiveServices {
  static final Telephony telephony = Telephony.instance;

  static Future<void> getCallLogs() async {
    try {
      Iterable<CallLogEntry> entries = await CallLog.get();
      for (var entry in entries) {
        debugPrint('📞 CallLog => Number: ${entry.number}, Duration: ${entry.duration}, Type: ${entry.callType}');
      }
    } catch (e) {
      debugPrint('❌ Call Log Error: $e');
    }
  }

  static void startSmsListener() {
    try {
      telephony.listenIncomingSms(
        onNewMessage: (SmsMessage msg) {
          debugPrint('💬 SMS => From: ${msg.address}, Body: ${msg.body}');
        },
        listenInBackground: false,
      );
    } catch (e) {
      debugPrint('❌ SMS Listener Error: $e');
    }
  }
}