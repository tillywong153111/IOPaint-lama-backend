@echo off
echo 正在安装IOPaint Web服务...

REM 检查Python是否安装
python --version >nul 2>&1
if errorlevel 1 (
    echo 错误: 请先安装Python 3.8+
    pause
    exit /b 1
)

REM 检查Node.js是否安装
node --version >nul 2>&1
if errorlevel 1 (
    echo 错误: 请先安装Node.js
    pause
    exit /b 1
)

REM 创建虚拟环境
echo 创建Python虚拟环境...
python -m venv venv
call venv\Scripts\activate.bat

REM 安装依赖
echo 安装Python依赖...
pip install -r requirements.txt

REM 构建前端
echo 构建前端...
cd web_app
npm install
npm run build
cd ..

REM 复制前端文件
echo 复制前端文件...
xcopy /E /I /Y web_app\dist iopaint\web_app\

echo 安装完成！
echo 启动服务: python main.py start --model lama --host 0.0.0.0 --port 8080
pause 