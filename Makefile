
CC ?= clang
CFLAGS := -m64 -std=c99 -Wall -Wextra -Wpedantic -fPIC
LDFLAGS := -L. -lmd5
DEBUG_FLAGS := -g -O0 -fsanitize=address
RELEASE_FLAGS := -O3

config ?= debug
ifeq ($(config),debug)
	CFLAGS += $(DEBUG_FLAGS)
else
	CFLAGS += $(RELEASE_FLAGS)
endif

# 目标文件名
# only for macos
LIB_NAME := libmd5.dylib
BIN_NAME := md5_test
LIB_PATH_VAR := DYLD_LIBRARY_PATH
LIB_LDFLAGS := -Wl,-install_name,@rpath/$(LIB_NAME)
# LIB_LDFLAGS := 
LDFLAGS += -Wl,-rpath,@loader_path

all: $(LIB_NAME) $(BIN_NAME)

$(LIB_NAME): md5.c md5.h
	$(CC) $(CFLAGS) -shared $(LIB_LDFLAGS) md5.c -o $(LIB_NAME)

$(BIN_NAME): test.c $(LIB_NAME)
	$(CC) $(CFLAGS) test.c $(LDFLAGS) -o $(BIN_NAME)

# .PHONY: all clean meta-info

clean:
	rm -f $(LIB_NAME) $(BIN_NAME) *.o

# r0ysue: 8e2b0b38f557578f578ef21b33e4df0d
run: $(BIN_NAME)
	./$(BIN_NAME) r0ysue

meta-info: md5
	file $(LIB_NAME)
	file $(BIN_NAME) 