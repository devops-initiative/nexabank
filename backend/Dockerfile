
# ==========================================
# Stage 1: Build
# ==========================================
FROM node:24-bookworm-slim AS builder

WORKDIR /app

# Copy dependency manifests
COPY package.json package-lock.json ./

# Install all dependencies required for building
RUN npm ci

# Copy application source
COPY tsconfig.json ./
COPY src ./src

# Compile TypeScript
RUN npm run build


# ==========================================
# Stage 2: Production
# ==========================================
FROM node:24-bookworm-slim AS production

ENV NODE_ENV=production

WORKDIR /app

# Copy dependency manifests
COPY package.json package-lock.json ./

# Install production dependencies only
RUN npm ci --omit=dev \
    && npm cache clean --force

# Copy compiled application from builder
COPY --from=builder /app/dist ./dist

# Run as non-root user
USER node

# Application port
EXPOSE 4000

# Start application
CMD ["node", "dist/server.js"]
