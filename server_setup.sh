#!/bin/bash

# IOPaint 云服务器部署脚本
# 请在Ubuntu/CentOS服务器上以root权限运行

set -e

echo "🚀 开始部署IOPaint Web服务..."
echo "=============================================="

# 检查是否为root用户
if [ "$EUID" -ne 0 ]; then
    echo "❌ 请使用root权限运行此脚本"
    exit 1
fi

# 检测操作系统
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$NAME
    VER=$VERSION_ID
else
    echo "❌ 无法检测操作系统版本"
    exit 1
fi

echo "✅ 检测到操作系统: $OS $VER"

# 更新系统包
echo "📦 更新系统包..."
if [[ $OS == *"Ubuntu"* ]]; then
    apt update && apt upgrade -y
    apt install -y curl wget git build-essential python3 python3-pip python3-venv nginx
elif [[ $OS == *"CentOS"* ]]; then
    yum update -y
    yum install -y curl wget git gcc gcc-c++ make python3 python3-pip python3-venv nginx
fi

# 安装Node.js 18
echo "📦 安装Node.js 18..."
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
if [[ $OS == *"Ubuntu"* ]]; then
    apt install -y nodejs
elif [[ $OS == *"CentOS"* ]]; then
    yum install -y nodejs
fi

# 检查安装结果
echo "🔍 检查环境..."
python3 --version
node --version
npm --version

# 创建应用目录
echo "📁 创建应用目录..."
mkdir -p /opt/iopaint
cd /opt/iopaint

# 如果当前目录有IOPaint项目文件，则复制
if [ -d "$(pwd)/IOPaint" ]; then
    echo "📁 发现IOPaint项目，开始复制..."
    cp -r IOPaint/* /opt/iopaint/
fi

# 创建Python虚拟环境
echo "🐍 创建Python虚拟环境..."
python3 -m venv venv
source venv/bin/activate

# 升级pip
pip install --upgrade pip

# 安装Python依赖
echo "📦 安装Python依赖..."
if [ -f requirements.txt ]; then
    pip install -r requirements.txt
else
    echo "❌ 找不到requirements.txt文件"
    exit 1
fi

# 构建前端
echo "🎨 构建前端..."
if [ -d "web_app" ]; then
    cd web_app
    npm install
    npm run build
    cd ..
    
    # 复制前端文件到后端
    echo "📁 复制前端文件..."
    mkdir -p iopaint/web_app
    cp -r web_app/dist/* iopaint/web_app/
else
    echo "❌ 找不到web_app目录"
    exit 1
fi

# 创建系统服务
echo "⚙️ 创建系统服务..."
cat > /etc/systemd/system/iopaint.service << EOF
[Unit]
Description=IOPaint Web Service
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/iopaint
Environment=PATH=/opt/iopaint/venv/bin
ExecStart=/opt/iopaint/venv/bin/python main.py start --model lama --host 0.0.0.0 --port 8080
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# 启动服务
echo "🚀 启动IOPaint服务..."
systemctl daemon-reload
systemctl enable iopaint
systemctl start iopaint

# 检查服务状态
sleep 5
if systemctl is-active --quiet iopaint; then
    echo "✅ IOPaint服务启动成功！"
else
    echo "❌ IOPaint服务启动失败，查看日志："
    journalctl -u iopaint --no-pager -l
    exit 1
fi

# 配置防火墙
echo "🔧 配置防火墙..."
if command -v ufw &> /dev/null; then
    ufw allow 8080/tcp
    ufw allow 80/tcp
    ufw allow 443/tcp
elif command -v firewall-cmd &> /dev/null; then
    firewall-cmd --permanent --add-port=8080/tcp
    firewall-cmd --permanent --add-port=80/tcp
    firewall-cmd --permanent --add-port=443/tcp
    firewall-cmd --reload
fi

echo "=============================================="
echo "🎉 部署完成！"
echo ""
echo "📍 服务信息："
echo "   - 服务地址: http://$(curl -s ifconfig.me):8080"
echo "   - 本地地址: http://localhost:8080"
echo ""
echo "🔧 管理命令："
echo "   - 查看状态: systemctl status iopaint"
echo "   - 停止服务: systemctl stop iopaint"
echo "   - 启动服务: systemctl start iopaint"
echo "   - 重启服务: systemctl restart iopaint"
echo "   - 查看日志: journalctl -u iopaint -f"
echo ""
echo "⚠️  注意事项："
echo "   - 请确保服务器安全组开放了8080端口"
echo "   - 建议配置域名和SSL证书"
echo "   - 定期备份模型文件和用户数据"
echo "==============================================" 