const test = require("node:test");
const assert = require("node:assert/strict");
const {
  canMarkAsDelivered,
  isAssignedToCourier,
  isCourierProfile,
} = require("../delivery_policy");

test("only courier profiles pass the role check", () => {
  assert.equal(isCourierProfile({ rol: "repartidor" }), true);
  assert.equal(isCourierProfile({ rol: "encargado" }), false);
  assert.equal(isCourierProfile(null), false);
});

test("an order is visible only to its assigned courier", () => {
  const order = { repartidor_id: "courier-uid" };

  assert.equal(isAssignedToCourier(order, "courier-uid"), true);
  assert.equal(isAssignedToCourier(order, "another-uid"), false);
  assert.equal(isAssignedToCourier(order, null), false);
});

test("only active delivery states can transition to delivered", () => {
  for (const status of [
    "pendiente",
    "preparando",
    "Preparando",
    "en camino",
  ]) {
    assert.equal(canMarkAsDelivered(status), true, status);
  }
  assert.equal(canMarkAsDelivered("entregado"), false);
  assert.equal(canMarkAsDelivered("cancelado"), false);
});
