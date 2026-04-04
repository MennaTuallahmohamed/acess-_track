# Access Track Backend

## Setup

1. Copy `.env.example` to `.env` and update `DATABASE_URL`.
2. Install dependencies:
   - `npm install`
3. Generate Prisma client:
   - `npm run prisma:generate`
4. Create/apply migrations:
   - `npm run prisma:migrate -- --name init`
5. Start API:
   - `npm run dev`

## API

- Health check: `GET /health`
- Generic CRUD base: `/api/:model`

Supported model names:

- `roles`
- `users`
- `locations`
- `deviceTypes`
- `devices`
- `inspectionTasks`
- `inspections`
- `inspectionImages`
- `maintenanceLogs`
- `deviceMovements`
- `deviceStatusHistory`
- `auditLogs`

Examples:

- `GET /api/devices`
- `GET /api/devices/1`
- `POST /api/devices`
- `PATCH /api/devices/1`
- `DELETE /api/devices/1`
