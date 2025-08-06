FROM python:3.10-slim

# 设置工作目录
WORKDIR /app

# 安装系统依赖
RUN apt-get update && apt-get install -y \
    curl \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# 安装Node.js
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - \
    && apt-get install -y nodejs

# 复制项目文件
COPY . .

# 构建前端
RUN cd web_app && npm install && npm run build && cd .. \
    && cp -r web_app/dist iopaint/web_app/

# 安装Python依赖
RUN pip install --no-cache-dir -r requirements.txt

# 暴露端口
EXPOSE 8080

# 启动命令
CMD ["python", "main.py", "start", "--model", "lama", "--host", "0.0.0.0", "--port", "8080"] 