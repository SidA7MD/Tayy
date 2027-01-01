import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../sign_in/sign_in_controller.dart';
import '../start/start_views.dart';
import 'addresses_controller.dart';
import 'location.dart';

/// A new address, or a change to a saved one. The pin is where the phone is when the button is tapped, so the person
/// fills this at the door. The map that lets them move it comes later.
class AddressForm extends ConsumerWidget {
  const AddressForm({super.key, this.addressId});

  /// Null for a new one.
  final String? addressId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final addresses = ref.watch(addressesProvider);
    final zones = ref.watch(zonesProvider);
    if (addresses.hasError || zones.hasError) {
      final offline = ApiProblem.from((addresses.error ?? zones.error)!)
          .offline;
      return MessageScreen(
        title: t.errorTitle,
        body: offline ? t.offlineBody : t.errorBody,
        action: (
          label: t.retry,
          onPressed: () => ref
            ..invalidate(addressesProvider)
            ..invalidate(zonesProvider),
        ),
      );
    }
    final saved = addresses.value;
    final known = zones.value;
    if (saved == null || known == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return _Form(
      // Only the address on arrival fills the fields: reading the list again never erases what was typed.
      key: ValueKey(addressId),
      address: saved.where((a) => a.id == addressId).firstOrNull,
      first: saved.isEmpty,
      zones: known,
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({
    super.key,
    required this.address,
    required this.first,
    required this.zones,
  });

  final Address? address;

  /// The first address is the default one without asking.
  final bool first;
  final List<Zone> zones;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final Address? _saved = widget.address;
  late final _label = TextEditingController(
    text: _saved?.kind == AddressKindEnum.other ? _saved?.label : null,
  );
  late final _line = TextEditingController(text: _saved?.line);
  late final _note = TextEditingController(text: _saved?.driverNote);
  late var _kind = switch (_saved?.kind) {
    AddressKindEnum.work => AddressInputKindEnum.work,
    AddressKindEnum.other => AddressInputKindEnum.other,
    _ => AddressInputKindEnum.home,
  };

  /// The only open district is chosen already.
  late String? _zoneId =
      _saved?.zone.id ??
      switch (widget.zones.where((z) => z.isOpen).toList()) {
        [final only] => only.id,
        _ => null,
      };
  late Point? _pin = _saved?.location;
  int? _meters;
  late bool _isDefault = _saved?.isDefault ?? false;
  bool _checked = false;
  bool _locating = false;
  bool _busy = false;
  LocationTrouble? _trouble;
  String? _error;

  @override
  void dispose() {
    _label.dispose();
    _line.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _trouble = null;
      _error = null;
    });
    LocationTrouble? trouble;
    Located? found;
    try {
      found = await ref.read(locateProvider)();
    } on LocationException catch (e) {
      trouble = e.trouble;
    } catch (_) {
      trouble = LocationTrouble.notFound;
    }
    if (!mounted) return;
    setState(() {
      _locating = false;
      _trouble = trouble;
      if (found != null) {
        _pin = found.point;
        _meters = found.meters;
      }
    });
  }

