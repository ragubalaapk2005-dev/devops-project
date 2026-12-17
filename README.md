# Final Project: Docker and Jenkins

## Part 1

### Question 1: Dockerfile

```dockerfile
FROM python:3.13.0-alpine3.20
WORKDIR /app
COPY sum.py /app/sum.py
CMD ["tail", "-f", "/dev/null"]
```

`tail -f /dev/null` never ends, so the container stays running and Jenkins can execute commands inside it.

In the `sum.py` listing of the subject, the second `sys.exit(1)` is not indented. Written that way, the script always exits before calculating. It is indented inside the `except` block here.

### Question 2: Build the image

Run this from the folder that contains the Dockerfile:

```
docker build -t sum-python .
```

### Question 3: Run the container

```
docker run -it --rm sum-python python /app/sum.py 5 10
```

Expected output: `15.0`

## Part 2: Jenkins pipeline

| Stage | What it does |
|---|---|
| Build | Builds the image from the Dockerfile |
| Run | Starts the container and stores its ID in `CONTAINER_ID` |
| Test | Runs `sum.py` for each line of `test_variables.txt` and compares the result |
| Deploy | Logs in to DockerHub, then tags and pushes the image |
| Post | Always stops and removes the container, even after a failure |

`toFloat()` is needed in the comparison: Python returns `3.3000000000000003` for 1.1 + 2.2, which is equal to 3.3 once both values are converted to Float.

## How to run the pipeline (Windows)

1. Keep this folder at `C:\Users\ragub\Documents\devops-project`, or change `DIR_PATH` in the Jenkinsfile.
2. Start Docker Desktop.
3. On DockerHub, create a personal access token with Read & Write permission.
4. In Jenkins, open Manage Jenkins > Credentials and add a "Username with password" credential:
   - Username: your DockerHub username
   - Password: the access token
   - ID: `dockerhub-credentials`
5. Create a new Pipeline job, paste the content of `Jenkinsfile` into the Pipeline script box, and save.
6. Click Build Now.

If the Build stage cannot connect to Docker, the Windows account that runs the Jenkins service probably has no access to Docker Desktop. Run the Jenkins service under your own Windows account.
