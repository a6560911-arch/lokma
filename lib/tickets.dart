import 'dart:convert';
import 'dart:typed_data';

import 'secure_store.dart';

/// Ticket payload: a compact, signed copy of the booking. The signature is an
/// HMAC-SHA256 over the booking fields with a key kept in the device keystore,
/// so a ticket cannot be made up or edited by hand.
const String kTicketPrefix = 'LKM1';

String ticketBody({
  required String code,
  required String restId,
  required String date,
  required String time,
  required int guests,
  required String tableId,
}) =>
    '$code|$restId|$date|$time|$guests|$tableId';

String ticketSignature(Uint8List key, String body) {
  final mac = Crypto.hmac(key, Uint8List.fromList(utf8.encode(body)));
  return Crypto.hex(mac.sublist(0, 8));
}

String ticketText(Uint8List key, String body) =>
    '$kTicketPrefix|$body|${ticketSignature(key, body)}';

class ParsedTicket {
  final bool ok;
  final String? body;
  final String? signature;
  final String? code;
  const ParsedTicket({required this.ok, this.body, this.signature, this.code});
}

ParsedTicket parseTicket(String raw) {
  final parts = raw.trim().split('|');
  if (parts.length != 8 || parts[0] != kTicketPrefix) {
    return const ParsedTicket(ok: false);
  }
  return ParsedTicket(
    ok: true,
    body: parts.sublist(1, 7).join('|'),
    signature: parts[7],
    code: parts[1],
  );
}

/// What the verifier found. status: valid | invalid | unknown | cancelled |
/// expired.
class TicketCheck {
  final String status;
  final String? code;
  final String? restId;
  final String? date;
  final String? time;
  final int? guests;
  final String? tableId;
  const TicketCheck(this.status,
      {this.code, this.restId, this.date, this.time, this.guests, this.tableId});
}
