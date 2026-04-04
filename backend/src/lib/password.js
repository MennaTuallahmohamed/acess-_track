"use strict";

const bcrypt = require("bcryptjs");

async function verifyPassword(plain, storedHash) {
  if (!storedHash || !plain) return false;
  if (storedHash.startsWith("$2")) {
    return bcrypt.compare(plain, storedHash);
  }
  return plain === storedHash;
}

async function hashPassword(plain) {
  return bcrypt.hash(plain, 10);
}

module.exports = { verifyPassword, hashPassword };
