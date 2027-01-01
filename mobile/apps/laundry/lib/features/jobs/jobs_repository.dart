import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

import '../../providers.dart';

/// The only one that asks the API about the laundry and its jobs. Every error comes out as an [ApiProblem].
class JobsRepository {
  const JobsRepository(this._session, this._upload);

  final ThiyabiSession _session;

  /// Sends a photo to the storage link, straight from the phone.
  final Dio _upload;

  LaundryApi get _api => _session.api.getLaundryApi();

  Future<T> _ask<T>(Future<Response<T>> call) async {
    try {
      return (await call).data as T;
    } catch (error) {
      throw ApiProblem.from(error);
    }
  }

  /// Every open job, the earliest deadline first.
  Future<List<LaundryJob>> jobs() => _ask(_api.listJobs());

  Future<LaundryMe> me() => _ask(_api.getLaundry());

  Future<String> supportPhone() async =>
      (await _ask(_session.api.getPublicApi().getPublicConfig()))
          .supportWhatsApp;

  Future<LaundryMe> setAvailability(bool accepting) => _ask(
    _api.setAvailability(availability: Availability(acceptingJobs: accepting)),
  );

  Future<LaundryJob> receive(String id, String key, List<String> letters) =>
      _ask(
        _api.receiveJob(
          orderId: id,
          idempotencyKey: key,
          receiveInput: ReceiveInput(bagLetters: letters),
        ),
      );

  Future<LaundryJob> count(String id, String key, Map<String, int> pieces) =>
      _ask(
        _api.countJob(
          orderId: id,
          idempotencyKey: key,
          countInput: CountInput(
            items: [
              for (final MapEntry(key: category, value: quantity)
                  in pieces.entries)
                if (quantity > 0)
                  ItemInput(categoryId: category, quantity: quantity),
            ],
          ),
        ),
      );

  Future<LaundryJob> ready(String id, String key) =>
      _ask(_api.readyJob(orderId: id, idempotencyKey: key));

  Future<void> report(String id, String key, IssueInput issue) => _ask(
    _api.laundryIssue(orderId: id, idempotencyKey: key, issueInput: issue),
  );

  /// Puts a photo in the storage and answers its id.
  Future<String> sendPhoto(String path) async {
    final bytes = await File(path).readAsBytes();
    final link = await _ask(
      _session.api.getFilesApi().createFile(
        fileRequest: FileRequest(
          purpose: FileRequestPurposeEnum.issuePhoto,
          contentType: FileRequestContentTypeEnum.imageSlashJpeg,
          sizeBytes: bytes.length,
        ),
      ),
    );
    await _ask(
      _upload.put<void>(
        link.uploadUrl,
        data: Stream.value(bytes),
        options: Options(
          headers: {...link.headers, Headers.contentLengthHeader: bytes.length},
        ),
      ),
    );
    return link.fileId;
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

final jobsRepositoryProvider = Provider<JobsRepository>(
  (ref) =>
      JobsRepository(ref.watch(sessionProvider), ref.watch(uploadProvider)),
);
