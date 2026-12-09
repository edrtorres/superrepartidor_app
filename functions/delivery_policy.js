const deliverableStatuses = new Set([
  "pendiente",
  "preparando",
  "Preparando",
  "en camino",
]);

function isCourierProfile(profile) {
  return profile?.rol === "repartidor";
}

function isAssignedToCourier(order, uid) {
  return typeof uid === "string" && order?.repartidor_id === uid;
}

function canMarkAsDelivered(status) {
  return deliverableStatuses.has(status);
}

module.exports = {
  canMarkAsDelivered,
  isAssignedToCourier,
  isCourierProfile,
};
