# Backend API of CentipedeClassifier.
# The image holds the code and the trained models. The data derived from the NIST library
# is not redistributed: mount app/backend/data/ (made by scripts/export_app_data.py) at run time.
FROM python:3.11-slim

LABEL org.opencontainers.image.source="https://github.com/solxire88/CentipedeClassifier"
LABEL org.opencontainers.image.description="CentipedeClassifier backend API (FastAPI)"
LABEL org.opencontainers.image.licenses="MIT"

ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1

WORKDIR /app/app/backend
COPY app/backend/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app/backend/*.py ./
COPY models/ /app/models/

USER 1000
EXPOSE 8000
CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port ${PORT:-8000}"]
