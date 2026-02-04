# Production-Ready Fullstack Template

🚀 A modern, production-ready template for building full-stack web applications with **FastAPI** (Python) and **React** (TypeScript).

## Features

- ⚡️ **Fast Setup**: One command to initialize your project
- 🏗️ **Modern Stack**: FastAPI, React 19, Python 3.13, TypeScript
- 🔧 **Developer Experience**: Hot reload, linting, type checking, testing
- 🐳 **Docker Ready**: Multi-stage builds, docker-compose for local development
- 📦 **Modern Tooling**: uv (Python), Biome (JS/TS), Vite
- 🎯 **Production Ready**: Security best practices, configuration management
- 📚 **Complete Example**: Full CRUD implementation included
- 🤖 **AI-Friendly**: Feature-based architecture, optimized for AI assistants

---

## Quick Start

### Prerequisites

- **Docker** (for PostgreSQL)
- **Python 3.13+**
- **Node.js 18+**
- **uv** ([install](https://github.com/astral-sh/uv))
- **Git**

### 1. Clone or Use This Template

```bash
# Use GitHub's "Use this template" button, or:
git clone https://github.com/yourusername/fullstack-template.git my-project
cd my-project
```

### 2. Run Interactive Setup

```bash
./scripts/setup.sh
```

The setup script will:
- Ask for project name, database settings, ports
- Generate secure secrets (SECRET_KEY, passwords)
- Replace all template placeholders with your values
- Create `.env` files
- Initialize git repository

### 3. Start Development

```bash
# Start PostgreSQL
docker-compose up -d

# Install dependencies (first time only)
cd backend && uv sync
cd ../frontend && npm install

# Start both servers
cd ..
./scripts/dev.sh
```

### 4. Open Your Application

- **Frontend**: http://localhost:5173
- **Backend**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs

That's it! You now have a running full-stack application.

---

## Tech Stack

### Backend

- **FastAPI** - Modern, fast web framework
- **Python 3.13** - Latest Python
- **SQLModel** - SQL databases with Pydantic models
- **PostgreSQL 16** - Production-grade database
- **Alembic** - Database migrations
- **uv** - Fast Python package manager
- **Ruff** - Fast linter
- **Mypy** - Type checking
- **Pytest** - Testing framework

### Frontend

- **React 19** - Latest React
- **TypeScript** - Type safety
- **Vite** - Lightning-fast build tool
- **Biome** - Fast linter/formatter (replaces ESLint + Prettier)

### DevOps

- **Docker & Docker Compose** - Containerization
- **Multi-stage Dockerfile** - Optimized production builds
- **Development Scripts** - Automated workflows

---

## Project Structure

```
.
├── backend/
│   ├── src/
│   │   ├── core/           # Shared utilities (config, db, deps)
│   │   ├── items/          # Example CRUD module
│   │   └── main.py         # FastAPI app
│   ├── tests/              # Backend tests
│   ├── pyproject.toml      # Python dependencies
│   └── .env                # Backend configuration
├── frontend/
│   ├── src/
│   │   ├── components/     # Shared components
│   │   ├── features/       # Feature modules
│   │   └── App.tsx         # Main app
│   ├── package.json        # Frontend dependencies
│   └── vite.config.ts      # Vite configuration
├── scripts/
│   ├── setup.sh            # Interactive project setup
│   ├── dev.sh              # Start development servers
│   └── build.sh            # Build and test pipeline
├── docker-compose.yml      # Local development infrastructure
├── Dockerfile              # Production build
└── README.md               # This file
```

---

## Development

### Start Development Servers

```bash
./scripts/dev.sh              # Both backend + frontend
./scripts/dev.sh --backend    # Backend only
./scripts/dev.sh --frontend   # Frontend only
```

### Run Tests & Linting

```bash
./scripts/build.sh --all      # Run everything

# Or individually:
cd backend
uv run pytest                 # Run tests
uv run ruff check .           # Lint code
uv run mypy .                 # Type check

cd frontend
npm run build                 # Build frontend
npm run lint                  # Lint code
```

### Database Migrations

```bash
cd backend

# Create migration after model changes
uv run alembic revision --autogenerate -m "Add new table"

# Apply migrations
uv run alembic upgrade head

# Rollback
uv run alembic downgrade -1
```

---

## Creating New Features

This template uses a **feature-based architecture**. Follow the included `items/` module as a reference:

### 1. Create Feature Module

```bash
mkdir backend/src/your_feature
```

### 2. Add Files

- **models.py** - SQLModel database models
- **schemas.py** - Pydantic request/response schemas
- **service.py** - Business logic
- **router.py** - FastAPI endpoints

### 3. Register Router

In `backend/src/main.py`:

```python
from src.your_feature.router import router as your_feature_router
app.include_router(your_feature_router, prefix=settings.API_V1_STR)
```

See [TEMPLATE.md](TEMPLATE.md) for detailed instructions.

---

## Configuration

Configuration is managed through `.env` files:

- `/.env` - Docker Compose (PostgreSQL, Redis, pgAdmin)
- `/backend/.env` - Backend API (database, secrets, CORS)

See [CONFIG.md](CONFIG.md) for full configuration reference.

### Key Variables

- `PROJECT_NAME` - Your project name
- `SECRET_KEY` - Auto-generated secure key
- `POSTGRES_*` - Database configuration
- `BACKEND_CORS_ORIGINS` - Allowed frontend origins

---

## Deployment

### Production Build

The multi-stage Dockerfile builds both frontend and backend:

```bash
docker build -t your-app .
docker run -p 8000:80 your-app
```

### Environment Variables

Set production variables:

```bash
ENVIRONMENT=production
SECRET_KEY=<strong-production-secret>
POSTGRES_SERVER=<production-db-host>
POSTGRES_PASSWORD=<strong-password>
BACKEND_CORS_ORIGINS=https://yourdomain.com
```

---

## Documentation

- **[TEMPLATE.md](TEMPLATE.md)** - How to use this template
- **[CONFIG.md](CONFIG.md)** - Configuration reference
- **[QUICKSTART.md](QUICKSTART.md)** - Step-by-step setup guide
- **[CLAUDE.md](CLAUDE.md)** - Architecture & AI coding guidance

---

## What's Included

### Complete CRUD Example

The `backend/src/items/` module demonstrates:

- ✅ Database models (SQLModel)
- ✅ API schemas (Pydantic)
- ✅ Business logic (Service layer)
- ✅ REST endpoints (FastAPI router)
- ✅ Dependency injection
- ✅ Error handling
- ✅ Type safety throughout

### Best Practices

- Feature-based code organization
- Separation of concerns (models, schemas, service, router)
- Type safety (TypeScript, Pydantic, Mypy)
- Environment-based configuration
- Security best practices (secrets, CORS, password hashing)
- Development/production parity

---

## Why This Template?

### vs. Other Templates

- ✅ **Latest versions**: React 19, Python 3.13, FastAPI latest
- ✅ **Modern tools**: uv (10-100x faster than pip), Biome (faster than ESLint)
- ✅ **Interactive setup**: One command to customize everything
- ✅ **Feature-based**: Better for scaling and AI assistants
- ✅ **Production-ready**: Security, Docker, configuration management
- ✅ **Minimal but complete**: Not bloated, but includes everything you need

### Modern Tooling Benefits

- **uv**: Faster dependency resolution and installation
- **Biome**: Single tool for linting + formatting, much faster
- **Vite**: Instant HMR, faster builds than webpack
- **Feature-based**: Easier to navigate, better for Claude Code / AI assistants

---

## Customization

### Remove Example Code

```bash
rm -rf backend/src/items
rm -rf backend/tests/items
```

Remove router import from `backend/src/main.py`.

### Add Authentication

Create `backend/src/auth/` module with:
- User models
- JWT token generation
- Login/register endpoints
- Password hashing (passlib already included)

### Add More Frontend Features

- **Tailwind CSS**: `cd frontend && npm install -D tailwindcss`
- **TanStack Router**: File-based routing
- **TanStack Query**: Server state management
- **Shadcn/ui**: UI component library

---

## Troubleshooting

### Port Already in Use

Change ports in `.env` files:
```bash
BACKEND_PORT=8001
FRONTEND_PORT=5174
```

### Database Connection Error

1. Check PostgreSQL is running: `docker-compose ps`
2. Verify credentials in `backend/.env`
3. Check database name matches

### CORS Error

Add your frontend URL to `backend/.env`:
```bash
BACKEND_CORS_ORIGINS=http://localhost:3000,http://localhost:5173
```

See [CONFIG.md](CONFIG.md#troubleshooting) for more.

---

## Contributing

Contributions welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

---

## License

[MIT License](LICENSE) - feel free to use this template for any project.

---

## Credits

Built with modern best practices and optimized for developer experience.

**Stack**:
- [FastAPI](https://fastapi.tiangolo.com/)
- [React](https://react.dev/)
- [SQLModel](https://sqlmodel.tiangolo.com/)
- [uv](https://github.com/astral-sh/uv)
- [Biome](https://biomejs.dev/)
- [Vite](https://vitejs.dev/)

---

## Support

- 📖 **Documentation**: See [TEMPLATE.md](TEMPLATE.md)
- 🐛 **Issues**: [GitHub Issues](https://github.com/yourusername/fullstack-template/issues)
- 💬 **Discussions**: [GitHub Discussions](https://github.com/yourusername/fullstack-template/discussions)

---

**Happy coding!** 🚀
