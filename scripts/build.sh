#!/bin/bash

# Local Build Script
# Runs all build, lint, and test jobs locally for development convenience

# Don't exit on error by default - continue running all jobs

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_stage() {
    echo -e "\n${BLUE}========================================${NC}"
    echo -e "${BLUE} $1${NC}"
    echo -e "${BLUE}========================================${NC}\n"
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

# Function to format duration in human-readable format
format_duration() {
    local duration=$1
    local minutes=$((duration / 60))
    local seconds=$((duration % 60))

    if [ $minutes -gt 0 ]; then
        printf "%dm %ds" $minutes $seconds
    else
        printf "%ds" $seconds
    fi
}

# Function to check if directory exists
check_directory() {
    if [ ! -d "$1" ]; then
        print_error "Directory $1 not found!"
        exit 1
    fi
}

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Check if backend and frontend directories exist
check_directory "$PROJECT_ROOT/backend"
check_directory "$PROJECT_ROOT/frontend"

# Source nvm if it exists (required for npm commands)
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# Command line options
RUN_BACKEND_LINT=false
RUN_FRONTEND_LINT=false
RUN_BACKEND_TEST=false
RUN_FRONTEND_TEST=false
RUN_FRONTEND_BUILD=false
CONTINUE_ON_ERROR=true
RUN_ANY_JOB=false

# Array to store job results for summary
declare -a JOB_RESULTS

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --backend-lint)
            RUN_BACKEND_LINT=true
            RUN_ANY_JOB=true
            shift
            ;;
        --frontend-lint)
            RUN_FRONTEND_LINT=true
            RUN_ANY_JOB=true
            shift
            ;;
        --backend-test)
            RUN_BACKEND_TEST=true
            RUN_ANY_JOB=true
            shift
            ;;
        --frontend-test)
            RUN_FRONTEND_TEST=true
            RUN_ANY_JOB=true
            shift
            ;;
        --frontend-build)
            RUN_FRONTEND_BUILD=true
            RUN_ANY_JOB=true
            shift
            ;;
        --all)
            RUN_BACKEND_LINT=true
            RUN_FRONTEND_LINT=true
            RUN_BACKEND_TEST=true
            RUN_FRONTEND_TEST=true
            RUN_FRONTEND_BUILD=true
            RUN_ANY_JOB=true
            shift
            ;;
        --continue-on-error)
            CONTINUE_ON_ERROR=true
            shift
            ;;
        --stop-on-error)
            CONTINUE_ON_ERROR=false
            set -e  # Exit on error
            shift
            ;;
        --help)
            echo "Local Build Script"
            echo ""
            echo "Usage: $0 [options]"
            echo ""
            echo "Options:"
            echo "  --backend-lint          Run backend linting"
            echo "  --frontend-lint         Run frontend linting"
            echo "  --backend-test          Run backend testing"
            echo "  --frontend-test         Run frontend testing"
            echo "  --frontend-build        Run frontend build"
            echo "  --all                   Run all jobs (default if no options specified)"
            echo "  --continue-on-error     Continue running even if a job fails (default)"
            echo "  --stop-on-error         Stop on first job failure"
            echo "  --help                  Show this help message"
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

# If no jobs were specified, run all by default
if [ "$RUN_ANY_JOB" = false ]; then
    RUN_BACKEND_LINT=true
    RUN_FRONTEND_LINT=true
    RUN_BACKEND_TEST=true
    RUN_FRONTEND_TEST=true
    RUN_FRONTEND_BUILD=true
fi

# Function to run a job and handle errors
run_job() {
    local job_name="$1"
    local job_function="$2"

    local start_time=$(date +%s)

    if $job_function; then
        local end_time=$(date +%s)
        local duration=$((end_time - start_time))
        local formatted_duration=$(format_duration $duration)
        print_success "$job_name completed successfully ($formatted_duration)"
        JOB_RESULTS+=("✓ $job_name: $formatted_duration")
    else
        local end_time=$(date +%s)
        local duration=$((end_time - start_time))
        local formatted_duration=$(format_duration $duration)
        print_error "$job_name failed ($formatted_duration)"
        JOB_RESULTS+=("✗ $job_name: $formatted_duration (FAILED)")
        if [ "$CONTINUE_ON_ERROR" = false ]; then
            exit 1
        fi
    fi
}

