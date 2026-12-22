CC = gcc
CFLAGS = -Wall -Wextra -Werror -std=c99 -pedantic -g

SRC_DIR = src
OBJ_DIR = obj
BIN_DIR = bin

.PHONY: all clean test

all: $(BIN_DIR)/orbitd $(BIN_DIR)/orbit

$(BIN_DIR)/orbitd: $(OBJ_DIR)/orbitd.o $(OBJ_DIR)/orbit.o
	$(CC) $(CFLAGS) -o $@ $^
