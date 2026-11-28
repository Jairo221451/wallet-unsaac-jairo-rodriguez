import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/auth_validators.dart';

void main() {
  group('AuthValidators (Sesión 03)', () {
    test('validateEmail valida formato correcto, vacío o inválido', () {
      expect(AuthValidators.validateEmail(''), 'Ingrese su correo electrónico');
      expect(AuthValidators.validateEmail('   '), 'Ingrese su correo electrónico');
      expect(AuthValidators.validateEmail('sin_arroba'), 'Ingrese un correo electrónico válido');
      expect(AuthValidators.validateEmail('usuario@dominio'), 'Ingrese un correo electrónico válido');
      expect(AuthValidators.validateEmail('estudiante@unsaac.edu.pe'), isNull);
    });

    test('validatePassword valida longitud mínima de 6 caracteres', () {
      expect(AuthValidators.validatePassword(''), 'Ingrese su contraseña');
      expect(AuthValidators.validatePassword('12345'), 'La contraseña debe tener al menos 6 caracteres');
      expect(AuthValidators.validatePassword('123456'), isNull);
      expect(AuthValidators.validatePassword('wallet123'), isNull);
    });

    test('validateConfirmPassword verifica igualdad exacta', () {
      expect(
        AuthValidators.validateConfirmPassword('', 'wallet123'),
        'Confirme su contraseña',
      );
      expect(
        AuthValidators.validateConfirmPassword('wallet124', 'wallet123'),
        'Las contraseñas no coinciden',
      );
      expect(
        AuthValidators.validateConfirmPassword('wallet123', 'wallet123'),
        isNull,
      );
    });

    test('validateName exige nombre no vacío y mínimo 2 caracteres', () {
      expect(AuthValidators.validateName(''), 'Ingrese su nombre completo');
      expect(AuthValidators.validateName('A'), 'El nombre debe tener al menos 2 caracteres');
      expect(AuthValidators.validateName('Jairo Rodriguez'), isNull);
    });
  });
}
