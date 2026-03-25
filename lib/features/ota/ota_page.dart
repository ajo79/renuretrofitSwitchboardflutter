import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../services/ota_service.dart';
import '../../services/preferences_service.dart';

class OtaPage extends StatefulWidget {
  const OtaPage({super.key});

  @override
  State<OtaPage> createState() => _OtaPageState();
}

class _OtaPageState extends State<OtaPage> {
  final TextEditingController _ipController = TextEditingController();
  final PreferencesService _preferencesService = PreferencesService();
  final OtaService _otaService = OtaService();

  File? _firmwareFile;
  String _fileName = 'No file selected';
  int _progress = 0;
  String _status = 'Ready';
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadDefaultIp();
  }

  Future<void> _loadDefaultIp() async {
    final String? ip1 = await _preferencesService.getDevice1Ip();
    final String? ip2 = await _preferencesService.getDevice2Ip();
    if (!mounted) return;
    _ipController.text = (ip1 != null && ip1.isNotEmpty) ? ip1 : (ip2 ?? '');
  }

  Future<void> _selectFile() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: <String>['bin', 'img', 'hex', 'ota'],
    );

    if (result == null ||
        result.files.isEmpty ||
        result.files.single.path == null) {
      return;
    }

    setState(() {
      _firmwareFile = File(result.files.single.path!);
      _fileName = result.files.single.name;
      _status = 'Firmware selected';
    });
  }

  Future<void> _startUpload() async {
    if (_isUploading) return;
    final String ip = _ipController.text.trim();

    if (ip.isEmpty) {
      setState(() => _status = 'Please enter device IP');
      return;
    }
    if (_firmwareFile == null) {
      setState(() => _status = 'No firmware file selected');
      return;
    }

    setState(() {
      _isUploading = true;
      _progress = 0;
      _status = 'Starting OTA...';
    });

    final OtaUploadResult result = await _otaService.uploadFirmware(
      ip: ip,
      firmwareFile: _firmwareFile!,
      onProgress: (int value) {
        if (!mounted) return;
        setState(() => _progress = value);
      },
    );

    if (!mounted) return;
    setState(() {
      _isUploading = false;
      _status = result.message;
    });
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSuccess = _status.toLowerCase().contains('success');
    final bool isError =
        _status.toLowerCase().contains('error') ||
        _status.toLowerCase().contains('failed');

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _buildTitle(),
            const SizedBox(height: 14),
            _buildPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextField(
                    controller: _ipController,
                    decoration: const InputDecoration(
                      labelText: 'Device IP Address',
                    ),
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _isUploading ? null : _selectFile,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Select Firmware File'),
                  ),
                  const SizedBox(height: 10),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.25),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                    child: Text(
                      _fileName,
                      key: ValueKey<String>(_fileName),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF4E5E75),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _buildPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    tween: Tween<double>(
                      begin: 0,
                      end: _isUploading ? (_progress / 100) : 0,
                    ),
                    builder: (context, value, child) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: _isUploading ? value : 0,
                              minHeight: 12,
                              color: const Color(0xFF2A67DA),
                              backgroundColor: const Color(0xFFDDE7FF),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isUploading ? '${(value * 100).round()}%' : '0%',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: const Color(0xFF5A6880),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: isSuccess
                          ? const Color(0x1E1E8E3E)
                          : isError
                          ? const Color(0x1ED44343)
                          : const Color(0x182960CC),
                      border: Border.all(
                        color: isSuccess
                            ? const Color(0x622E9A4A)
                            : isError
                            ? const Color(0x62CA4A4A)
                            : const Color(0x624B6EBE),
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Text(
                        _status,
                        key: ValueKey<String>(_status),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isSuccess
                              ? const Color(0xFF1E6D31)
                              : isError
                              ? const Color(0xFF963434)
                              : const Color(0xFF345489),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _isUploading ? null : _startUpload,
                    icon: const Icon(Icons.system_update_alt),
                    label: Text(
                      _isUploading ? 'Uploading...' : 'Start OTA Update',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        'OTA Firmware Update',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: const Color(0xFF174BA9),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildPanel({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFFFFFF), Color(0xFFF7FAFF)],
        ),
        border: Border.all(color: const Color(0x1F2C67C6)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            blurRadius: 18,
            spreadRadius: 1,
            offset: Offset(0, 8),
            color: Color(0x1A2C61C3),
          ),
        ],
      ),
      child: child,
    );
  }
}
