class Issue {
  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final DateTime reportedDate;
  final String reportedBy;
  final IssueStatus status;
  final String? imagePath;

  Issue({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.reportedDate,
    required this.reportedBy,
    this.status = IssueStatus.pending,
    this.imagePath,
  });
}

enum IssueStatus {
  pending,
  inProgress,
  resolved,
  rejected
}

enum IssueCategory {
  roads,
  streetLights,
  water,
  garbage,
  parks,
  other
}

class User {
  final String id;
  final String name;
  final String email;
  final UserRole role;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });
}

enum UserRole {
  citizen,
  authority
}
