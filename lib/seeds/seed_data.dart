import 'package:cloud_firestore/cloud_firestore.dart';

class SeedData {
  static const _workers = [
    {
      'uid': 'worker-1',
      'name': 'Ahmed Khan',
      'trade': 'electrician',
      'serviceArea': 'Gulberg, Lahore',
      'priceMin': 500,
      'priceMax': 2000,
      'phoneNumber': '0300-1111111',
      'location': GeoPoint(31.5204, 74.3587),
    },
    {
      'uid': 'worker-2',
      'name': 'Bilal Mahmood',
      'trade': 'plumber',
      'serviceArea': 'Model Town, Lahore',
      'priceMin': 800,
      'priceMax': 3000,
      'phoneNumber': '0300-2222222',
      'location': GeoPoint(31.5497, 74.3436),
    },
    {
      'uid': 'worker-3',
      'name': 'Sajid Hussain',
      'trade': 'AC technician',
      'serviceArea': 'Defence, Lahore',
      'priceMin': 1000,
      'priceMax': 5000,
      'phoneNumber': '0300-3333333',
      'location': GeoPoint(31.4729, 74.4107),
    },
    {
      'uid': 'worker-4',
      'name': 'Tariq Mehmood',
      'trade': 'carpenter',
      'serviceArea': 'Ichhra, Lahore',
      'priceMin': 600,
      'priceMax': 2500,
      'phoneNumber': '0300-4444444',
      'location': GeoPoint(31.4877, 74.2957),
    },
    {
      'uid': 'worker-5',
      'name': 'Faisal Riaz',
      'trade': 'electrician',
      'serviceArea': 'Johar Town, Lahore',
      'priceMin': 400,
      'priceMax': 1500,
      'phoneNumber': '0300-5555555',
      'location': GeoPoint(31.5167, 74.3167),
    },
    {
      'uid': 'worker-6',
      'name': 'Nadeem Akhtar',
      'trade': 'plumber',
      'serviceArea': 'Garden Town, Lahore',
      'priceMin': 700,
      'priceMax': 2800,
      'phoneNumber': '0300-6666666',
      'location': GeoPoint(31.5464, 74.3725),
    },
    {
      'uid': 'worker-7',
      'name': 'Kamran Abbas',
      'trade': 'tailor',
      'serviceArea': 'Lakshmi Chowk, Lahore',
      'priceMin': 300,
      'priceMax': 1200,
      'phoneNumber': '0300-7777777',
      'location': GeoPoint(31.4811, 74.3468),
    },
    {
      'uid': 'worker-8',
      'name': 'Usman Ghani',
      'trade': 'AC technician',
      'serviceArea': 'Cantt, Lahore',
      'priceMin': 1200,
      'priceMax': 6000,
      'phoneNumber': '0300-8888888',
      'location': GeoPoint(31.5090, 74.3789),
    },
    {
      'uid': 'worker-9',
      'name': 'Imran Ali',
      'trade': 'carpenter',
      'serviceArea': 'Shadman, Lahore',
      'priceMin': 500,
      'priceMax': 2000,
      'phoneNumber': '0300-9999999',
      'location': GeoPoint(31.5278, 74.3350),
    },
    {
      'uid': 'worker-10',
      'name': 'Rashid Latif',
      'trade': 'tailor',
      'serviceArea': 'Samanabad, Lahore',
      'priceMin': 350,
      'priceMax': 1500,
      'phoneNumber': '0301-0000000',
      'location': GeoPoint(31.4979, 74.3029),
    },
  ];

  static const _customers = [
    {
      'uid': 'demo-customer-1',
      'email': 'customer1@demo.com',
      'role': 'customer',
    },
    {
      'uid': 'demo-customer-2',
      'email': 'customer2@demo.com',
      'role': 'customer',
    },
  ];

  static final _jobs = [
    {
      'customerId': 'demo-customer-1',
      'trade': 'electrician',
      'description': 'Office wiring keeps tripping the breaker',
      'urgency': 'Now',
      'location': GeoPoint(31.5220, 74.3600),
      'status': 'completed',
      'acceptedWorkerId': 'worker-1',
      'matchedWorkers': <String>['worker-1', 'worker-5'],
    },
    {
      'customerId': 'demo-customer-2',
      'trade': 'plumber',
      'description': 'Replace old bathroom faucet with a new one',
      'urgency': 'Scheduled',
      'location': GeoPoint(31.5510, 74.3450),
      'status': 'completed',
      'acceptedWorkerId': 'worker-2',
      'matchedWorkers': <String>['worker-2', 'worker-6'],
    },
    {
      'customerId': 'demo-customer-1',
      'trade': 'AC technician',
      'description': 'Split AC not cooling, likely needs gas refill',
      'urgency': 'Now',
      'location': GeoPoint(31.4740, 74.4120),
      'status': 'completed',
      'acceptedWorkerId': 'worker-3',
      'matchedWorkers': <String>['worker-3', 'worker-8'],
    },
  ];

  static final _ratings = [
    {'stars': 4, 'comment': 'Fixed the wiring quickly. Very professional.', 'raterId': 'demo-customer-1', 'ratedUserId': 'worker-1'},
    {'stars': 5, 'comment': 'Excellent work! Clean installation, arrived on time.', 'raterId': 'demo-customer-2', 'ratedUserId': 'worker-2'},
    {'stars': 3, 'comment': 'Took a bit long but the AC is working now.', 'raterId': 'demo-customer-1', 'ratedUserId': 'worker-3'},
  ];



  static Future<void> seedDatabase(FirebaseFirestore db) async {
    final batch = db.batch();

    for (final w in _workers) {
      final ref = db.collection('workers').doc(w['uid'] as String);
      batch.set(ref, {
        'name': w['name'],
        'trade': w['trade'],
        'serviceArea': w['serviceArea'],
        'priceMin': w['priceMin'],
        'priceMax': w['priceMax'],
        'phoneNumber': w['phoneNumber'],
        'location': w['location'],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    for (final c in _customers) {
      final ref = db.collection('users').doc(c['uid'] as String);
      batch.set(ref, {
        'email': c['email'],
        'role': c['role'],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    final jobIds = <String>[];
    for (final j in _jobs) {
      final ref = db.collection('jobs').doc();
      jobIds.add(ref.id);
      batch.set(ref, {
        'customerId': j['customerId'],
        'trade': j['trade'],
        'description': j['description'],
        'urgency': j['urgency'],
        'location': j['location'],
        'status': 'completed',
        'acceptedWorkerId': j['acceptedWorkerId'],
        'matchedWorkers': j['matchedWorkers'],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    for (int i = 0; i < _ratings.length; i++) {
      final r = _ratings[i];
      final jobId = jobIds[i];
      final docId = '${jobId}_${r['raterId']}';
      final ref = db.collection('ratings').doc(docId);
      batch.set(ref, {
        'jobId': jobId,
        'raterId': r['raterId'],
        'ratedUserId': r['ratedUserId'],
        'stars': r['stars'],
        'comment': r['comment'],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit().timeout(const Duration(seconds: 20), onTimeout: () => throw Exception('Seeding timed out. Check your connection.'));
  }
}
