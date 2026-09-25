import 'dart:io';
import 'package:image_picker/image_picker.dart';

abstract class DiseaseEvent {}

class PickImageEvent extends DiseaseEvent {
  final ImageSource source;
  final String? cropHint;

  PickImageEvent({this.source = ImageSource.gallery, this.cropHint});
}

class UploadImageEvent extends DiseaseEvent {
  final File image;
  final String? cropHint;

  UploadImageEvent(this.image, {this.cropHint});
}

class ResetEvent extends DiseaseEvent {}