import 'package:app/domain/entities/serial_device.dart';
import 'package:app/injection/app_dependencies.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/presentation/controllers/devices_controller.dart';
import 'package:app/presentation/controllers/settings_controller.dart';
import 'package:app/presentation/theme/app_colors.dart';
import 'package:app/presentation/theme/app_spacing.dart';
import 'package:app/presentation/theme/app_typography.dart';
import 'package:app/presentation/views/console_view.dart';
import 'package:app/presentation/views/settings_view.dart';
import 'package:app/presentation/widgets/primary_button.dart';
import 'package:app/presentation/widgets/trace_indicator.dart';
import 'package:flutter/material.dart';

class DevicesView extends StatefulWidget {
  final DevicesController devicesController;
  final SettingsController settingsController;
  final AppDependencies dependencies;

  const DevicesView({
    super.key,
    required this.devicesController,
    required this.settingsController,
    required this.dependencies,
  });

  @override
  State<DevicesView> createState() => _DevicesViewState();
}

class _DevicesViewState extends State<DevicesView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.devicesController.scan();
      }
    });
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SettingsView(
          settingsController: widget.settingsController,
        ),
      ),
    );
  }

  Future<void> _openConsole(SerialDevice device) async {
    final connected = await widget.devicesController.connect(device);
    if (!connected || !mounted) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ConsoleView(
          consoleController: widget.dependencies.createConsoleController(device),
          assistantController: widget.dependencies.createAssistantController(),
          settingsController: widget.settingsController,
          device: device,
        ),
      ),
    );
    if (!mounted) {
      return;
    }
    await widget.devicesController.scan();
  }

  @override
  void dispose() {
    widget.devicesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.devicesController,
          builder: (context, _) {
            final status = widget.devicesController.status;
            final devices = widget.devicesController.devices;
            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutter,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: AppSpacing.touchTarget,
                            child: Row(
                              children: [
                                const _Wordmark(),
                                const Spacer(),
                                IconButton(
                                  onPressed: _openSettings,
                                  tooltip: localizations.settingsTooltip,
                                  icon: const Icon(Icons.tune),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sectionGap),
                          TraceIndicator(state: _traceState(status)),
                          const SizedBox(height: AppSpacing.largeGap),
                          Text(
                            _title(localizations, status),
                            style: AppTypography.title,
                          ),
                          const SizedBox(height: AppSpacing.smallGap),
                          Text(
                            _subtitle(localizations, status),
                            style: AppTypography.bodyMuted,
                          ),
                          const SizedBox(height: AppSpacing.largeGap),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final device in devices) ...[
                                  const Divider(height: 1),
                                  _DeviceRow(
                                    device: device,
                                    enabled: status != DevicesStatus.connecting &&
                                        status != DevicesStatus.scanning,
                                    onTap: () => _openConsole(device),
                                  ),
                                ],
                                if (devices.isNotEmpty) const Divider(height: 1),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.largeGap),
                          PrimaryButton(
                            label: status == DevicesStatus.scanning
                                ? localizations.scanningDevices
                                : localizations.scanDevices,
                            onPressed: status == DevicesStatus.scanning
                                ? null
                                : () => widget.devicesController.scan(),
                          ),
                          const SizedBox(height: AppSpacing.mediumGap),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  TraceState _traceState(DevicesStatus status) {
    switch (status) {
      case DevicesStatus.scanning:
        return TraceState.scanning;
      case DevicesStatus.connecting:
        return TraceState.connected;
      case DevicesStatus.ready:
      case DevicesStatus.empty:
      case DevicesStatus.connectFailed:
      case DevicesStatus.scanFailed:
        return TraceState.idle;
    }
  }

  String _title(AppLocalizations localizations, DevicesStatus status) {
    switch (status) {
      case DevicesStatus.scanning:
        return localizations.devicesTitleScanning;
      case DevicesStatus.empty:
        return localizations.devicesTitleEmpty;
      case DevicesStatus.ready:
        return localizations.devicesTitleReady;
      case DevicesStatus.connecting:
        return localizations.devicesTitleConnecting;
      case DevicesStatus.connectFailed:
        return localizations.devicesTitleConnectFailed;
      case DevicesStatus.scanFailed:
        return localizations.devicesTitleScanFailed;
    }
  }

  String _subtitle(AppLocalizations localizations, DevicesStatus status) {
    switch (status) {
      case DevicesStatus.scanning:
        return localizations.devicesSubtitleScanning;
      case DevicesStatus.empty:
        return localizations.devicesSubtitleEmpty;
      case DevicesStatus.ready:
        return localizations.devicesSubtitleReady;
      case DevicesStatus.connecting:
        return localizations.devicesSubtitleConnecting;
      case DevicesStatus.connectFailed:
        return localizations.devicesSubtitleConnectFailed;
      case DevicesStatus.scanFailed:
        return localizations.devicesSubtitleScanFailed;
    }
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('RedTeam', style: AppTypography.wordmark),
        Text(
          '32',
          style: TextStyle(
            fontFamily: AppTypography.monoFamily,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            height: 1.2,
            color: AppColors.accent,
          ),
        ),
      ],
    );
  }
}

class _DeviceRow extends StatelessWidget {
  final SerialDevice device;
  final bool enabled;
  final VoidCallback onTap;

  const _DeviceRow({
    required this.device,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final name = (device.name == null || device.name!.trim().isEmpty)
        ? localizations.unknownDevice
        : device.name!;
    final manufacturer =
        (device.manufacturer == null || device.manufacturer!.trim().isEmpty)
            ? localizations.unknownManufacturer
            : device.manufacturer!;
    return InkWell(
      onTap: enabled ? onTap : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.rowMinHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.mediumGap),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTypography.label),
                    const SizedBox(height: AppSpacing.titleGap),
                    Text(manufacturer, style: AppTypography.meta),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.smallGap),
              const Icon(Icons.chevron_right, color: AppColors.accent),
            ],
          ),
        ),
      ),
    );
  }
}
