sealed class AppFailure {
  const AppFailure([this.details]);
  final String? details;
}

class PermissionDenied extends AppFailure {
  const PermissionDenied({this.permanentlyDenied = false, String? details})
      : super(details);
  final bool permanentlyDenied;
}

class ImageTooDark extends AppFailure {
  const ImageTooDark([super.details]);
}

class ImageBlurry extends AppFailure {
  const ImageBlurry([super.details]);
}

class OcrFailed extends AppFailure {
  const OcrFailed([super.details]);
}

class OcrEmpty extends AppFailure {
  const OcrEmpty([super.details]);
}

class VoiceMissing extends AppFailure {
  const VoiceMissing(this.langCode, [super.details]);
  final String langCode;
}

class PackMissing extends AppFailure {
  const PackMissing(this.langCode, [super.details]);
  final String langCode;
}

class StorageFailure extends AppFailure {
  const StorageFailure([super.details]);
}

sealed class Result<T> {
  const Result();

  R when<R>({
    required R Function(T value) ok,
    required R Function(AppFailure failure) err,
  });

  bool get isOk => this is Ok<T>;
  bool get isErr => this is Err<T>;
}

class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;

  @override
  R when<R>({
    required R Function(T value) ok,
    required R Function(AppFailure failure) err,
  }) =>
      ok(value);
}

class Err<T> extends Result<T> {
  const Err(this.failure);
  final AppFailure failure;

  @override
  R when<R>({
    required R Function(T value) ok,
    required R Function(AppFailure failure) err,
  }) =>
      err(failure);
}
