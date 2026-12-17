
# Stage 1: Build dependencies
FROM python:3.9-slim AS builder

WORKDIR /build

COPY requirements.txt .

RUN pip install --no-cache-dir --prefix=/install -r requirements.txt


# Stage 2: Production image
FROM python:3.9-slim AS production

# Update Debian security packages
RUN apt-get update && \
    apt-get upgrade -y && \
    rm -rf /var/lib/apt/lists/*

ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PATH="/usr/local/bin:$PATH"

# Create non-root application user
RUN groupadd --system appuser && \
    useradd --system --gid appuser --create-home appuser

WORKDIR /app

# Copy installed Python dependencies
COPY --from=builder /install /usr/local

# Copy application with correct ownership
COPY --chown=appuser:appuser . /app

# Run as non-root
USER appuser

EXPOSE 8000

ENTRYPOINT ["gunicorn"]

CMD ["techcake_site.wsgi:application", \
     "--bind", "0.0.0.0:8000", \
     "--workers", "2", \
     "--access-logfile", "-", \
     "--error-logfile", "-"]
