
# ==========================================
# ORBIT - BUILD SYSTEM
# ==========================================

# Compiler
CC = gcc

# Compiler flags
CPPFLAGS = -Isrc -D_POSIX_C_SOURCE=200809L
CFLAGS = -std=c17 -Wall -Wextra -Wpedantic -O2 -g

# Linker flags and libraries
LDFLAGS =
LDLIBS = -lsqlite3

# ==========================================
# DIRECTORIES
# ==========================================

SRC_DIR = src
TEST_DIR = tests
OBJ_DIR = obj
BIN_DIR = bin

# ==========================================
# SOURCE FILES
# ==========================================

# Shared IPC implementation
COMMON_SRC = $(SRC_DIR)/common/ipc.c

# Daemon core
CORE_SRC = $(SRC_DIR)/core/tasks.c \
           $(SRC_DIR)/core/timer.c \
           $(SRC_DIR)/core/db.c

# ==========================================
# OBJECT FILES
# ==========================================

COMMON_OBJ = $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR)/%.o,$(COMMON_SRC))

CORE_OBJ = $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR)/%.o,$(CORE_SRC))

# Executable-specific objects
CLI_OBJ = $(OBJ_DIR)/orbit.o $(COMMON_OBJ)

DAEMON_OBJ = $(OBJ_DIR)/orbitd.o \
             $(COMMON_OBJ) \
             $(CORE_OBJ)

# ==========================================
# TEST FILES
# ==========================================

# Automatically discover test_*.c files
TEST_SRC = $(wildcard $(TEST_DIR)/test_*.c)

TEST_OBJ = $(patsubst $(TEST_DIR)/%.c,$(OBJ_DIR)/tests/%.o,$(TEST_SRC))

TEST_BIN = $(patsubst $(TEST_DIR)/%.c,$(BIN_DIR)/%,$(TEST_SRC))

# ==========================================
# DEFAULT TARGET
# ==========================================

.DEFAULT_GOAL := all

.PHONY: all clean test rebuild

all: $(BIN_DIR)/orbit $(BIN_DIR)/orbitd

# ==========================================
# BUILD CLI
# ==========================================

$(BIN_DIR)/orbit: $(CLI_OBJ)
	@mkdir -p $(@D)
	$(CC) $(LDFLAGS) $^ -o $@

# ==========================================
# BUILD DAEMON
# ==========================================

$(BIN_DIR)/orbitd: $(DAEMON_OBJ)
	@mkdir -p $(@D)
	$(CC) $(LDFLAGS) $^ -o $@ $(LDLIBS)

# ==========================================
# COMPILE SOURCE FILES
# ==========================================

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) -MMD -MP -c $< -o $@

# ==========================================
# COMPILE TEST FILES
# ==========================================

$(OBJ_DIR)/tests/%.o: $(TEST_DIR)/%.c
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) -MMD -MP -c $< -o $@

# ==========================================
# LINK TEST EXECUTABLES
# ==========================================

$(BIN_DIR)/test_%: $(OBJ_DIR)/tests/test_%.o $(CORE_OBJ) $(COMMON_OBJ)
	@mkdir -p $(@D)
	$(CC) $(LDFLAGS) $^ -o $@ $(LDLIBS)

# ==========================================
# RUN TESTS
# ==========================================

test: $(TEST_BIN)
	@if [ -z "$(strip $(TEST_BIN))" ]; then \
		echo "ERROR: No tests found in $(TEST_DIR)/"; \
		exit 1; \
	fi
	@set -e; \
	for t in $(TEST_BIN); do \
		echo "Running $$t"; \
		./$$t; \
	done
	@echo "All tests passed!"

# ==========================================
# CLEAN BUILD
# ==========================================

clean:
	rm -rf $(OBJ_DIR) $(BIN_DIR)

rebuild:
	$(MAKE) clean
	$(MAKE) all

# ==========================================
# HEADER DEPENDENCIES
# ==========================================

ALL_OBJ = $(sort $(CLI_OBJ) $(DAEMON_OBJ) $(TEST_OBJ))

-include $(ALL_OBJ:.o=.d)
