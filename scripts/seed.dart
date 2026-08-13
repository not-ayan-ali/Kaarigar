import 'dart:convert';
import 'dart:io';

const String version = '1.0.0';
const String _usage = '''Usage:
  dart run scripts/seed.dart ^
      --api-key=AIzaSy... ^
      --project-id=kaarigar-2 ^
      --email=customer1@demo.com ^
      --password=test1234

Required:
  --api-key       Firebase Web API key (from firebase_options.dart or Project Settings)
  --project-id    Firebase project ID (e.g., kaarigar-2)
  --email         Email of an existing Firebase Auth user with Firestore write access
  --password      Password for that user

Optional:
  --verbose       Print each document as it is created
''';

void main(List<String> args) async {
  final argsMap = <String, String>{};
  for (final arg in args) {
    if (arg.startsWith('--')) {
      final parts = arg.substring(2).split('=');
      if (parts.length == 2) argsMap[parts[0]] = parts[1];
      if (parts.length == 1) argsMap[parts[0]] = 'true';
    }
  }

  final apiKey = argsMap['api-key'];
  final projectId = argsMap['project-id'];
  final email = argsMap['email'];
  final password = argsMap['password'];
  final verbose = argsMap['verbose'] == 'true';

  if (apiKey == null || projectId == null || email == null || password == null) {
    stderr.writeln(_usage);
    exit(1);
  }

  print('Authenticating with Firebase...');
  final idToken = await _signIn(apiKey, email, password);
  print('Authenticated.\n');

  print('Seeding Firestore (project: $projectId)...\n');

  var created = 0;

  // ── users ──
  for (final c in _customers) {
    await _createDoc(idToken, projectId, 'users', c['uid'] as String, c['fields'] as Map<String, dynamic>, verbose);
    created++;
  }

  // ── workers ──
  for (final w in _workers) {
    await _createDoc(idToken, projectId, 'workers', w['uid'] as String, w['fields'] as Map<String, dynamic>, verbose);
    created++;
  }

  // ── completed jobs + ratings ──
  final jobs = _completedJobs;
  for (int i = 0; i < jobs.length; i++) {
    final j = jobs[i];
    final jobId = j['jobId'] as String;
    await _createDoc(idToken, projectId, 'jobs', jobId, j['fields'] as Map<String, dynamic>, verbose);
    created++;

    // rating for this completed job
    final r = _jobRatings[i];
    final ratingDocId = '${jobId}_${r['raterId']}';
    await _createDoc(idToken, projectId, 'ratings', ratingDocId, r['fields'] as Map<String, dynamic>, verbose);
    created++;
  }

  // ── open jobs ──
  for (final j in _openJobs) {
    await _createDoc(idToken, projectId, 'jobs', j['jobId'] as String, j['fields'] as Map<String, dynamic>, verbose);
    created++;
  }

  print('\nDone! Created $created documents.');
  print('\nWorkers seeded:');
  for (final w in _workers) {
    final f = w['fields'] as Map<String, dynamic>;
    print('  ${f['name']!['stringValue']} - ${f['trade']!['stringValue']}');
  }
  print('\nOpen jobs:');
  for (final j in _openJobs) {
    final f = j['fields'] as Map<String, dynamic>;
    print('  ${f['description']!['stringValue']} (${f['trade']!['stringValue']})');
  }
}

// ---------------------------------------------------------------------------
// Firebase Auth REST API – sign in with email/password
// ---------------------------------------------------------------------------
Future<String> _signIn(String apiKey, String email, String password) async {
  final client = HttpClient();
  try {
    final uri = Uri.parse(
        'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey');
    final req = await client.postUrl(uri);
    req.headers.contentType = ContentType.json;
    req.write(jsonEncode({
      'email': email,
      'password': password,
      'returnSecureToken': true,
    }));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode != 200) {
      throw HttpException(
          'Auth failed (${res.statusCode}): ${_prettyBody(body)}');
    }
    final data = jsonDecode(body) as Map<String, dynamic>;
    return data['idToken'] as String;
  } finally {
    client.close();
  }
}

