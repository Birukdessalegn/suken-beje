import 'package:equatable/equatable.dart';

enum AppNotificationType {
  outOfStock,
  lowStock,
  pendingInvite,
  expenseDue,
  syncConflict,
  syncPending,
}

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.route,
    this.opensSyncSheet = false,
  });

  final String id;
  final AppNotificationType type;
  final String title;
  final String body;
  final String? route;
  final bool opensSyncSheet;

  @override
  List<Object?> get props => [id, type, title, body, route, opensSyncSheet];
}
