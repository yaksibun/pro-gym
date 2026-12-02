import 'package:equatable/equatable.dart';

/// Picks the price: the gym charges men and women differently.
enum Gender { male, female }

class Member extends Equatable {
  const Member({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.code,
    this.number = 0,
    this.gender,
  });

  final String id;
  final String fullName;

  /// Digits only, with country code: "998901234567".
  final String phone;

  /// The value encoded in the member's personal QR code.
  final String code;

  /// Unique member number ("№ 1027") typed at the kiosk; 0 = not assigned.
  final int number;

  /// `null` only for members added before prices depended on it.
  final Gender? gender;

  List<String> get _parts =>
      fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();

  String get firstName => _parts.isEmpty ? '' : _parts.first;

  /// "Jasur K." — safe to show on the public kiosk screen.
  String get shortName {
    final parts = _parts;
    if (parts.length < 2) return firstName;
    return '${parts.first} ${_firstLetter(parts[1])}.';
  }

  String get initials {
    final parts = _parts;
    if (parts.isEmpty) return '?';
    final second = parts.length > 1 ? _firstLetter(parts[1]) : '';
    return (_firstLetter(parts.first) + second).toUpperCase();
  }

  static String _firstLetter(String word) =>
      word.isEmpty ? '' : String.fromCharCode(word.runes.first);

  @override
  List<Object?> get props => [id, fullName, phone, code, number, gender];
}
