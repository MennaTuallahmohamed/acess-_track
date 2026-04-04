"use strict";

const express = require("express");
const path = require("path");
const fs = require("fs");
const multer = require("multer");
const { PrismaClient } = require("@prisma/client");
const { ok, fail } = require("../lib/respond");
const { signAccessToken } = require("../lib/jwt");
const { verifyPassword } = require("../lib/password");
const { formatReportNumber } = require("../lib/reportNumber");
const { createInspectionWithSideEffects } = require("../lib/inspectionService");
const { requireAuth } = require("../middleware/auth");

const prisma = new PrismaClient();
const router = express.Router();

const uploadDir = path.join(__dirname, "../../uploads");
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, uploadDir),
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname) || ".jpg";
    cb(null, `insp-${Date.now()}-${Math.random().toString(36).slice(2, 10)}${ext}`);
  }
});
const upload = multer({ storage, limits: { fileSize: 12 * 1024 * 1024 } });

function startEndOfToday() {
  const now = new Date();
  const start = new Date(now.getFullYear(), now.getMonth(), now.getDate(), 0, 0, 0, 0);
  const end = new Date(now.getFullYear(), now.getMonth(), now.getDate(), 23, 59, 59, 999);
  return { start, end };
}

function userPublic(u) {
  return {
    id: u.id,
    fullName:
      u.fullName ||
      [u.firstName, u.lastName].filter(Boolean).join(" ").trim() ||
      u.username ||
      u.email ||
      "",
    username: u.username,
    email: u.email,
    jobTitle: u.jobTitle,
    region: u.region || "",
    role: u.role?.name?.toUpperCase?.() || "TECHNICIAN",
    isActive: u.isActive,
    status: u.status
  };
}

/** POST /auth/login */
router.post("/auth/login", async (req, res) => {
  const emailOrUsername = (req.body?.emailOrUsername ?? req.body?.username ?? "")
    .toString()
    .trim();
  const password = (req.body?.password ?? "").toString();
  if (!emailOrUsername || !password) {
    return fail(res, "Missing credentials", 400);
  }
  try {
    const user = await prisma.user.findFirst({
      where: {
        OR: [
          { username: emailOrUsername },
          { email: emailOrUsername },
          { officeNumber: emailOrUsername }
        ],
        isActive: true,
        status: "ACTIVE"
      },
      include: { role: true }
    });
    if (!user) {
      return fail(res, "Invalid credentials", 401);
    }
    const match = await verifyPassword(password, user.passwordHash);
    if (!match) {
      return fail(res, "Invalid credentials", 401);
    }
    const accessToken = signAccessToken(user.id, user.role.name);
    return ok(res, {
      accessToken,
      user: userPublic(user)
    });
  } catch (e) {
    return fail(res, e.message, 400);
  }
});

/** GET /dashboard/technician */
router.get("/dashboard/technician", requireAuth, async (req, res) => {
  const technicianId = req.userId;
  try {
    const user = await prisma.user.findUnique({
      where: { id: technicianId },
      include: { role: true }
    });
    if (!user) {
      return fail(res, "User not found", 404);
    }
    const { start, end } = startEndOfToday();

    const todayRows = await prisma.inspection.findMany({
      where: {
        technicianId,
        inspectedAt: { gte: start, lte: end }
      }
    });

    const todayInspections = todayRows.length;
    const okDevices = todayRows.filter((r) => r.inspectionStatus === "OK").length;
    const needMaintenance = todayRows.filter((r) =>
      ["NOT_OK", "PARTIAL"].includes(r.inspectionStatus)
    ).length;
    const pendingReview = todayRows.filter((r) => r.inspectionStatus === "NOT_REACHABLE").length;

    const latest = await prisma.inspection.findMany({
      where: { technicianId },
      orderBy: { inspectedAt: "desc" },
      take: 10,
      include: {
        device: { include: { deviceType: true, location: true } }
      }
    });

    const latestInspections = latest.map((i) => ({
      inspectionId: i.id,
      deviceId: i.deviceId,
      deviceName: i.device?.deviceName || "",
      status: i.inspectionStatus,
      inspectedAt: i.inspectedAt.toISOString()
    }));

    const technicianName =
      user.fullName ||
      [user.firstName, user.lastName].filter(Boolean).join(" ").trim() ||
      user.username ||
      "";

    return ok(res, {
      technicianId,
      technicianName,
      todayInspections,
      okDevices,
      needMaintenance,
      pendingReview,
      latestInspections
    });
  } catch (e) {
    return fail(res, e.message, 400);
  }
});

/** GET /devices/lookup/:code */
router.get("/devices/lookup/:code", requireAuth, async (req, res) => {
  let code;
  try {
    code = decodeURIComponent(req.params.code || "");
  } catch {
    code = req.params.code || "";
  }
  if (!code.trim()) {
    return fail(res, "Missing code", 400);
  }
  try {
    const device = await prisma.device.findFirst({
      where: {
        OR: [{ deviceCode: code }, { barcode: code }]
      },
      include: { location: true, deviceType: true }
    });
    if (!device) {
      return fail(res, "Device not found", 404);
    }

    const lastInsp = await prisma.inspection.findFirst({
      where: { deviceId: device.id },
      orderBy: { inspectedAt: "desc" },
      include: { technician: true }
    });

    let lastInspectorName = null;
    if (lastInsp?.technician) {
      const t = lastInsp.technician;
      lastInspectorName =
        t.fullName ||
        [t.firstName, t.lastName].filter(Boolean).join(" ").trim() ||
        t.username ||
        null;
    }

    const data = {
      ...device,
      lastInspectorName,
      lastInspectionRecordAt: lastInsp?.inspectedAt?.toISOString?.() || null
    };

    return ok(res, data);
  } catch (e) {
    return fail(res, e.message, 400);
  }
});

