.PHONY: build run clean

build:
	./build.sh

run: build
	open "dist/Auto Hide Others.app"

clean:
	rm -rf .build dist