// ---------------------------------------------------------------------------
// Firestore REST API – create a document
// ---------------------------------------------------------------------------
Future<void> _createDoc(String idToken, String projectId, String collection,
    String docId, Map<String, dynamic> fields, bool verbose) async {
  final client = HttpClient();
  try {
    final uri = Uri.parse(
        'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/$collection'
        '?documentId=$docId');
    final req = await client.postUrl(uri);
    req.headers.set('Authorization', 'Bearer $idToken');
    req.headers.contentType = ContentType.json;
    req.write(jsonEncode({'fields': fields}));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode != 200) {
      stderr.writeln('ERROR creating $collection/$docId (${res.statusCode}): ${_prettyBody(body)}');
    } else if (verbose) {
      print('  $collection/$docId');
    }
  } finally {
    client.close();
  }
}

String _prettyBody(String json) {
  try {
    return const JsonEncoder.withIndent('  ').convert(jsonDecode(json));
  } catch (_) {
    return json;
  }
}

// ---------------------------------------------------------------------------
// Helper to build Firestore field values
// ---------------------------------------------------------------------------
Map<String, dynamic> _s(String v) => {'stringValue': v};
Map<String, dynamic> _i(int v) => {'integerValue': v.toString()};
Map<String, dynamic> _g(double lat, double lng) =>
    {'geoPointValue': {'latitude': lat, 'longitude': lng}};
Map<String, dynamic> _ts(String iso) => {'timestampValue': iso};
Map<String, dynamic> _arr(List<String> v) =>
    {'arrayValue': {'values': v.map((e) => _s(e)).toList()}};

// ---------------------------------------------------------------------------
// DATA
// ---------------------------------------------------------------------------

const _now = '2026-07-26T10:00:00Z';
final _past = DateTime(2026, 6, 15).toUtc().toIso8601String();

// ── Customers ──
final _customers = [
  {
    'uid': 'demo-customer-1',
    'fields': {
      'email': _s('customer1@demo.com'),
      'role': _s('customer'),
      'createdAt': _ts('2026-01-01T00:00:00Z'),
    },
  },
  {
    'uid': 'demo-customer-2',
    'fields': {
      'email': _s('customer2@demo.com'),
      'role': _s('customer'),
      'createdAt': _ts('2026-01-01T00:00:00Z'),
    },
  },
];

