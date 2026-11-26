# ---- Frontend (TanStack Start, Nitro node-server output) ----
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json* ./
# `npm install` (not `npm ci`) so the first build works even if the lockfile is stale.
# After you commit a regenerated package-lock.json you can switch this to `npm ci`.
RUN npm install --no-audit --no-fund
COPY . .

# VITE_* values are baked into the bundle at build time, so they are build args.
ARG VITE_API_BASE_URL=/api
ARG VITE_USE_MOCK_API=false
ARG VITE_GOOGLE_CLIENT_ID=
ENV VITE_API_BASE_URL=$VITE_API_BASE_URL \
    VITE_USE_MOCK_API=$VITE_USE_MOCK_API \
    VITE_GOOGLE_CLIENT_ID=$VITE_GOOGLE_CLIENT_ID
RUN npm run build

FROM node:22-alpine AS runtime
WORKDIR /app
ENV NODE_ENV=production PORT=3000 HOST=0.0.0.0
# Nitro bundles its own dependencies, so only the build output is needed.
COPY --from=build /app/.output ./.output
EXPOSE 3000
USER node
CMD ["node", ".output/server/index.mjs"]