  Future<void> _save(L10n t) async {
    setState(() {
      _checked = true;
      _error = null;
    });
    final label = _labelOf(t);
    final zoneId = _zoneId;
    final pin = _pin;
    if (label.isEmpty ||
        _line.text.trim().isEmpty ||
        zoneId == null ||
        pin == null) {
      return;
    }
    setState(() => _busy = true);
    final note = _note.text.trim();
    final (:address, :error) = await ref
        .read(addressesProvider.notifier)
        .save(
          AddressInput(
            kind: _kind,
            label: label,
            zoneId: zoneId,
            line: _line.text.trim(),
            driverNote: note.isEmpty ? null : note,
            location: pin,
            isDefault: _isDefault,
          ),
          id: _saved?.id,
        );
    if (!mounted) return;
    if (address != null) {
      _close(address.id);
    } else {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  Future<void> _remove(L10n t, Address address) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => SimpleDialog(
        backgroundColor: ThiyabiColors.card,
        title: Text(
          t.removeAddressTitle(address.label),
          style: ThiyabiText.name,
        ),
        children: [
          SimpleDialogOption(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              t.removeAddress,
              style: thiyabiText(
                15,
                FontWeight.w600,
                color: ThiyabiColors.error,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 8),
            child: ThiyabiButton(
              label: t.keepAddress,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await ref.read(addressesProvider.notifier).remove(address.id);
    if (!mounted) return;
    if (error == null) {
      _close(null);
    } else {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  /// The booking that opened this form chooses the address it gets back.
  void _close(String? id) =>
      context.canPop() ? context.pop(id) : context.go('/addresses');

  String _labelOf(L10n t) => switch (_kind) {
    AddressInputKindEnum.home => t.addressHome,
    AddressInputKindEnum.work => t.addressWork,
    _ => _label.text.trim(),
  };

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final saved = _saved;
    Widget wrong(String text) => Padding(
      padding: const EdgeInsetsDirectional.only(top: 6),
      child: Text(
        text,
        style: thiyabiText(13, FontWeight.w400, color: ThiyabiColors.error),
      ),
    );
    return ThiyabiScreen(
      header: ThiyabiHeader(
        back: (label: t.goBack, onPressed: () => _close(null)),
        title: saved == null ? t.newAddress : t.editAddress,
        subtitle: t.addressSubtitle,
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ThiyabiButton(
            label: t.saveAddress,
            onPressed: _busy || _locating ? null : () => _save(t),
          ),
          if (saved != null) ...[
            const SizedBox(height: 10),
            ThiyabiButton.outline(
              label: t.removeAddress,
              onPressed: _busy ? null : () => _remove(t, saved),
            ),
          ],
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final code?) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                refusal(t, code),
                style: thiyabiText(
                  14,
                  FontWeight.w600,
                  color: ThiyabiColors.error,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          ThiyabiSegments(
            value: _kind,
            onChanged: (kind) => setState(() => _kind = kind),
            options: [
              (AddressInputKindEnum.home, t.addressHome),
              (AddressInputKindEnum.work, t.addressWork),
              (AddressInputKindEnum.other, t.addressOther),
            ],
          ),
          const SizedBox(height: 16),
          if (_kind == AddressInputKindEnum.other) ...[
            ThiyabiField(
              label: t.addressLabel,
              controller: _label,
              maxLength: 60,
              error: _checked && _label.text.trim().isEmpty
                  ? t.addressLabelRequired
                  : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
          ],
          Text(t.pinTitle, style: ThiyabiText.name),
          Text(t.pinHint, style: ThiyabiText.second),
          const SizedBox(height: 10),
          _Pin(
            pin: _pin,
            meters: _meters,
            locating: _locating,
            onLocate: _locate,
          ),
          if (_trouble case final trouble?) ...[
            wrong(switch (trouble) {
              LocationTrouble.off => t.locationOff,
              LocationTrouble.denied => t.locationDenied,
              LocationTrouble.blocked => t.locationBlocked,
              LocationTrouble.notFound => t.locationNotFound,
            }),
            if (trouble == LocationTrouble.off ||
                trouble == LocationTrouble.blocked)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => ref.read(locationSettingsProvider)(trouble),
                  child: Text(t.openSettings),
                ),
              ),
          ] else if (_checked && _pin == null)
            wrong(t.pinRequired),
          const SizedBox(height: 20),
          ThiyabiField(
            label: t.addressLine,
            controller: _line,
            maxLength: 200,
            error: _checked && _line.text.trim().isEmpty
                ? t.addressLineRequired
                : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          ThiyabiField(label: t.driverNote, controller: _note, maxLength: 200),
          const SizedBox(height: 20),
          Text(t.district, style: ThiyabiText.name),
          const SizedBox(height: 8),
          for (final zone in widget.zones) ...[
            ThiyabiCard(
              selected: _zoneId == zone.id,
              onTap: zone.isOpen
                  ? () => setState(() => _zoneId = zone.id)
                  : null,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      nameOf(t, zone.name),
                      style: zone.isOpen
                          ? ThiyabiText.name
                          : ThiyabiText.second,
                    ),
                  ),
                  if (zone.isOpen)
                    ThiyabiRadio(selected: _zoneId == zone.id)
                  else
                    ThiyabiBadge(label: t.districtSoon, tone: BadgeTone.amber),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (_checked && _zoneId == null) wrong(t.districtRequired),
          if (!widget.first && !(saved?.isDefault ?? false)) ...[
            const SizedBox(height: 12),
            ThiyabiToggle(
              label: t.makeDefault,
              on: _isDefault,
              onChanged: (on) => setState(() => _isDefault = on),
            ),
          ],
        ],
      ),
    );
  }
}

/// Where the driver will come: nothing yet, or a place that can be checked on the map.
class _Pin extends StatelessWidget {
  const _Pin({
    required this.pin,
    required this.meters,
    required this.locating,
    required this.onLocate,
  });

  final Point? pin;
  final int? meters;
  final bool locating;
  final VoidCallback onLocate;

  /// Beyond this, a driver would look for the door in the wrong street.
  static const _roughMeters = 50;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final pin = this.pin;
    final meters = this.meters;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pin != null) ...[
          ThiyabiRow(
            icon: ThiyabiIcons.mapPin,
            tone: BadgeTone.green,
            title: t.pinSaved,
            second: meters == null
                ? t.checkOnMap
                : meters > _roughMeters
                ? t.pinRough(meters)
                : '${t.pinPrecise(meters)} · ${t.checkOnMap}',
            onTap: () => launchUrl(
              Uri.https('www.google.com', '/maps/search/', {
                'api': '1',
                'query': '${pin.lat},${pin.lng}',
              }),
              mode: LaunchMode.externalApplication,
            ),
          ),
          const SizedBox(height: 10),
        ],
        ThiyabiButton.outline(
          icon: ThiyabiIcons.mapPin,
          label: locating
              ? t.locating
              : pin == null
              ? t.useMyPosition
              : t.usePositionAgain,
          onPressed: locating ? null : onLocate,
        ),
      ],
    );
  }
}
