# Freshservice MCP Server - HTTP Transport
# Production-ready Docker image for Azure AI Foundry and other HTTP-based deployments
# syntax=docker/dockerfile:1

FROM python:3.13-slim

# Set working directory
WORKDIR /app

# Create non-root user for security
RUN useradd --create-home --shell /bin/bash appuser

# Install system dependencies for building Python packages
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copy project definition
COPY pyproject.toml ./
COPY src ./src

# Install project and dependencies
RUN pip install --no-cache-dir .

# Switch to non-root user
USER appuser

# Set default environment variables for HTTP transport
ENV MCP_TRANSPORT=http
ENV MCP_HOST=0.0.0.0
ENV MCP_PORT=8000

# Expose the HTTP port
EXPOSE 8000

# Health check for container orchestration (Kubernetes, ECS, etc.)
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')" || exit 1

# Use python module entrypoint to start the MCP server
ENTRYPOINT ["python", "-m", "freshservice_mcp.server"]
