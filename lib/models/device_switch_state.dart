class DeviceSwitchState {
  const DeviceSwitchState({
    this.light = false,
    this.fan = false,
    this.socket = false,
    this.ac = false,
  });

  final bool light;
  final bool fan;
  final bool socket;
  final bool ac;

  DeviceSwitchState copyWith({bool? light, bool? fan, bool? socket, bool? ac}) {
    return DeviceSwitchState(
      light: light ?? this.light,
      fan: fan ?? this.fan,
      socket: socket ?? this.socket,
      ac: ac ?? this.ac,
    );
  }

  bool getByKey(String key) {
    switch (key) {
      case 'light':
        return light;
      case 'fan':
        return fan;
      case 'socket':
        return socket;
      case 'ac':
        return ac;
      default:
        return false;
    }
  }

  DeviceSwitchState setByKey(String key, bool value) {
    switch (key) {
      case 'light':
        return copyWith(light: value);
      case 'fan':
        return copyWith(fan: value);
      case 'socket':
        return copyWith(socket: value);
      case 'ac':
        return copyWith(ac: value);
      default:
        return this;
    }
  }

  static DeviceSwitchState fromGpioLines(
    Iterable<String> lines, {
    DeviceSwitchState fallback = const DeviceSwitchState(),
  }) {
    bool? light;
    bool? fan;
    bool? socket;
    bool? ac;

    for (final String rawLine in lines) {
      final String line = rawLine.trim();
      if (line.startsWith('GPIO28=')) light = line.endsWith('1');
      if (line.startsWith('GPIO29=')) fan = line.endsWith('1');
      if (line.startsWith('GPIO31=')) socket = line.endsWith('1');
      if (line.startsWith('GPIO34=')) ac = line.endsWith('1');
    }

    return fallback.copyWith(
      light: light ?? fallback.light,
      fan: fan ?? fallback.fan,
      socket: socket ?? fallback.socket,
      ac: ac ?? fallback.ac,
    );
  }
}