// ── 8 Workers across 5 trades ──
final _workers = [
  {
    'uid': 'worker-1',
    'fields': {
      'name': _s('Ahmed Khan'),
      'trade': _s('electrician'),
      'serviceArea': _s('Gulberg, Lahore'),
      'priceMin': _i(500),
      'priceMax': _i(2000),
      'phoneNumber': _s('0300-1111111'),
      'location': _g(31.5204, 74.3587),
      'createdAt': _ts(_past),
    },
  },
  {
    'uid': 'worker-2',
    'fields': {
      'name': _s('Bilal Mahmood'),
      'trade': _s('plumber'),
      'serviceArea': _s('Model Town, Lahore'),
      'priceMin': _i(800),
      'priceMax': _i(3000),
      'phoneNumber': _s('0300-2222222'),
      'location': _g(31.5497, 74.3436),
      'createdAt': _ts(_past),
    },
  },
  {
    'uid': 'worker-3',
    'fields': {
      'name': _s('Sajid Hussain'),
      'trade': _s('AC technician'),
      'serviceArea': _s('Defence, Lahore'),
      'priceMin': _i(1000),
      'priceMax': _i(5000),
      'phoneNumber': _s('0300-3333333'),
      'location': _g(31.4729, 74.4107),
      'createdAt': _ts(_past),
    },
  },
  {
    'uid': 'worker-4',
    'fields': {
      'name': _s('Tariq Mehmood'),
      'trade': _s('carpenter'),
      'serviceArea': _s('Ichhra, Lahore'),
      'priceMin': _i(600),
      'priceMax': _i(2500),
      'phoneNumber': _s('0300-4444444'),
      'location': _g(31.4877, 74.2957),
      'createdAt': _ts(_past),
    },
  },
  {
    'uid': 'worker-5',
    'fields': {
      'name': _s('Faisal Riaz'),
      'trade': _s('electrician'),
      'serviceArea': _s('Johar Town, Lahore'),
      'priceMin': _i(400),
      'priceMax': _i(1500),
      'phoneNumber': _s('0300-5555555'),
      'location': _g(31.5167, 74.3167),
      'createdAt': _ts(_past),
    },
  },
  {
    'uid': 'worker-6',
    'fields': {
      'name': _s('Nadeem Akhtar'),
      'trade': _s('plumber'),
      'serviceArea': _s('Garden Town, Lahore'),
      'priceMin': _i(700),
      'priceMax': _i(2800),
      'phoneNumber': _s('0300-6666666'),
      'location': _g(31.5464, 74.3725),
      'createdAt': _ts(_past),
    },
  },
  {
    'uid': 'worker-7',
    'fields': {
      'name': _s('Kamran Abbas'),
      'trade': _s('tailor'),
      'serviceArea': _s('Lakshmi Chowk, Lahore'),
      'priceMin': _i(300),
      'priceMax': _i(1200),
      'phoneNumber': _s('0300-7777777'),
      'location': _g(31.4811, 74.3468),
      'createdAt': _ts(_past),
    },
  },
  {
    'uid': 'worker-8',
    'fields': {
      'name': _s('Usman Ghani'),
      'trade': _s('AC technician'),
      'serviceArea': _s('Cantt, Lahore'),
      'priceMin': _i(1200),
      'priceMax': _i(6000),
      'phoneNumber': _s('0300-8888888'),
      'location': _g(31.5090, 74.3789),
      'createdAt': _ts(_past),
    },
  },
];

