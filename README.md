# API Guardian

API monitoring and incident tracking platform. Add an endpoint, and API Guardian checks it on a schedule, records response time and uptime, opens an incident when it fails, and emails an alert.

**Live demo:** https://apiguardian-web.onrender.com
**API health check:** https://apiguardian-api.onrender.com/api/health

> Hosted on Render's free plan, so the first load after idle can take about a minute while the services wake up.

## Features

- Email/password sign-up and login, plus Google sign-in
- Create, edit, pause and delete monitors (URL, HTTP method, expected status code, timeout, check interval)
- Background checker that records response time, status (up / degraded / down) and a latency history
- Incidents opened automatically after consecutive failures, with a timeline, and auto-resolved on recovery
- Email alerts (down and recovered) sent through SMTP
- Dashboard with overview, monitors, incidents, analytics, alerts and status pages

## Tech stack

| Layer | Technology |
|---|---|
| Frontend | React 19, TanStack Start / Router, Vite, Tailwind CSS, Radix UI, Recharts, three.js |
| Backend | Node.js, Express |
| Database | MongoDB (Atlas) with Mongoose |
| Auth | JWT, bcryptjs, Google ID token verification |
| Scheduling | node-cron |
| Email | Nodemailer (SMTP) |
| Hosting | Render (two web services), MongoDB Atlas |
| Optional | Docker, docker-compose, GitHub Actions + AWS (see `DEPLOY.md`) |

## Architecture

```
Browser (React app, Render web service)
        |  HTTPS, JSON + JWT
        v
Express API (Render web service)  <---->  MongoDB Atlas
        |
        +-- node-cron checker: fetches each monitor's URL, updates status,
            opens/resolves incidents, sends email alerts via SMTP
```

## API routes

| Method | Route | Purpose |
|---|---|---|
| GET | `/api/health` | Health check |
| POST | `/api/auth/signup`, `/api/auth/login`, `/api/auth/google` | Authentication |
| GET | `/api/auth/me` | Current user |
| GET, POST | `/api/monitors` | List / create monitors |
| GET, PUT, DELETE | `/api/monitors/:id` | Read / update / delete a monitor |
| POST | `/api/monitors/:id/pause` | Pause or resume a monitor |
| GET | `/api/incidents`, `/api/incidents/:id` | List / read incidents |
| POST | `/api/incidents/:id/resolve` | Resolve an incident |
| GET | `/api/overview` | Dashboard summary |

## Project structure

```
src/              React app (routes, components, API client)
backend/src/      Express API
  app.js          App setup and routes
  server.js       Starts the server and the checker
  checker.js      Scheduled monitor checks and incident logic
  mailer.js       Email alerts
  models/         User, Monitor, Incident (Mongoose)
  routes/         auth, monitors, incidents, overview
render.yaml       Render Blueprint (both services)
Dockerfile, docker-compose.yml, deploy/   Optional container setup
```

## Run locally

You need Node.js 22 and a MongoDB connection string (a free Atlas cluster works).

```sh
# 1. Backend
cd backend
cp .env.example .env     # then fill in MONGODB_URI and
