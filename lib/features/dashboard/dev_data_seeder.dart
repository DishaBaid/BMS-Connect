import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DevDataSeeder {
  static Future<void> seedDemoData() async {
    final firestore = FirebaseFirestore.instance;
    final collegeRef = firestore.collection('colleges').doc('bmsce');

    // 1. Seed Roles configuration
    final roles = {
      'student': {
        'permissions': ['view_all_attendance', 'view_marks', 'apply_leaves'],
      },
      'teacher': {
        'permissions': ['mark_attendance', 'upload_marks', 'create_notices', 'create_events'],
      },
      'hod': {
        'permissions': ['view_all_attendance', 'approve_leaves', 'create_notices', 'create_events', 'manage_users'],
      },
      'admin': {
        'permissions': ['manage_users', 'manage_roles', 'create_notices', 'create_events'],
      },
      'super_admin': {
        'permissions': ['manage_users', 'manage_roles', 'create_notices', 'create_events', 'bypass_approvals'],
      }
    };

    for (final entry in roles.entries) {
      await collegeRef.collection('roles').doc(entry.key).set(entry.value);
    }

    // 2. Initialize secondary app and create Auth users, obtaining their UIDs.
    final Map<String, String> emailToUid = {
      'admin@gmail.com': 'admin_gmail',
      'daksh.singh@bmsce.ac.in': 'student_daksh',
      'disha.baid@bmsce.ac.in': 'student_disha',
      'chinmayi.lc@bmsce.ac.in': 'student_chinmayi',
      'dhruv.sharma@bmsce.ac.in': 'student_dhruv',
      'ramesh.sharma@bmsce.ac.in': 'teacher_sharma',
      'anjali.verma@bmsce.ac.in': 'teacher_verma',
      'asha.hegde@bmsce.ac.in': 'hod_hegde',
      'registrar@bmsce.ac.in': 'admin_bmsce',
      'superadmin@bmsce.ac.in': 'super_admin_bmsce',
    };

    try {
      final tempApp = await Firebase.initializeApp(
        name: 'SeederApp',
        options: Firebase.app().options,
      );
      final tempAuth = FirebaseAuth.instanceFor(app: tempApp);

      for (final email in emailToUid.keys) {
        String uid;
        final pwd = email == 'admin@gmail.com' ? 'adminadmin' : '123456';
        try {
          final cred = await tempAuth.createUserWithEmailAndPassword(
            email: email,
            password: pwd,
          );
          uid = cred.user!.uid;
        } catch (e) {
          // If already exists, sign in to retrieve the UID
          try {
            final cred = await tempAuth.signInWithEmailAndPassword(
              email: email,
              password: pwd,
            );
            uid = cred.user!.uid;
          } catch (signInErr) {
            print('Sign in error during seeding for $email: $signInErr');
            continue;
          }
        }
        // Update the map with the actual UID from Firebase Authentication
        emailToUid[email] = uid;
      }
      await tempApp.delete();
    } catch (e) {
      print('Secondary app initialization or execution failed: $e');
    }

    // Dynamic UIDs mapping helper functions
    String getUid(String email, String fallback) => emailToUid[email] ?? fallback;

    // 3. Seed Sample/Demo Users
    final sampleUsers = [
      {
        'uid': getUid('admin@gmail.com', 'admin_gmail'),
        'name': 'Super Admin',
        'email': 'admin@gmail.com',
        'photoUrl': '',
        'department': 'ADMIN',
        'semester': null,
        'section': null,
        'primaryRole': 'super_admin',
        'assignedRoles': ['super_admin'],
        'approvalStatus': 'approved',
        'createdAt': Timestamp.now(),
      },
      {
        'uid': getUid('daksh.singh@bmsce.ac.in', 'student_daksh'),
        'name': 'Daksh Singh',
        'email': 'daksh.singh@bmsce.ac.in',
        'photoUrl': '',
        'department': 'CSE',
        'semester': 4,
        'section': 'CSE-A',
        'primaryRole': 'student',
        'assignedRoles': ['student'],
        'approvalStatus': 'approved',
        'createdAt': Timestamp.now(),
      },
      {
        'uid': getUid('disha.baid@bmsce.ac.in', 'student_disha'),
        'name': 'Disha Baid',
        'email': 'disha.baid@bmsce.ac.in',
        'photoUrl': '',
        'department': 'CSE',
        'semester': 4,
        'section': 'CSE-A',
        'primaryRole': 'student',
        'assignedRoles': ['student'],
        'approvalStatus': 'approved',
        'createdAt': Timestamp.now(),
      },
      {
        'uid': getUid('chinmayi.lc@bmsce.ac.in', 'student_chinmayi'),
        'name': 'Chinmayi L C',
        'email': 'chinmayi.lc@bmsce.ac.in',
        'photoUrl': '',
        'department': 'CSE',
        'semester': 4,
        'section': 'CSE-A',
        'primaryRole': 'student',
        'assignedRoles': ['student'],
        'approvalStatus': 'approved',
        'createdAt': Timestamp.now(),
      },
      {
        'uid': getUid('dhruv.sharma@bmsce.ac.in', 'student_dhruv'),
        'name': 'Dhruv Kumar Sharma',
        'email': 'dhruv.sharma@bmsce.ac.in',
        'photoUrl': '',
        'department': 'CSE',
        'semester': 4,
        'section': 'CSE-B',
        'primaryRole': 'student',
        'assignedRoles': ['student'],
        'approvalStatus': 'approved',
        'createdAt': Timestamp.now(),
      },
      {
        'uid': getUid('ramesh.sharma@bmsce.ac.in', 'teacher_sharma'),
        'name': 'Dr. Ramesh Sharma',
        'email': 'ramesh.sharma@bmsce.ac.in',
        'photoUrl': '',
        'department': 'CSE',
        'semester': null,
        'section': null,
        'primaryRole': 'teacher',
        'assignedRoles': ['teacher'],
        'approvalStatus': 'approved',
        'createdAt': Timestamp.now(),
      },
      {
        'uid': getUid('anjali.verma@bmsce.ac.in', 'teacher_verma'),
        'name': 'Prof. Anjali Verma',
        'email': 'anjali.verma@bmsce.ac.in',
        'photoUrl': '',
        'department': 'CSE',
        'semester': null,
        'section': null,
        'primaryRole': 'teacher',
        'assignedRoles': ['teacher'],
        'approvalStatus': 'approved',
        'createdAt': Timestamp.now(),
      },
      {
        'uid': getUid('asha.hegde@bmsce.ac.in', 'hod_hegde'),
        'name': 'Dr. Asha Hegde',
        'email': 'asha.hegde@bmsce.ac.in',
        'photoUrl': '',
        'department': 'CSE',
        'semester': null,
        'section': null,
        'primaryRole': 'hod',
        'assignedRoles': ['hod'],
        'approvalStatus': 'approved',
        'createdAt': Timestamp.now(),
      },
      {
        'uid': getUid('registrar@bmsce.ac.in', 'admin_bmsce'),
        'name': 'BMSCE Registrar',
        'email': 'registrar@bmsce.ac.in',
        'photoUrl': '',
        'department': 'ADMIN',
        'semester': null,
        'section': null,
        'primaryRole': 'admin',
        'assignedRoles': ['admin'],
        'approvalStatus': 'approved',
        'createdAt': Timestamp.now(),
      },
      {
        'uid': getUid('superadmin@bmsce.ac.in', 'super_admin_bmsce'),
        'name': 'Super Admin Manager',
        'email': 'superadmin@bmsce.ac.in',
        'photoUrl': '',
        'department': 'ADMIN',
        'semester': null,
        'section': null,
        'primaryRole': 'super_admin',
        'assignedRoles': ['super_admin'],
        'approvalStatus': 'approved',
        'createdAt': Timestamp.now(),
      }
    ];

    for (final user in sampleUsers) {
      final uid = user['uid'] as String;
      await collegeRef.collection('users').doc(uid).set(user);
    }

    // 4. Seed Role Requests, Audit Logs, and Notifications
    final sampleRequests = [
      {
        'userId': getUid('ramesh.sharma@bmsce.ac.in', 'teacher_sharma'),
        'userName': 'Dr. Ramesh Sharma',
        'requestedRole': 'hod',
        'justification': 'Assigned as acting HOD for the summer term.',
        'status': 'pending',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      }
    ];

    for (final req in sampleRequests) {
      await collegeRef.collection('role_requests').add(req);
    }

    final sampleLogs = [
      {
        'action': 'approve_registration',
        'actorId': getUid('registrar@bmsce.ac.in', 'admin_bmsce'),
        'targetUserId': getUid('daksh.singh@bmsce.ac.in', 'student_daksh'),
        'timestamp': Timestamp.now(),
        'details': {'status': 'approved'},
      }
    ];

    for (final log in sampleLogs) {
      await collegeRef.collection('audit_logs').add(log);
    }

    final sampleNotifications = [
      {
        'targetUserId': getUid('daksh.singh@bmsce.ac.in', 'student_daksh'),
        'title': 'Welcome to BMS Connect',
        'message': 'Your profile has been successfully approved by the administrator.',
        'type': 'system',
        'isRead': false,
        'createdAt': Timestamp.now(),
      }
    ];

    for (final notif in sampleNotifications) {
      await collegeRef.collection('notifications').add(notif);
    }

    // 5. Seed Circular Notices
    final sampleNotices = [
      {
        'title': 'End Semester Exam Schedule',
        'content': 'The End Semester Examinations for all UG programs will commence on July 15th, 2026. Detailed time tables are available on the department boards.',
        'category': 'Academic',
        'department': null,
        'attachments': ['https://bmsce.ac.in/exams/timetable.pdf'],
        'authorName': 'BMSCE Registrar',
        'createdAt': Timestamp.now(),
        'readBy': [getUid('daksh.singh@bmsce.ac.in', 'student_daksh')],
      },
      {
        'title': 'BMSCE Phase Shift 2026 Hackathon',
        'content': 'Register now for the annual national level tech symposium Phase Shift Hackathon. Prize pool of up to 1,50,000 INR!',
        'category': 'Event',
        'department': 'CSE',
        'attachments': [],
        'authorName': 'Dr. Asha Hegde',
        'createdAt': Timestamp.now(),
        'readBy': [],
      }
    ];

    for (final notice in sampleNotices) {
      await collegeRef.collection('notices').add(notice);
    }

    // 6. Seed Events
    final sampleEvents = [
      {
        'title': 'Google AI/ML Workshop',
        'description': 'A comprehensive hands-on workshop covering Gemini APIs, Vertex AI, and Antigravity Agent framework integration in Flutter apps.',
        'date': Timestamp.fromDate(DateTime.now().add(const Duration(days: 3))),
        'location': 'Auditorium 1, CSE Block',
        'coordinator': 'Dr. Ramesh Sharma',
        'rsvpCount': 24,
        'category': 'workshop',
      },
      {
        'title': 'Sports Day Selections',
        'description': 'Annual athletic selection trials for volleyball, basketball, and track & field events at BMSCE campus ground.',
        'date': Timestamp.fromDate(DateTime.now().add(const Duration(days: 5))),
        'location': 'Campus Main Ground',
        'coordinator': 'Physical Education Dept',
        'rsvpCount': 10,
        'category': 'sports',
      }
    ];

    for (final ev in sampleEvents) {
      await collegeRef.collection('events').add(ev);
    }

    // 7. Seed Academic Records for Students
    final dakshUid = getUid('daksh.singh@bmsce.ac.in', 'student_daksh');
    final academicRef = collegeRef.collection('academic_records').doc(dakshUid);
    await academicRef.set({
      'cgpa': 9.25,
      'gpa': {
        '1': 9.0,
        '2': 9.3,
        '3': 9.1,
        '4': 9.6,
      }
    });

    final dishaUid = getUid('disha.baid@bmsce.ac.in', 'student_disha');
    final academicRefDisha = collegeRef.collection('academic_records').doc(dishaUid);
    await academicRefDisha.set({
      'cgpa': 8.75,
      'gpa': {
        '1': 8.5,
        '2': 8.8,
        '3': 8.9,
        '4': 8.8,
      }
    });

    final subjects = {
      'Microprocessors & Microcontrollers': {
        'semester': 4,
        'cie1': 18.5,
        'cie2': 19.0,
        'cie3': 18.0,
        'assignment': 10.0,
        'lab': 19.5,
        'see': 48.0,
        'totalMarks': 95.0,
        'grade': 'O',
        'lastUpdated': Timestamp.now(),
      },
      'Design & Analysis of Algorithms': {
        'semester': 4,
        'cie1': 17.0,
        'cie2': 18.0,
        'cie3': 17.5,
        'assignment': 9.0,
        'lab': 18.0,
        'see': 45.0,
        'totalMarks': 89.0,
        'grade': 'A+',
        'lastUpdated': Timestamp.now(),
      },
      'Database Management Systems': {
        'semester': 4,
        'cie1': 19.0,
        'cie2': 19.5,
        'cie3': 20.0,
        'assignment': 10.0,
        'lab': 20.0,
        'see': 49.0,
        'totalMarks': 99.0,
        'grade': 'O',
        'lastUpdated': Timestamp.now(),
      }
    };

    for (final entry in subjects.entries) {
      await academicRef.collection('subjects').doc(entry.key).set(entry.value);
      await academicRefDisha.collection('subjects').doc(entry.key).set(entry.value);
    }

    // 8. Seed Leave Applications
    final sampleLeaves = [
      {
        'studentId': dakshUid,
        'studentName': 'Daksh Singh',
        'department': 'CSE',
        'startDate': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 10))),
        'endDate': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 8))),
        'reason': 'Medical Leave due to viral fever.',
        'status': 'approved',
        'documentUrl': 'https://bmsce.ac.in/docs/medical_cert.pdf',
        'reviewerId': getUid('asha.hegde@bmsce.ac.in', 'hod_hegde'),
        'reviewerComments': 'Approved. Take care and consult with subject coordinators to recover missed CIE lab classes.',
        'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 12))),
      },
      {
        'studentId': dakshUid,
        'studentName': 'Daksh Singh',
        'department': 'CSE',
        'startDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 7))),
        'endDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 9))),
        'reason': 'Attending hackathon finals in Mumbai.',
        'status': 'pending',
        'documentUrl': null,
        'reviewerId': null,
        'reviewerComments': null,
        'createdAt': Timestamp.now(),
      },
      {
        'studentId': dishaUid,
        'studentName': 'Disha Baid',
        'department': 'CSE',
        'startDate': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 2))),
        'endDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 1))),
        'reason': 'Family emergency leave.',
        'status': 'rejected',
        'documentUrl': null,
        'reviewerId': getUid('asha.hegde@bmsce.ac.in', 'hod_hegde'),
        'reviewerComments': 'Rejected due to critical upcoming CIE-2 tests.',
        'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 4))),
      }
    ];

    for (final leave in sampleLeaves) {
      await collegeRef.collection('leave_applications').add(leave);
    }

    // 9. Seed Attendance logs
    final sampleAttendance = [
      {
        'subject': 'Database Management Systems',
        'date': Timestamp.now(),
        'markedBy': getUid('ramesh.sharma@bmsce.ac.in', 'teacher_sharma'),
        'presentStudents': [
          dakshUid,
          dishaUid,
          getUid('chinmayi.lc@bmsce.ac.in', 'student_chinmayi'),
        ],
        'absentStudents': [],
      },
      {
        'subject': 'Design & Analysis of Algorithms',
        'date': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1))),
        'markedBy': getUid('ramesh.sharma@bmsce.ac.in', 'teacher_sharma'),
        'presentStudents': [dishaUid],
        'absentStudents': [
          dakshUid,
          getUid('chinmayi.lc@bmsce.ac.in', 'student_chinmayi'),
        ],
      }
    ];

    for (final att in sampleAttendance) {
      await collegeRef.collection('attendance').add(att);
    }
  }
}
