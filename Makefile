.DEFAULT_GOAL := help

FLUTTER ?= flutter
DART ?= dart
DEVICE ?= chrome
PUB_HOSTED_URL ?= https://pub.flutter-io.cn
FLUTTER_STORAGE_BASE_URL ?= https://storage.flutter-io.cn

export PUB_HOSTED_URL
export FLUTTER_STORAGE_BASE_URL

.PHONY: help get format analyze test check build run clean

help:
	@echo "可用命令："
	@echo "  make get      获取 Flutter 依赖"
	@echo "  make format   格式化 Dart 代码"
	@echo "  make analyze  执行 Dart 静态检查"
	@echo "  make test     运行测试"
	@echo "  make check    执行格式、分析与测试检查"
	@echo "  make build    构建 Flutter Web（产物：build/web）"
	@echo "  make run      启动 Flutter Web 开发服务器"
	@echo "  make clean    清理构建产物"

get:
	$(FLUTTER) pub get

format:
	$(DART) format lib test

analyze:
	$(FLUTTER) analyze

test:
	$(FLUTTER) test

check: get
	$(DART) format --output=none --set-exit-if-changed lib test
	$(FLUTTER) analyze
	$(FLUTTER) test

build: get
	$(FLUTTER) build web --release --no-web-resources-cdn --no-wasm-dry-run

run: get
	$(FLUTTER) run -d $(DEVICE) --no-web-resources-cdn

clean:
	$(FLUTTER) clean
