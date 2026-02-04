# How to Use This Template

This is a production-ready fullstack template for building modern web applications with FastAPI and React.

## What's Included

### Backend
- **Framework**: FastAPI + Python 3.13
- **Database**: PostgreSQL 16 + SQLModel ORM
- **Migrations**: Alembic
- **Package Manager**: uv (fast, modern)
- **Code Quality**: Ruff, Mypy, Pytest

### Frontend
- **Framework**: React 19 + TypeScript
- **Build Tool**: Vite
- **Styling**: CSS (easily add Tailwind CSS v4)
- **Linter**: Biome (replaces ESLint + Prettier)

### DevOps
- **Docker**: Multi-stage Dockerfile + docker-compose
- **Scripts**: Development and build automation
- **Feature-based architecture**: Scalable code organization

### Example Code
- **Items CRUD**: Complete example with models, schemas, service, router
- **Database setup**: Connection management and dependency injection
- **API patterns**: RESTful endpoints with FastAPI best practices

---

## Quick Start

### 1. Run the Setup Script

```bash
./scripts/setup.sh
```

This interactive script will:
- Prompt for project name, description, database settings
- Generate secure secrets (SECRET_KEY, passwords)
- Replace all template placeholders
- Create .env files
- Initialize git repository (optional)

### 2. Start Infrastructure

```bash
docker-compose up -d
```

This starts PostgreSQL in a Docker container.

### 3. Install Dependencies

```bash
# Backend
cd backend
uv sync

# Frontend (in a new terminal)
cd frontend
npm install
```

### 4. Start Development Servers

```bash
./scripts/dev.sh
```

This starts both backend (port 8000) and frontend (port 5173) in development mode with hot reload.

### 5. Visit Your Application

- **Frontend**: http://localhost:5173
- **Backend API**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs

---

## Template Structure

### Backend Architecture

Feature-based modules with shared core utilities:

```
backend/src/
├── core/          # Shared utilities
│   ├── config.py  # Settings management (Pydantic)
│   ├── db.py      # Database connection
│   ├── deps.py    # FastAPI dependencies (get_db)
│   └── security.py # Auth utilities (add when needed)
├── items/         # Example CRUD feature
│   ├── models.py  # SQLModel database models
│   ├── schemas.py # Pydantic API schemas
│   ├── service.py # Business logic
│   └── router.py  # FastAPI endpoints
└── main.py        # App initialization
```

### Frontend Architecture

```
frontend/src/
├── components/    # Shared UI components
├── features/      # Feature modules (future)
├── lib/           # Utilities, API client
├── App.tsx        # Main application
└── main.tsx       # Entry point
```

---

## Creating New Features

Follow the **items** module pattern:

### 1. Create Feature Directory

```bash
mkdir backend/src/your_feature
```

### 2. Add Module Files

**models.py** - Database models (SQLModel):
```python
from sqlmodel import Field, SQLModel

class YourModel(SQLModel, table=True):
    id: int | None = Field(default=None, primary_key=True)
    name: str
```

**schemas.py** - API request/response schemas (Pydantic):
```python
from pydantic import BaseModel

class YourModelCreate(BaseModel):
    name: str

class YourModelResponse(BaseModel):
    id: int
    name: str
```

**service.py** - Business logic:
```python
from sqlmodel import Session
from .models import YourModel

class YourService:
    @staticmethod
    def create(db: Session, data):
        item = YourModel(**data.model_dump())
        db.add(item)
        db.commit()
        return item
```

**router.py** - API endpoints:
```python
from fastapi import APIRouter, Depends
from sqlmodel import Session
from src.core.deps import get_db

router = APIRouter(prefix="/your-feature", tags=["your-feature"])

@router.post("/")
def create(data: YourModelCreate, db: Session = Depends(get_db)):
    return YourService.create(db, data)
```

### 3. Register Router

In `backend/src/main.py`:
```python
from src.your_feature.router import router as your_feature_router

app.include_router(your_feature_router, prefix=settings.API_V1_STR)
```

### 4. Add Tests

Create `backend/tests/your_feature/test_your_feature.py`

---

## Configuration

All configuration is in `.env` files. See [CONFIG.md](CONFIG.md) for details.

### Key Variables

- **PROJECT_NAME**: Display name
- **SECRET_KEY**: JWT/session secret (auto-generated)
- **DATABASE_URL**: Constructed from POSTGRES_* vars
- **CORS_ORIGINS**: Allowed frontend origins

### Environment Files

- `/.env` - Docker Compose settings
- `/backend/.env` - Backend API settings

---

## Development Workflow

### Start Development

```bash
./scripts/dev.sh                 # Both servers
./scripts/dev.sh --backend       # Backend only
./scripts/dev.sh --frontend      # Frontend only
```

### Run Tests & Linting

```bash
./scripts/build.sh --all         # Full pipeline

# Or individually:
cd backend
uv run pytest
uv run ruff check .
uv run mypy .

cd frontend
npm run build
npm run lint
```

### Database Migrations (Alembic)

```bash
cd backend

# Create migration after model changes
uv run alembic revision --autogenerate -m "description"

# Apply migrations
uv run alembic upgrade head
```

---

## Customization

### Remove Example Items Module

If you don't need the items example:

```bash
rm -rf backend/src/items
rm -rf backend/tests/items
```

Then remove the router import from `backend/src/main.py`.

### Add Your Features

1. Follow the items module pattern (see "Creating New Features")
2. Keep files small and focused
3. Use dependency injection (FastAPI Depends)
4. Write tests for new features

### Add Frontend Features

1. Create feature modules in `frontend/src/features/`
2. Use React hooks for state management
3. Fetch from backend API via `/api/v1` proxy

---

## Deployment

### Production Build

The included multi-stage Dockerfile builds both frontend and backend:

```bash
docker build -t your-app .
docker run -p 8000:80 your-app
```

### Environment Variables

Set production environment variables:
- `ENVIRONMENT=production`
- `SECRET_KEY=<strong-secret>`
- `POSTGRES_*` with production database
- `BACKEND_CORS_ORIGINS` with your domain

---

## Tech Stack Details

### Why These Choices?

- **FastAPI**: Fast, modern, automatic API docs
- **SQLModel**: Combines Pydantic validation + SQLAlchemy ORM
- **uv**: 10-100x faster than pip, better dependency resolution
- **Biome**: Single tool replaces ESLint + Prettier, much faster
- **React 19**: Latest with improved performance
- **Feature-based architecture**: Better for AI assistants (Claude Code), easier to navigate

### Adding More Tools

- **Tailwind CSS**: `cd frontend && npm install -D tailwindcss`
- **TanStack Query**: `npm install @tanstack/react-query`
- **Redis**: Uncomment in docker-compose.yml
- **Authentication**: Add `backend/src/auth/` module

---

## Documentation

- **Quick Start**: [QUICKSTART.md](QUICKSTART.md) - Step-by-step setup
- **Architecture**: [CLAUDE.md](CLAUDE.md) - Coding patterns and AI guidance
- **Configuration**: [CONFIG.md](CONFIG.md) - Environment variables reference
- **This File**: Template usage and customization

---

## Troubleshooting

### Port Already in Use

Change ports in `.env` files or use different defaults in setup.sh.

### Database Connection Error

1. Check PostgreSQL is running: `docker-compose ps`
2. Verify credentials in `backend/.env`
3. Check database name exists

### Frontend Can't Reach Backend

1. Ensure backend is running on port 8000
2. Check CORS settings in `backend/.env`
3. Verify Vite proxy in `frontend/vite.config.ts`

---

## License

[Add your license here]

## Credits

Built with the Production-Ready Fullstack Template.
