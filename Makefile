BUILD_DIR := .build

DEBUG_DIR := debug
RELEASE_DIR := release

NAME := zoomie

FLAGS := --build-dir .build
RELEASE_FLAGS := -g0 --optlevel=max --optsize=tiny --single-module=yes --merge-functions=yes --unroll-loops=yes --loop-vectorize=yes --strip-unused=yes
RELEASE_FLAGS += -z -Wl,--gc-sections -z -Wl,-s --reloc=none
LIBS := --libdir libs --lib raylib6

.PHONY: build run fetch fmt

run: build
	./$(BUILD_DIR)/$(DEBUG_DIR)/$(NAME)

build: main.c3
	c3c compile -o $(BUILD_DIR)/$(DEBUG_DIR)/$(NAME) $(FLAGS) $(LIBS) main.c3

build-final: main.c3
	c3c compile -o $(BUILD_DIR)/$(RELEASE_DIR)/$(NAME) $(FLAGS) $(RELEASE_FLAGS) $(LIBS) main.c3
	strip --strip-all --remove-section=.comment --remove-section=.note* $(BUILD_DIR)/$(RELEASE_DIR)/$(NAME)

fetch:
	c3c vendor-fetch raylib6
	mkdir libs
	mv raylib6.c3l libs/

fmt: main.c3
	c3fmt --in-place main.c3
