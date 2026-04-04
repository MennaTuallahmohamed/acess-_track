"use strict";

const jwt = require("jsonwebtoken");

const secret = process.env.JWT_SECRET || "access-track-dev-secret-change-in-production";

function signAccessToken(userId, roleName) {
  return jwt.sign({ sub: userId, role: roleName }, secret, { expiresIn: "7d" });
}

function verifyAccessToken(token) {
  return jwt.verify(token, secret);
}

module.exports = { signAccessToken, verifyAccessToken };
