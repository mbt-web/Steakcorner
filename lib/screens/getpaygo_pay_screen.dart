import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/qr_code.dart';

/// GetPayGo payment, opened from checkout. Pay on the spot from the phone:
/// pick a source, confirm with your 6-digit PIN, get a digital receipt.
/// Demo only: no money moves. Pops with the payment reference when paid.
class GetPayGoPayScreen extends StatefulWidget {
  const GetPayGoPayScreen({super.key, required this.amount, required this.label});

  final int amount;

  /// e.g. "Table 4 · Dine in".
  final String label;

  @override
  State<GetPayGoPayScreen> createState() => _GetPayGoPayScreenState();
}

enum _Step { review, pin, processing, done }

class _GetPayGoPayScreenState extends State<GetPayGoPayScreen> {
  _Step _step = _Step.review;
  String _source = 'GetPayGo wallet';
  String _pin = '';
  String? _ref;

  static const _sources = ['GetPayGo wallet', 'GCash', 'Maya', 'Card •••• 4417'];

  Future<void> _onDigit(String d) async {
    if (_step != _Step.pin || _pin.length >= 6) return;
    setState(() => _pin += d);
    if (_pin.length == 6) {
      final state = AppScope.read(context);
      setState(() => _step = _Step.processing);
      await Future<void>.delayed(const Duration(milliseconds: 1300));
      if (!mounted) return;
      setState(() {
        _ref = state.newPaymentRef();
        _step = _Step.done;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      backgroundColor: GpgColors.night,
      appBar: AppBar(
        backgroundColor: GpgColors.night,
        foregroundColor: Colors.white,
        leading: _step == _Step.done || _step == _Step.processing
            ? const SizedBox.shrink()
            : IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        title: const _GpgWordmark(),
        centerTitle: true,
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: switch (_step) {
            _Step.review => _review(state),
            _Step.pin => _pinPad(),
            _Step.processing => _processing(),
            _Step.done => _done(),
          },
        ),
      ),
    );
  }

  Widget _merchantCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: GpgColors.deep, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.all(4),
            child: Image.asset('assets/brand/logo.png', fit: BoxFit.contain),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('${DemoData.storeName} · ${DemoData.storeBranch}',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(widget.label, style: const TextStyle(color: GpgColors.goldLight, fontSize: 12.5)),
              ],
            ),
          ),
          const Icon(Icons.verified, color: GpgColors.gold),
        ],
      ),
    );
  }

  Widget _review(AppState state) {
    return ListView(
      key: const ValueKey('review'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        _merchantCard(),
        const SizedBox(height: 28),
        const Text('AMOUNT TO PAY',
            textAlign: TextAlign.center,
            style: TextStyle(color: GpgColors.goldLight, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2)),
        const SizedBox(height: 6),
        Text('${peso(widget.amount)}.00',
            textAlign: TextAlign.center,
            style: const TextStyle(color: GpgColors.gold, fontSize: 44, fontWeight: FontWeight.w900)),
        const SizedBox(height: 28),
        const Text('PAY WITH',
            style: TextStyle(color: GpgColors.goldLight, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2)),
        const SizedBox(height: 8),
        for (final s in _sources)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: _source == s ? GpgColors.cream : Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _source = s),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _source == s ? GpgColors.gold : GpgColors.line, width: 2),
                  ),
                  child: Row(
                    children: [
                      Icon(_source == s ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                          color: _source == s ? GpgColors.goldDeep : GpgColors.muted),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(s,
                            style: const TextStyle(fontWeight: FontWeight.w800, color: GpgColors.night, fontSize: 15)),
                      ),
                      if (s == 'GetPayGo wallet')
                        Text('Balance ${peso(state.gpgBalance)}',
                            style: const TextStyle(color: GpgColors.muted, fontSize: 12.5, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 20),
        SizedBox(
          height: 56,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: GpgColors.gold,
              foregroundColor: GpgColors.night,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
            ),
            onPressed: () => setState(() => _step = _Step.pin),
            child: Text('Pay ${peso(widget.amount)}.00', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Secured by GetPayGo · Demo: no money is charged',
            textAlign: TextAlign.center, style: TextStyle(color: GpgColors.muted, fontSize: 12)),
      ],
    );
  }

  Widget _pinPad() {
    Widget padKey(String label, {VoidCallback? onTap, IconData? icon}) => Expanded(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Material(
              color: GpgColors.deep,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: onTap ?? () => _onDigit(label),
                child: SizedBox(
                  height: 62,
                  child: Center(
                    child: icon != null
                        ? Icon(icon, color: Colors.white)
                        : Text(label, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ),
          ),
        );

    return Padding(
      key: const ValueKey('pin'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        children: [
          Text('Enter your GetPayGo PIN to pay ${peso(widget.amount)}.00',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('via $_source', style: const TextStyle(color: GpgColors.goldLight, fontSize: 13)),
          const SizedBox(height: 26),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 6; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 7),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length ? GpgColors.gold : Colors.transparent,
                    border: Border.all(color: GpgColors.gold, width: 2),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Demo: tap any 6 digits', style: TextStyle(color: GpgColors.muted, fontSize: 12)),
          const Spacer(),
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ])
            Row(children: [for (final d in row) padKey(d)]),
          Row(
            children: [
              padKey('', icon: Icons.fingerprint, onTap: () async {
                // Demo: fingerprint fills the PIN.
                for (var i = _pin.length; i < 6; i++) {
                  await _onDigit('0');
                }
              }),
              padKey('0'),
              padKey('', icon: Icons.backspace_outlined, onTap: () {
                if (_pin.isNotEmpty) setState(() => _pin = _pin.substring(0, _pin.length - 1));
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _processing() {
    return const Center(
      key: ValueKey('processing'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 56, height: 56, child: CircularProgressIndicator(color: GpgColors.gold, strokeWidth: 4)),
          SizedBox(height: 18),
          Text('Paying Steak Corner…', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _done() {
    return ListView(
      key: const ValueKey('done'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: Color(0xFF16A34A),
            child: Icon(Icons.check, color: Colors.white, size: 46),
          ),
        ),
        const SizedBox(height: 14),
        const Text('Payment successful',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text('${peso(widget.amount)}.00 to ${DemoData.storeName} · ${widget.label}',
            textAlign: TextAlign.center, style: const TextStyle(color: GpgColors.goldLight)),
        const SizedBox(height: 22),
        Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
            child: Column(
              children: [
                const DemoQr(size: 190, seed: 11),
                const SizedBox(height: 10),
                const Text('DIGITAL RECEIPT',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2, color: GpgColors.goldDeep)),
                const SizedBox(height: 2),
                Text(_ref ?? '', style: const TextStyle(fontWeight: FontWeight.w800, color: GpgColors.night)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: GpgColors.deep, borderRadius: BorderRadius.circular(16)),
          child: const Row(
            children: [
              Icon(Icons.notifications_active, color: GpgColors.gold),
              SizedBox(width: 10),
              Expanded(
                child: Text('Steak Corner staff can see your payment now. No need to line up at the cashier.',
                    style: TextStyle(color: Colors.white, fontSize: 13, height: 1.3)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          height: 56,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: GpgColors.gold,
              foregroundColor: GpgColors.night,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
            ),
            onPressed: () => Navigator.pop(context, _ref),
            child: const Text('Back to Steak Corner', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          ),
        ),
      ],
    );
  }
}

class _GpgWordmark extends StatelessWidget {
  const _GpgWordmark();

  @override
  Widget build(BuildContext context) {
    return const Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'GET', style: TextStyle(color: GpgColors.gold)),
          TextSpan(text: 'PAYGO', style: TextStyle(color: Colors.white)),
        ],
      ),
      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1, fontStyle: FontStyle.italic),
    );
  }
}
