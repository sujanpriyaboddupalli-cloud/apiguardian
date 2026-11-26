# Deploying API Guardian on AWS

Stack: Docker → GitHub Actions → Amazon ECR → EC2 (Docker Compose + Caddy) → MongoDB Atlas.

## What each file does
| File | Purpose |
|---|---|
| `Dockerfile` | Builds the frontend into a standalone Node server (port 3000). |
| `backend/Dockerfile` | Packages the Express API + cron checker (port 4000). |
| `docker-compose.yml` | Local full stack (Mongo + API + web): `docker compose up --build`. |
| `deploy/docker-compose.prod.yml` | Runs on EC2: Caddy + web + api, images pulled from ECR. |
| `deploy/Caddyfile` | Routes `DOMAIN` → web, `API_DOMAIN` → api, with automatic HTTPS. |
| `deploy/.env.example` | Server-side secrets template (copy to `deploy/.env` on EC2). |
| `.github/workflows/ci-cd.yml` | Lint + build on every push; on `main` also builds images, pushes to ECR, redeploys EC2. |

## One-time AWS setup
1. **ECR:** create two repositories, `apiguardian-web` and `apiguardian-api`.
2. **EC2:** Ubuntu 24.04, t3.small. Security group: 80/443 open to all, 22 to your IP. Attach an Elastic IP.
3. **EC2 role:** attach an IAM instance role with `AmazonEC2ContainerRegistryReadOnly`.
4. **On the server:**
   ```sh
   sudo apt update && sudo apt install -y docker.io docker-compose-v2 unzip curl
   curl -s https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip -o awscliv2.zip && unzip -q awscliv2.zip && sudo ./aws/install
   sudo usermod -aG docker ubuntu   # log out and back in
   mkdir -p ~/apiguardian/deploy
   ```
   Copy `deploy/docker-compose.prod.yml` and `deploy/Caddyfile` there, and create `deploy/.env` from `deploy/.env.example`.
5. **DNS:** point `DOMAIN` and `API_DOMAIN` (A records) at the Elastic IP.
6. **MongoDB Atlas:** create a cluster, a DB user, and allow the EC2 Elastic IP in Network Access.
7. **GitHub → AWS (OIDC):** create an IAM role trusted by `token.actions.githubusercontent.com` for your repo, with ECR push permissions.
8. **Google sign-in (optional):** add `https://DOMAIN` as an authorized origin in Google Cloud Console.

## GitHub settings
- Secrets: `AWS_ROLE_ARN`, `EC2_HOST` (Elastic IP), `EC2_SSH_KEY` (private key text).
- Variables: `AWS_REGION`, `API_DOMAIN`, `VITE_GOOGLE_CLIENT_ID`.

Push to `main` and the pipeline deploys.

## Notes
- Run `npm install` once and commit the new `package-lock.json` (the old one still lists the removed Lovable package). Then you can change `npm install` to `npm ci` in the Dockerfile and workflow.
- Never commit `.env` files. They are git-ignored.
- The files in this guide were written without being run, so expect small fixes on the first deploy.