// ── 16 Completed Jobs (2 per worker) ──
final _completedJobs = [
  {
    'jobId': 'seed-job-1',
    'fields': {
      'customerId': _s('demo-customer-1'),
      'trade': _s('electrician'),
      'description': _s('Kitchen circuit breaker keeps tripping, needs replacement'),
      'urgency': _s('Now'),
      'location': _g(31.5220, 74.3600),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-1'),
      'matchedWorkers': _arr(['worker-1', 'worker-5']),
      'createdAt': _ts('2026-06-20T09:15:00Z'),
    },
  },
  {
    'jobId': 'seed-job-2',
    'fields': {
      'customerId': _s('demo-customer-2'),
      'trade': _s('electrician'),
      'description': _s('Install two new power outlets in the bedroom'),
      'urgency': _s('Scheduled'),
      'location': _g(31.5180, 74.3550),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-1'),
      'matchedWorkers': _arr(['worker-1', 'worker-5']),
      'createdAt': _ts('2026-07-01T14:30:00Z'),
    },
  },
  {
    'jobId': 'seed-job-3',
    'fields': {
      'customerId': _s('demo-customer-1'),
      'trade': _s('plumber'),
      'description': _s('Leaking pipe under kitchen sink needs repair'),
      'urgency': _s('Now'),
      'location': _g(31.5510, 74.3450),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-2'),
      'matchedWorkers': _arr(['worker-2', 'worker-6']),
      'createdAt': _ts('2026-06-18T16:45:00Z'),
    },
  },
  {
    'jobId': 'seed-job-4',
    'fields': {
      'customerId': _s('demo-customer-2'),
      'trade': _s('plumber'),
      'description': _s('Install new water heater in bathroom'),
      'urgency': _s('Scheduled'),
      'location': _g(31.5480, 74.3400),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-2'),
      'matchedWorkers': _arr(['worker-2', 'worker-6']),
      'createdAt': _ts('2026-07-05T08:00:00Z'),
    },
  },
  {
    'jobId': 'seed-job-5',
    'fields': {
      'customerId': _s('demo-customer-1'),
      'trade': _s('AC technician'),
      'description': _s('Split AC not cooling, suspected gas leak'),
      'urgency': _s('Now'),
      'location': _g(31.4740, 74.4120),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-3'),
      'matchedWorkers': _arr(['worker-3', 'worker-8']),
      'createdAt': _ts('2026-06-10T11:20:00Z'),
    },
  },
  {
    'jobId': 'seed-job-6',
    'fields': {
      'customerId': _s('demo-customer-2'),
      'trade': _s('AC technician'),
      'description': _s('Annual AC maintenance and deep cleaning'),
      'urgency': _s('Scheduled'),
      'location': _g(31.4700, 74.4080),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-3'),
      'matchedWorkers': _arr(['worker-3', 'worker-8']),
      'createdAt': _ts('2026-06-25T07:30:00Z'),
    },
  },
  {
    'jobId': 'seed-job-7',
    'fields': {
      'customerId': _s('demo-customer-1'),
      'trade': _s('carpenter'),
      'description': _s('Build custom wooden wardrobe for master bedroom'),
      'urgency': _s('Scheduled'),
      'location': _g(31.4890, 74.2970),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-4'),
      'matchedWorkers': _arr(['worker-4']),
      'createdAt': _ts('2026-06-05T10:00:00Z'),
    },
  },
  {
    'jobId': 'seed-job-8',
    'fields': {
      'customerId': _s('demo-customer-2'),
      'trade': _s('carpenter'),
      'description': _s('Repair broken dining chair and fix table leg'),
      'urgency': _s('Now'),
      'location': _g(31.4850, 74.2930),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-4'),
      'matchedWorkers': _arr(['worker-4']),
      'createdAt': _ts('2026-07-10T13:15:00Z'),
    },
  },
  {
    'jobId': 'seed-job-9',
    'fields': {
      'customerId': _s('demo-customer-1'),
      'trade': _s('electrician'),
      'description': _s('Complete house wiring for new room extension'),
      'urgency': _s('Scheduled'),
      'location': _g(31.5180, 74.3180),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-5'),
      'matchedWorkers': _arr(['worker-5', 'worker-1']),
      'createdAt': _ts('2026-06-12T09:00:00Z'),
    },
  },
  {
    'jobId': 'seed-job-10',
    'fields': {
      'customerId': _s('demo-customer-2'),
      'trade': _s('electrician'),
      'description': _s('Fix frequent power fluctuations in the office'),
      'urgency': _s('Now'),
      'location': _g(31.5140, 74.3140),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-5'),
      'matchedWorkers': _arr(['worker-5', 'worker-1']),
      'createdAt': _ts('2026-07-08T15:30:00Z'),
    },
  },
  {
    'jobId': 'seed-job-11',
    'fields': {
      'customerId': _s('demo-customer-1'),
      'trade': _s('plumber'),
      'description': _s('Unclog main bathroom drain'),
      'urgency': _s('Now'),
      'location': _g(31.5480, 74.3740),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-6'),
      'matchedWorkers': _arr(['worker-6', 'worker-2']),
      'createdAt': _ts('2026-06-22T17:00:00Z'),
    },
  },
  {
    'jobId': 'seed-job-12',
    'fields': {
      'customerId': _s('demo-customer-2'),
      'trade': _s('plumber'),
      'description': _s('Replace old kitchen faucet with new pull-down model'),
      'urgency': _s('Scheduled'),
      'location': _g(31.5440, 74.3700),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-6'),
      'matchedWorkers': _arr(['worker-6', 'worker-2']),
      'createdAt': _ts('2026-07-03T11:45:00Z'),
    },
  },
  {
    'jobId': 'seed-job-13',
    'fields': {
      'customerId': _s('demo-customer-1'),
      'trade': _s('tailor'),
      'description': _s('Alter three-piece suit for wedding'),
      'urgency': _s('Scheduled'),
      'location': _g(31.4820, 74.3480),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-7'),
      'matchedWorkers': _arr(['worker-7']),
      'createdAt': _ts('2026-06-28T12:00:00Z'),
    },
  },
  {
    'jobId': 'seed-job-14',
    'fields': {
      'customerId': _s('demo-customer-2'),
      'trade': _s('tailor'),
      'description': _s('Stitch new curtains for drawing room (6 panels)'),
      'urgency': _s('Scheduled'),
      'location': _g(31.4790, 74.3440),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-7'),
      'matchedWorkers': _arr(['worker-7']),
      'createdAt': _ts('2026-07-15T10:30:00Z'),
    },
  },
  {
    'jobId': 'seed-job-15',
    'fields': {
      'customerId': _s('demo-customer-1'),
      'trade': _s('AC technician'),
      'description': _s('Comprehensive AC servicing for 3 split units'),
      'urgency': _s('Scheduled'),
      'location': _g(31.5110, 74.3800),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-8'),
      'matchedWorkers': _arr(['worker-8', 'worker-3']),
      'createdAt': _ts('2026-06-08T08:30:00Z'),
    },
  },
  {
    'jobId': 'seed-job-16',
    'fields': {
      'customerId': _s('demo-customer-2'),
      'trade': _s('AC technician'),
      'description': _s('Install new 1.5 ton split AC in bedroom'),
      'urgency': _s('Now'),
      'location': _g(31.5070, 74.3760),
      'status': _s('completed'),
      'acceptedWorkerId': _s('worker-8'),
      'matchedWorkers': _arr(['worker-8', 'worker-3']),
      'createdAt': _ts('2026-07-12T07:00:00Z'),
    },
  },
];

