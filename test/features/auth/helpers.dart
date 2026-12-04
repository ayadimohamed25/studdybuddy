import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studdybuddy/features/auth/domain/repositories/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const tUser = AppUser(id: 'uid-1', email: 'ana@mail.com', displayName: 'Ana');
