import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'car.dart';
import 'car_review_screen.dart' show CarDraft, CarReviewScreen;

enum ReadFailure { unclear, wrongDocument, dailyLimit, noInternet, generic }

class ReadError implements Exception {
  const ReadError(this.failure);
  final ReadFailure failure;
}

/// The AI Istimara reader (SPEC §8, FR-07, FR-11).
/// The photo is resized, sent once to `read-document`, then deleted.
class IstimaraReader {
  IstimaraReader(this._client);
  final SupabaseClient _client;

  static const longestSide = 1600;
  static const jpegQuality = 80;

  Future<CarDraft> read(XFile photo) async {
    final Uint8List jpeg;
    try {
      jpeg = await _shrink(photo);
    } catch (_) {
      throw const ReadError(ReadFailure.unclear);
    } finally {
      // FR-11: the picker's copy is removed as soon as it has been read.
      if (!kIsWeb) {
        unawaited(File(photo.path).delete().then((_) {}, onError: (_) {}));
      }
    }

    try {
      final response = await _client.functions
          .invoke(
            'read-document',
            body: {
              'document_type': 'istimara',
              'media_type': 'image/jpeg',
              'image_base64': base64Encode(jpeg),
            },
          )
          .timeout(const Duration(seconds: 40));
      return draftFromReadResult(response.data);
    } on ReadError {
      rethrow;
    } on FunctionException catch (e) {
      throw ReadError(
        e.status == 429 ? ReadFailure.dailyLimit : ReadFailure.generic,
      );
    } on SocketException {
      throw const ReadError(ReadFailure.noInternet);
    } on TimeoutException {
      throw const ReadError(ReadFailure.noInternet);
    } catch (_) {
      throw const ReadError(ReadFailure.generic);
    }
  }

  /// Longest side 1600 px, JPEG 80% (SPEC §8 step 2).
  Future<Uint8List> _shrink(XFile photo) async {
    final bytes = await photo.readAsBytes();
    // No compression plugin on the web demo; the photo is sent as is.
    if (kIsWeb) return bytes;
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final w = descriptor.width, h = descriptor.height;
    descriptor.dispose();
    buffer.dispose();

    // The plugin scales so the short side reaches minWidth/minHeight, so
    // asking for the short side keeps the long side at 1600 (or smaller).
    final long = math.max(w, h), short = math.min(w, h);
    final target = long <= longestSide
        ? short
        : (short * longestSide / long).round();
    return FlutterImageCompress.compressWithList(
      bytes,
      minWidth: target,
      minHeight: target,
      quality: jpegQuality,
      format: CompressFormat.jpeg,
      keepExif: false,
    );
  }
}

/// Turns the function's JSON (SPEC §8) into a draft for the review screen.
/// Throws [ReadError] for unclear photos and wrong documents.
CarDraft draftFromReadResult(Object? data) {
  Object? map = data;
  if (data is String) {
    try {
      map = jsonDecode(data);
    } on FormatException {
      throw const ReadError(ReadFailure.generic);
    }
  }
  if (map is! Map) throw const ReadError(ReadFailure.generic);

  switch (map['status']) {
    case 'ok':
      break;
    case 'wrong_document':
      throw const ReadError(ReadFailure.wrongDocument);
    case 'unclear':
      throw const ReadError(ReadFailure.unclear);
    default:
      throw const ReadError(ReadFailure.generic);
  }

  final fields = map['fields'];
  if (fields is! Map) throw const ReadError(ReadFailure.unclear);

  final low = <String>{};
  T? value<T>(String name, String key) {
    final f = fields[name];
    if (f is! Map) {
      low.add(key);
      return null;
    }
    final v = f['value'];
    if (v is! T) {
      low.add(key);
      return null;
    }
    if (f['confidence'] != 'high') low.add(key);
    return v;
  }

  final expiry = value<String>('registration_expiry', 'expiry');
  final draft = CarDraft(
    ownerName: value<String>('owner_name', 'owner'),
    ownerNameLatin: value<String>('owner_name_latin', 'owner_latin'),
    plateNumber: value<String>('plate_number', 'plate'),
    make: value<String>('make', 'make'),
    model: value<String>('model', 'model'),
    year: _inYearRange(value<num>('year', 'year')?.toInt()),
    registrationExpiry: expiry == null ? null : DateTime.tryParse(expiry),
    color: CarColor.fromDb(value<String>('color', 'color')),
    bodyType: BodyType.fromDb(value<String>('body_type', 'body')),
    lowConfidence: low,
  );

  // Nothing useful was read: treat it as an unclear photo.
  if (draft.make == null && draft.model == null && draft.ownerName == null) {
    throw const ReadError(ReadFailure.unclear);
  }
  return draft;
}

/// Keeps the year inside the review screen's dropdown.
int? _inYearRange(int? y) =>
    y != null && y >= CarReviewScreen.minYear && y <= CarReviewScreen.maxYear
    ? y
    : null;
