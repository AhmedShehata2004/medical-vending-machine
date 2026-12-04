import 'dart:typed_data';
import 'package:equatable/equatable.dart';

class ImageUploadPayload extends Equatable {
  final Uint8List bytes;
  final String fileName;
  final String mimeType;
  final String folder;

  const ImageUploadPayload({
    required this.bytes,
    required this.fileName,
    this.mimeType = 'image/jpeg',
    this.folder = 'medicines',
  });

  @override
  List<Object?> get props => [bytes, fileName, mimeType, folder];
}

abstract class ImageUploadService {
  Future<String> uploadImage(ImageUploadPayload payload);
  Future<void> deleteImageByUrl(String imageUrl);
}