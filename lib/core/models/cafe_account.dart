import '../advance_dart.dart';

class CafeAccount {
  const CafeAccount({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.isGuest,
  });

  final String id;
  final String? email;
  final String displayName;
  final UserRole role;
  final bool isGuest;
}
