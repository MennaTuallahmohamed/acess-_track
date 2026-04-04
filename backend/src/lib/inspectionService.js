"use strict";

const { PrismaClient } = require("@prisma/client");
const { formatReportNumber } = require("./reportNumber");

/**
 * Creates an inspection and applies device status / history / maintenance rules.
 * @param {import('@prisma/client').PrismaClient} prisma
 */
async function createInspectionWithSideEffects(prisma, body, expectedTechnicianId) {
  const {
    deviceId,
    technicianId,
    taskId,
    inspectionStatus,
    issueReason,
    notes,
    latitude,
    longitude,
    locationText,
    inspectedAt
  } = body;

  if (Number(technicianId) !== Number(expectedTechnicianId)) {
    const err = new Error("technicianId does not match authenticated user");
    err.statusCode = 403;
    throw err;
  }

  const inspectedDate = inspectedAt ? new Date(inspectedAt) : new Date();

  return prisma.$transaction(async (tx) => {
    const device = await tx.device.findUnique({ where: { id: Number(deviceId) } });
    if (!device) {
      const err = new Error("Device not found");
      err.statusCode = 404;
      throw err;
    }

    const oldStatus = device.currentStatus;

    const inspection = await tx.inspection.create({
      data: {
        deviceId: Number(deviceId),
        technicianId: Number(technicianId),
        taskId: taskId != null ? Number(taskId) : null,
        inspectionStatus,
        issueReason: issueReason || null,
        notes: notes || null,
        latitude: latitude != null ? Number(latitude) : null,
        longitude: longitude != null ? Number(longitude) : null,
        locationText: locationText || null,
        inspectedAt: inspectedDate
      }
    });

    let newDeviceStatus = oldStatus;

    if (inspectionStatus === "OK") {
      newDeviceStatus = "OK";
    } else if (inspectionStatus === "NOT_OK") {
      newDeviceStatus = "NEEDS_MAINTENANCE";
    } else if (inspectionStatus === "PARTIAL") {
      newDeviceStatus = "NEEDS_MAINTENANCE";
    } else if (inspectionStatus === "NOT_REACHABLE") {
      newDeviceStatus = "UNDER_MAINTENANCE";
    }

    await tx.device.update({
      where: { id: Number(deviceId) },
      data: {
        currentStatus: newDeviceStatus,
        lastInspectionAt: inspectedDate
      }
    });

    await tx.deviceStatusHistory.create({
      data: {
        deviceId: Number(deviceId),
        oldStatus,
        newStatus: newDeviceStatus,
        changedById: Number(technicianId),
        note:
          `نتيجة التفتيش: ${inspectionStatus}` +
          (notes ? ` — ${String(notes).slice(0, 400)}` : "")
      }
    });

    if (inspectionStatus === "NOT_OK") {
      await tx.maintenanceLog.create({
        data: {
          deviceId: Number(deviceId),
          createdById: Number(technicianId),
          status: "OPEN",
          issueReason: issueReason || notes || "تم الإبلاغ أثناء التفتيش",
          notes: notes || null,
          sentOut: false,
          startedAt: inspectedDate
        }
      });
    }

    const reportNumber = formatReportNumber(inspection.id, inspection.inspectedAt);

    return { inspection, reportNumber };
  });
}

module.exports = { createInspectionWithSideEffects };
