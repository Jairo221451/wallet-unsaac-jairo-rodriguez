import 'package:equatable/equatable.dart';

/// Estado de privacidad de la pantalla financiera.
///
/// Es un estado estrictamente de presentación (UI): no altera las entidades del
/// dominio ni modifica los datos almacenados en el repositorio.
class PrivacyState extends Equatable {
  const PrivacyState({this.hideBalance = false});

  final bool hideBalance;

  PrivacyState copyWith({bool? hideBalance}) =>
      PrivacyState(hideBalance: hideBalance ?? this.hideBalance);

  @override
  List<Object?> get props => [hideBalance];
}
