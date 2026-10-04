BUILDIR := .build
NAME := zoomie
OUTPUT := $(BUILDIR)/$(NAME)

FLAGS := --build-dir .build
LIBS := --libdir libs --lib raylib6

.PHONY: build run fetch

run: build
	./$(OUTPUT)

build: main.c3
	c3c compile -o $(OUTPUT) $(FLAGS) $(LIBS) main.c3

fetch:
	c3c vendor-fetch raylib6
	mkdir libs
	mv raylib6.c3l libs/
