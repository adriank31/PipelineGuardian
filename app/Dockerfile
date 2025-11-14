# Use a minimal Python base image
FROM python:3.12-slim

# Create non-root user
RUN useradd -ms /bin/bash appuser

WORKDIR /app

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY app.py .

# Drop privileges
USER appuser

# Expose the Flask port
EXPOSE 5000

# Run the app
CMD ["python", "app.py"]
