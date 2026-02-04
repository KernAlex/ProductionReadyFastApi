# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

PantryScraps is an AI application that takes photos from a user's fridge and pantry and turns them into recipes. The project is in early infrastructure setup phase.

**Jira Project**: [PS (PantryScraps)](https://selcon-service.atlassian.net/jira/software/projects/PS/boards/34)
**Confluence Space**: [SD](https://selcon-service.atlassian.net/wiki/spaces/SD/pages/21987618/Spec+Documentation)

## Development Workflow

**IMPORTANT**: When working with Claude Code:
- The user will always run `./scripts/dev.sh` and `./scripts/build.sh` themselves
- Claude should NEVER execute these scripts directly
- The user will report the results (success or error messages) to Claude
- Claude should analyze the reported results and suggest fixes or next steps

## Development Setup

### Infrastructure Services (Docker)

```bash
# Start PostgreSQL database and application
docker-compose up -d

# Stop services
docker-compose down

# Reset all data
docker-compose down -v

# Rebuild after code changes
docker-compose up -d --build
```

**Service Ports**:
- Application (Frontend + Backend): `localhost:8000`
- PostgreSQL: `localhost:5432`

**Database Credentials (local development)**:
- Database: `pantryscraps_db`
- User: `postgres`
- Password: `localdev123`

### Quick Start

```bash
# Start both backend and frontend
./scripts/dev.sh

# Or run individually
./scripts/dev.sh --backend   # Backend only
./scripts/dev.sh --frontend  # Frontend only
```

**Servers will be available at**:
- Frontend: http://localhost:5173
- Backend: http://localhost:8000
- API Docs: http://localhost:8000/docs

### Backend Development

This project uses [uv](https://github.com/astral-sh/uv) for Python package management:

```bash
cd backend

# Install dependencies and sync environment
uv sync

# Run database migrations (when setup)
uv run alembic upgrade head

# Create a new migration (after model changes)
uv run alembic revision --autogenerate -m "description"

# Start backend server
uv run uvicorn src.main:app --reload --port 8000

# Run tests
uv run pytest

# Run linter
uv run ruff check .
uv run ruff format .
```

### Frontend Development

```bash
cd frontend

# Install dependencies
npm install

# Start dev server
npm run dev

# Build for production
npm run build

# Run linter/formatter
npm run lint

# Generate API client from backend OpenAPI spec (when setup)
npm run generate-client

# Run E2E tests (when setup)
npm run test:e2e
```

## Technology Stack

### Backend
- **Framework**: FastAPI (Python 3.13+)
- **Database**: PostgreSQL 16
- **ORM**: SQLModel (combines Pydantic + SQLAlchemy)
- **Migrations**: Alembic
- **Package Manager**: uv (replaces pip/venv)
- **API Versioning**: None initially (add `/api/v1/` when needed)

### Frontend
- **Framework**: React 19
- **Build Tool**: Vite
- **Language**: TypeScript
- **Routing**: TanStack Router (file-based routing)
- **Data Fetching**: TanStack Query
- **UI Components**: Shadcn/ui (Radix UI + Tailwind)
- **Styling**: Tailwind CSS v4
- **Forms**: React Hook Form + Zod validation
- **Linter/Formatter**: Biome (replaces ESLint + Prettier)
- **E2E Testing**: Playwright
- **API Client**: Auto-generated from OpenAPI spec

### AI Services
- **Recipe Generation**: Claude API (Anthropic)
- **Image Recognition**: Claude Vision API (ingredient detection from photos)
- **Agent Integration**: [Claude Agent SDK](https://platform.claude.com/docs/en/agent-sdk/overview#built-in-tools) with built-in tools for enhanced AI capabilities

### Mobile
- **Approach**: Responsive web only (no separate mobile app)
- **Testing**: Chrome DevTools mobile view + real phone via WiFi

## Custom Claude Code Commands

This project has custom slash commands for generating specifications:

### `/spec-backend [JIRA-TICKET-ID]`
Generates comprehensive backend specification from a Jira ticket. The command:
1. Fetches ticket from Jira using Atlassian MCP
2. Analyzes all technical aspects (API design, data models, security, performance, edge cases)
3. Makes **ZERO assumptions** - asks clarifying questions
4. Captures user's design reasoning
5. Saves spec to `~/.claude/specs/{filename}.md`
6. Publishes to Confluence under [Spec Documentation](https://selcon-service.atlassian.net/wiki/spaces/SD/pages/21987618/Spec+Documentation)

### `/spec-frontend [JIRA-TICKET-ID]`
Similar to backend spec but focuses on:
- Component architecture and state management
- UX/UI design and accessibility
- Modern design patterns
- Performance optimization
- Browser compatibility
- Mobile responsiveness

**Important**: Both spec commands require the Atlassian MCP to be connected. They will load necessary MCP tools automatically.

## Atlassian Integration

**Cloud ID**: `34290dfd-d428-4390-bf29-d91d64eef0df`
**Jira URL**: `https://selcon-service.atlassian.net`

The project uses the Atlassian MCP for:
- Fetching Jira tickets (PS project)
- Creating/updating Confluence pages (SD space)
- Managing project issues and documentation

When working with Jira/Confluence:
1. Use `mcp__atlassian__getAccessibleAtlassianResources` to get cloud ID
2. Always verify you're working with the correct project (PS) or space (SD)
3. Link related Jira issues in commit messages and documentation

## Architecture Decisions

### Backend Structure: Feature-Based Modules

Organize code by **features with shared core utilities** to keep files small and focused for better Claude Code context management.

**Directory Structure**:
```
backend/
├── src/
│   ├── auth/
│   │   ├── models.py      # SQLModel models (User, Token, etc.)
│   │   ├── router.py      # FastAPI router endpoints
│   │   ├── service.py     # Business logic
│   │   └── schemas.py     # Pydantic request/response schemas (if needed separately)
│   ├── recipes/
│   │   ├── models.py      # Recipe SQLModel models
│   │   ├── router.py      # Recipe CRUD endpoints
│   │   ├── service.py     # Recipe generation logic
│   │   └── ai_service.py  # Claude API integration
│   ├── images/
│   │   ├── models.py      # Image metadata models
│   │   ├── router.py      # Image upload endpoints
│   │   ├── service.py     # Image processing
│   │   └── storage.py     # S3/file storage logic
│   └── core/
│       ├── config.py      # Settings (Pydantic BaseSettings)
│       ├── db.py          # Database session management
│       ├── security.py    # Auth utilities (JWT, password hashing)
│       └── deps.py        # Dependency injection (get_db, get_current_user)
├── alembic/               # Database migrations
├── tests/
│   ├── auth/
│   ├── recipes/
│   └── conftest.py
└── main.py                # FastAPI app initialization
```

**Key Principles**:
- **Small files**: Each module file focuses on one concern (models, routing, business logic)
- **Feature isolation**: Each feature is self-contained with its own models, routers, services
- **Shared core**: Common utilities (db, security, config) in `core/` to avoid duplication
- **SQLModel**: Use SQLModel for database models (combines Pydantic validation + SQLAlchemy ORM)
- **Service layer**: Business logic goes in `service.py`, not in routers

### Frontend Structure: Feature-Based with Shared Components

```
frontend/
├── src/
│   ├── features/
│   │   ├── auth/
│   │   │   ├── components/    # Auth-specific components
│   │   │   ├── hooks/         # useAuth, useLogin, etc.
│   │   │   └── api.ts         # Auth API calls
│   │   ├── recipes/
│   │   │   ├── components/    # RecipeCard, RecipeList, etc.
│   │   │   ├── hooks/         # useRecipes, useRecipeGeneration
│   │   │   └── api.ts         # Recipe API calls
│   │   └── images/
│   │       ├── components/    # ImageUpload, ImagePreview
│   │       ├── hooks/         # useImageUpload
│   │       └── api.ts         # Image upload API
│   ├── components/
│   │   ├── ui/                # Shadcn components (Button, Dialog, etc.)
│   │   └── common/            # Shared components (Header, Footer, Layout)
│   ├── routes/                # TanStack Router routes (file-based)
│   ├── lib/
│   │   ├── api-client/        # Auto-generated from OpenAPI
│   │   └── utils.ts           # Shared utilities
│   └── hooks/                 # Global hooks (useTheme, etc.)
```

**Key Principles**:
- **Feature folders**: Group related components, hooks, and API calls
- **Shared UI**: Reusable components in `components/ui/` and `components/common/`
- **File-based routing**: Routes defined by file structure in `routes/`
- **Type safety**: TypeScript + auto-generated API client from OpenAPI

### Application Features (Core MVP)

1. **Image Upload & Processing**
   - Users upload photos of fridge/pantry contents
   - Images sent to Claude Vision API for ingredient detection

2. **AI Recipe Generation**
   - Detected ingredients sent to Claude API
   - Generate recipes based on available ingredients

3. **Ingredient Recognition**
   - Computer vision via Claude Vision API
   - Parse and structure ingredient data

**Scope Note**: Keeping features simple initially. User accounts, recipe saving, and advanced features will be added later as needed.

### Pending Research (Spikes)

- **PS-2**: Architecture patterns (Complete - decisions documented above)
- **PS-3**: DevOps tooling (CI/CD platform, containerization, monitoring, IaC)

## Reference Template

The project uses [full-stack-fastapi-template](https://github.com/fastapi/full-stack-fastapi-template) as a reference. This template is available at `/home/kerna/projects/full-stack-fastapi-template` (added as additional working directory).

When implementing backend features, check the template for:
- FastAPI project structure patterns
- Alembic migration setup
- Database session management
- API router organization
- Authentication/authorization patterns

## Project Status

**Current Phase**: Infrastructure Setup (PS-1 Epic)

### Completed
- Docker Compose setup with PostgreSQL database
- Multi-stage Dockerfile for production builds
- Backend Hello World (FastAPI with Python 3.13)
- Frontend Hello World (React 19 + Vite + TypeScript)
- Development and build scripts (dev.sh, build.sh)
- Custom spec commands for backend and frontend
- uv package manager integration
- Basic project documentation

### In Progress
- PS-2: Architecture patterns research
- PS-3: DevOps tooling research

### Upcoming
- PS-4: FastAPI backend project structure
- PS-5: Database infrastructure setup
- PS-6: CI/CD pipeline
- PS-7: Frontend application structure
- PS-8/PS-9: Team onboarding (Beau and Brandt)

## Development Workflow

1. **New Features**: Create Jira ticket in PS project
2. **Specifications**: Use `/spec-backend` or `/spec-frontend` commands to generate detailed specs
3. **Implementation**: Follow spec, update Jira ticket status
4. **Testing**: Include tests (framework TBD in PS-3)
5. **Documentation**: Update Confluence via spec commands or manually

## Key Principles

- **Zero Assumptions**: When unclear, ask questions. Don't guess or assume requirements.
- **Modern Design**: Use contemporary patterns and best practices for both backend and frontend.
- **Comprehensive Analysis**: Consider UX, performance, security, accessibility, and edge cases.
- **Documentation First**: Generate specs before implementation to ensure alignment.
