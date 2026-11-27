
# Use an official Python base image
FROM python:3.14-slim

# Set working directory
WORKDIR /app

# Create a dedicated non-root user
RUN useradd --create-home appuser

# Copy dependency file
COPY requirements.txt .

# Install dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application source code
COPY --chown=appuser:appuser app/ ./app/
COPY --chown=appuser:appuser wsgi.py .

# Switch to non-root user
USER appuser

# Expose application port
EXPOSE 8000

# Start Gunicorn
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "wsgi:app"]

