#!/bin/bash

# Fullstack Template Setup Script
# Interactively initializes a new project from this template

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

print_header() {
    echo -e "\n${CYAN}╔════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Fullstack Template Setup              ║${NC}"
    echo -e "${CYAN}║  FastAPI + React + TypeScript          ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════╝${NC}\n"
}

print_section() {
    echo -e "\n${BLUE}▶ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Check if already initialized
check_already_initialized() {
    local template_count=$(find "$PROJECT_ROOT" -name "*.template" 2>/dev/null | wc -l)
    if [ "$template_count" -eq 0 ]; then
        print_warning "No .template files found!"
        echo "This template may have already been initialized, or template files are missing."
        read -p "Continue anyway? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 0
        fi
    fi
}

# Check prerequisites
check_prerequisites() {
    print_section "Checking Prerequisites"

    local missing=0

    # Check Docker
    if command -v docker &> /dev/null; then
        print_success "Docker found"
    else
        print_warning "Docker not found (optional for development)"
    fi

    # Check Python
    if command -v python3 &> /dev/null; then
        local python_version=$(python3 --version | awk '{print $2}')
        print_success "Python $python_version found"
    else
        print_error "Python 3.13+ required"
        missing=1
    fi

    # Check Node.js
    if command -v node &> /dev/null; then
        local node_version=$(node --version)
        print_success "Node.js $node_version found"
    else
        print_error "Node.js 18+ required"
        missing=1
    fi

    # Check uv
    if command -v uv &> /dev/null; then
        print_success "uv found"
    else
        print_warning "uv not found (install: curl -LsSf https://astral.sh/uv/install.sh | sh)"
    fi

    # Check git
    if command -v git &> /dev/null; then
        print_success "Git found"
    else
        print_warning "Git not found (optional)"
    fi

    if [ $missing -eq 1 ]; then
        print_error "Missing required dependencies. Please install them and try again."
        exit 1
    fi
}

# Helper functions
to_kebab_case() {
    echo "$1" | tr '[:upper:]' '[:lower:]' | tr ' _' '-' | sed 's/--*/-/g' | sed 's/^-//;s/-$//'
}

to_snake_case() {
    echo "$1" | tr '[:upper:]' '[:lower:]' | tr ' -' '_' | sed 's/__*/_/g' | sed 's/^_//;s/_$//'
}

to_lowercase() {
    echo "$1" | tr '[:upper:]' '[:lower:]'
}

generate_secret_key() {
    if command -v python3 &> /dev/null; then
        python3 -c 'import secrets; print(secrets.token_urlsafe(32))'
    else
        openssl rand -base64 32 | tr -d '\n='
    fi
}

generate_db_password() {
    openssl rand -base64 16 | tr -d '\n='
}

validate_project_name() {
    local name="$1"
    if [ -z "$name" ]; then
        return 1
    fi
    if [ ${#name} -gt 50 ]; then
        print_error "Project name too long (max 50 characters)"
        return 1
    fi
    return 0
}

validate_db_name() {
    local name="$1"
    if [[ ! "$name" =~ ^[a-zA-Z0-9_]+$ ]]; then
        print_error "Database name must contain only letters, numbers, and underscores"
        return 1
    fi
    return 0
}

validate_email() {
    local email="$1"
    if [[ "$email" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
        return 0
    else
        print_error "Invalid email format"
        return 1
    fi
}

# Gather user inputs
gather_inputs() {
    print_section "Project Configuration"

    # Project Name
    while true; do
        read -p "Enter project name (e.g., 'My Awesome App'): " PROJECT_NAME
        if validate_project_name "$PROJECT_NAME"; then
            PROJECT_NAME_KEBAB=$(to_kebab_case "$PROJECT_NAME")
            PROJECT_NAME_SNAKE=$(to_snake_case "$PROJECT_NAME")
            PROJECT_NAME_LOWER=$(to_lowercase "$PROJECT_NAME")
            echo "  → Kebab case: $PROJECT_NAME_KEBAB"
            echo "  → Snake case: $PROJECT_NAME_SNAKE"
            break
        fi
    done

    # Project Description
    read -p "Enter short description [A fullstack FastAPI + React application]: " PROJECT_DESCRIPTION
    PROJECT_DESCRIPTION=${PROJECT_DESCRIPTION:-"A fullstack FastAPI + React application"}

    # Project Version
    read -p "Enter project version [0.1.0]: " PROJECT_VERSION
    PROJECT_VERSION=${PROJECT_VERSION:-"0.1.0"}

    # Database Name
    while true; do
        read -p "Enter database name [${PROJECT_NAME_SNAKE}_db]: " DB_NAME
        DB_NAME=${DB_NAME:-"${PROJECT_NAME_SNAKE}_db"}
        if validate_db_name "$DB_NAME"; then
            break
        fi
    done

    # Database User
    read -p "Enter database user [postgres]: " DB_USER
    DB_USER=${DB_USER:-"postgres"}

    # Database Password
    read -p "Generate secure database password? (Y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        DB_PASSWORD=$(generate_db_password)
        print_success "Generated secure password"
    else
        while true; do
            read -s -p "Enter database password (min 12 chars): " DB_PASSWORD
            echo
            if [ ${#DB_PASSWORD} -ge 12 ]; then
                break
            else
                print_error "Password must be at least 12 characters"
            fi
        done
    fi

    # Ports
    read -p "Use default ports? (Backend: 8000, Frontend: 5173, Postgres: 5432) (Y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Nn]$ ]]; then
        read -p "Backend port [8000]: " BACKEND_PORT
        BACKEND_PORT=${BACKEND_PORT:-8000}
        read -p "Frontend port [5173]: " FRONTEND_PORT
        FRONTEND_PORT=${FRONTEND_PORT:-5173}
        read -p "Postgres port [5432]: " DB_PORT
        DB_PORT=${DB_PORT:-5432}
    else
        BACKEND_PORT=8000
        FRONTEND_PORT=5173
        DB_PORT=5432
    fi

    REDIS_PORT=6379
    PGADMIN_PORT=5050

    # Admin Email
    while true; do
        read -p "Enter admin email [admin@${PROJECT_NAME_KEBAB}.local]: " ADMIN_EMAIL
        ADMIN_EMAIL=${ADMIN_EMAIL:-"admin@${PROJECT_NAME_KEBAB}.local"}
        if validate_email "$ADMIN_EMAIL"; then
            break
        fi
    done

    # Generate SECRET_KEY
    print_section "Generating Secrets"
    SECRET_KEY=$(generate_secret_key)
    print_success "Generated SECRET_KEY"

    # Docker container prefix
    DOCKER_CONTAINER_PREFIX="$PROJECT_NAME_KEBAB"
}

# Show confirmation
show_confirmation() {
    print_section "Configuration Summary"
    echo ""
    echo "╔═══════════════════════════╤═══════════════════════════════════════════════╗"
    printf "║ %-25s │ %-45s ║\n" "Project Name" "$PROJECT_NAME"
    printf "║ %-25s │ %-45s ║\n" "Project (kebab)" "$PROJECT_NAME_KEBAB"
    printf "║ %-25s │ %-45s ║\n" "Project (snake)" "$PROJECT_NAME_SNAKE"
    printf "║ %-25s │ %-45s ║\n" "Description" "${PROJECT_DESCRIPTION:0:45}"
    printf "║ %-25s │ %-45s ║\n" "Version" "$PROJECT_VERSION"
    echo "╟───────────────────────────┼───────────────────────────────────────────────╢"
    printf "║ %-25s │ %-45s ║\n" "Database Name" "$DB_NAME"
    printf "║ %-25s │ %-45s ║\n" "Database User" "$DB_USER"
    printf "║ %-25s │ %-45s ║\n" "Database Password" "${DB_PASSWORD:0:20}..."
    printf "║ %-25s │ %-45s ║\n" "Database Port" "$DB_PORT"
    echo "╟───────────────────────────┼───────────────────────────────────────────────╢"
    printf "║ %-25s │ %-45s ║\n" "Backend Port" "$BACKEND_PORT"
    printf "║ %-25s │ %-45s ║\n" "Frontend Port" "$FRONTEND_PORT"
    printf "║ %-25s │ %-45s ║\n" "Admin Email" "$ADMIN_EMAIL"
    echo "╚═══════════════════════════╧═══════════════════════════════════════════════╝"
    echo ""

    read -p "Proceed with setup? (Y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Nn]$ ]]; then
        print_warning "Setup cancelled"
        exit 0
    fi
}

# Process template files
process_templates() {
    print_section "Processing Template Files"

    # Find all .template files
    cd "$PROJECT_ROOT"
    local template_files=$(find . -name "*.template" -type f | grep -v node_modules | grep -v .venv | grep -v .git)

    if [ -z "$template_files" ]; then
        print_warning "No template files found to process"
        return
    fi

    # Process each template file
    echo "$template_files" | while read -r template_file; do
        local output_file="${template_file%.template}"

        # Replace placeholders
        sed -e "s|{{PROJECT_NAME}}|$PROJECT_NAME|g" \
            -e "s|{{PROJECT_NAME_LOWER}}|$PROJECT_NAME_LOWER|g" \
            -e "s|{{PROJECT_NAME_SNAKE}}|$PROJECT_NAME_SNAKE|g" \
            -e "s|{{PROJECT_NAME_KEBAB}}|$PROJECT_NAME_KEBAB|g" \
            -e "s|{{PROJECT_DESCRIPTION}}|$PROJECT_DESCRIPTION|g" \
            -e "s|{{PROJECT_VERSION}}|$PROJECT_VERSION|g" \
            -e "s|{{DB_NAME}}|$DB_NAME|g" \
            -e "s|{{DB_USER}}|$DB_USER|g" \
            -e "s|{{DB_PASSWORD}}|$DB_PASSWORD|g" \
            -e "s|{{DB_PORT}}|$DB_PORT|g" \
            -e "s|{{DOCKER_CONTAINER_PREFIX}}|$DOCKER_CONTAINER_PREFIX|g" \
            -e "s|{{ADMIN_EMAIL}}|$ADMIN_EMAIL|g" \
            -e "s|{{SECRET_KEY}}|$SECRET_KEY|g" \
            -e "s|{{BACKEND_PORT}}|$BACKEND_PORT|g" \
            -e "s|{{FRONTEND_PORT}}|$FRONTEND_PORT|g" \
            -e "s|{{REDIS_PORT}}|$REDIS_PORT|g" \
            -e "s|{{PGADMIN_PORT}}|$PGADMIN_PORT|g" \
            "$template_file" > "$output_file"

        # Remove template file
        rm "$template_file"

        print_success "Processed: $output_file"
    done
}

# Create .env files
create_env_files() {
    print_section "Creating Environment Files"

    cd "$PROJECT_ROOT"

    # Root .env
    if [ -f ".env.example" ] && [ ! -f ".env" ]; then
        cp .env.example .env
        print_success "Created .env"
    fi

    # Backend .env
    if [ -f "backend/.env.example" ] && [ ! -f "backend/.env" ]; then
        cp backend/.env.example backend/.env
        print_success "Created backend/.env"
    fi
}

# Initialize git repository
init_git() {
    cd "$PROJECT_ROOT"

    if [ ! -d ".git" ]; then
        read -p "Initialize git repository? (Y/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Nn]$ ]]; then
            git init
            git add .
            git commit -m "Initial commit from fullstack-template

Project: $PROJECT_NAME
Generated with template setup script"
            print_success "Git repository initialized"
        fi
    else
        print_warning "Git repository already exists"
    fi
}

# Show next steps
show_next_steps() {
    print_section "Setup Complete! 🎉"
    echo ""
    echo "Next steps:"
    echo ""
    echo "1. Review configuration in .env files:"
    echo "   - $PROJECT_ROOT/.env"
    echo "   - $PROJECT_ROOT/backend/.env"
    echo ""
    echo "2. Start infrastructure (PostgreSQL):"
    echo "   ${CYAN}docker-compose up -d${NC}"
    echo ""
    echo "3. Install dependencies:"
    echo "   Backend:  ${CYAN}cd backend && uv sync${NC}"
    echo "   Frontend: ${CYAN}cd frontend && npm install${NC}"
    echo ""
    echo "4. Start development servers:"
    echo "   ${CYAN}./scripts/dev.sh${NC}"
    echo ""
    echo "5. Visit your application:"
    echo "   Frontend: ${GREEN}http://localhost:$FRONTEND_PORT${NC}"
    echo "   Backend:  ${GREEN}http://localhost:$BACKEND_PORT${NC}"
    echo "   API Docs: ${GREEN}http://localhost:$BACKEND_PORT/docs${NC}"
    echo ""
    echo "Documentation:"
    echo "  - Quick start:   QUICKSTART.md"
    echo "  - Architecture:  CLAUDE.md"
    echo "  - Configuration: CONFIG.md"
    echo "  - Template guide: TEMPLATE.md"
    echo ""
    print_success "Happy coding! 🚀"
}

# Main execution
main() {
    print_header
    check_already_initialized
    check_prerequisites
    gather_inputs
    show_confirmation
    process_templates
    create_env_files
    init_git
    show_next_steps
}

main
