FROM python:3.12-slim-bookworm

ENV PYTHONPATH=/app \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONHASHSEED=random \
    UV_SYSTEM_PYTHON=1 \
    PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION=python \
    UV_PROJECT_ENVIRONMENT="/usr/local/"

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    && update-ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && pip install --no-cache-dir uv

COPY pyproject.toml ./

COPY . .

RUN uv sync --no-dev

RUN useradd --create-home \
    --shell /bin/bash --uid 1000 agent && \
    mkdir -p /app/logs && \
    chown -R agent:agent /app

USER agent

EXPOSE 10002

CMD ["python", "main.py"]