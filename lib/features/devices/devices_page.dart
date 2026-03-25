import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_constants.dart';
import '../../models/device_switch_state.dart';
import '../../services/preferences_service.dart';
import '../../services/tcp_device_service.dart';
import 'widgets/device_switch_card.dart';

class DevicesPage extends StatefulWidget {
  const DevicesPage({super.key});

  @override
  State<DevicesPage> createState() => _DevicesPageState();
}

class _DevicesPageState extends State<DevicesPage> {
  final PreferencesService _preferencesService = PreferencesService();
  final TcpDeviceService _tcpDeviceService = TcpDeviceService();

  String? _device1Ip;
  String? _device2Ip;
  bool _sb1Online = false;
  bool _sb2Online = false;
  bool _loading = true;
  bool _animateCards = false;

  DeviceSwitchState _sb1State = const DeviceSwitchState();
  DeviceSwitchState _sb2State = const DeviceSwitchState();

  Timer? _pingTimer;
  Timer? _statusTimer;
  bool _syncInProgress = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadIps();
    await _refreshConnectivity();
    await _refreshStatuses();
    _startTimers();
    if (mounted) {
      setState(() {
        _loading = false;
      });
      Future<void>.delayed(const Duration(milliseconds: 90), () {
        if (!mounted) return;
        setState(() => _animateCards = true);
      });
    }
  }

  Future<void> _loadIps() async {
    final String? ip1 = await _preferencesService.getDevice1Ip();
    final String? ip2 = await _preferencesService.getDevice2Ip();
    if (!mounted) return;
    setState(() {
      _device1Ip = ip1;
      _device2Ip = ip2;
    });
  }

  void _startTimers() {
    _pingTimer?.cancel();
    _statusTimer?.cancel();

    _pingTimer = Timer.periodic(AppConstants.pingInterval, (_) {
      _refreshConnectivity();
    });
    _statusTimer = Timer.periodic(AppConstants.statusPollInterval, (_) {
      _refreshStatuses();
    });
  }

  Future<void> _refreshConnectivity() async {
    if (!mounted) return;
    final bool sb1 = await _tcpDeviceService.ping(_device1Ip);
    final bool sb2 = await _tcpDeviceService.ping(_device2Ip);
    if (!mounted) return;
    setState(() {
      _sb1Online = sb1;
      _sb2Online = sb2;
    });
  }

  Future<void> _refreshStatuses() async {
    if (_syncInProgress) return;
    _syncInProgress = true;

    try {
      final Future<DeviceSwitchState?> sb1Future =
          _device1Ip == null || _device1Ip!.isEmpty
          ? Future<DeviceSwitchState?>.value(null)
          : _tcpDeviceService.fetchStatus(_device1Ip!);

      final Future<DeviceSwitchState?> sb2Future =
          _device2Ip == null || _device2Ip!.isEmpty
          ? Future<DeviceSwitchState?>.value(null)
          : _tcpDeviceService.fetchStatus(_device2Ip!);

      final List<DeviceSwitchState?> results = await Future.wait(
        <Future<DeviceSwitchState?>>[sb1Future, sb2Future],
      );

      if (!mounted) return;
      setState(() {
        if (results[0] != null) _sb1State = results[0]!;
        if (results[1] != null) _sb2State = results[1]!;
      });
    } finally {
      _syncInProgress = false;
    }
  }

  Future<void> _toggleSwitch({
    required bool isSb1,
    required String key,
    required bool value,
  }) async {
    final String? ip = isSb1 ? _device1Ip : _device2Ip;
    if (ip == null || ip.isEmpty) {
      _showSnack(
        'IP for ${isSb1 ? "SB1" : "SB2"} is not set. Provision first.',
      );
      return;
    }

    setState(() {
      if (isSb1) {
        _sb1State = _sb1State.setByKey(key, value);
      } else {
        _sb2State = _sb2State.setByKey(key, value);
      }
    });

    final String command = _commandForKey(key, value);
    try {
      await _tcpDeviceService.sendCommand(ip: ip, command: command);
    } catch (e) {
      _showSnack('Failed to send command to $ip');
      await _refreshStatuses();
    }
  }

  String _commandForKey(String key, bool on) {
    final String suffix = on ? 'ON' : 'OFF';
    switch (key) {
      case 'light':
        return 'GPIO1_$suffix';
      case 'fan':
        return 'GPIO2_$suffix';
      case 'socket':
        return 'GPIO3_$suffix';
      case 'ac':
        return 'GPIO4_$suffix';
      default:
        return 'GPIO1_$suffix';
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _pingTimer?.cancel();
    _statusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          await _loadIps();
          await _refreshConnectivity();
          await _refreshStatuses();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          children: <Widget>[
            _buildHeader(),
            const SizedBox(height: 16),
            _buildGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFEFF5FF), Color(0xFFFFFFFF)],
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            blurRadius: 20,
            color: Color(0x1A2E5AC2),
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          const Expanded(
            child: Text(
              'Switchboard Status',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
          ),
          _buildWifiPill('SB1', _sb1Online),
          const SizedBox(width: 8),
          _buildWifiPill('SB2', _sb2Online),
        ],
      ),
    );
  }

  Widget _buildWifiPill(String label, bool online) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: online ? const Color(0x1C2EA448) : const Color(0x16A33A3A),
        border: Border.all(
          color: online ? const Color(0x662EA448) : const Color(0x66B95A5A),
        ),
      ),
      child: Row(
        children: <Widget>[
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: Image.asset(
              online
                  ? 'assets/images/ic_wifi_on.png'
                  : 'assets/images/ic_wifi_off.png',
              key: ValueKey<bool>(online),
              width: 18,
              height: 18,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: online ? const Color(0xFF2C7E3C) : const Color(0xFF8E3D3D),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    final List<_SwitchItem> items = <_SwitchItem>[
      _SwitchItem(
        'assets/images/ic_lightbulb.png',
        'Light SB1',
        _sb1State.light,
        true,
        'light',
      ),
      _SwitchItem(
        'assets/images/ic_fan.png',
        'Fan SB1',
        _sb1State.fan,
        true,
        'fan',
      ),
      _SwitchItem(
        'assets/images/ic_socket.png',
        'Socket SB1',
        _sb1State.socket,
        true,
        'socket',
      ),
      _SwitchItem(
        'assets/images/ic_ac_blue.png',
        'AC SB1',
        _sb1State.ac,
        true,
        'ac',
      ),
      _SwitchItem(
        'assets/images/ic_lightbulb.png',
        'Light SB2',
        _sb2State.light,
        false,
        'light',
      ),
      _SwitchItem(
        'assets/images/ic_fan.png',
        'Fan SB2',
        _sb2State.fan,
        false,
        'fan',
      ),
      _SwitchItem(
        'assets/images/ic_socket.png',
        'Socket SB2',
        _sb2State.socket,
        false,
        'socket',
      ),
      _SwitchItem(
        'assets/images/ic_ac_blue.png',
        'AC SB2',
        _sb2State.ac,
        false,
        'ac',
      ),
    ];

    return GridView.builder(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.93,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (BuildContext context, int index) {
        final _SwitchItem item = items[index];
        final bool online = item.isSb1 ? _sb1Online : _sb2Online;
        return DeviceSwitchCard(
          iconAsset: item.icon,
          title: item.title,
          value: item.value,
          animateIn: _animateCards,
          delayIndex: index,
          isOnline: online,
          onChanged: (bool value) =>
              _toggleSwitch(isSb1: item.isSb1, key: item.key, value: value),
        );
      },
    );
  }
}

class _SwitchItem {
  const _SwitchItem(this.icon, this.title, this.value, this.isSb1, this.key);

  final String icon;
  final String title;
  final bool value;
  final bool isSb1;
  final String key;
}
