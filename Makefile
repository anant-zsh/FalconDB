PORT ?= 5001

run: build
	@./bin/FalconDB --listenAddr :$(PORT)

build:
	@go build -o bin/FalconDB .
	

