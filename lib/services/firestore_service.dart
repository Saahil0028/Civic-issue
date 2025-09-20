import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/issue.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Add a new report
  Future<String?> addReport(Issue issue) async {
    try {
      DocumentReference docRef = await _firestore.collection('reports').add({
        'title': issue.title,
        'description': issue.description,
        'category': issue.category,
        'location': issue.location,
        'reportedDate': Timestamp.fromDate(issue.reportedDate),
        'reportedBy': issue.reportedBy,
        'reportedByUid': _auth.currentUser?.uid,
        'status': issue.status.name,
        'imagePath': issue.imagePath,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      print('Error adding report: $e');
      return null;
    }
  }

  // Get reports stream for current user
  Stream<List<Issue>> getUserReportsStream() {
    if (_auth.currentUser == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('reports')
        .where('reportedByUid', isEqualTo: _auth.currentUser!.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        return Issue(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          category: data['category'] ?? '',
          location: data['location'] ?? '',
          reportedDate: (data['reportedDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
          reportedBy: data['reportedBy'] ?? '',
          status: IssueStatus.values.firstWhere(
            (status) => status.name == data['status'],
            orElse: () => IssueStatus.pending,
          ),
          imagePath: data['imagePath'],
        );
      }).toList();
    });
  }

  // Get all reports stream (for authorities)
  Stream<List<Issue>> getAllReportsStream() {
    return _firestore
        .collection('reports')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        return Issue(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          category: data['category'] ?? '',
          location: data['location'] ?? '',
          reportedDate: (data['reportedDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
          reportedBy: data['reportedBy'] ?? '',
          status: IssueStatus.values.firstWhere(
            (status) => status.name == data['status'],
            orElse: () => IssueStatus.pending,
          ),
          imagePath: data['imagePath'],
        );
      }).toList();
    });
  }

  // Update report status
  Future<bool> updateReportStatus(String reportId, IssueStatus newStatus) async {
    try {
      await _firestore.collection('reports').doc(reportId).update({
        'status': newStatus.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error updating report status: $e');
      return false;
    }
  }

  // Get report statistics
  Future<Map<String, int>> getReportStatistics({String? userId}) async {
    try {
      Query query = _firestore.collection('reports');
      
      if (userId != null) {
        query = query.where('reportedByUid', isEqualTo: userId);
      }

      QuerySnapshot snapshot = await query.get();
      
      Map<String, int> stats = {
        'total': 0,
        'pending': 0,
        'inProgress': 0,
        'resolved': 0,
        'rejected': 0,
      };

      for (DocumentSnapshot doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        String status = data['status'] ?? 'pending';
        
        stats['total'] = (stats['total'] ?? 0) + 1;
        stats[status] = (stats[status] ?? 0) + 1;
      }

      return stats;
    } catch (e) {
      print('Error getting statistics: $e');
      return {
        'total': 0,
        'pending': 0,
        'inProgress': 0,
        'resolved': 0,
        'rejected': 0,
      };
    }
  }

  // Get reports by status
  Stream<List<Issue>> getReportsByStatus(IssueStatus status) {
    return _firestore
        .collection('reports')
        .where('status', isEqualTo: status.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        return Issue(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          category: data['category'] ?? '',
          location: data['location'] ?? '',
          reportedDate: (data['reportedDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
          reportedBy: data['reportedBy'] ?? '',
          status: IssueStatus.values.firstWhere(
            (s) => s.name == data['status'],
            orElse: () => IssueStatus.pending,
          ),
          imagePath: data['imagePath'],
        );
      }).toList();
    });
  }
}
