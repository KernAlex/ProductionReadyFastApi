# Quick Start Guide

Get PantryScraps up and running in minutes!

## Prerequisites Check

```bash
# Check if you have the required tools
docker --version        # Should be installed
python --version        # Should be 3.13+
uv --version           # Should be installed
node --version         # Should be 18+
npm --version          # Should be installed
```

**Don't have uv?** Install it:
```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

## Step 1: Start Infrastructure (Docker)

```bash
# Copy environment file for Docker services
cp .env.example .env

# Start PostgreSQL, Redis, and pgAdmin
docker-compose up -d

# Verify services are running
docker-compose ps
```

You should see:
- ✅ PostgreSQL on port 5432
- ✅ Redis on port 6379
- ✅ pgAdmin on port 5050

## Step 2: Start the Application

### Option A: Start Everything (Recommended)

```bash
# This starts both backend and frontend
./scripts/dev.sh
```

### Option B: Start Separately

**Terminal 1 - Backend**:
```bash
cd backend
cp .env.example .env
uv sync
uv run uvicorn src.main:app --reload --port 8000
```

**Terminal 2 - Frontend**:
```bash
cd frontend
npm install
npm run dev
```

## Step 3: Verify It's Working

Open your browser and visit:
- **Frontend**: http://localhost:5173 (you should see "Hello World!" page)
- **Backend**: http://localhost:8000 (you should see fancy "Hello World!" HTML)
- **API Docs**: http://localhost:8000/docs (Swagger UI)
- **Health Check**: http://localhost:8000/api/health (JSON response)
- **pgAdmin**: http://localhost:5050 (admin@pantryscraps.local / admin)

## Troubleshooting

### Backend won't start

```bash
cd backend

# Make sure dependencies are installed
uv sync

# Check if .env exists
ls -la .env

# If not, copy from example
cp .env.example .env
```

### Frontend won't start

```bash
cd frontend

# Reinstall dependencies
rm -rf node_modules package-lock.json
npm install

# Try again
npm run dev
```

### Docker services won't start

```bash
# Stop all containers
docker-compose down

# Remove volumes and start fresh
docker-compose down -v
docker-compose up -d
```

### Port already in use

```bash
# Check what's using the port
lsof -i :8000  # backend
lsof -i :5173  # frontend
lsof -i :5432  # postgres

# Kill the process or change port in .env
```

## Next Steps

1. **Explore the API**: Visit http://localhost:8000/docs to see interactive API documentation
2. **Make changes**: Edit `backend/src/main.py` or `frontend/src/App.tsx` and see hot reload in action
3. **Add features**: Check CLAUDE.md for architecture guidelines
4. **Read README**: See README.md for detailed documentation

## Development Workflow

```bash
# Start development servers
./scripts/dev.sh

# Run tests (in separate terminal)
cd backend && uv run pytest
cd frontend && npm run test:e2e

# Run linting
cd backend && uv run ruff check .
cd frontend && npm run lint

# Build for production
cd frontend && npm run build
```

## Common Commands

```bash
# Backend
cd backend
uv sync                                    # Install/update dependencies
uv run uvicorn src.main:app --reload      # Start server
uv run pytest                              # Run tests
uv run ruff check . && uv run ruff format .  # Lint and format

# Frontend
cd frontend
npm install                                # Install dependencies
npm run dev                                # Start dev server
npm run build                              # Build for production
npm run lint                               # Lint and format

# Docker
docker-compose up -d                       # Start infrastructure
docker-compose down                        # Stop infrastructure
docker-compose logs -f postgres            # View logs
docker-compose exec postgres psql -U postgres  # Connect to DB
```

## Help & Support

- **Documentation**: See README.md and CLAUDE.md
- **Issues**: Check GitHub issues
- **Jira Board**: https://selcon-service.atlassian.net/jira/software/projects/PS/boards/34

Happy coding! 🍳
