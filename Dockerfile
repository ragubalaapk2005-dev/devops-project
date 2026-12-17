# Official Python image
FROM python:3.13.0-alpine3.20

# Working directory inside the container
WORKDIR /app

# Copy the script into /app
COPY sum.py /app/sum.py

# Keep the container running so Jenkins can use "docker exec" on it
CMD ["tail", "-f", "/dev/null"]
