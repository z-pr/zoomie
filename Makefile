BUILD_DIR := .build

DEBUG_DIR := debug
RELEASE_DIR := release

NAME := zoomie

FLAGS := --build-dir .build
LIBS := --libdir libs --lib raylib6

.PHONY: build run fetch

run: build
	./$(BUILD_DIR)/$(DEBUG_DIR)/$(NAME)

build: main.c3
	c3c compile -o $(BUILD_DIR)/$(DEBUG_DIR)/$(NAME) $(FLAGS) $(LIBS) main.c3

build-final: main.c3
	c3c compile -o $(BUILD_DIR)/$(RELEASE_DIR)/$(NAME) $(FLAGS) -O5 $(LIBS) main.c3

fetch:
	c3c vendor-fetch raylib6
	mkdir libs
	mv raylib6.c3l libs/
