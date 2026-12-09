const { initializeApp } = require("firebase-admin/app");
const { FieldPath, getFirestore } = require("firebase-admin/firestore");
const { HttpsError, onCall } = require("firebase-functions/v2/https");
const {
  canMarkAsDelivered,
  isAssignedToCourier,
  isCourierProfile,
} = require("./delivery_policy");

initializeApp();

const db = getFirestore();
const region = "us-east1";

async function requireCourier(uid) {
  const profile = await db.collection("perfiles").doc(uid).get();
  if (!profile.exists || !isCourierProfile(profile.data())) {
    throw new HttpsError(
      "permission-denied",
      "La cuenta no tiene el rol de repartidor.",
    );
  }
}

function requireAuthenticatedUid(request) {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError("unauthenticated", "Debes iniciar sesión.");
  }
  return uid;
}

function requireOrderId(value) {
  if (typeof value !== "string" || value.length === 0 || value.includes("/")) {
    throw new HttpsError("invalid-argument", "El identificador del pedido no es válido.");
  }
  return value;
}

function serializeOrder(document) {
  const data = document.data();
  if (typeof data.estado !== "string") {
    throw new HttpsError(
      "failed-precondition",
      "El pedido no tiene un estado válido.",
    );
  }
  const number = data.id;
  const createdAt = data.creado_at;
  return {
    orderId: document.id,
    number: typeof number === "number" ? number : null,
    status: data.estado,
    total: typeof data.total === "string" ? data.total : null,
    createdAt:
      createdAt && typeof createdAt.toDate === "function"
        ? createdAt.toDate().toISOString()
        : null,
    hasAddress: data.direccion_id !== null && data.direccion_id !== undefined,
  };
}

exports.listAssignedOrders = onCall({ region }, async (request) => {
  const uid = requireAuthenticatedUid(request);
  await requireCourier(uid);

  const requestedPageSize = request.data?.pageSize ?? 50;
  if (
    typeof requestedPageSize !== "number" ||
    !Number.isInteger(requestedPageSize) ||
    requestedPageSize < 1 ||
    requestedPageSize > 100
  ) {
    throw new HttpsError(
      "invalid-argument",
      "El tamaño de página debe estar entre 1 y 100.",
    );
  }

  const cursor = request.data?.cursor;
  if (cursor !== undefined && (typeof cursor !== "string" || cursor.includes("/"))) {
    throw new HttpsError("invalid-argument", "El cursor no es válido.");
  }

  let query = db
    .collection("pedidos")
    .where("repartidor_id", "==", uid)
    .orderBy(FieldPath.documentId())
    .limit(requestedPageSize + 1);
  if (cursor) query = query.startAfter(cursor);

  const result = await query.get();
  const hasMore = result.docs.length > requestedPageSize;
  const documents = result.docs.slice(0, requestedPageSize);
  return {
    orders: documents.map(serializeOrder),
    nextCursor: hasMore ? documents[documents.length - 1].id : null,
  };
});

exports.getDeliveryAddress = onCall({ region }, async (request) => {
  const uid = requireAuthenticatedUid(request);
  await requireCourier(uid);
  const orderId = requireOrderId(request.data?.orderId);

  const orderSnapshot = await db.collection("pedidos").doc(orderId).get();
  if (
    !orderSnapshot.exists ||
    !isAssignedToCourier(orderSnapshot.data(), uid)
  ) {
    throw new HttpsError("not-found", "No se encontró el pedido asignado.");
  }

  const order = orderSnapshot.data();
  const addressId = order.direccion_id;
  if (addressId === null || addressId === undefined) {
    return { address: null };
  }

  const addressSnapshot = await db
    .collection("direcciones")
    .doc(String(addressId))
    .get();
  if (!addressSnapshot.exists) {
    throw new HttpsError(
      "failed-precondition",
      "No se encontró la dirección asociada al pedido.",
    );
  }

  const address = addressSnapshot.data();
  if (
    typeof order.perfil_id !== "string" ||
    address.perfil_id !== order.perfil_id
  ) {
    throw new HttpsError(
      "failed-precondition",
      "La dirección no pertenece al cliente del pedido.",
    );
  }

  return {
    address: {
      text: typeof address.direccion_texto === "string"
        ? address.direccion_texto
        : "",
      latitude: typeof address.latitud === "number" ? address.latitud : null,
      longitude: typeof address.longitud === "number" ? address.longitud : null,
    },
  };
});

exports.markOrderDelivered = onCall({ region }, async (request) => {
  const uid = requireAuthenticatedUid(request);
  const orderId = requireOrderId(request.data?.orderId);
  const profileRef = db.collection("perfiles").doc(uid);
  const orderRef = db.collection("pedidos").doc(orderId);

  return db.runTransaction(async (transaction) => {
    const [profileSnapshot, orderSnapshot] = await Promise.all([
      transaction.get(profileRef),
      transaction.get(orderRef),
    ]);

    if (
      !profileSnapshot.exists ||
      profileSnapshot.get("rol") !== "repartidor"
    ) {
      throw new HttpsError(
        "permission-denied",
        "La cuenta no tiene el rol de repartidor.",
      );
    }
    if (!orderSnapshot.exists || orderSnapshot.get("repartidor_id") !== uid) {
      throw new HttpsError("not-found", "No se encontró el pedido asignado.");
    }

    const order = orderSnapshot.data();
    if (!isAssignedToCourier(order, uid)) {
      throw new HttpsError("not-found", "No se encontró el pedido asignado.");
    }

    const currentStatus = order.estado;
    if (currentStatus === "entregado") {
      return { status: "entregado", alreadyDelivered: true };
    }
    if (!canMarkAsDelivered(currentStatus)) {
      throw new HttpsError(
        "failed-precondition",
        "El estado actual no permite marcar este pedido como entregado.",
      );
    }

    transaction.update(orderRef, { estado: "entregado" });
    return { status: "entregado", alreadyDelivered: false };
  });
});
