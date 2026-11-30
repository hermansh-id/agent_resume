# Use Python 3.11 as base image
FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Install Poetry
RUN curl -sSL https://install.python-poetry.org | python3 -
ENV PATH="/root/.local/bin:$PATH"

# Copy project files
COPY pyproject.toml poetry.lock* ./
COPY src ./src
COPY README.md ./

# Install project dependencies
RUN poetry config virtualenvs.create false \
    && poetry install --only main --no-interaction --no-ansi

# AWS Lambda Web Adapter (no-op outside Lambda; lets this image run on Lambda)
COPY --from=public.ecr.aws/awsguru/aws-lambda-adapter:0.9.1 /lambda-adapter /opt/extensions/lambda-adapter
ENV AWS_LWA_PORT=8080

# Expose the FastAPI port
EXPOSE 8080

# Set environment variables (Placeholders, should be provided at runtime)
# ENV OPENAI_API_KEY=
# ENV QDRANT_URL=
# ENV QDRANT_API_KEY=
# ENV QDRANT_COLLECTION_NAME=
# ENV EMBEDDING_MODEL=
# ENV LLM_MODEL=

# Set the command to run the FastAPI server
CMD ["uvicorn", "agent_st.server:app", "--host", "0.0.0.0", "--port", "8080"]
