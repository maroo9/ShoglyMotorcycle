import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shoghly/Models/MotorcycleModel.dart';
import 'package:shoghly/Models/PaymentModel.dart';
import 'package:shoghly/Models/DebtModel.dart';
import 'package:shoghly/Models/representativeModel.dart';
import 'package:shoghly/fetures/mainlayout/tabs/Motorcycles/Motorcycles.dart';

import '../Models/MotorcycleIncomeRecordModel.dart';
import '../Models/MaintenanceModel.dart';
import '../Models/NotificationModel.dart';
import '../Models/UserModel (Operation Manager).dart';

class FirebaseServices {
  /// git the instance of the firebase firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<UserCredential> registers(String email, String password,
      String phone) async {
    UserCredential userCredential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password);
    return userCredential;
  }

  static Future<UserCredential> login(String email, String password) async {
    UserCredential userCredential = await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password);
    return userCredential;
  }
  static addUserToFirestore(UserModel user) {
    FirebaseFirestore db = FirebaseFirestore.instance;
    CollectionReference<UserModel> usercollection =
    db.collection("Users").withConverter<UserModel>(
      fromFirestore: (snapshot, _) => UserModel.fromJson(snapshot.data()!),
      toFirestore: (user, _) => user.toJson(),
    );
    DocumentReference<UserModel> userDocument = usercollection.doc(user.id);
    return userDocument.set(user);
  }
  static Future<UserModel?> getUserById(String id) async {
    FirebaseFirestore db = FirebaseFirestore.instance;
    CollectionReference<UserModel> usercollection =
    db.collection("Users").withConverter<UserModel>(
      fromFirestore: (snapshot, _) => UserModel.fromJson(snapshot.data()!),
      toFirestore: (user, _) => user.toJson(),
    );
    DocumentReference<UserModel> userDocument = usercollection.doc(id);
    DocumentSnapshot<UserModel> userSnapshot = await userDocument.get();
    return userSnapshot.data();
  }

  static Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }
  /// add the motor cycles to fire store :
  static Future<void> addMotorCyclesTofirestore(MotorcycleModel Motor) {
    FirebaseFirestore dbs = FirebaseFirestore.instance;
    CollectionReference<MotorcycleModel> MotorCollections =
    dbs.collection("Motors").withConverter<MotorcycleModel>(
      fromFirestore: (snapshot, _) => MotorcycleModel.fromJson(snapshot.data()!),
      toFirestore: (Motor, _) => Motor.toJson(),
    );
    DocumentReference<MotorcycleModel> Motordocument = MotorCollections.doc(Motor.id);
    return Motordocument.set(Motor);
  }
  /// function to  update the user to fire base fire store
  static Future<void>UpdateUserToFirestore(MotorcycleModel Motor) {
    FirebaseFirestore db = FirebaseFirestore.instance;
    CollectionReference<MotorcycleModel> MotorCollections =
    db.collection("Motors").withConverter<MotorcycleModel>(
      fromFirestore: (snapshot, _) => MotorcycleModel.fromJson(snapshot.data()!),
      toFirestore: (Motor, _) => Motor.toJson(),
    );
    DocumentReference<MotorcycleModel> userDocument = MotorCollections.doc(Motor.id);
    return userDocument.update(Motor.toJson());
  }



  static Future<void> addMotorRepresttiveTofirestore(RepresentativeModel representative) {
    FirebaseFirestore dbs = FirebaseFirestore.instance;
    CollectionReference<RepresentativeModel> RepresentativeCollections =
    dbs.collection("Representatives").withConverter<RepresentativeModel>(
      fromFirestore: (snapshot, _) => RepresentativeModel.fromJson(snapshot.data()!),
      toFirestore: (representative, _) => representative.toJson(),
    );
    DocumentReference<RepresentativeModel> representativedocument = RepresentativeCollections.doc(representative.id);
    return representativedocument.set(representative);
  }
  /// The Payments withe the reset day   section  the firestore:
  static Future<void> addPaymentsTofirestore(PaymentModel payment) {
    FirebaseFirestore dbs = FirebaseFirestore.instance;
    CollectionReference<PaymentModel>paymentCollections =
    dbs.collection("Payments").withConverter<PaymentModel>(
      fromFirestore: (snapshot, _) => PaymentModel.fromJson(snapshot.data()!),
      toFirestore: (payment, _) => payment.toJson(),
    );
    DocumentReference<PaymentModel> paymentedocument = paymentCollections.doc(payment.id);
    return paymentedocument.set(payment);
  }

  static CollectionReference<DebtModel> get _debts => FirebaseFirestore.instance
      .collection('Debts')
      .withConverter<DebtModel>(
        fromFirestore: (snapshot, _) => DebtModel.fromJson(snapshot.data()!),
        toFirestore: (debt, _) => debt.toJson(),
      );

  static Stream<List<DebtModel>> streamDebts() => _debts.snapshots().map(
      (query) => query.docs.map((doc) => doc.data()).toList());

  static Future<void> saveDebt(DebtModel debt) => _debts.doc(debt.id).set(debt);

  static Future<void> addDebtRepayment(String debtId, DebtRepayment repayment) async {
    final ref = _debts.doc(debtId);
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      final debt = snapshot.data();
      if (debt == null) throw StateError('Debt was not found.');
      if (repayment.amount <= 0 || repayment.amount > debt.remainingAmount + 0.001) {
        throw StateError('Repayment must be greater than zero and no more than the remaining balance.');
      }
      transaction.set(ref, DebtModel(
        id: debt.id,
        personName: debt.personName,
        representativeId: debt.representativeId,
        originalAmount: debt.originalAmount,
        date: debt.date,
        note: debt.note,
        repayments: [...debt.repayments, repayment],
      ));
    });
  }

  /// The Maintance  section  the firestore:
  static Future<void> addMentanceTofirestore(MaintenanceModel Maintenance ) {
    FirebaseFirestore dbs = FirebaseFirestore.instance;
    CollectionReference<MaintenanceModel>MaintenanceCollections =
    dbs.collection("Maintenances").withConverter<MaintenanceModel>(
      fromFirestore: (snapshot, _) => MaintenanceModel.fromJson(snapshot.data()!),
      toFirestore: (Maintenance, _) => Maintenance.toJson(),
    );
    DocumentReference<MaintenanceModel> Maintenancedocument = MaintenanceCollections.doc(Maintenance.id);
    return Maintenancedocument.set(Maintenance);
  }
  static Future<void> addNotification(NotificationModel notification) async {
    FirebaseFirestore an = FirebaseFirestore.instance;
    CollectionReference<NotificationModel> notificationsCollection =
    an.collection("notifications").withConverter<NotificationModel>(
      fromFirestore: (snapshot, _) =>
          NotificationModel.fromJson(snapshot.data()!),
      toFirestore: (notification, _) => notification.toJson(),
    );

    await notificationsCollection.add(notification);
  }



  static Future<void> addTotalIncome( MotorcycleIncomeRecordModel totalincome) async {
    FirebaseFirestore an = FirebaseFirestore.instance;
    CollectionReference<MotorcycleIncomeRecordModel>incomesCollection=
    an.collection("totalincomes").withConverter<MotorcycleIncomeRecordModel>(
      fromFirestore: (snapshot, _) => MotorcycleIncomeRecordModel.fromjson(snapshot.data()!, snapshot.id),
      toFirestore: (income, _) => income.tojson(),
    );

    await incomesCollection.add(totalincome);
  }

  // Archives every payment passed in into `totalincomes` (permanent),
  /// then deletes them from `Payments`. Atomic — either both happen or neither.
  static Future<void> archiveAndResetDay(
      List<PaymentModel> paymentsToArchive,
      ) async {
    final FirebaseFirestore db = FirebaseFirestore.instance;
    final WriteBatch batch = db.batch();

    for (final payment in paymentsToArchive) {
      final DocumentReference incomeRef =
      db.collection("totalincomes").doc(); // new permanent record

      final MotorcycleIncomeRecordModel record = MotorcycleIncomeRecordModel(
        id: incomeRef.id,
        motorcycleId: payment.motorcycleId,
        representativeId: payment.representativeId,
        TOTAL: payment.amount,
        date: payment.paymentDate.toDate(),
        note: "Daily Reset Archive",
      );

      batch.set(incomeRef, record.tojson());

      final DocumentReference paymentRef =
      db.collection("Payments").doc(payment.id);
      batch.delete(paymentRef);
    }

    await batch.commit();
  }










