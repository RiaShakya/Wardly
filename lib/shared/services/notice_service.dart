import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/notice_model.dart';

class NoticeService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  Future<String> createNotice({
    required String title,
    required String description,
    required String category,
    required String location,
    required String createdBy,
    bool isEmergency = false,
  }) async {
    final ref = db.collection('notices').doc();

    final notice = NoticeModel(
      id: ref.id,
      title: title,
      description: description,
      category: category,
      location: location,
      createdBy: createdBy,
      isEmergency: isEmergency,
    );

    await ref.set(notice.toMap());

    return ref.id;
  }

  Stream<List<NoticeModel>> getNotices() {
    return db.collection('notices').snapshots().map(
          (snapshot) {
        final notices = snapshot.docs
            .map((doc) => NoticeModel.fromDoc(doc))
            .toList();

        notices.sort((a, b) =>
            (b.createdAt ?? DateTime(2000))
                .compareTo(a.                                                                                                           createdAt ?? DateTime(2000)));

        return notices;
      },
    );
  }

  Future<void> deleteNotice(String noticeId) async {
    await db.collection('notices').doc(noticeId).delete();
  }
}
