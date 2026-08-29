.DEFAULT_GOAL := help

FLUTTER ?= flutter
DEVICE ?= chrome

.PHONY: help get analyze test build run clean

help:
	@echo "可用命令："
	@echo "  make get      获取 Flutter 依赖"
	@echo "  make analyze  执行 Dart 静态检查"
	@echo "  make test     运行测试"
	@echo "  make build    构建 Flutter Web（产物：build/web）"
	@echo "  make run      启动 Flutter Web 开发服务器"
	@echo "  make clean    清理构建产物"

get:
	$(FLUTTER) pub get

analyze:
	$(FLUTTER) analyze --no-fatal-infos

test:
	$(FLUTTER) test

build: get
	$(FLUTTER) build web --release

run: get
	$(FLUTTER) run -d $(DEVICE)

clean:
	$(FLUTTER) clean
