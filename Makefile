# Thyroid Hybrid DX - Development Commands

.PHONY: help build up down train inference xai test clean install-deps

help: ## Show this help message
	@echo "Available commands:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

# Docker Commands
build: ## Build all Docker images
	docker compose build

up: ## Start all services
	docker compose up -d

down: ## Stop all services
	docker compose down

logs: ## View logs from all services
	docker compose logs -f

restart: ## Restart all services
	docker compose restart

# Development Commands
install-deps: ## Install Python dependencies locally
	pip install -r backend/requirements.txt
	pip install -r frontend/requirements.txt

# Model Training
train: ## Train the CNN model
	docker compose exec backend python -m app.ml.train_cnn

train-efficientnet: ## Train with EfficientNet transfer learning
	docker compose exec backend python -c "from app.ml.train_cnn import main; import os; os.environ['MODEL_TYPE']='efficientnet'; main()"

# Model Inference
inference: ## Run inference on sample image
	docker compose exec backend python -m app.ml.infer --image /app/sample_data/sample_ultrasound.jpg

predict: ## Alias for inference
	$(MAKE) inference

# XAI Commands
xai: ## Generate XAI explanations (legacy)
	docker compose exec backend python -m app.xai.generate_explanations --image /app/sample_data/sample_ultrasound.jpg

gradcam: ## Generate Grad-CAM explanation
	python xai_cli.py gradcam /app/sample_data/sample_ultrasound.jpg --output results/

shap: ## Generate SHAP explanation
	python xai_cli.py shap /app/sample_data/sample_ultrasound.jpg --output results/

lime: ## Generate LIME explanation
	python xai_cli.py lime /app/sample_data/sample_ultrasound.jpg --output results/

xai-all: ## Generate all XAI explanations
	python xai_cli.py all /app/sample_data/sample_ultrasound.jpg --output results/

xai-batch: ## Process multiple images with XAI
	python xai_cli.py batch data/test_images/ results/batch/ --method all

# Testing
test: ## Run all tests
	docker compose exec backend pytest -v backend/tests/

test-smoke: ## Run smoke tests only
	docker compose exec backend pytest -v backend/tests/test_smoke.py

test-local: ## Run tests locally (without Docker)
	pytest -v backend/tests/

# Database Commands
db-migrate: ## Run database migrations
	docker compose exec backend alembic upgrade head

db-reset: ## Reset database
	docker compose exec backend alembic downgrade base
	docker compose exec backend alembic upgrade head

# Data Management
download-datasets: ## Instructions for downloading datasets
	@echo "📥 Dataset Download Instructions:"
	@echo "1. Stanford AIMI: https://aimi.stanford.edu/"
	@echo "2. TN5000: Contact research providers"
	@echo "3. Place datasets in data/ directory"
	@echo "4. See data/DATASET_SETUP.md for structure"

check-datasets: ## Check if datasets are properly configured
	@echo "🔍 Checking dataset configuration..."
	@ls -la data/ || echo "❌ data/ directory not found"
	@ls -la data/stanford_aimi/ 2>/dev/null || echo "⚠️  Stanford AIMI dataset not found"
	@ls -la data/tn5000/ 2>/dev/null || echo "⚠️  TN5000 dataset not found"

# Monitoring and Logs
monitor: ## Monitor system resources
	docker compose exec backend python -c "import psutil; print(f'CPU: {psutil.cpu_percent()}%, Memory: {psutil.virtual_memory().percent}%')"

model-info: ## Show model information
	docker compose exec backend python -c "from app.ml.train_cnn import *; import json; print(json.dumps({'model_exists': os.path.exists('/app/models/cnn_model.h5')}, indent=2))"

# Cleanup Commands
clean: ## Clean up Docker resources
	docker compose down --volumes --remove-orphans
	docker system prune -f

clean-models: ## Remove trained models
	docker compose exec backend rm -rf /app/models/*

clean-results: ## Remove XAI results
	rm -rf results/

clean-all: ## Complete cleanup
	$(MAKE) clean
	$(MAKE) clean-models
	$(MAKE) clean-results

# Production Commands
prod-build: ## Build for production
	docker compose -f docker-compose.yml -f docker-compose.prod.yml build

prod-up: ## Start production services
	docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# Development Shortcuts
dev: ## Start development environment
	$(MAKE) build
	$(MAKE) up
	@echo "🚀 Development environment started!"
	@echo "📱 Frontend: http://localhost:8501"
	@echo "🔧 Backend API: http://localhost:8000"
	@echo "📚 API Docs: http://localhost:8000/docs"

demo: ## Run a complete demo
	$(MAKE) dev
	@echo "⏳ Waiting for services to start..."
	@sleep 10
	$(MAKE) train
	$(MAKE) inference
	$(MAKE) xai-all
	@echo "✅ Demo complete! Check results/ directory"

# CI/CD
ci-test: ## Run CI tests locally
	docker compose -f docker-compose.test.yml up --build --abort-on-container-exit

lint: ## Run code linting
	docker compose exec backend python -m compileall backend/app/
	docker compose exec backend python -m py_compile backend/app/**/*.py

format: ## Format code
	docker compose exec backend python -m black backend/app/
	docker compose exec backend python -m isort backend/app/
