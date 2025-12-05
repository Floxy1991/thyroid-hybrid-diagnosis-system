# Thyroid Hybrid DX Starter

Production-ready starter for **Optimising Thyroid Cancer Diagnosis: A Hybrid Machine Learning + Rule-Based System**.

## Stack
- **Frontend**: Streamlit
- **Backend**: FastAPI
- **DB**: MySQL (SQLAlchemy)
- **ML**: TensorFlow/Keras (with optional PyTorch)
- **XAI**: Grad-CAM, SHAP, LIME
- **Rules**: Experta (CLIPS-like)
- **CI/CD**: GitHub Actions
- **Container**: Docker, docker-compose

## Quick Start (Dev)
```bash
# 1) Duplicate .env.example to .env and adjust values
cp .env.example .env

# 2) Start services
docker compose up --build

# 3) FastAPI docs:
# http://localhost:8000/docs

# 4) Streamlit app:
# http://localhost:8501
```

## Data
Place datasets under `data/`:
- Stanford AIMI Thyroid Ultrasound Dataset (images)
- TN5000 dataset (tabular / metadata)

> Keep PHI out; ensure de-identified data and follow your ethics approval.

## Migrations
Use Alembic (already wired via SQLAlchemy URL):
```bash
docker compose exec backend alembic revision --autogenerate -m "init"
docker compose exec backend alembic upgrade head
```

## Tests
```bash
docker compose exec backend pytest -q
```

## Make Targets (optional, if you have make)
- `make train` – train CNN
- `make inference` – run sample inference
- `make xai` – generate XAI artefacts
```

