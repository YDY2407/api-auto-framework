FROM python:3.11-slim

ARG ALLURE_VERSION=2.30.0

WORKDIR /app

ENV TZ=Asia/Shanghai PYTHONUNBUFFERED=1

# 1. 将 Debian 源换为国内清华源，安装最小 Java + Allure CLI，并在同一层清理缓存
RUN sed -i 's/deb.debian.org/mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list.d/debian.sources \
    && apt-get update && apt-get install -y --no-install-recommends \
        default-jre-headless curl unzip \
    && curl -fsSL "https://repo.maven.apache.org/maven2/io/qameta/allure/allure-commandline/${ALLURE_VERSION}/allure-commandline-${ALLURE_VERSION}.zip" -o /tmp/allure.zip \
    && unzip -q /tmp/allure.zip -d /opt \
    && ln -s "/opt/allure-${ALLURE_VERSION}/bin/allure" /usr/local/bin/allure \
    && rm -f /tmp/allure.zip \
    && rm -rf /var/lib/apt/lists/*

# 2. 先拷贝依赖清单并用清华 pip 源安装（最大化命中缓存）
COPY requirements.txt .
RUN pip install --no-cache-dir -i https://pypi.tuna.tsinghua.edu.cn/simple -r requirements.txt

# 3. 拷贝项目代码并给入口脚本加可执行权限
COPY . .
RUN chmod +x /app/docker-entrypoint.sh

ENTRYPOINT ["/app/docker-entrypoint.sh"]
CMD []
