const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');
const geo = require('../lib/utils/geo');
const roles = require('../lib/utils/roleHelpers');
const enums = require('../lib/constants/enums');
const storeReview = require('../lib/utils/storeReview');

// Runs the real check-in controller with stubbed models; the phone is far from the shop.
async function checkIn(phone, bodyPatch = {}) {
  const created = [];
  const party = { party_id: 'p1', state_id: 's1', latitude: 21.17, longitude: 72.83, location_source: 'verified' };
  const models = {
    Party: { findOne: async () => party },
    Salesman: { findOne: async () => ({ salesman_id: 'sm1' }) },
    SalesmanCheckIns: { findOne: async () => null, create: async (d) => { created.push(d); return { id: 'c1', ...d }; } },
  };
  const context = { module: { exports: {} }, console, process, require: (name) => {
    if (name.startsWith('../models/')) return models[path.basename(name)] || {};
    if (name === 'sequelize') return { Op: {} };
    if (name === '../utils/geo') return geo;
    if (name === '../utils/roleHelpers') return roles;
    if (name === '../utils/storeReview') return storeReview;
    if (name === '../constants/enums') return enums;
    if (name === '../utils/workingStates') return { salesmanCoversState: async () => true };
    if (name === '../utils/scopeHelpers') return { resolveUserScope: async () => ({ salesmanId: 'sm1' }) };
    if (name === '../utils/auditLogger') return { logAudit: async () => {} };
    return {};
  } };
  vm.runInNewContext(fs.readFileSync(path.join(__dirname, '../lib/controllers/salesmanCheckInsController.js'), 'utf8'), context);
  const now = new Date().toISOString();
  const later = new Date(Date.now() + 60000).toISOString();
  const req = { user: { user_id: 'u1', phone }, userRoleName: 'salesman', userRoleNames: ['salesman'], body: {
    party_id: 'p1', contact_person: 'Test', type: 'visit', check_in_date: now, in_time: now, out_time: later,
    next_visit_date: now, latitude: 37.42, longitude: -122.08, ...bodyPatch } };
  const res = { status(n) { this.statusCode = n; return this; }, json(d) { this.data = d; return this; } };
  await context.module.exports.createSalesmanCheckIn(req, res);
  return { res, created };
}

test('store review account can check in far from the shop', async () => {
  const { res, created } = await checkIn('+917600032000');
  assert.equal(res.statusCode, 201, JSON.stringify(res.data)); assert.equal(created.length, 1);
});
test('every other salesman is still refused, including other OTP-bypass numbers', async () => {
  for (const phone of ['+919876543210', '+917601010101']) {
    const { res, created } = await checkIn(phone);
    assert.equal(res.statusCode, 403, JSON.stringify(res.data)); assert.equal(res.data.code, 'too_far'); assert.equal(created.length, 0);
  }
});
test('review account must still send a location, and a phone in the body gives no exemption', async () => {
  const noLocation = (await checkIn('+917600032000', { latitude: null, longitude: null })).res;
  assert.equal(noLocation.statusCode, 400); assert.match(noLocation.data.error, /location/i);
  assert.equal((await checkIn('+919876543210', { phone: '+917600032000' })).res.statusCode, 403);
});
test('missing user or phone is never the review account', () => {
  for (const u of [undefined, null, {}, { phone: '' }, { phone: '32000' }]) assert.equal(storeReview.isStoreReviewUser(u), false);
});
