import 'dart:io';

abstract class DiseaseState {
  final File? selectedImage;
  const DiseaseState({this.selectedImage});
}

class DiseaseInitial extends DiseaseState {
  const DiseaseInitial({super.selectedImage});
}

class DiseaseLoading extends DiseaseState {
  const DiseaseLoading(File selectedImage) : super(selectedImage: selectedImage);
}

class DiseaseSuccess extends DiseaseState {
  final String disease;
  final double confidence;
  final String advice;
  final String? crop;
  final String? cause;
  final String? organicTreatment;
  final String? severity;

  const DiseaseSuccess(
    File selectedImage,
    this.disease,
    this.confidence,
    this.advice, {
    this.crop,
    this.cause,
    this.organicTreatment,
    this.severity,
  }) : super(selectedImage: selectedImage);
}

class DiseaseError extends DiseaseState {
  final String error;
  const DiseaseError(this.error, {super.selectedImage});
}