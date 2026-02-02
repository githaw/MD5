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
CFLAGS  := -Wall -O2 -fPIC -I.
LIB_LDFLAGS := -shared -Wl,-soname,libmd5.so
BIN_LDFLAGS := -L. -lmd5 -Wl,-rpath,'$$ORIGIN'

# 4. 项目结构
LIB_TARGET := libmd5.so
BIN_TARGET := md5_test

# 5. 编译规则
all: info $(LIB_TARGET) $(BIN_TARGET)

info:
	@echo "Detected NDK: $(NDK_HOME)"
	@echo "Using CC:     $(CC)"

# 编译动态库
$(LIB_TARGET): md5.c md5.h
	$(CC) $(CFLAGS) $(LIB_LDFLAGS) md5.c -o $@

# 编译测试程序 (链接动态库)
$(BIN_TARGET): test.c $(LIB_TARGET)
	$(CC) $(CFLAGS) test.c $(BIN_LDFLAGS) -o $@

clean:
	rm -f $(LIB_TARGET) $(BIN_TARGET) *.o

.PHONY: all clean info

# r0ysue: 8e2b0b38f557578f578ef21b33e4df0d
run: all
	@echo "--- Pushing files to Android ---"
	adb push $(LIB_TARGET) /data/local/tmp
	adb push $(BIN_TARGET) /data/local/tmp
	@echo "--- Executing ---"
	# 即使设置了 RPATH，有时为了保险也可以加 LD_LIBRARY_PATH
	adb shell "chmod +x /data/local/tmp/$(BIN_TARGET) && cd /data/local/tmp && ./$(BIN_TARGET) r0ysue"

meta-info: all
	file $(LIB_TARGET)
	file $(BIN_TARGET)
	$(TOOLCHAIN)/bin/llvm-readelf -d $(BIN_TARGET) | grep -E "NEEDED|RPATH|RUNPATH"