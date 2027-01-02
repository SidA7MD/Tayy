import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

import '../../providers.dart';
import 'day.dart';

/// The only one that asks the API about the round, and that sends what the driver did.
class DayRepository {
  const DayRepository(this._session, this._language, this._upload);

  final ThiyabiSession _session;
  final String _language;

  /// Sends a photo to the storage link, straight from the phone.
  final Dio _upload;

  DriverApi get _api => _session.api.getDriverApi();
  Map<String, dynamic> get _headers => {'Accept-Language': _language};

  /// The whole round with the details of every stop left, so that the day can be finished without network.
  Future<Day> load(Day? before) async {
    final me = await _api.getDriver();
    final round = await _api.getRound(headers: _headers);
    final stops = round.data!.stops;
    final details = <String, Stop>{};
    await Future.wait([
      for (final stop in stops)
        if (stop.status == StopSummaryStatusEnum.pending ||
            stop.status == StopSummaryStatusEnum.enRoute ||
            stop.status == StopSummaryStatusEnum.arrived)
          _api
              .getStop(stopId: stop.id, headers: _headers)
              .then((answer) => details[stop.id] = answer.data!),
    ]);
    return Day(
      name: me.data!.fullName,
      phone: me.data!.phone,
      onDuty: me.data!.onDuty,
      cash: round.data!.cashOnHand,
      vehicle: me.data!.vehicle,
      cashLimit: me.data!.cashLimit,
      dispatchPhone: await _dispatchPhone() ?? before?.dispatchPhone,
      waiting: round.data!.waitingOrders,
      sentAt: round.data!.sentAt,
      notReady: [
        for (final one in round.data!.notReady)
          (laundry: one.laundry, orderCode: one.orderCode),
      ],
      coming: await _coming() ?? before?.coming ?? const [],
      stops: [
        for (final stop in stops)
          DayStop.of(stop, details[stop.id], before: before?.find(stop.id)),
      ],
    );
  }

  /// The days after today. The round of today works without them.
  Future<List<ComingDay>?> _coming() async {
    try {
      return [
        for (final round in (await _api.listComingRounds(
          headers: _headers,
        )).data!)
          ComingDay(
            day: round.day,
            stops: [for (final stop in round.stops) DayStop.of(stop, null)],
          ),
      ];
    } on DioException {
      return null;
    }
  }

  Future<String?> _dispatchPhone() async {
    try {
      return (await _session.api.getPublicApi().getPublicConfig())
          .data!
          .supportWhatsApp;
    } on DioException {
      return null;
    }
  }

  /// A stop of a coming day, read when it is opened.
  Future<Stop> details(String stopId) async =>
      (await _api.getStop(stopId: stopId, headers: _headers)).data!;

  /// A mission before its day. It needs the network: the round of today changes with it.
  Future<void> startEarly(String stopId, String key, DateTime at) =>
      _api.startStop(
        stopId: stopId,
        idempotencyKey: key,
        occurred: Occurred(occurredAt: at),
      );

  Future<bool> setDuty(bool onDuty) async =>
      (await _api.setDuty(duty: Duty(onDuty: onDuty))).data!.onDuty;

  Future<SendResult> send(QueuedAction action) async {
    final body = action.body.cast<String, dynamic>();
    final (id, key) = (action.target, action.key);
    try {
      await switch (action.kind) {
        'start' => _api.startStop(
          stopId: id,
          idempotencyKey: key,
          occurred: Occurred.fromJson(body),
        ),
        'arrive' => _api.arriveStop(
          stopId: id,
          idempotencyKey: key,
          occurred: Occurred.fromJson(body),
        ),
        'pickup' => _api.completePickup(
          stopId: id,
          idempotencyKey: key,
          pickupDone: PickupDone.fromJson(body),
        ),
        'dropoff' => _api.completeDropoff(
          stopId: id,
          idempotencyKey: key,
          dropoffDone: DropoffDone.fromJson(body),
        ),
        'collect' => _api.completeCollect(
          stopId: id,
          idempotencyKey: key,
          collectDone: CollectDone.fromJson(body),
        ),
        'deliver' => _api.completeDelivery(
          stopId: id,
          idempotencyKey: key,
          deliverDone: DeliverDone.fromJson(body),
        ),
        'fail' => _api.failStop(
          stopId: id,
          idempotencyKey: key,
          stopFailed: StopFailed.fromJson(body),
        ),
        _ => throw StateError('unknown action ${action.kind}'),
      };
      return const Sent();
    } on DioException catch (error) {
      final problem = ApiProblem.from(error);
      final status = problem.status ?? 0;
      // The server has the action when its answer cannot be read.
      if (status >= 200 && status < 300) return const Sent();
      return switch (status) {
        0 || 401 || 408 || 429 || >= 500 => const TryLater(),
        _ when problem.code == 'work_in_progress' => const TryLater(),
        _ => Refused(problem.code),
      };
    }
  }

  /// Uploads the photo and writes its id in the action. Null without network. A photo that cannot be stored is left
  /// behind: the action matters more.
  Future<QueuedAction?> sendPhoto(QueuedAction action) async {
    try {
      final file = File(action.photo!);
      if (!await file.exists()) return action.withPhotoSent(action.body);
      final bytes = await file.readAsBytes();
      final link = (await _session.api.getFilesApi().createFile(
        fileRequest: FileRequest(
          purpose: FileRequestPurposeEnum.issuePhoto,
          contentType: FileRequestContentTypeEnum.imageSlashJpeg,
          sizeBytes: bytes.length,
        ),
      )).data!;
      await _upload.put<void>(
        link.uploadUrl,
        data: Stream.value(bytes),
        options: Options(
          headers: {...link.headers, Headers.contentLengthHeader: bytes.length},
        ),
      );
      return action.withPhotoSent({
        ...action.body,
        'fileIds': [link.fileId],
      });
    } on DioException catch (error) {
      return ApiProblem.from(error).offline
          ? null
          : action.withPhotoSent(action.body);
    } on FileSystemException {
      return action.withPhotoSent(action.body);
    }
  }
}

final uploadProvider = Provider<Dio>(
  (ref) => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(minutes: 2),
    ),
  ),
);

final dayRepositoryProvider = Provider<DayRepository>(
  (ref) => DayRepository(
    ref.watch(sessionProvider),
    ref.watch(localeProvider).languageCode,
    ref.watch(uploadProvider),
  ),
);
