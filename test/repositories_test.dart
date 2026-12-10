import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reciclame/features/auth/domain/user_role.dart';
import 'package:reciclame/features/pickup/data/pickup_repository.dart';
import 'package:reciclame/features/pickup/domain/pickup_request.dart';
import 'package:reciclame/features/profile/domain/user_profile.dart';
import 'package:reciclame/features/recycling/data/recycling_repository.dart';
import 'package:reciclame/features/recycling/domain/recyclable_material.dart';
import 'package:reciclame/features/rewards/data/rewards_repository.dart';
import 'package:reciclame/features/rewards/domain/reward.dart';

Future<FakeFirebaseFirestore> _db() async {
  final db = FakeFirebaseFirestore();
  await db
      .doc('usuarios/ana')
      .set(
        UserProfile.newUserData(
          name: 'Ana',
          email: 'ana@x.cl',
          role: UserRole.resident,
        ),
      );
  await db.doc('config/materiales').set({'glass': 100, 'plastic': 200});
  await db.doc('recompensas/compost').set({
    'nombre': 'Compost',
    'descripcion': '',
    'costo': 800,
    'activa': true,
  });
  return db;
}

Future<UserProfile> _profile(FakeFirebaseFirestore db) async =>
    UserProfile.fromDoc(await db.doc('usuarios/ana').get());

void main() {
  test('registrar reciclaje suma puntos, kilos y contador', () async {
    final db = await _db();
    final repo = RecyclingRepository(db);
    final pts = await repo.register(
      uid: 'ana',
      material: RecyclableMaterial.plastic,
      kg: 2.5,
    );
    await Future<void>.delayed(Duration.zero);
    expect(pts, 500, reason: 'usa la tasa configurada (200 pts/kg)');
    final p = await _profile(db);
    expect(p.points, 500);
    expect(p.lifetimePoints, 500);
    expect(p.totalKg, 2.5);
    expect(p.recordCount, 1);
    expect(p.kgByMaterial['plastic'], 2.5);
    final history = await repo.watchHistory('ana').first;
    expect(history.single.points, 500);
  });

  test('el historial se ordena del más reciente al más antiguo', () async {
    final db = await _db();
    final repo = RecyclingRepository(db);
    await repo.register(uid: 'ana', material: RecyclableMaterial.glass, kg: 1);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await repo.register(
      uid: 'ana',
      material: RecyclableMaterial.plastic,
      kg: 1,
    );
    await Future<void>.delayed(Duration.zero);
    final history = await repo.watchHistory('ana').first;
    expect(history.map((r) => r.material), [
      RecyclableMaterial.plastic,
      RecyclableMaterial.glass,
    ]);
  });

  test('canjear descuenta puntos sin bajar los históricos', () async {
    final db = await _db();
    await RecyclingRepository(db)
        .register(uid: 'ana', material: RecyclableMaterial.glass, kg: 10);
    await Future<void>.delayed(Duration.zero);
    final rewards = RewardsRepository(db);
    await rewards.redeem(uid: 'ana', rewardId: 'compost');
    final p = await _profile(db);
    expect(p.points, 200);
    expect(p.lifetimePoints, 1000);
    final mine = await rewards.watchMyRedemptions('ana').first;
    expect(mine.single.status, RequestStatus.pendiente);
  });

  test('canjear sin saldo lanza InsufficientPointsException', () async {
    final db = await _db();
    expect(
      () => RewardsRepository(db).redeem(uid: 'ana', rewardId: 'compost'),
      throwsA(
        isA<InsufficientPointsException>().having(
          (e) => e.missing,
          'faltan',
          800,
        ),
      ),
    );
  });

  test('rechazar un canje devuelve los puntos', () async {
    final db = await _db();
    await db.doc('usuarios/ana').update({'puntos': 800});
    final rewards = RewardsRepository(db);
    await rewards.redeem(uid: 'ana', rewardId: 'compost');
    final c = (await rewards.watchAllRedemptions().first).single;
    await rewards.setStatus(c, RequestStatus.rechazado);
    expect((await _profile(db)).points, 800);
  });

  test('solicitar retiro a domicilio', () async {
    final db = await _db();
    final repo = PickupRepository(db);
    repo.request(
      uid: 'ana',
      userName: 'Ana',
      type: PickupType.organicos,
      address: 'Te Pito o Te Henua S/N',
      date: DateTime(2026, 12, 10),
      slot: PickupSlots.all.first,
    );
    await Future<void>.delayed(Duration.zero);
    final mine = await repo.watchMine('ana').first;
    expect(mine.single.type, PickupType.organicos);
    expect(mine.single.status, RequestStatus.pendiente);
  });
}
