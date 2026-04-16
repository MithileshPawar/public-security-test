# Deliberately insecure Dockerfile for IaC scanning testing.
# Contains multiple KICS-detectable misconfigurations.

# CKV_DOCKER_2: Healthcheck missing
# CKV_DOCKER_3: Using latest tag
FROM node:latest

# CKV_DOCKER_4: Running as root (no USER directive until late)
# CKV_DOCKER_8: Using ADD instead of COPY for local files
ADD . /app

WORKDIR /app

# CKV_DOCKER_9: Using curl in RUN without --fail
RUN apt-get update && apt-get install -y python3 curl wget

# CKV_DOCKER_6: Storing secrets in ENV
ENV DATABASE_URL=postgres://admin:supersecret123@db.prod.example.com:5432/mydb
ENV API_KEY=sk_live_1234567890abcdef
ENV AWS_ACCESS_KEY_ID=AKIAIOSFODNN7EXAMPLE
ENV AWS_SECRET_ACCESS_KEY=wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY

# Install with no lockfile verification
RUN npm install --legacy-peer-deps

# CKV_DOCKER_7: Multiple apt-get update/install without cleanup
RUN apt-get install -y git openssh-client

EXPOSE 3000
EXPOSE 8080

# No HEALTHCHECK instruction
# Running as root (no USER directive)

CMD ["node", "server.js"]
