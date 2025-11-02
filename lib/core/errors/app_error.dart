import 'package:equatable/equatable.dart';

abstract class AppError extends Equatable {
  final String message;
  final String? code;

  const AppError({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

class NetworkError extends AppError {
  const NetworkError({required super.message, super.code});

  factory NetworkError.noConnection() {
    return const NetworkError(
      message: 'Tidak ada koneksi internet',
      code: 'NO_CONNECTION',
    );
  }

  factory NetworkError.timeout() {
    return const NetworkError(
      message: 'Koneksi timeout, silakan coba lagi',
      code: 'TIMEOUT',
    );
  }

  factory NetworkError.requestCancelled() {
    return const NetworkError(
      message: 'Request dibatalkan',
      code: 'REQUEST_CANCELLED',
    );
  }
}

class ServerError extends AppError {
  final int? statusCode;

  const ServerError({required super.message, super.code, this.statusCode});

  factory ServerError.internal() {
    return const ServerError(
      message: 'Terjadi kesalahan pada server',
      code: 'INTERNAL_SERVER_ERROR',
      statusCode: 500,
    );
  }

  factory ServerError.badRequest() {
    return const ServerError(
      message: 'Request tidak valid',
      code: 'BAD_REQUEST',
      statusCode: 400,
    );
  }

  factory ServerError.unauthorized() {
    return const ServerError(
      message: 'Email atau password salah',
      code: 'UNAUTHORIZED',
      statusCode: 401,
    );
  }

  factory ServerError.forbidden() {
    return const ServerError(
      message: 'Anda tidak memiliki akses untuk melakukan ini',
      code: 'FORBIDDEN',
      statusCode: 403,
    );
  }

  factory ServerError.notFound() {
    return const ServerError(
      message: 'Data tidak ditemukan',
      code: 'NOT_FOUND',
      statusCode: 404,
    );
  }
}

class ValidationError extends AppError {
  final Map<String, List<String>>? errors;

  const ValidationError({required super.message, super.code, this.errors});
}

class CacheError extends AppError {
  const CacheError({required super.message, super.code});
}

class LocationError extends AppError {
  const LocationError({required super.message, super.code});

  factory LocationError.permissionDenied() {
    return const LocationError(
      message: 'Izin lokasi ditolak',
      code: 'PERMISSION_DENIED',
    );
  }

  factory LocationError.serviceDisabled() {
    return const LocationError(
      message: 'Layanan lokasi dinonaktifkan',
      code: 'SERVICE_DISABLED',
    );
  }
}

class FileError extends AppError {
  const FileError({required super.message, super.code});

  factory FileError.fileTooLarge() {
    return const FileError(
      message: 'Ukuran file terlalu besar',
      code: 'FILE_TOO_LARGE',
    );
  }

  factory FileError.invalidFormat() {
    return const FileError(
      message: 'Format file tidak didukung',
      code: 'INVALID_FORMAT',
    );
  }
}
