# Variables
COMPOSE_FILE_DEV = compose.dev.yaml
COMPOSE_FILE_PROD = compose.yaml
PROJECT_NAME = ai-agent

# Colors for output
GREEN = \033[0;32m
YELLOW = \033[1;33m
RED = \033[0;31m
NC = \033[0m # No Color

.PHONY: help dev prod build-dev build-prod up-dev up-prod down-dev down-prod logs-dev logs-prod shell test clean install stop-dev stop-prod stop-all

# Default target shows help
help: ## Show available commands
	@echo "$(GREEN)Available commands:$(NC)"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  $(YELLOW)%-15s$(NC) %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# Development commands
dev: ## Start in development mode
	@echo "$(GREEN)Starting in development mode...$(NC)"
	docker compose -f $(COMPOSE_FILE_DEV) up

dev-build: ## Rebuild and start in development mode
	@echo "$(GREEN)Rebuilding and starting in development mode...$(NC)"
	docker compose -f $(COMPOSE_FILE_DEV) up --build

dev-d: ## Start in development mode in background
	@echo "$(GREEN)Starting in development mode in background...$(NC)"
	docker compose -f $(COMPOSE_FILE_DEV) up -d

dev-down: ## Stop dev containers
	@echo "$(YELLOW)Stopping dev containers...$(NC)"
	docker compose -f $(COMPOSE_FILE_DEV) down

dev-stop: ## Stop dev containers without removing them
	@echo "$(YELLOW)Stopping dev containers without removing...$(NC)"
	docker compose -f $(COMPOSE_FILE_DEV) stop

dev-logs: ## Show dev containers logs
	docker compose -f $(COMPOSE_FILE_DEV) logs -f

dev-shell: ## Enter dev container shell
	docker compose -f $(COMPOSE_FILE_DEV) exec server sh

# Production commands
prod: ## Start in production mode
	@echo "$(GREEN)Starting in production mode...$(NC)"
	docker compose -f $(COMPOSE_FILE_PROD) up

prod-build: ## Rebuild and start in production mode
	@echo "$(GREEN)Rebuilding and starting in production mode...$(NC)"
	docker compose -f $(COMPOSE_FILE_PROD) up --build

prod-d: ## Start in production mode in background
	@echo "$(GREEN)Starting in production mode in background...$(NC)"
	docker compose -f $(COMPOSE_FILE_PROD) up -d

prod-down: ## Stop production containers
	@echo "$(YELLOW)Stopping production containers...$(NC)"
	docker compose -f $(COMPOSE_FILE_PROD) down

prod-stop: ## Stop production containers without removing them
	@echo "$(YELLOW)Stopping production containers without removing...$(NC)"
	docker compose -f $(COMPOSE_FILE_PROD) stop

prod-logs: ## Show production containers logs
	docker compose -f $(COMPOSE_FILE_PROD) logs -f

# Common stop commands
stop-dev: ## Alias for dev-stop
	@make dev-stop

stop-prod: ## Alias for prod-stop
	@make prod-stop

stop-all: ## Stop all containers (dev and prod)
	@echo "$(YELLOW)Stopping all containers...$(NC)"
	docker compose -f $(COMPOSE_FILE_DEV) stop 2>/dev/null || true
	docker compose -f $(COMPOSE_FILE_PROD) stop 2>/dev/null || true

# Common commands
build-dev: ## Build dev image
	docker compose -f $(COMPOSE_FILE_DEV) build

build-prod: ## Build production image
	docker compose -f $(COMPOSE_FILE_PROD) build

restart-dev: ## Restart dev containers
	@echo "$(YELLOW)Restarting dev containers...$(NC)"
	docker compose -f $(COMPOSE_FILE_DEV) restart

restart-prod: ## Restart production containers
	@echo "$(YELLOW)Restarting production containers...$(NC)"
	docker compose -f $(COMPOSE_FILE_PROD) restart

# Cleanup
clean: ## Clean all project containers and images
	@echo "$(RED)Cleaning all containers and images...$(NC)"
	docker compose -f $(COMPOSE_FILE_DEV) down --rmi all --volumes --remove-orphans
	docker compose -f $(COMPOSE_FILE_PROD) down --rmi all --volumes --remove-orphans

clean-dev: ## Clean only dev containers
	@echo "$(RED)Cleaning dev containers...$(NC)"
	docker compose -f $(COMPOSE_FILE_DEV) down --rmi all --volumes --remove-orphans

clean-prod: ## Clean only production containers
	@echo "$(RED)Cleaning production containers...$(NC)"
	docker compose -f $(COMPOSE_FILE_PROD) down --rmi all --volumes --remove-orphans

# Force stop commands (using docker stop directly)
force-stop-dev: ## Force stop dev containers using docker stop
	@echo "$(RED)Force stopping dev containers...$(NC)"
	@docker ps -q --filter "name=$(PROJECT_NAME)" | xargs -r docker stop

force-stop-all: ## Force stop all project containers using docker stop
	@echo "$(RED)Force stopping all project containers...$(NC)"
	@docker ps -aq --filter "name=$(PROJECT_NAME)" | xargs -r docker stop

# Information
ps: ## Show running containers
	@echo "$(GREEN)Dev containers:$(NC)"
	docker compose -f $(COMPOSE_FILE_DEV) ps
	@echo "$(GREEN)Production containers:$(NC)"
	docker compose -f $(COMPOSE_FILE_PROD) ps


npm-audit: ## Check dependencies security
	docker compose -f $(COMPOSE_FILE_DEV) exec server yarn audit

update-deps: ## Update dependencies interactively
	docker compose -f $(COMPOSE_FILE_DEV) exec server yarn upgrade-interactive