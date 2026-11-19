.PHONY: ci test codegen apk web clean help

help:
	@echo "Code Orbit - Development & Build Commands"
	@echo "  make ci       - Run format check, analyze, and test in Docker"
	@echo "  make test     - Run tests with coverage output in Docker"
	@echo "  make codegen  - Run build_runner code generation and write to host"
	@echo "  make apk      - Build release APK into ./dist/app-release.apk"
	@echo "  make web      - Build and serve web preview on http://localhost:8080"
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

clean:
	rm -rf dist coverage build .dart_tool
