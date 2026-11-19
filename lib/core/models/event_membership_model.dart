import 'package:flutter/foundation.dart';
import 'universal_event_model.dart';

/// Event-Scoped Membership Types
enum EventMembershipType {
  owner('Owner / Super Admin', 'owner'),
  organiser('Event Organiser', 'organiser'),
  administrator('Event Administrator', 'administrator'),
  departmentHead('Department Head', 'departmentHead'),
  teamLead('Team Lead', 'teamLead'),
  staff('Operations Staff', 'staff'),
  volunteer('Field Squad Volunteer', 'volunteer'),
  gateStaff('Gate Scanner Staff', 'gateStaff'),
  attendee('Registered Attendee', 'attendee'),
  speaker('Keynote Speaker', 'speaker'),
  guest('VIP Guest', 'guest'),
  vendor('Vendor / Supplier', 'vendor'),
  sponsor('Event Sponsor', 'sponsor');

  final String title;
  final String key;
  const EventMembershipType(this.title, this.key);

  static EventMembershipType fromString(String val) {
    final clean = val.toLowerCase().trim();
    for (final t in EventMembershipType.values) {
      if (t.key.toLowerCase() == clean || t.name.toLowerCase() == clean) {
        return t;
      }
    }
    if (clean.contains('owner') || clean.contains('creator')) return EventMembershipType.owner;
    if (clean.contains('head') || clean.contains('lead')) return EventMembershipType.departmentHead;
    if (clean.contains('admin')) return EventMembershipType.administrator;
    if (clean.contains('staff') && clean.contains('gate')) return EventMembershipType.gateStaff;
    if (clean.contains('staff')) return EventMembershipType.staff;
    if (clean.contains('volunteer') || clean.contains('crew')) return EventMembershipType.volunteer;
    if (clean.contains('speaker')) return EventMembershipType.speaker;
    if (clean.contains('guest') || clean.contains('vip')) return EventMembershipType.guest;
    if (clean.contains('vendor')) return EventMembershipType.vendor;
    if (clean.contains('sponsor')) return EventMembershipType.sponsor;
    return EventMembershipType.attendee;
  }

  /// Map to legacy EventRole for seamless backward compatibility
  EventRole toLegacyEventRole() {
    switch (this) {
      case EventMembershipType.owner:
      case EventMembershipType.organiser:
        return EventRole.creator;
      case EventMembershipType.administrator:
      case EventMembershipType.departmentHead:
        return EventRole.departmentHead;
      case EventMembershipType.teamLead:
      case EventMembershipType.staff:
        return EventRole.coordinator;
      case EventMembershipType.volunteer:
      case EventMembershipType.gateStaff:
        return EventRole.volunteer;
      case EventMembershipType.attendee:
      case EventMembershipType.speaker:
      case EventMembershipType.guest:
      case EventMembershipType.vendor:
      case EventMembershipType.sponsor:
        return EventRole.participant;
    }
  }

  /// Check whether this membership grants access to the internal Creator Workspace
  bool get hasWorkspaceAccess {
    switch (this) {
      case EventMembershipType.owner:
      case EventMembershipType.organiser:
      case EventMembershipType.administrator:
      case EventMembershipType.departmentHead:
      case EventMembershipType.teamLead:
      case EventMembershipType.staff:
      case EventMembershipType.volunteer:
      case EventMembershipType.gateStaff:
        return true;
      case EventMembershipType.attendee:
      case EventMembershipType.speaker:
      case EventMembershipType.guest:
      case EventMembershipType.vendor:
      case EventMembershipType.sponsor:
        return false;
    }
  }
}

/// Status of an Event Membership
enum MembershipStatus {
  invited,
  pending,
  active,
  suspended,
  revoked,
  expired,
  rejected;

  static MembershipStatus fromString(String val) {
    return MembershipStatus.values.firstWhere(
      (s) => s.name.toLowerCase() == val.toLowerCase().trim(),
      orElse: () => MembershipStatus.active,
    );
  }
}

/// GroundFlow Event-Scoped Membership Model
@immutable
class EventMembershipModel {
  final String membershipId;
  final String eventId; // Event Code or Document ID
  final String userId; // Firebase Auth UID
  final String userEmail;
  final String userName;
  final EventMembershipType membershipType;
  final String roleId;
  final String? departmentId;
  final String? teamId;
  final List<String> assignedResourceIds;
  final MembershipStatus membershipStatus;
  final String? invitedBy;
  final String? invitationId;
  final DateTime joinedAt;
  final DateTime? expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const EventMembershipModel({
    required this.membershipId,
    required this.eventId,
    required this.userId,
    required this.userEmail,
    required this.userName,
    required this.membershipType,
    this.roleId = '',
    this.departmentId,
    this.teamId,
    this.assignedResourceIds = const [],
    this.membershipStatus = MembershipStatus.active,
    this.invitedBy,
    this.invitationId,
    required this.joinedAt,
    this.expiresAt,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => membershipStatus == MembershipStatus.active;
  bool get isRevoked => membershipStatus == MembershipStatus.revoked;
  bool get isSuspended => membershipStatus == MembershipStatus.suspended;
  bool get isExpired {
    if (membershipStatus == MembershipStatus.expired) return true;
    if (expiresAt != null && DateTime.now().isAfter(expiresAt!)) return true;
    return false;
  }

  Map<String, dynamic> toJson() => {
    'membershipId': membershipId,
    'eventId': eventId,
    'userId': userId,
    'userEmail': userEmail,
    'userName': userName,
    'membershipType': membershipType.key,
    'roleId': roleId,
    'departmentId': departmentId,
    'teamId': teamId,
    'assignedResourceIds': assignedResourceIds,
    'membershipStatus': membershipStatus.name,
    'invitedBy': invitedBy,
    'invitationId': invitationId,
    'joinedAt': joinedAt.toIso8601String(),
    'expiresAt': expiresAt?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory EventMembershipModel.fromJson(Map<String, dynamic> json) {
    return EventMembershipModel(
      membershipId: json['membershipId'] as String? ?? '',
      eventId: json['eventId'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userEmail: json['userEmail'] as String? ?? '',
      userName: json['userName'] as String? ?? '',
      membershipType: EventMembershipType.fromString(json['membershipType'] as String? ?? 'attendee'),
      roleId: json['roleId'] as String? ?? '',
      departmentId: json['departmentId'] as String?,
      teamId: json['teamId'] as String?,
      assignedResourceIds: (json['assignedResourceIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      membershipStatus: MembershipStatus.fromString(json['membershipStatus'] as String? ?? 'active'),
      invitedBy: json['invitedBy'] as String?,
      invitationId: json['invitationId'] as String?,
      joinedAt: json['joinedAt'] != null ? DateTime.tryParse(json['joinedAt'] as String) ?? DateTime.now() : DateTime.now(),
      expiresAt: json['expiresAt'] != null ? DateTime.tryParse(json['expiresAt'] as String) : null,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now() : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'] as String) ?? DateTime.now() : DateTime.now(),
    );
  }
}
