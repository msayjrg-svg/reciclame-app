// Pruebas de las reglas de seguridad con el emulador de Firestore.
// Ejecutar: npm test  (requiere Java)
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails, assertSucceeds, initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, increment, query, where, runTransaction, serverTimestamp, setDoc, updateDoc, writeBatch,
} from 'firebase/firestore';

let env;
const newUser = (rol, extra = {}) => ({
  nombre: 'Test', email: 't@x.cl', rol,
  puntos: 0, puntosHistoricos: 0, kgTotal: 0, registros: 0, kgPorMaterial: {}, ...extra,
});

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-reciclame',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8'), host: '127.0.0.1', port: 8080 },
  });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'config/materiales'),
      { glass: 100, plastic: 120, paper: 80, aluminum: 150, organic: 50 });
    await setDoc(doc(db, 'usuarios/ana'), newUser('resident', { puntos: 1000, puntosHistoricos: 1000 }));
    await setDoc(doc(db, 'usuarios/tom'), newUser('tourist'));
    await setDoc(doc(db, 'usuarios/muni'), newUser('municipal'));
    await setDoc(doc(db, 'recompensas/compost'), { nombre: 'Compost', costo: 800, activa: true });
  });
});

const db = (uid) => env.authenticatedContext(uid).firestore();

function recycleBatch(fs, uid, id, { kg, material = 'glass', puntos, userPuntos = puntos }) {
  const b = writeBatch(fs);
  b.set(doc(fs, `registros_reciclaje/${id}`), {
    uid, material, kg, puntos, creadoEn: serverTimestamp(), creadoLocal: Date.now(),
  });
  b.update(doc(fs, `usuarios/${uid}`), {
    puntos: increment(userPuntos), puntosHistoricos: increment(userPuntos),
    kgTotal: increment(kg), registros: increment(1),
    [`kgPorMaterial.${material}`]: increment(kg), ultimoRegistroId: id,
  });
  return b.commit();
}

describe('perfiles', () => {
  test('crear perfil residente o turista con contadores en cero', async () => {
    await assertSucceeds(setDoc(doc(db('nuevo'), 'usuarios/nuevo'), newUser('tourist')));
  });
  test('no se puede crear un perfil municipal desde la app', async () => {
    await assertFails(setDoc(doc(db('x'), 'usuarios/x'), newUser('municipal')));
  });
  test('no se puede crear un perfil con puntos', async () => {
    await assertFails(setDoc(doc(db('x'), 'usuarios/x'), newUser('resident', { puntos: 99 })));
  });
  test('no se puede cambiar el propio rol ni sumarse puntos', async () => {
    await assertFails(updateDoc(doc(db('tom'), 'usuarios/tom'), { rol: 'municipal' }));
    await assertFails(updateDoc(doc(db('ana'), 'usuarios/ana'), { puntos: 99999 }));
  });
  test('sí se puede cambiar el nombre', async () => {
    await assertSucceeds(updateDoc(doc(db('ana'), 'usuarios/ana'), { nombre: 'Ana P.' }));
  });
  test('no se puede leer el perfil de otro usuario', async () => {
    await assertFails(getDoc(doc(db('tom'), 'usuarios/ana')));
    await assertSucceeds(getDoc(doc(db('muni'), 'usuarios/ana')));
  });
});

