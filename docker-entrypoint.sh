#!/usr/bin/env bash
set -uo pipefail

# 1. 运行 pytest，"$@" 会把外部传进来的参数（如 -m smoke）原样透传给 pytest
pytest --alluredir=reports/allure-results --clean-alluredir "$@"
PYTEST_EXIT_CODE=$?

# 2. 无论测试成败，都生成 Allure 报告（标准网页版 + 双击即看的单文件离线版）
allure generate reports/allure-results -o reports/allure-report --clean
allure generate reports/allure-results -o reports/allure-single --clean --single-file

# 3. 把 pytest 原本的退出码原样还给容器/CI，绝不吞掉失败状态
exit "${PYTEST_EXIT_CODE}"
