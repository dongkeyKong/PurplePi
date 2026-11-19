FROM python:3.11-alpine

WORKDIR /app

RUN pip install --no-cache-dir flask

COPY app.py /app/app.py

# Plant CTF Flag 1 in filesystem
RUN echo "FLAG{1_w3b_1nj3ct10n_pwn3d}" > /secret_flag.txt

EXPOSE 80

CMD ["python", "app.py"]
