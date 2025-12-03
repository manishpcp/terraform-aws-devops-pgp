#!/bin/bash
set -e

echo "Creating/refreshing systemd unit for aws-devops-pgp..."

cat << 'EOF' > /etc/systemd/system/aws-devops-pgp.service
[Unit]
Description=AWS DevOps PGP Flask App
After=network.target

[Service]
User=root
WorkingDirectory=/opt/aws-devops-pgp
ExecStart=/usr/bin/python3 app.py
Restart=always
Environment=FLASK_ENV=production

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable aws-devops-pgp
systemctl restart aws-devops-pgp
