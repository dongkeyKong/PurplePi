FROM python:3.11-alpine

RUN apk add --no-cache iptables iproute2 bash

WORKDIR /app

COPY auto_containment.py /app/auto_containment.py

CMD ["python", "auto_containment.py"]
