import '../models/event_membership_model.dart';
import '../models/universal_event_model.dart';
import '../state/ground_flow_realtime_store.dart';

/// Central Permission Resolution & Access Control Service for GroundFlow
class PermissionResolutionService {
  static final PermissionResolutionService _instance = PermissionResolutionService._internal();
  factory PermissionResolutionService() => _instance;
  PermissionResolutionService._internal();

  /// Resolve the Event-Scoped Membership for a user in a specific event
  EventMembershipModel resolveMembership({
    required String eventCode,
    required String userEmail,
    required String userName,
    required String userId,
    Map<String, dynamic>? eventData,
    EventParticipantModel? participantData,
  }) {
    final cleanCode = eventCode.toUpperCase().trim();
    final cleanEmail = userEmail.toLowerCase().trim();

    // 1. Check if the user is the original creator / owner of the event
    if (eventData != null) {
      final ownerEmail = eventData['createdBy']?.toString().toLowerCase().trim() ?? '';
      if (cleanEmail.isNotEmpty && ownerEmail == cleanEmail) {
        return EventMembershipModel(
          membershipId: 'mem_owner_${cleanCode}_$cleanEmail',
          eventId: cleanCode,
          userId: userId,
          userEmail: cleanEmail,
          userName: userName.isNotEmpty ? userName : 'Event Owner',
          membershipType: EventMembershipType.owner,
          roleId: 'role_owner',
          membershipStatus: MembershipStatus.active,
          joinedAt: DateTime.now(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }
    }

    // 2. Check if the user has an assigned participant or staff record
    if (participantData != null) {
      final type = EventMembershipType.fromString(participantData.assignedRole);

      return EventMembershipModel(
        membershipId: 'mem_${cleanCode}_${participantData.id}',
        eventId: cleanCode,
        userId: userId,
        userEmail: cleanEmail,
        userName: participantData.name.isNotEmpty ? participantData.name : userName,
        membershipType: type,
        roleId: 'role_${type.key}',
        departmentId: participantData.department,
        teamId: participantData.assignedTeam,
        membershipStatus: MembershipStatus.active,
        joinedAt: participantData.registeredAt,
        createdAt: participantData.registeredAt,
        updatedAt: DateTime.now(),
      );
    }

    // 3. Fallback: Any other user is strictly an Attendee / Participant
    return EventMembershipModel(
      membershipId: 'mem_att_${cleanCode}_$cleanEmail',
      eventId: cleanCode,
      userId: userId,
      userEmail: cleanEmail,
      userName: userName,
      membershipType: EventMembershipType.attendee,
      roleId: 'role_attendee',
      membershipStatus: MembershipStatus.active,
      joinedAt: DateTime.now(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// Check whether the user has a specific permission in the event
  bool hasPermission({
    required EventMembershipModel membership,
    required String permission,
    String? targetDepartment,
    String? targetGate,
  }) {
    if (!membership.isActive) return false;

    // Owners and Organisers possess universal operational permissions
    if (membership.membershipType == EventMembershipType.owner ||
        membership.membershipType == EventMembershipType.organiser) {
      return true;
    }

    switch (permission) {
      // 1. Workspace Routing Clearance
      case 'workspace.access':
        return membership.membershipType.hasWorkspaceAccess;

      // 2. Attendance & Physical QR Camera Scanning
      case 'attendance.scan':
        return membership.membershipType == EventMembershipType.gateStaff ||
            membership.membershipType == EventMembershipType.volunteer ||
            membership.membershipType == EventMembershipType.staff ||
            membership.membershipType == EventMembershipType.teamLead ||
            membership.membershipType == EventMembershipType.departmentHead ||
            membership.membershipType == EventMembershipType.administrator;

      // 3. Email Automation Management
      case 'email.automate':
        return membership.membershipType == EventMembershipType.administrator ||
            membership.membershipType == EventMembershipType.departmentHead;

      // 4. Task Creation & Department Scoping
      case 'tasks.create':
        if (membership.membershipType == EventMembershipType.administrator) return true;
        if (membership.membershipType == EventMembershipType.departmentHead ||
            membership.membershipType == EventMembershipType.teamLead) {
          if (targetDepartment == null || targetDepartment.isEmpty) return true;
          return membership.departmentId?.toLowerCase().trim() == targetDepartment.toLowerCase().trim();
        }
        return false;

      // 5. Broadcast Operational Announcements
      case 'broadcast.send':
        return membership.membershipType == EventMembershipType.administrator ||
            membership.membershipType == EventMembershipType.departmentHead ||
            membership.membershipType == EventMembershipType.teamLead;

      // 6. Finance & Budget Allocation
      case 'finance.manage':
        return membership.membershipType == EventMembershipType.administrator ||
            membership.membershipType == EventMembershipType.departmentHead;

      // 7. Attendee Self-Service (Pass & Registration)
      case 'pass.view_own':
      case 'registration.view_own':
        return true;

      default:
        return false;
    }
  }

  /// Convenience evaluation using GroundFlowRealtimeStore
  bool canAccessCreatorWorkspace(GroundFlowRealtimeStore store, String eventCode) {
    final cleanCode = eventCode.toUpperCase().trim();
    final role = store.getUserRoleForEvent(cleanCode);
    return role != EventRole.participant;
  }

  /// Evaluate if user can operate the Gate QR Camera Scanner
  bool canScanAtGate(GroundFlowRealtimeStore store, String eventCode) {
    final cleanCode = eventCode.toUpperCase().trim();
    final role = store.getUserRoleForEvent(cleanCode);
    return role != EventRole.participant;
  }
}