/** POST /inspections */
router.post("/inspections", requireAuth, async (req, res) => {
  try {
    const { inspection, reportNumber } = await createInspectionWithSideEffects(
      prisma,
      req.body,
      req.userId
    );
    const out = {
      id: inspection.id,
      deviceId: inspection.deviceId,
      technicianId: inspection.technicianId,
      taskId: inspection.taskId,
      inspectionStatus: inspection.inspectionStatus,
      issueReason: inspection.issueReason,
      notes: inspection.notes,
      latitude: inspection.latitude,
      longitude: inspection.longitude,
      locationText: inspection.locationText,
      inspectedAt: inspection.inspectedAt.toISOString(),
      reportNumber
    };
    return ok(res, out, 201);
  } catch (e) {
    const code = e.statusCode || 400;
    return fail(res, e.message, code);
  }
});

/** POST /inspection-images */
router.post(
  "/inspection-images",
  requireAuth,
  upload.single("image"),
  async (req, res) => {
    try {
      const inspectionId = Number(req.body.inspectionId);
      const imageType = (req.body.imageType || "inspection").toString();
      if (!inspectionId || !req.file) {
        return fail(res, "inspectionId and image file required", 400);
      }

      const insp = await prisma.inspection.findUnique({ where: { id: inspectionId } });
      if (!insp || insp.technicianId !== req.userId) {
        return fail(res, "Inspection not found or forbidden", 403);
      }

      const imageUrl = `/uploads/${req.file.filename}`;
      const row = await prisma.inspectionImage.create({
        data: {
          inspectionId,
          imageUrl,
          imageType
        }
      });

      return ok(
        res,
        {
          id: row.id,
          inspectionId: row.inspectionId,
          imageUrl,
          imageType: row.imageType,
          createdAt: row.createdAt.toISOString()
        },
        201
      );
    } catch (e) {
      return fail(res, e.message, 400);
    }
  }
);

/** GET /inspections/my-history */
router.get("/inspections/my-history", requireAuth, async (req, res) => {
  try {
    const rows = await prisma.inspection.findMany({
      where: { technicianId: req.userId },
      orderBy: { inspectedAt: "desc" },
      take: 500,
      include: { device: true }
    });
    const data = rows.map((i) => ({
      inspectionId: i.id,
      deviceId: i.deviceId,
      deviceName: i.device?.deviceName || "",
      locationText: i.locationText || "",
      inspectionStatus: i.inspectionStatus,
      inspectedAt: i.inspectedAt.toISOString(),
      reportNumber: formatReportNumber(i.id, i.inspectedAt)
    }));
    return ok(res, data);
  } catch (e) {
    return fail(res, e.message, 400);
  }
});

/** GET /users/me */
router.get("/users/me", requireAuth, async (req, res) => {
  try {
    const user = await prisma.user.findUnique({
      where: { id: req.userId },
      include: { role: true }
    });
    if (!user) {
      return fail(res, "Not found", 404);
    }
    const totalInspections = await prisma.inspection.count({
      where: { technicianId: user.id }
    });
    const now = new Date();
    const monthStart = new Date(now.getFullYear(), now.getMonth(), 1);
    const monthlyInspections = await prisma.inspection.count({
      where: {
        technicianId: user.id,
        inspectedAt: { gte: monthStart }
      }
    });
    const completionRate = Math.min(100, Math.round((monthlyInspections / 25) * 100));

    return ok(res, {
      id: user.id,
      fullName:
        user.fullName ||
        [user.firstName, user.lastName].filter(Boolean).join(" ").trim() ||
        user.username ||
        "",
      username: user.username,
      jobTitle: user.jobTitle,
      region: user.region || "",
      monthlyInspections,
      totalInspections,
      completionRate
    });
  } catch (e) {
    return fail(res, e.message, 400);
  }
});

/** GET /notifications/my-notifications */
router.get("/notifications/my-notifications", requireAuth, async (req, res) => {
  try {
    const rows = await prisma.notification.findMany({
      where: { userId: req.userId },
      orderBy: { createdAt: "desc" },
      take: 100
    });
    const data = rows.map((n) => ({
      id: n.id,
      userId: n.userId,
      title: n.title,
      body: n.body,
      type: n.type,
      referenceId: n.referenceId,
      isRead: n.isRead,
      createdAt: n.createdAt.toISOString()
    }));
    return ok(res, data);
  } catch (e) {
    return fail(res, e.message, 400);
  }
});

/** POST /sync/push */
router.post("/sync/push", requireAuth, async (req, res) => {
  const inspections = Array.isArray(req.body?.inspections) ? req.body.inspections : [];
  let synced = 0;
  const errors = [];
  for (const item of inspections) {
    try {
      await createInspectionWithSideEffects(prisma, item, req.userId);
      synced += 1;
    } catch (e) {
      errors.push({ localId: item.localId, message: e.message });
    }
  }
  return ok(res, { synced, failed: errors.length, errors });
});

module.exports = router;
