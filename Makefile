run: build
	@./bin/FalconDB --listenAddr :5001

build:
	@go build -o bin/FalconDB .
	

