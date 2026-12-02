FROM python:3.12-alpine
WORKDIR /
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . /
ENTRYPOINT ["python3", "noisy.py"]
CMD ["--config", "config.json"]