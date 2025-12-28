# Deployment Guide

## Overview

This guide covers deploying the YouTube Downloader application to production. There are multiple approaches available depending on your infrastructure.

## Prerequisites

- Docker and Docker Compose installed
- Domain name (for HTTPS)
- Server with at least 2GB RAM and 10GB disk space
- Linux-based server (Ubuntu 20.04+ recommended)

## Option 1: Docker Compose (Recommended for Quick Deployment)

### 1. Clone and Setup

```bash
# Clone or transfer project to server
git clone <your-repo> youtube-downloader
cd youtube-downloader

# Create production environment files
cat > .env.prod << EOF
PORT=4000
MIX_ENV=prod
DOWNLOAD_DIR=/var/downloads
MAX_CONCURRENT_DOWNLOADS=10
FILE_RETENTION_SECONDS=1800
FRONTEND_URL=https://yourdomain.com
YTDLP_COMMAND=yt-dlp
FFMPEG_COMMAND=ffmpeg
LOG_LEVEL=warn
EOF

# Create downloads directory with proper permissions
sudo mkdir -p /var/downloads
sudo chown 1000:1000 /var/downloads
sudo chmod 755 /var/downloads
```

### 2. Build and Deploy

```bash
# Build images
docker-compose build

# Start services
docker-compose up -d

# View logs
docker-compose logs -f api

# Check status
docker-compose ps
```

### 3. Update Frontend Configuration

In `frontend/.env.production`, update:

```env
REACT_APP_API_URL=https://yourdomain.com/api
```

### 4. SSL/HTTPS Setup with Nginx Reverse Proxy

Create `nginx-proxy.conf`:

```nginx
server {
    listen 80;
    server_name yourdomain.com;

    # Redirect HTTP to HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name yourdomain.com;

    # SSL certificates (use Let's Encrypt)
    ssl_certificate /etc/letsencrypt/live/yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/yourdomain.com/privkey.pem;

    # SSL configuration
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;

    location / {
        proxy_pass http://localhost:80;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### 5. Setup SSL Certificate (Let's Encrypt)

```bash
# Install certbot
sudo apt-get install certbot python3-certbot-nginx

# Get certificate
sudo certbot certonly --standalone -d yourdomain.com

# Setup auto-renewal
sudo certbot renew --dry-run
```

## Option 2: Manual Deployment on Linux

### 1. Install Dependencies

```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install -y \
    elixir \
    erlang \
    nodejs \
    npm \
    git \
    yt-dlp \
    ffmpeg \
    nginx \
    supervisor

# Verify installations
elixir --version
node --version
yt-dlp --version
ffmpeg -version
```

### 2. Clone and Setup Application

```bash
# Create application user
sudo useradd -m -s /bin/bash downloader

# Clone repository
git clone <your-repo> /opt/youtube-downloader
cd /opt/youtube-downloader

# Fix permissions
sudo chown -R downloader:downloader /opt/youtube-downloader

# Create downloads directory
sudo mkdir -p /var/downloads
sudo chown downloader:downloader /var/downloads
```

### 3. Build Backend

```bash
# Switch to app directory
cd /opt/youtube-downloader

# Create production environment
cat > .env << EOF
PORT=4000
MIX_ENV=prod
DOWNLOAD_DIR=/var/downloads
MAX_CONCURRENT_DOWNLOADS=10
FILE_RETENTION_SECONDS=1800
FRONTEND_URL=https://yourdomain.com
YTDLP_COMMAND=yt-dlp
FFMPEG_COMMAND=ffmpeg
LOG_LEVEL=warn
EOF

# Install and build
mix deps.get
MIX_ENV=prod mix compile
MIX_ENV=prod mix release
```

### 4. Build Frontend

```bash
cd frontend

# Update .env.production
echo "REACT_APP_API_URL=https://yourdomain.com/api" > .env.production

# Install and build
npm install
npm run build

# Copy build to nginx
sudo cp -r build /var/www/youtube-downloader-web
sudo chown -R www-data:www-data /var/www/youtube-downloader-web
```

### 5. Setup Supervisor for Backend Service

Create `/etc/supervisor/conf.d/youtube-downloader.conf`:

```ini
[program:youtube-downloader]
process_name=%(program_name)s
command=/opt/youtube-downloader/_build/prod/rel/ydownload/bin/ydownload start
autostart=true
autorestart=true
stderr_logfile=/var/log/youtube-downloader.err.log
stdout_logfile=/var/log/youtube-downloader.out.log
user=downloader
environment=HOME=/home/downloader
```

Start the service:

```bash
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl start youtube-downloader

# Check status
sudo supervisorctl status youtube-downloader
```

### 6. Configure Nginx

Create `/etc/nginx/sites-available/youtube-downloader`:

```nginx
upstream youtube_api {
    server localhost:4000;
}

