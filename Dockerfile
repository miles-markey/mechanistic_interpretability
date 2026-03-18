FROM python:3.8-slim

# System deps
RUN apt-get update && apt-get install -y \
    git build-essential curl && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

# Install Poetry via pip, and tell it NOT to create its own venvs
RUN pip install --upgrade pip && \
    pip install "poetry==1.8.3" && \
    poetry config virtualenvs.create false


# Copy only project metadata first for better Docker layer caching
# (we expect TransformerLens to be a subdirectory)
COPY TransformerLens/pyproject.toml TransformerLens/poetry.lock* ./TransformerLens/

# Install project + dev deps inside container env
WORKDIR /workspace/TransformerLens

RUN poetry install --with dev

# Optional: set back to repo root as default workdir
WORKDIR /workspace

# Default command: Jupyter Notebook
EXPOSE 8888

CMD ["bash", "-lc", "jupyter notebook --ip=0.0.0.0 --no-browser --allow-root"]