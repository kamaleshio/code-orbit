.PHONY: ci test codegen apk web clean rollback help

help:
	@echo "Code Orbit - Development & Build Commands"
	@echo "  make ci       - Run format check, analyze, and test in Docker"
	@echo "  make test     - Run tests with coverage output in Docker"
	@echo "  make codegen  - Run build_runner code generation and write to host"
	@echo "  make apk      - Build release APK into ./dist/app-release.apk"
	@echo "  make web      - Build and serve web preview on http://localhost:8080"
	@echo "  make rollback TAG=<v> - Roll back deployment to specific version tag"
	@echo "  make clean    - Remove build artifacts, coverage, and dist folders"

ci:
	docker compose build ci
	docker compose run --rm ci

test:
	docker compose build deps
	docker compose run --rm test

codegen:
	docker compose build deps
	docker compose run --rm codegen

apk:
	mkdir -p dist
	docker compose build apk
	docker compose run --rm apk

web:
	docker compose up --build web

rollback:
	@if [ -z "$(TAG)" ]; then echo "Error: TAG is required. Usage: make rollback TAG=<version>"; exit 1; fi
	@echo "Rolling back to Code Orbit tag $(TAG)..."
	docker pull codeorbit:$(TAG) || echo "Using local image codeorbit:$(TAG)"
	docker tag codeorbit:$(TAG) codeorbit:latest
	docker compose up -d web

clean:
	rm -rf dist coverage build .dart_tool
