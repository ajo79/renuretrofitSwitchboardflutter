import 'package:flutter/material.dart';

import '../../core/app_constants.dart';
import '../../services/ble_provisioning_service.dart';
import '../../services/preferences_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _ssidController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final PreferencesService _preferencesService = PreferencesService();
  final BleProvisioningService _bleService = BleProvisioningService();

  bool _busySb1 = false;
  bool _busySb2 = false;
  String _status = 'Idle';
  String _savedIp1 = '-';
  String _savedIp2 = '-';

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final WifiCredentials creds = await _preferencesService
        .getWifiCredentials();
    final String? ip1 = await _preferencesService.getDevice1Ip();
    final String? ip2 = await _preferencesService.getDevice2Ip();

    if (!mounted) return;
    setState(() {
      _ssidController.text = creds.ssid;
      _passwordController.text = creds.password;
      _savedIp1 = (ip1 != null && ip1.isNotEmpty) ? ip1 : '-';
      _savedIp2 = (ip2 != null && ip2.isNotEmpty) ? ip2 : '-';
    });
  }

  Future<void> _provisionDevice(bool isSb1) async {
    final String ssid = _ssidController.text.trim();
    final String pass = _passwordController.text.trim();
    if (ssid.isEmpty || pass.isEmpty) {
      setState(() => _status = 'Enter SSID & Password');
      return;
    }

    setState(() {
      if (isSb1) {
        _busySb1 = true;
      } else {
        _busySb2 = true;
      }
      _status = 'Starting BLE provisioning...';
    });

    await _preferencesService.saveWifiCredentials(ssid, pass);

    try {
      final String ip = await _bleService.provisionDevice(
        targetMac: isSb1 ? AppConstants.macDevice1 : AppConstants.macDevice2,
        ssid: ssid,
        password: pass,
        onStatus: (String message) {
          if (!mounted) return;
          setState(() => _status = message);
        },
      );

      if (ip.isNotEmpty) {
        if (isSb1) {
          await _preferencesService.setDevice1Ip(ip);
        } else {
          await _preferencesService.setDevice2Ip(ip);
        }
      }

      await _loadSavedData();
      if (!mounted) return;
      setState(() {
        _status = ip.isEmpty
            ? 'Credentials sent, but no IP received for ${isSb1 ? "SB1" : "SB2"}.'
            : 'Provisioning successful for ${isSb1 ? "SB1" : "SB2"}.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          if (isSb1) {
            _busySb1 = false;
          } else {
            _busySb2 = false;
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _ssidController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSuccess = _status.toLowerCase().contains('successful');
    final bool isError = _status.toLowerCase().contains('error');

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'BLE Provisioning',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: const Color(0xFF164BAA),
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            _buildSection(
              child: Column(
                children: <Widget>[
                  TextField(
                    controller: _ssidController,
                    decoration: const InputDecoration(labelText: 'SSID'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passwordController,
                    decoration: const InputDecoration(labelText: 'Password'),
                    obscureText: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildActionRow(
              title: 'SB1',
              busy: _busySb1,
              onConnect: () => _provisionDevice(true),
              onSend: () => _provisionDevice(true),
              savedIp: _savedIp1,
            ),
            const SizedBox(height: 10),
            _buildActionRow(
              title: 'SB2',
              busy: _busySb2,
              onConnect: () => _provisionDevice(false),
              onSend: () => _provisionDevice(false),
              savedIp: _savedIp2,
            ),
            const SizedBox(height: 14),
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSuccess
                    ? const Color(0x1C228A41)
                    : isError
                    ? const Color(0x1CCE4B4B)
                    : const Color(0x1A2F61CD),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSuccess
                      ? const Color(0x6A2A9B47)
                      : isError
                      ? const Color(0x6ACC4B4B)
                      : const Color(0x6A4D72BF),
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  _status,
                  key: ValueKey<String>(_status),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isSuccess
                        ? const Color(0xFF1F6F34)
                        : isError
                        ? const Color(0xFF983A3A)
                        : const Color(0xFF2F548C),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Colors.white, Color(0xFFF7FAFF)],
        ),
        border: Border.all(color: const Color(0x1F2B64C2)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            blurRadius: 16,
            offset: Offset(0, 8),
            color: Color(0x162B60C5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildActionRow({
    required String title,
    required bool busy,
    required VoidCallback onConnect,
    required VoidCallback onSend,
    required String savedIp,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, busy ? -2 : 0, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: busy ? const Color(0x664D73C8) : const Color(0x1A000000),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                '$title Provisioning',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: const Color(0x162B60C4),
                ),
                child: Text(
                  'IP: $savedIp',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF34558A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: busy ? null : onConnect,
            icon: const Icon(Icons.search),
            label: Text('Connect $title'),
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: busy ? null : onSend,
            icon: const Icon(Icons.send),
            label: Text('Send SSID PASS $title'),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: busy
                ? const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: LinearProgressIndicator(minHeight: 6),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
