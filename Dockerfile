# Stage 1: Build React Frontend
FROM node:22.16-alpine AS frontend-builder

# Set working directory for frontend
WORKDIR /app/frontend

# Copy frontend package files and install dependencies
COPY frontend/package.json ./
COPY frontend/package-lock.json ./
# If you use yarn or pnpm, adjust accordingly (e.g., copy yarn.lock or pnpm-lock.yaml and use yarn install or pnpm install)
RUN npm install

# Copy the rest of the frontend source code
COPY frontend/ ./

# Build the frontend
RUN npm run build

# Stage 2: Python Backend
FROM python:3.13-slim

# -- Install UV --
# https://docs.astral.sh/uv/guides/integration/docker/
# First install curl, then install UV using the standalone installer
# The installer requires curl (and certificates) to download the release archive
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates

RUN apt-get update && apt-get install -y curl && \
    curl -LsSf https://astral.sh/uv/install.sh | sh && \
    apt-get clean && rm -rf /var/lib/apt/lists/*
ENV PATH="/root/.local/bin:$PATH"
# -- End of UV installation --

# Install tesseract-ocr for image text extraction
RUN apt-get update && apt-get install -y tesseract-ocr && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# -- Copy built frontend from builder stage --
# The app.py expects the frontend build to be at ../frontend/dist relative to its own location.
# If app.py is at /deps/backend/src/agent/app.py, then ../frontend/dist resolves to /deps/frontend/dist.
COPY --from=frontend-builder /app/frontend/dist /app/frontend/dist

# Set frontend path for production
ENV FRONTEND_DIST_PATH=/app/frontend/dist
# -- End of copying built frontend --

# -- Installing all local dependencies using UV --
# Set working directory for backend
WORKDIR /app/backend

# Copy dependency files
COPY backend/pyproject.toml backend/uv.lock ./

# Export and install dependencies
RUN uv export --frozen --no-cache > requirements.txt && \
    UV_SYSTEM_PYTHON=1 uv pip install --system -r requirements.txt
# -- End of local dependencies install --

# Bring in the actual application code
COPY backend/src ./src

CMD ["fastapi", "run", "/app/backend/src/main.py", "--port", "80", "--host", "0.0.0.0", "--forwarded-allow-ips", "*"]