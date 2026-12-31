const { storeReviewNumbers } = require('../constants/constants');

const lastTen = (p) => String(p || '').replace(/\D/g, '').slice(-10);

// True only for the logged-in store-review test account. Pass req.user (loaded from the
// database by the auth middleware), never a phone number taken from the request body.
function isStoreReviewUser(user) {
    const key = lastTen(user && user.phone);
    return key.length === 10 && storeReviewNumbers.some((n) => lastTen(n) === key);
}

module.exports = { isStoreReviewUser };
