FROM python:3.11-alpine

WORKDIR /app

RUN pip install --no-cache-dir flask

COPY dashboard.py /app/dashboard.py

EXPOSE 8443

CMD ["python", "dashboard.py"]