# Job functions
backend_lint() {
    print_stage "Backend Lint"
    cd "$PROJECT_ROOT/backend"

    # Check if uv is installed
    if ! command -v uv &> /dev/null; then
        print_warning "uv not found, please follow dev setup instructions to install uv on your system..."
        return 1
    fi

    uv sync --frozen
    uv run ruff check --fix .
    uv run ruff format .
}

frontend_lint() {
    print_stage "Frontend Lint"
    cd "$PROJECT_ROOT/frontend"

    npm ci
    npm run lint
}

backend_test() {
    print_stage "Backend Test"
    cd "$PROJECT_ROOT/backend"

    # Check if uv is installed
    if ! command -v uv &> /dev/null; then
        print_warning "uv not found, please follow dev setup instructions to install uv on your system..."
        return 1
    fi

    # Check if any test files exist
    if ! find tests -type f -name "test_*.py" -print -quit 2>/dev/null | grep -q .; then
        print_warning "No test files found - skipping backend tests"
        return 0
    fi

    uv sync --frozen
    uv run pytest
}

frontend_test() {
    print_stage "Frontend Test"
    cd "$PROJECT_ROOT/frontend"

    npm ci

    # Check if any test files exist
    if ! find src -type f \( -name "*.test.ts" -o -name "*.test.tsx" -o -name "*.spec.ts" -o -name "*.spec.tsx" \) -print -quit 2>/dev/null | grep -q .; then
        print_warning "No test files found - skipping frontend tests"
        return 0
    fi

    # Check if test script exists in package.json
    if ! npm run test:run --dry-run 2>/dev/null; then
        print_warning "test:run script not found in package.json - skipping frontend tests"
        return 0
    fi

    npm run test:run
}

frontend_build() {
    print_stage "Frontend Build"
    cd "$PROJECT_ROOT/frontend"

    npm ci
    npm run build

    if [ -d "dist" ]; then
        print_success "Build artifacts created in frontend/dist/"
    fi
}

# Main execution
PIPELINE_START_TIME=$(date +%s)
START_TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

echo -e "${BLUE}Starting Local Build Script at $START_TIMESTAMP...${NC}\n"

# Run jobs based on flags
if [ "$RUN_BACKEND_LINT" = true ]; then
    run_job "Backend Lint" backend_lint
fi

if [ "$RUN_FRONTEND_LINT" = true ]; then
    run_job "Frontend Lint" frontend_lint
fi

if [ "$RUN_FRONTEND_TEST" = true ]; then
    run_job "Frontend Test" frontend_test
fi

if [ "$RUN_FRONTEND_BUILD" = true ]; then
    run_job "Frontend Build" frontend_build
fi

if [ "$RUN_BACKEND_TEST" = true ]; then
    run_job "Backend Test" backend_test
fi


PIPELINE_END_TIME=$(date +%s)
TOTAL_DURATION=$((PIPELINE_END_TIME - PIPELINE_START_TIME))
END_TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

echo -e "\n${BLUE}========================================${NC}"
echo -e "${BLUE} Build Summary${NC}"
echo -e "${BLUE}========================================${NC}"

# Display job results summary
for result in "${JOB_RESULTS[@]}"; do
    if [[ $result == "FAILED" ]]; then
        echo -e "${RED}$result${NC}"
    else
        echo -e "${GREEN}$result${NC}"
    fi
done

echo -e "\n${BLUE}========================================${NC}"
echo -e "${GREEN}✓ Build script completed at $END_TIMESTAMP${NC}"
echo -e "${GREEN}✓ Total duration: $(format_duration $TOTAL_DURATION)${NC}"
echo -e "${BLUE}========================================${NC}"


