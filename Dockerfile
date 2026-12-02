FROM python:3.12-alpine
WORKDIR /app
RUN adduser -D -h /app noisy
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN chown -R noisy:noisy /app
USER noisy
ENTRYPOINT ["python3", "noisy.py"]
CMD ["--config", "config.json"]