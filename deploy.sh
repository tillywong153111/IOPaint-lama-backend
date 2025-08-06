#!/bin/bash

# IOPaint Web服务部署脚本
# 适用于Ubuntu/CentOS服务器

echo "开始部署IOPaint Web服务..."

# 更新系统
sudo apt update && sudo apt upgrade -y

# 安装Python 3.8+
sudo apt install python3 python3-pip python3-venv -y

# 安装Node.js (用于前端构建)
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install nodejs -y

# 安装CUDA (如果有GPU)
# sudo apt install nvidia-cuda-toolkit -y

# 创建项目目录
mkdir -p /opt/iopaint
cd /opt/iopaint

# 克隆项目 (如果从Git部署)
# git clone https://github.com/Sanster/IOPaint.git .

# 或者直接复制项目文件到服务器

# 创建虚拟环境
python3 -m venv venv
source venv/bin/activate

# 安装Python依赖
pip install -r requirements.txt

# 构建前端
cd web_app
npm install
npm run build
cd ..

# 复制前端文件到后端
cp -r web_app/dist iopaint/web_app/

# 创建服务配置文件
sudo tee /etc/systemd/system/iopaint.service > /dev/null <<EOF
[Unit]
Description=IOPaint Web Service
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/opt/iopaint
Environment=PATH=/opt/iopaint/venv/bin
ExecStart=/opt/iopaint/venv/bin/python main.py start --model lama --host 0.0.0.0 --port 80
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# 启动服务
sudo systemctl daemon-reload
sudo systemctl enable iopaint
sudo systemctl start iopaint

echo "部署完成！"
echo "服务地址: http://your-server-ip"
echo "查看服务状态: sudo systemctl status iopaint"
echo "查看日志: sudo journalctl -u iopaint -f" 