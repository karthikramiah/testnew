```json
{
  "dockerfile": "FROM python:3.9-slim as base

# Application stage
FROM base as builder

WORKDIR /app

# Install build dependencies
RUN apt-get update && \\
    apt-get install -y --no-install-recommends gcc libpq-dev && \\
    rm -rf /var/lib/apt/lists/*

COPY testnew/requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Final stage
FROM base as final

WORKDIR /app

# Copy dependencies from builder stage
COPY --from=builder /app /app

# Copy application files
COPY testnew/app.py testnew/config.yaml /app/

# Create non-root user
RUN useradd -m appuser && \\
    chown -R appuser:appuser /app

USER appuser

ENV PORT=5000
ENV PYTHONUNBUFFERED=1

EXPOSE $PORT

# Health check
HEALTHCHECK --interval=30s --timeout=3s CMD curl -f http://localhost:$PORT/api/v1/resource || exit 1

# Run the application
CMD [\"gunicorn\", \"--bind\", \"0.0.0.0:5000\", \"app:app\"]
",
  "dockerignore": "*.pyc
__pycache__/
.env
",
  "docker_compose": "version: '3.7'

services:
  testnew:
    build:
      context: .
      dockerfile: Dockerfile
    ports:
      - \"5000:5000\"
    environment:
      - PORT=5000
      - DATABASE_URL=postgresql://user:password@localhost/dbname
      - SECRET_KEY=your-secret-key
    volumes:
      - ./logs:/app/logs
      - ./data:/app/data
"
}
```