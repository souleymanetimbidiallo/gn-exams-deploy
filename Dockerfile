# One image definition for the three GN Exams apps; each build context is an app repo.
# Stage 1 drops local-only files (works the same with Docker and Podman, unlike per-Dockerfile ignore files).
FROM python:3.12-slim AS source
COPY . /src
RUN cd /src && rm -rf .git .venv .vscode .devcontainer .pytest_cache tests .streamlit/secrets.toml \
    && find . -name __pycache__ -prune -exec rm -rf {} + \
    && rm -f data/*.parquet

FROM python:3.12-slim
WORKDIR /app
COPY --from=source /src/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY --from=source /src .
# The apps write a parquet cache next to their data on first load.
RUN useradd --create-home app && chown -R app /app
USER app
ARG BASE_PATH
ENV BASE_PATH=${BASE_PATH}
EXPOSE 8501
CMD streamlit run app.py --server.port=8501 --server.address=0.0.0.0 --server.headless=true --server.baseUrlPath=${BASE_PATH} --browser.gatherUsageStats=false --client.toolbarMode=viewer
