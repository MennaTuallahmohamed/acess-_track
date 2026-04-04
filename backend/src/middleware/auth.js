"use strict";

const { verifyAccessToken } = require("../lib/jwt");
const { fail } = require("../lib/respond");

function requireAuth(req, res, next) {
  const h = req.headers.authorization;
  if (!h || !h.startsWith("Bearer ")) {
    return fail(res, "Unauthorized", 401);
  }
  const token = h.slice(7).trim();
  if (!token) {
    return fail(res, "Unauthorized", 401);
  }
  try {
    const payload = verifyAccessToken(token);
    req.userId = Number(payload.sub);
    req.userRole = payload.role;
    next();
  } catch {
    return fail(res, "Invalid or expired token", 401);
  }
}

module.exports = { requireAuth };
