import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'data.dart';
import 'state.dart';
import 'tickets.dart';
import 'widgets.dart';

/// Scans a booking ticket with the camera and checks its signature and the
/// booking behind it.
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});
  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  late final MobileScannerController _ctrl = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  TicketCheck? _result;
  String? _raw;
  String? _cameraError;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_result != null) return;
    String? raw;
    for (final b in capture.barcodes) {
      if (b.rawValue != null && b.rawValue!.isNotEmpty) {
        raw = b.rawValue;
        break;
      }
    }
    if (raw == null) return;
    final a = Scope.of(context);
    final check = a.checkTicket(raw);
    setState(() {
      _raw = raw;
      _result = check;
    });
    _ctrl.stop();
  }

  void _again() {
    setState(() {
      _result = null;
      _raw = null;
    });
    _ctrl.start();
  }

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(a.t('verify_ticket'))),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 6, 20, 30), children: [
        Text(a.t('verify_sub'),
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.6)),
        const SizedBox(height: 16),
        Container(
          height: 330,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 8))],
          ),
          clipBehavior: Clip.antiAlias,
          child: _result != null
              ? _resultView(a, _result!)
              : Stack(alignment: Alignment.center, children: [
                  MobileScanner(
                    controller: _ctrl,
                    onDetect: _onDetect,
                    errorBuilder: (c, err) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted && _cameraError != err.errorCode.name) {
                          setState(() => _cameraError = err.errorCode.name);
                        }
                      });
                      return Container(
                        color: Colors.black,
                        padding: const EdgeInsets.all(20),
                        child: Center(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.no_photography_outlined, color: Colors.white54, size: 42),
                            const SizedBox(height: 10),
                            Text(a.t('no_camera'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70, height: 1.5)),
                          ]),
                        ),
                      );
                    },
                  ),
                  IgnorePointer(
                    child: Container(
                      width: 210,
                      height: 210,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                    ),
                  ),
                ]),
        ),
        const SizedBox(height: 16),
        if (_result != null)
          RedButton(a.t('scan_again'), _again, icon: Icons.qr_code_scanner_rounded)
        else
          Center(
            child: Text(a.t('scan_hint'),
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5)),
          ),
        if (_raw != null) ...[
          const SizedBox(height: 18),
          Text(a.t('ticket_content'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(14)),
            child: Text(_raw!,
                style: const TextStyle(fontSize: 11.5, height: 1.5),
                textDirection: TextDirection.ltr),
          ),
        ],
      ]),
    );
  }

  Widget _resultView(AppState a, TicketCheck r) {
    final ok = r.status == 'valid';
    final color = ok ? kGreen : kRed;
    final label = switch (r.status) {
      'valid' => a.t('ticket_valid'),
      'cancelled' => a.t('ticket_cancelled'),
      'expired' => a.t('ticket_expired'),
      'unknown' => a.t('ticket_unknown'),
      _ => a.t('ticket_invalid'),
    };
    final detail = switch (r.status) {
      'valid' => a.t('ticket_valid_d'),
      'cancelled' => a.t('ticket_cancelled_d'),
      'expired' => a.t('ticket_expired_d'),
      'unknown' => a.t('ticket_unknown_d'),
      _ => a.t('ticket_invalid_d'),
    };
    final rest = r.restId == null ? null : restOf(r.restId!);
    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.all(18),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: color.withOpacity(0.14), shape: BoxShape.circle),
          child: Icon(ok ? Icons.verified_rounded : Icons.gpp_bad_rounded, color: color, size: 38),
        ),
        const SizedBox(height: 12),
        Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
        const SizedBox(height: 6),
        Text(detail,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600, height: 1.5)),
        if (rest != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: color.withOpacity(0.07), borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              Text(a.restName(rest),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
              const SizedBox(height: 4),
              Text(
                '${a.digits(r.code ?? '')} · ${a.digits(r.date ?? '')} · ${a.digits(r.time ?? '')} · ${a.t('table')} ${a.digits((r.tableId ?? '').replaceFirst('T', ''))}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}
