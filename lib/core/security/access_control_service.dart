import 'app_user_roles.dart';
import 'module_permissions.dart';
import 'role_permissions.dart';

class AccessControlService {
  final AppUserRole currentUserRole;

  AccessControlService({required this.currentUserRole});

  bool isRole(AppUserRole role) {
    return currentUserRole == role;
  }

  bool hasAuthorityOver(AppUserRole targetRole) {
    return currentUserRole.hasAuthorityOver(targetRole);
  }

  bool canAccess({
    required AppModule module,
    PermissionAction action = PermissionAction.read,
  }) {
    if (currentUserRole == AppUserRole.superAdmin) return true;

    final permissions = RolePermissionsConfig.getPermissionsForRole(currentUserRole);

    try {
      final modulePerm = permissions.firstWhere((p) => p.module == module);
      return modulePerm.can(action);
    } catch (e) {
      return false;
    }
  }

  List<AppModule> getAccessibleModules() {
    if (currentUserRole == AppUserRole.superAdmin) {
      return AppModule.values;
    }
    final permissions = RolePermissionsConfig.getPermissionsForRole(currentUserRole);
    return permissions.map((p) => p.module).toList();
  }
}