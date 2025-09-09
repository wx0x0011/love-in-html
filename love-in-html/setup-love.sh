#!/bin/bash
set -e

# 参数(按需修改) 
SITE_DIR="/usr/share/nginx/html/love"     # 你的网页目录
CRT_SRC="/root/certificate.crt"           # 现有证书路径（公钥）
KEY_SRC="/root/private.key"               # 现有证书路径（私钥）
CRT_DST="/etc/pki/nginx/server.crt"
KEY_DST="/etc/pki/nginx/private/server.key"
CONF="/etc/nginx/conf.d/love-8443.conf"   
HTTPS_PORT=8443                           # HTTPS 端口（自定义）
PROJECT_SRC="/tmp/love-confession-web"     # 上传的项目源码目录

# 安装 Nginx 
echo "[1/6] 安装 Nginx..."
sudo dnf install -y epel-release nginx
sudo systemctl enable --now nginx

# 准备站点目录 
echo "[2/6] 创建站点目录: $SITE_DIR"
sudo mkdir -p "$SITE_DIR"

# 复制整个项目文件结构
echo "[3/6] 部署项目文件..."
if [ -d "$PROJECT_SRC/src" ]; then
    # 复制项目的 src 目录内容到站点目录
    sudo cp -r "$PROJECT_SRC/src/"* "$SITE_DIR/"
    echo "已复制项目文件结构"
else
    # 兼容旧的单文件方式
    if [ -f /tmp/index.html ]; then
        sudo mv /tmp/index.html "$SITE_DIR/"
        echo "已复制 index.html"
    fi
    if [ -f /tmp/music.mp3 ]; then
        sudo mkdir -p "$SITE_DIR/assets/audio"
        sudo mv /tmp/music.mp3 "$SITE_DIR/assets/audio/"
        echo "已复制音乐文件"
    fi
fi

# 创建必要的目录结构（如果不存在）
sudo mkdir -p "$SITE_DIR/assets/audio"
sudo mkdir -p "$SITE_DIR/assets/images"

# 设置权限
sudo chown -R nginx:nginx "$SITE_DIR"
sudo chmod -R 755 "$SITE_DIR"

# 安装证书 (无证书则不需要配置,证书用于https)
echo "[4/6] 配置 SSL 证书..."
if [ -f "$CRT_SRC" ] && [ -f "$KEY_SRC" ]; then
    sudo mkdir -p /etc/pki/nginx/private
    sudo cp "$CRT_SRC" "$CRT_DST"
    sudo cp "$KEY_SRC" "$KEY_DST"
    sudo chown root:root "$CRT_DST" "$KEY_DST"
    sudo chmod 644 "$CRT_DST"
    sudo chmod 600 "$KEY_DST"
    sudo restorecon -Rv /etc/pki/nginx
    echo "SSL 证书配置完成"
else
    echo "警告: 未找到 SSL 证书文件，将使用 HTTP"
    HTTPS_PORT=8080
fi

# 写 Nginx 配置
echo "[5/6] 写入 Nginx 配置..."
if [ -f "$CRT_DST" ] && [ -f "$KEY_DST" ]; then
    # HTTPS 配置
    sudo tee "$CONF" >/dev/null <<NGINX
server {
    listen ${HTTPS_PORT} ssl;
    server_name _;

    ssl_certificate     ${CRT_DST};
    ssl_certificate_key ${KEY_DST};
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;

    root  ${SITE_DIR};
    index index.html;

    # 静态资源缓存
    location ~* \.(css|js|jpg|jpeg|png|gif|ico|svg|mp3|mp4)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # 主页面
    location / {
        try_files \$uri \$uri/ =404;
        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-Content-Type-Options "nosniff" always;
    }

    # 安全头
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
}
NGINX
else
    # HTTP 配置（备用）
    sudo tee "$CONF" >/dev/null <<NGINX
server {
    listen ${HTTPS_PORT};
    server_name _;

    root  ${SITE_DIR};
    index index.html;

    # 静态资源缓存
    location ~* \.(css|js|jpg|jpeg|png|gif|ico|svg|mp3|mp4)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # 主页面
    location / {
        try_files \$uri \$uri/ =404;
        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-Content-Type-Options "nosniff" always;
    }
}
NGINX
fi

sudo nginx -t
sudo systemctl reload nginx

# 防火墙放行端口
echo "[6/6] 放行端口 $HTTPS_PORT..."
sudo firewall-cmd --permanent --add-port=${HTTPS_PORT}/tcp
sudo firewall-cmd --reload

# 显示部署结果
echo ""
echo "🎉 部署完成!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ -f "$CRT_DST" ] && [ -f "$KEY_DST" ]; then
    echo "🔗 访问地址: https://你的IP:${HTTPS_PORT}/"
    echo "🔒 SSL: 已启用"
else
    echo "🔗 访问地址: http://你的IP:${HTTPS_PORT}/"
    echo "⚠️  SSL: 未启用 (HTTP)"
fi
echo "📁 网页目录: $SITE_DIR"
echo "📋 配置文件: $CONF"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📦 项目文件结构:"
ls -la "$SITE_DIR"
echo ""
echo "💡 使用提示:"
echo "   - 上传项目时请打包整个 love-confession-web 目录到 /tmp/"
echo "   - 音乐文件放在 assets/audio/music.mp3"
echo "   - 可通过修改 CONFIG 对象自定义内容"