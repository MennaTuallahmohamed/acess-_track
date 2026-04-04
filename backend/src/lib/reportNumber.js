"use strict";

function formatReportNumber(inspectionId, inspectedAt) {
  const d = inspectedAt ? new Date(inspectedAt) : new Date();
  const y = d.getFullYear();
  const n = String(inspectionId).padStart(5, "0");
  return `RPT-${y}-${n}`;
}

module.exports = { formatReportNumber };