describe('registro de reciclaje', () => {
  test('residente registra 2,5 kg de vidrio = 250 pts', async () => {
    await assertSucceeds(recycleBatch(db('ana'), 'ana', 'r1', { kg: 2.5, puntos: 250 }));
  });
  test('puntos inflados se rechazan', async () => {
    await assertFails(recycleBatch(db('ana'), 'ana', 'r1', { kg: 1, puntos: 5000 }));
  });
  test('sumar al usuario más puntos que el registro se rechaza', async () => {
    await assertFails(recycleBatch(db('ana'), 'ana', 'r1', { kg: 1, puntos: 100, userPuntos: 900 }));
  });
  test('redondeo: 0,3 kg de aluminio = 45 pts', async () => {
    await assertSucceeds(recycleBatch(db('ana'), 'ana', 'r1', { kg: 0.3, material: 'aluminum', puntos: 45 }));
  });
  test('más de 50 kg se rechaza', async () => {
    await assertFails(recycleBatch(db('ana'), 'ana', 'r1', { kg: 60, puntos: 6000 }));
  });
  test('dos registros seguidos (como al sincronizar sin conexión)', async () => {
    const fs = db('ana');
    await assertSucceeds(recycleBatch(fs, 'ana', 'r1', { kg: 1, puntos: 100 }));
    await assertSucceeds(recycleBatch(fs, 'ana', 'r2', { kg: 2, material: 'plastic', puntos: 240 }));
  });
  test('reutilizar un registro ya existente se rechaza', async () => {
    const fs = db('ana');
    await recycleBatch(fs, 'ana', 'r1', { kg: 1, puntos: 100 });
    await assertFails(updateDoc(doc(fs, 'usuarios/ana'), {
      puntos: increment(100), puntosHistoricos: increment(100), registros: increment(1),
      ultimoRegistroId: 'r1',
    }));
  });
  test('sin config/materiales se usan los puntos por defecto', async () => {
    await env.withSecurityRulesDisabled((ctx) => deleteDoc(doc(ctx.firestore(), 'config/materiales')));
    await assertSucceeds(recycleBatch(db('ana'), 'ana', 'r1', { kg: 2, material: 'plastic', puntos: 240 }));
    await assertFails(recycleBatch(db('ana'), 'ana', 'r2', { kg: 1, puntos: 999 }));
  });
  test('el residente puede leer su historial (consulta por uid)', async () => {
    const fs = db('ana');
    await recycleBatch(fs, 'ana', 'r1', { kg: 1, puntos: 100 });
    await assertSucceeds(getDocs(query(collection(fs, 'registros_reciclaje'), where('uid', '==', 'ana'))));
    await assertFails(getDocs(query(collection(db('tom'), 'registros_reciclaje'), where('uid', '==', 'ana'))));
  });
  test('turista no puede registrar reciclaje', async () => {
    await assertFails(recycleBatch(db('tom'), 'tom', 'r1', { kg: 1, puntos: 100 }));
  });
  test('los registros son inmutables', async () => {
    await recycleBatch(db('ana'), 'ana', 'r1', { kg: 1, puntos: 100 });
    await assertFails(updateDoc(doc(db('ana'), 'registros_reciclaje/r1'), { kg: 40 }));
  });
});

describe('canje de recompensas', () => {
  const redeem = (fs, uid, id, costo = 800, descuento = costo) => runTransaction(fs, async (tx) => {
    await tx.get(doc(fs, `usuarios/${uid}`));
    tx.set(doc(fs, `canjes/${id}`), {
      uid, recompensaId: 'compost', recompensaNombre: 'Compost', costo, estado: 'pendiente',
      creadoEn: serverTimestamp(),
    });
    tx.update(doc(fs, `usuarios/${uid}`), { puntos: increment(-descuento), ultimoCanjeId: id });
  });

  test('canje válido descuenta el costo', async () => {
    await assertSucceeds(redeem(db('ana'), 'ana', 'c1'));
  });
  test('sin saldo suficiente se rechaza', async () => {
    const fs = db('ana');
    await redeem(fs, 'ana', 'c1');
    await assertFails(redeem(fs, 'ana', 'c2'));
  });
  test('costo alterado se rechaza', async () => {
    await assertFails(redeem(db('ana'), 'ana', 'c1', 1, 1));
  });
  test('municipal cambia el estado del canje', async () => {
    await redeem(db('ana'), 'ana', 'c1');
    await assertSucceeds(updateDoc(doc(db('muni'), 'canjes/c1'), { estado: 'aprobado' }));
    await assertFails(updateDoc(doc(db('ana'), 'canjes/c1'), { estado: 'entregado' }));
  });
});

describe('retiros y contenido', () => {
  test('residente pide retiro; municipal lo confirma', async () => {
    await assertSucceeds(setDoc(doc(db('ana'), 'solicitudes_retiro/s1'), {
      uid: 'ana', tipo: 'reciclables', direccion: 'Te Pito o Te Henua', fecha: new Date(),
      bloque: '10:00 - 14:00', estado: 'pendiente',
    }));
    await assertSucceeds(updateDoc(doc(db('muni'), 'solicitudes_retiro/s1'), { estado: 'aprobado' }));
  });
  test('cualquiera ve los puntos limpios; solo municipal los edita', async () => {
    await assertSucceeds(getDoc(doc(env.unauthenticatedContext().firestore(), 'puntos_limpios/p1')));
    await assertFails(setDoc(doc(db('ana'), 'puntos_limpios/p1'), { nombre: 'x' }));
    await assertSucceeds(setDoc(doc(db('muni'), 'puntos_limpios/p1'), { nombre: 'x' }));
  });
  test('solo municipal edita recompensas y puntaje', async () => {
    await assertFails(updateDoc(doc(db('ana'), 'recompensas/compost'), { costo: 1 }));
    await assertFails(updateDoc(doc(db('ana'), 'config/materiales'), { glass: 9999 }));
    await assertSucceeds(updateDoc(doc(db('muni'), 'recompensas/compost'), { costo: 900 }));
  });
});