///..........................................................................................
  ///Streams  of data

/// get the motor cycles from fire store :
  static Stream<List<MotorcycleModel>> streamMotorcycles() {
    FirebaseFirestore ff = FirebaseFirestore.instance;
    CollectionReference<MotorcycleModel> allMotors =
    ff.collection("Motors").withConverter<MotorcycleModel>(
      fromFirestore: (snapshot, _) => MotorcycleModel.fromJson(snapshot.data()!),
      toFirestore: (Motor, _) => Motor.toJson(),
    );

    return allMotors
        .snapshots()
        .map((query) => query.docs.map((doc) => doc.data()).toList());
  }

  static Stream<List<RepresentativeModel>> streamRepresentatives() {
    FirebaseFirestore ff = FirebaseFirestore.instance;
    CollectionReference<RepresentativeModel> allReprestitive =
    ff.collection("Representatives").withConverter<RepresentativeModel>(
      fromFirestore: (snapshot, _) => RepresentativeModel.fromJson(snapshot.data()!),
      toFirestore: (representative, _) => representative.toJson(),
    );

    return allReprestitive
        .snapshots()
        .map((query) => query.docs.map((doc) => doc.data()).toList());
  }

  static Stream<List<PaymentModel>> streamPayments() {
    FirebaseFirestore ff = FirebaseFirestore.instance;
    CollectionReference<PaymentModel> allPayments =
    ff.collection("Payments").withConverter<PaymentModel>(
      fromFirestore: (snapshot, _) => PaymentModel.fromJson(snapshot.data()!),
      toFirestore: (payment, _) => payment.toJson(),
    );

    return allPayments
        .snapshots()
        .map((query) => query.docs.map((doc) => doc.data()).toList());
  }


  static Stream<List<MaintenanceModel>> streamMaintenance() {
    FirebaseFirestore ff = FirebaseFirestore.instance;
    CollectionReference<MaintenanceModel> allMaintances =
    ff.collection("Maintenances").withConverter<MaintenanceModel>(
      fromFirestore: (snapshot, _) => MaintenanceModel.fromJson(snapshot.data()!),
      toFirestore: (payment, _) => payment.toJson(),
    );

    return allMaintances
        .snapshots()
        .map((query) => query.docs.map((doc) => doc.data()).toList());
  }











  static Stream<List<MotorcycleIncomeRecordModel>> streamIncomes() {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    final CollectionReference<MotorcycleIncomeRecordModel> incomesCollection =
    firestore
        .collection("totalincomes")
        .withConverter<MotorcycleIncomeRecordModel>(
      fromFirestore: (snapshot, _) =>
          MotorcycleIncomeRecordModel.fromjson(
            snapshot.data()!,
            snapshot.id,
          ),
      toFirestore: (totalincome, _) => totalincome.tojson(),
    );

    return incomesCollection.snapshots().map(
          (query) => query.docs.map((doc) => doc.data()).toList(),
    );
  }














  static Stream<List<NotificationModel>>streamNotficationss(String userId){
    final FirebaseFirestore _firestore = FirebaseFirestore.instance;
    return _firestore
        .collection("notifications")
        .where("userId", isEqualTo: userId).orderBy("createdAt", descending: true)
        .withConverter<NotificationModel>(
      fromFirestore: (snapshot, _) =>
          NotificationModel.fromJson(snapshot.data()!),
      toFirestore: (notification, _) => notification.toJson(),
    )
        .snapshots()
        .map((query) => query.docs.map((doc) => doc.data()).toList());
  }

























}


