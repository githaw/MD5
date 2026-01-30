# 1. 基础环境校验
ifndef ANDROID_SDK_HOME
    $(error ANDROID_SDK_HOME is not defined. Please set it to your Android SDK root.)
endif

# 2. 自动推导最新的 NDK 版本 (按版本号降序排列取第一个)
NDK_ROOT := $(ANDROID_SDK_HOME)/ndk
LATEST_NDK := $(shell ls -1 $(NDK_ROOT) 2>/dev/null | sort -V | tail -n 1)

ifeq ($(LATEST_NDK),)
    $(error No NDK versions found in $(NDK_ROOT))
endif

NDK_HOME := $(NDK_ROOT)/$(LATEST_NDK)

# 3. 配置交叉编译工具链 (针对主流的 aarch64 架构)
# 注意：现代 NDK 统一使用 LLVM/Clang
HOST_OS   := $(shell uname -s | tr '[:upper:]' '[:lower:]')
TOOLCHAIN := $(NDK_HOME)/toolchains/llvm/prebuilt/$(HOST_OS)-x86_64
SYSROOT   := $(TOOLCHAIN)/sysroot

# 编译器定义
CC      := $(TOOLCHAIN)/bin/aarch64-linux-android33-clang
CFLAGS  := -Wall -O2
LDFLAGS := 

# 4. 项目结构
TARGET  := md5
SRC     := md5.c
OBJ     := $(SRC:.c=.o)

# 5. 编译规则
all: info $(TARGET)

info:
	@echo "Detected NDK: $(NDK_HOME)"
	@echo "Using CC:     $(CC)"

$(TARGET): $(OBJ)
	$(CC) $(OBJ) -o $@ $(LDFLAGS)

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -f $(TARGET) $(OBJ)

.PHONY: all clean info

# r0ysue: 8e2b0b38f557578f578ef21b33e4df0d
run: md5
	adb push md5 /data/local/tmp
	adb shell /data/local/tmp/md5 r0ysue 

meta-info: md5
	file md5
	$(CC) --version