#!/bin/bash
mkdir -p /opt/web                               # 웹 파일 폴더
echo "OK from $(hostname)" > /opt/web/index.html  # 어느 서버인지 표시
cat > /etc/systemd/system/web.service << 'UNIT'
[Unit]
Description=demo web
After=network.target
[Service]
ExecStart=/usr/bin/python3 -m http.server 8080 --directory /opt/web
Restart=always
User=nobody
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload                         # 새 서비스 파일 읽기
systemctl enable --now web                      # 부팅 시 자동 시작 + 지금 시작
