# Local HTTP service

A small Python HTTP service packaged with Docker Compose. It has no third-party Python dependencies and needs no cloud account.

## Run it

Install Docker with the Compose plugin, then run:

```sh
make up
```

Or run `docker compose up --build -d`. Compose builds the image, publishes port 8080, and restarts the container after a crash.

## Check it

Open <http://localhost:8080/health> or run `curl -i http://localhost:8080/health`; a healthy response is HTTP 200 with `{"status": "ok"}`. The root endpoint at <http://localhost:8080/> returns a greeting. Compose also checks `/health` every 10 seconds; see `docker compose ps` for its health status.

Run the tests locally with `make test` (Python 3 required). Stop the service with `make down`.

## Operations note

Alert on repeated container restarts or a health check that remains unhealthy: either means the service is not reliably serving requests. First inspect `docker compose logs web`, then use `docker compose up -d --build` to deploy a changed image. Compose restarts a crashed container, but it does not automatically roll back a bad update.

## What I would change next

For a real service, I would add structured request metrics and a graceful shutdown timeout, then measure the impact before adding more operational machinery.