// ── 16 Ratings (1 per completed job, customer rates worker) ──
final _jobRatings = [
  {
    'raterId': 'demo-customer-1',
    'fields': {
      'jobId': _s('seed-job-1'),
      'raterId': _s('demo-customer-1'),
      'ratedUserId': _s('worker-1'),
      'stars': _i(4),
      'comment': _s('Fixed the breaker quickly. Very professional work.'),
      'createdAt': _ts('2026-06-20T12:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-2',
    'fields': {
      'jobId': _s('seed-job-2'),
      'raterId': _s('demo-customer-2'),
      'ratedUserId': _s('worker-1'),
      'stars': _i(5),
      'comment': _s('Excellent work. Neat wiring and on time.'),
      'createdAt': _ts('2026-07-01T17:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-1',
    'fields': {
      'jobId': _s('seed-job-3'),
      'raterId': _s('demo-customer-1'),
      'ratedUserId': _s('worker-2'),
      'stars': _i(5),
      'comment': _s('Great plumber. Fixed the leak fast and cleaned up after.'),
      'createdAt': _ts('2026-06-18T19:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-2',
    'fields': {
      'jobId': _s('seed-job-4'),
      'raterId': _s('demo-customer-2'),
      'ratedUserId': _s('worker-2'),
      'stars': _i(4),
      'comment': _s('Water heater installed properly. Good quality work.'),
      'createdAt': _ts('2026-07-05T12:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-1',
    'fields': {
      'jobId': _s('seed-job-5'),
      'raterId': _s('demo-customer-1'),
      'ratedUserId': _s('worker-3'),
      'stars': _i(3),
      'comment': _s('AC is cooling now, but took two visits to fix it.'),
      'createdAt': _ts('2026-06-12T14:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-2',
    'fields': {
      'jobId': _s('seed-job-6'),
      'raterId': _s('demo-customer-2'),
      'ratedUserId': _s('worker-3'),
      'stars': _i(4),
      'comment': _s('Good maintenance service. AC running smoothly.'),
      'createdAt': _ts('2026-06-25T11:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-1',
    'fields': {
      'jobId': _s('seed-job-7'),
      'raterId': _s('demo-customer-1'),
      'ratedUserId': _s('worker-4'),
      'stars': _i(5),
      'comment': _s('Beautiful wardrobe! Excellent craftsmanship and finish.'),
      'createdAt': _ts('2026-06-10T16:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-2',
    'fields': {
      'jobId': _s('seed-job-8'),
      'raterId': _s('demo-customer-2'),
      'ratedUserId': _s('worker-4'),
      'stars': _i(4),
      'comment': _s('Chairs repaired perfectly. Looks good as new.'),
      'createdAt': _ts('2026-07-10T16:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-1',
    'fields': {
      'jobId': _s('seed-job-9'),
      'raterId': _s('demo-customer-1'),
      'ratedUserId': _s('worker-5'),
      'stars': _i(4),
      'comment': _s('House extension wiring done well. Everything works.'),
      'createdAt': _ts('2026-06-15T14:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-2',
    'fields': {
      'jobId': _s('seed-job-10'),
      'raterId': _s('demo-customer-2'),
      'ratedUserId': _s('worker-5'),
      'stars': _i(3),
      'comment': _s('Power fluctuations fixed, but arrived 30 min late.'),
      'createdAt': _ts('2026-07-08T18:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-1',
    'fields': {
      'jobId': _s('seed-job-11'),
      'raterId': _s('demo-customer-1'),
      'ratedUserId': _s('worker-6'),
      'stars': _i(4),
      'comment': _s('Drain unclogged quickly. Professional service.'),
      'createdAt': _ts('2026-06-22T19:30:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-2',
    'fields': {
      'jobId': _s('seed-job-12'),
      'raterId': _s('demo-customer-2'),
      'ratedUserId': _s('worker-6'),
      'stars': _i(5),
      'comment': _s('New faucet looks amazing. Very skilled plumber.'),
      'createdAt': _ts('2026-07-03T14:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-1',
    'fields': {
      'jobId': _s('seed-job-13'),
      'raterId': _s('demo-customer-1'),
      'ratedUserId': _s('worker-7'),
      'stars': _i(5),
      'comment': _s('Perfect fit! The suit looks tailored to perfection.'),
      'createdAt': _ts('2026-06-30T18:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-2',
    'fields': {
      'jobId': _s('seed-job-14'),
      'raterId': _s('demo-customer-2'),
      'ratedUserId': _s('worker-7'),
      'stars': _i(4),
      'comment': _s('Beautiful curtains. Great fabric work and stitching.'),
      'createdAt': _ts('2026-07-17T15:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-1',
    'fields': {
      'jobId': _s('seed-job-15'),
      'raterId': _s('demo-customer-1'),
      'ratedUserId': _s('worker-8'),
      'stars': _i(4),
      'comment': _s('All 3 ACs serviced. Good work, fair price.'),
      'createdAt': _ts('2026-06-08T13:00:00Z'),
    },
  },
  {
    'raterId': 'demo-customer-2',
    'fields': {
      'jobId': _s('seed-job-16'),
      'raterId': _s('demo-customer-2'),
      'ratedUserId': _s('worker-8'),
      'stars': _i(5),
      'comment': _s('New AC installed perfectly. Very professional team.'),
      'createdAt': _ts('2026-07-12T13:00:00Z'),
    },
  },
];

// ── 2 Open Jobs ──
final _openJobs = [
  {
    'jobId': 'seed-open-job-1',
    'fields': {
      'customerId': _s('demo-customer-1'),
      'trade': _s('electrician'),
      'description': _s('Urgent: Half the house has no power. Need electrician ASAP.'),
      'urgency': _s('Now'),
      'location': _g(31.5250, 74.3620),
      'status': _s('open'),
      'matchedWorkers': _arr(['worker-1', 'worker-5']),
      'createdAt': _ts(_now),
    },
  },
  {
    'jobId': 'seed-open-job-2',
    'fields': {
      'customerId': _s('demo-customer-2'),
      'trade': _s('plumber'),
      'description': _s('Main water pipe burst in the backyard. Emergency!'),
      'urgency': _s('Now'),
      'location': _g(31.5530, 74.3470),
      'status': _s('open'),
      'matchedWorkers': _arr(['worker-2', 'worker-6']),
      'createdAt': _ts(_now),
    },
  },
];
