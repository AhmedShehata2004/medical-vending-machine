import 'dart:convert';
import 'package:http/http.dart' as http;
import '../errors/exceptions.dart';
import 'image_upload_service.dart';
import 'dart:async';
import 'dart:io';

class CloudinaryImageUploadService implements ImageUploadService {
  final String cloudName;
  final String uploadPreset;
  final http.Client _client;

  CloudinaryImageUploadService({
    this.cloudName = 't0p106ls',
    this.uploadPreset = 'medicines_unsigned',
    http.Client? client,
  }) : _client = client ?? http.Client();

  @override
  Future<String> uploadImage(ImageUploadPayload payload) async {
    if (cloudName.trim().isEmpty || uploadPreset.trim().isEmpty) {
      throw const ImageUploadException(
        message: 'إعدادات رفع الصور غير مكتملة',
      );
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    try {
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = uploadPreset
        ..fields['folder'] = payload.folder
        ..files.add(
          http.MultipartFile.fromBytes(
            'file',
            payload.bytes,
            filename: payload.fileName,
          ),
        );

      final streamedResponse = await _client
    .send(request)
    .timeout(const Duration(seconds: 20));
      final responseBody = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode != 200) {
        throw ImageUploadException(
          message: 'فشل رفع الصورة (${streamedResponse.statusCode})',
        );
      }

      final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
      final secureUrl = decoded['secure_url'] as String? ?? '';
      final parsed = Uri.tryParse(secureUrl);

      if (parsed == null || parsed.scheme != 'https') {
        throw const ImageUploadException(
          message: 'الرابط العائد من السيرفر غير صالح',
        );
      }

      return secureUrl;
    }    on SocketException {
      throw const ImageUploadException(
        message: 'لا يوجد اتصال بالإنترنت لرفع الصورة',
      );
    } on TimeoutException {
      throw const ImageUploadException(
        message: 'الإنترنت ضعيف جداً، انتهت مهلة رفع الصورة',
      );
    } on ImageUploadException {
      rethrow;
    } catch (e) {
      throw ImageUploadException(message: 'خطأ أثناء رفع الصورة: $e');
    }
  }

  @override
  Future<void> deleteImageByUrl(String imageUrl) async {}
}