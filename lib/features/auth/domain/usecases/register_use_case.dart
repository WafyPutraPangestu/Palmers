import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/auth/domain/entities/user_entity.dart';
import 'package:palmers/features/auth/domain/repositories/auth_repository.dart';

class RegisterUseCase implements UseCase<UserEntity, RegisterParams> {
  final AuthRepository repository;

  const RegisterUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(RegisterParams params) async {
    return await repository.register(params);
  }
}

class RegisterParams extends Equatable {
  final String name;
  final String email;
  final String password;
  final String passwordConfirmation;

  const RegisterParams({
    required this.name,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'password': password,
    'password_confirmation': passwordConfirmation,
  };

  @override
  List<Object?> get props => [name, email, password, passwordConfirmation];
}
