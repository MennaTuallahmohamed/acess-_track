require("dotenv").config();

const express = require("express");
const cors = require("cors");
const path = require("path");
const { PrismaClient } = require("@prisma/client");
const mobileRouter = require("./routes/mobile");

const app = express();
const prisma = new PrismaClient();

app.use(cors());
app.use(express.json());
app.use("/uploads", express.static(path.join(__dirname, "../uploads")));
app.use(mobileRouter);

const port = Number(process.env.PORT || 4000);

const modelConfig = {
  roles: { delegate: "role", include: { users: true } },
  users: { delegate: "user", include: { role: true } },
  locations: { delegate: "location", include: { devices: true } },
  deviceTypes: { delegate: "deviceType", include: { devices: true } },
  devices: {
    delegate: "device",
    include: { location: true, deviceType: true }
  },
  inspectionTasks: {
    delegate: "inspectionTask",
    include: { device: true, assignedTo: true, createdBy: true }
  },
  inspections: {
    delegate: "inspection",
    include: { device: true, technician: true, task: true, images: true }
  },
  inspectionImages: { delegate: "inspectionImage", include: { inspection: true } },
  maintenanceLogs: {
    delegate: "maintenanceLog",
    include: { device: true, createdBy: true }
  },
  deviceMovements: { delegate: "deviceMovement", include: { device: true, movedBy: true } },
  deviceStatusHistory: {
    delegate: "deviceStatusHistory",
    include: { device: true, changedBy: true }
  },
  auditLogs: { delegate: "auditLog", include: { user: true } },
  notifications: { delegate: "notification", include: { user: true } }
};

function getDelegate(modelKey) {
  const config = modelConfig[modelKey];
  if (!config) return null;
  return { prismaDelegate: prisma[config.delegate], include: config.include };
}

function parseId(value) {
  const id = Number(value);
  return Number.isInteger(id) && id > 0 ? id : null;
}

app.get("/health", async (_req, res) => {
  try {
    await prisma.$queryRaw`SELECT 1`;
    return res.json({ ok: true, db: "connected" });
  } catch (error) {
    return res.status(500).json({ ok: false, db: "disconnected", error: error.message });
  }
});

app.get("/api/:model", async (req, res) => {
  const delegate = getDelegate(req.params.model);
  if (!delegate) return res.status(404).json({ message: "Model not found" });

  try {
    const items = await delegate.prismaDelegate.findMany({ include: delegate.include });
    return res.json(items);
  } catch (error) {
    return res.status(400).json({ message: error.message });
  }
});

app.get("/api/:model/:id", async (req, res) => {
  const delegate = getDelegate(req.params.model);
  if (!delegate) return res.status(404).json({ message: "Model not found" });

  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ message: "Invalid id" });

  try {
    const item = await delegate.prismaDelegate.findUnique({
      where: { id },
      include: delegate.include
    });

    if (!item) return res.status(404).json({ message: "Not found" });
    return res.json(item);
  } catch (error) {
    return res.status(400).json({ message: error.message });
  }
});

app.post("/api/:model", async (req, res) => {
  const delegate = getDelegate(req.params.model);
  if (!delegate) return res.status(404).json({ message: "Model not found" });

  try {
    const created = await delegate.prismaDelegate.create({ data: req.body });
    return res.status(201).json(created);
  } catch (error) {
    return res.status(400).json({ message: error.message });
  }
});

app.patch("/api/:model/:id", async (req, res) => {
  const delegate = getDelegate(req.params.model);
  if (!delegate) return res.status(404).json({ message: "Model not found" });

  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ message: "Invalid id" });

  try {
    const updated = await delegate.prismaDelegate.update({
      where: { id },
      data: req.body
    });
    return res.json(updated);
  } catch (error) {
    return res.status(400).json({ message: error.message });
  }
});

app.delete("/api/:model/:id", async (req, res) => {
  const delegate = getDelegate(req.params.model);
  if (!delegate) return res.status(404).json({ message: "Model not found" });

  const id = parseId(req.params.id);
  if (!id) return res.status(400).json({ message: "Invalid id" });

  try {
    await delegate.prismaDelegate.delete({ where: { id } });
    return res.status(204).send();
  } catch (error) {
    return res.status(400).json({ message: error.message });
  }
});

async function start() {
  try {
    await prisma.$connect();
    app.listen(port, () => {
      console.log(`Backend listening on http://localhost:${port}`);
    });
  } catch (error) {
    console.error("Failed to start server:", error);
    process.exit(1);
  }
}

start();