describe('comunidad: sectores', () => {
  beforeEach(async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      const fs = ctx.firestore();
      await setDoc(doc(fs, 'sectores/tahai'), { nombre: 'Tahai', puntos: 0, kg: 0, vecinos: 0, kgMes: {} });
      await setDoc(doc(fs, 'sectores/moeroa'), { nombre: 'Moeroa', puntos: 0, kg: 0, vecinos: 3, kgMes: {} });
    });
  });

  function join(fs, uid, nuevo, anterior) {
    const b = writeBatch(fs);
    b.update(doc(fs, `usuarios/${uid}`), { sector: nuevo });
    b.update(doc(fs, `sectores/${nuevo}`), { vecinos: increment(1) });
    if (anterior) b.update(doc(fs, `sectores/${anterior}`), { vecinos: increment(-1) });
    return b.commit();
  }

  function recycleWithSector(fs, uid, id, sector, { kg, puntos, mes = '2026-12', sectorPuntos = puntos }) {
    const b = writeBatch(fs);
    b.set(doc(fs, `registros_reciclaje/${id}`), {
      uid, material: 'glass', kg, puntos, mes, creadoEn: serverTimestamp(), creadoLocal: Date.now(),
    });
    b.update(doc(fs, `usuarios/${uid}`), {
      puntos: increment(puntos), puntosHistoricos: increment(puntos),
      kgTotal: increment(kg), registros: increment(1),
      'kgPorMaterial.glass': increment(kg), ultimoRegistroId: id,
    });
    b.update(doc(fs, `sectores/${sector}`), {
      puntos: increment(sectorPuntos), kg: increment(kg), [`kgMes.${mes}`]: increment(kg),
    });
    return b.commit();
  }

  test('residente se une a un sector y luego se cambia', async () => {
    await assertSucceeds(join(db('ana'), 'ana', 'tahai'));
    await assertSucceeds(join(db('ana'), 'ana', 'moeroa', 'tahai'));
  });
  test('no se puede unir sin sumar vecino, ni el turista', async () => {
    await assertFails(updateDoc(doc(db('ana'), 'usuarios/ana'), { sector: 'tahai' }));
    await assertFails(join(db('tom'), 'tom', 'tahai'));
  });
  test('no se pueden sumar vecinos ni puntos al sector libremente', async () => {
    await assertFails(updateDoc(doc(db('ana'), 'sectores/tahai'), { vecinos: increment(1) }));
    await assertFails(updateDoc(doc(db('ana'), 'sectores/tahai'), { puntos: 9999 }));
  });
  test('el reciclaje suma puntos y kg al sector del vecino', async () => {
    await assertSucceeds(join(db('ana'), 'ana', 'tahai'));
    await assertSucceeds(recycleWithSector(db('ana'), 'ana', 'r1', 'tahai', { kg: 2.5, puntos: 250 }));
    await assertFails(recycleWithSector(db('ana'), 'ana', 'r2', 'tahai', { kg: 1, puntos: 100, sectorPuntos: 5000 }));
    await assertFails(recycleWithSector(db('ana'), 'ana', 'r3', 'moeroa', { kg: 1, puntos: 100 }));
  });
  test('todos leen el ranking; solo el municipio crea sectores', async () => {
    await assertSucceeds(getDocs(collection(db('tom'), 'sectores')));
    await assertFails(setDoc(doc(db('ana'), 'sectores/nuevo'), { nombre: 'X', puntos: 0, kg: 0, vecinos: 0, kgMes: {} }));
    await assertSucceeds(setDoc(doc(db('muni'), 'sectores/nuevo'), { nombre: 'X', puntos: 0, kg: 0, vecinos: 0, kgMes: {} }));
  });
});

describe('avisos', () => {
  test('el municipio publica y todos leen', async () => {
    await assertSucceeds(setDoc(doc(db('muni'), 'avisos/a1'), { titulo: 'Corte de agua', texto: '...', tipo: 'emergencia' }));
    await assertSucceeds(getDocs(collection(db('tom'), 'avisos')));
    await assertFails(setDoc(doc(db('ana'), 'avisos/a2'), { titulo: 'x' }));
  });
  test('el usuario marca sus avisos como leídos', async () => {
    await assertSucceeds(updateDoc(doc(db('ana'), 'usuarios/ana'), { avisosLeidosHasta: serverTimestamp() }));
  });
});

describe('cuenta de funcionario', () => {
  test('sin código municipal configurado no se puede crear', async () => {
    await assertFails(setDoc(doc(db('f1'), 'usuarios/f1'), newUser('municipal', { codigoMunicipal: 'x' })));
  });
  test('con el código correcto sí; con uno incorrecto no', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'privado/municipal'), { codigo: 'RAPA-2026' });
    });
    await assertFails(setDoc(doc(db('f2'), 'usuarios/f2'), newUser('municipal', { codigoMunicipal: 'otro' })));
    await assertSucceeds(setDoc(doc(db('f3'), 'usuarios/f3'), newUser('municipal', { codigoMunicipal: 'RAPA-2026' })));
  });
  test('nadie puede leer el código', async () => {
    await assertFails(getDoc(doc(db('muni'), 'privado/municipal')));
    await assertFails(getDoc(doc(db('ana'), 'privado/municipal')));
  });
});