server {
    listen 80;
    server_name yourdomain.com;

    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name yourdomain.com;

    ssl_certificate /etc/letsencrypt/live/yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/yourdomain.com/privkey.pem;

    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;

    # Root for frontend
    root /var/www/youtube-downloader-web;

    # Frontend - React Router
    location / {
        try_files $uri $uri/ /index.html;
        expires -1;
    }

    # Static assets
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # API proxy
    location /api {
        proxy_pass http://youtube_api;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        # Timeouts for large file downloads
        proxy_connect_timeout 10m;
        proxy_send_timeout 10m;
        proxy_read_timeout 10m;
    }
}
```

Enable the site:

```bash
sudo ln -s /etc/nginx/sites-available/youtube-downloader \
           /etc/nginx/sites-enabled/

sudo nginx -t
sudo systemctl restart nginx
```

## Option 3: Kubernetes Deployment

### 1. Build Docker Images

```bash
# Backend
docker build -t youtube-downloader-api:latest .

# Frontend
docker build -f frontend/Dockerfile -t youtube-downloader-web:latest .

# Push to registry (e.g., Docker Hub)
docker push yourusername/youtube-downloader-api:latest
docker push yourusername/youtube-downloader-web:latest
```

### 2. Create Kubernetes Manifests

Create `k8s/deployment.yaml`:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: youtube-downloader-api
  labels:
    app: youtube-downloader
spec:
  replicas: 2
  selector:
    matchLabels:
      app: youtube-downloader
      component: api
  template:
    metadata:
      labels:
        app: youtube-downloader
        component: api
    spec:
      containers:
        - name: api
          image: yourusername/youtube-downloader-api:latest
          ports:
            - containerPort: 4000
          env:
            - name: MIX_ENV
              value: "prod"
            - name: PORT
              value: "4000"
            - name: DOWNLOAD_DIR
              value: "/downloads"
          resources:
            requests:
              memory: "512Mi"
              cpu: "250m"
            limits:
              memory: "1Gi"
              cpu: "500m"
          volumeMounts:
            - name: downloads
              mountPath: /downloads
      volumes:
        - name: downloads
          emptyDir: {}
---
apiVersion: v1
kind: Service
metadata:
  name: youtube-downloader-api
spec:
  selector:
    app: youtube-downloader
    component: api
  ports:
    - port: 4000
      targetPort: 4000
  type: ClusterIP
```

### 3. Deploy to Kubernetes

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml

# Check deployment
kubectl get deployments
kubectl get pods
```

## Monitoring and Maintenance

### Logging

```bash
# View application logs
docker-compose logs -f api

# Or with supervisor
tail -f /var/log/youtube-downloader.out.log
tail -f /var/log/youtube-downloader.err.log
```

### Backup

```bash
# Backup downloaded files
tar -czf downloads-backup-$(date +%Y%m%d).tar.gz /var/downloads

# Backup configuration
tar -czf config-backup-$(date +%Y%m%d).tar.gz \
    /opt/youtube-downloader/.env \
    /etc/nginx/sites-available/youtube-downloader
```

### Monitoring

```bash
# Check disk usage
du -sh /var/downloads

# Monitor processes
ps aux | grep downloader

# Check logs for errors
grep -i error /var/log/youtube-downloader.err.log
```

### Update Application

```bash
# Pull latest changes
cd /opt/youtube-downloader
git pull origin main

# Rebuild
MIX_ENV=prod mix deps.get
MIX_ENV=prod mix compile
MIX_ENV=prod mix release

# Restart service
sudo supervisorctl restart youtube-downloader
```

## Troubleshooting

### Port Already in Use

```bash
# Kill process using port 4000
sudo lsof -i :4000
sudo kill -9 <PID>
```

### Out of Disk Space

```bash
# Clean old downloads
find /var/downloads -type f -mtime +7 -delete

# Check disk usage
du -sh /var/downloads/*
```

### High Memory Usage

```bash
# Reduce concurrent downloads
# Edit .env: MAX_CONCURRENT_DOWNLOADS=3

# Reduce file retention
# Edit .env: FILE_RETENTION_SECONDS=900
```

### SSL Certificate Issues

```bash
# Renew certificate
sudo certbot renew --force-renewal

# Check certificate expiration
sudo certbot certificates
```

## Security Checklist

- [ ] Enable HTTPS with valid SSL certificate
- [ ] Configure firewall (allow only ports 22, 80, 443)
- [ ] Set strong file permissions on download directory
- [ ] Regularly update system packages
- [ ] Configure rate limiting appropriately
- [ ] Monitor disk space usage
- [ ] Backup configuration and important files
- [ ] Use strong environment variable secrets
- [ ] Enable security headers in Nginx
- [ ] Monitor application logs for errors

## Performance Optimization

### For High Traffic:

1. **Increase Concurrent Downloads**

   ```bash
   MAX_CONCURRENT_DOWNLOADS=20
   ```

2. **Increase File Retention**

   ```bash
   FILE_RETENTION_SECONDS=7200  # 2 hours
   ```

3. **Add Caching**

   - Configure Nginx caching for static assets
   - Use CDN for frontend assets

4. **Scale Backend**

   - Run multiple instances behind load balancer
   - Use Kubernetes for automatic scaling

5. **Database (Future)**
   - Add PostgreSQL for persistent data
   - Cache frequently accessed videos

## Support

For deployment issues, check:

1. Application logs
2. System logs: `journalctl -xe`
3. Nginx logs: `/var/log/nginx/error.log`
4. Supervisor logs: `/var/log/supervisor/`
