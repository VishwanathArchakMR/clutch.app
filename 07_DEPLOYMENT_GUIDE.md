# CLUTCH - Production Deployment Guide

**Complete Deployment Instructions for CLUTCH Fitness System**

---

## Table of Contents

1. [Pre-Deployment Checklist](#pre-deployment-checklist)
2. [Environment Configuration](#environment-configuration)
3. [Frontend Deployment](#frontend-deployment)
4. [Backend Deployment](#backend-deployment)
5. [Database Deployment](#database-deployment)
6. [Domain & SSL Setup](#domain-and-ssl-setup)
7. [Post-Deployment Verification](#post-deployment-verification)
8. [Monitoring & Maintenance](#monitoring-and-maintenance)

---

## Pre-Deployment Checklist

### Code Quality
- [ ] All console.log statements removed from production code
- [ ] Error handling implemented for all async operations
- [ ] Input validation on all endpoints
- [ ] No hardcoded secrets or API keys
- [ ] No test data in production database
- [ ] Code linting passed (ESLint for JS)
- [ ] TypeScript compilation successful (if using TS)
- [ ] All imports resolved correctly

### Security
- [ ] HTTPS/SSL certificates obtained
- [ ] CORS configured for production domains only
- [ ] Rate limiting implemented
- [ ] Password hashing verified (bcryptjs)
- [ ] JWT secrets are strong (32+ characters)
- [ ] Database passwords are strong
- [ ] SQL injection prevention verified (parameterized queries)
- [ ] XSS prevention implemented (input sanitization)

### Performance
- [ ] Database indexes created
- [ ] API response times optimized
- [ ] Frontend build optimized (minified, code-split)
- [ ] Images optimized and compressed
- [ ] Caching strategy implemented
- [ ] Database connection pooling configured
- [ ] CDN configured for static assets (optional)

### Testing
- [ ] Unit tests passed
- [ ] Integration tests passed
- [ ] End-to-end tests passed
- [ ] Performance tests passed
- [ ] Security tests passed
- [ ] Cross-browser testing completed
- [ ] Mobile testing completed

### Documentation
- [ ] API documentation complete
- [ ] Database schema documented
- [ ] Deployment runbooks created
- [ ] Incident response procedures documented
- [ ] Team onboarding guide created

---

## Environment Configuration

### Environment Variables

**Create `.env` file in project root:**

```env
# Frontend (.env.local in frontend directory)
VITE_API_URL=https://api.clutchfitness.com/api
VITE_ENVIRONMENT=production

# Backend (.env in project root)
NODE_ENV=production
PORT=5000
LOG_LEVEL=info

# Database
DB_HOST=clutch-db.mysql.database.azure.com
DB_PORT=3306
DB_USER=admin_user
DB_PASSWORD=StrongPassword123!@#
DB_NAME=clutch_fitness

# JWT
JWT_SECRET=your-super-secret-jwt-key-min-32-characters-long
JWT_REFRESH_SECRET=your-super-secret-refresh-key-min-32-characters
JWT_EXPIRY=24h
JWT_REFRESH_EXPIRY=7d

# CORS
CORS_ORIGIN=https://clutchfitness.com

# Email (Optional - for notifications)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password

# Application
APP_NAME=CLUTCH Fitness
APP_URL=https://clutchfitness.com
```

### Environment Security

1. **Never commit `.env` files to version control**
2. **Use a secrets manager:**
   - AWS Secrets Manager
   - Azure Key Vault
   - HashiCorp Vault
   - GitHub Secrets (for CI/CD)

3. **Rotate secrets regularly (every 90 days)**

---

## Frontend Deployment

### Option 1: Vercel (Recommended)

**Step 1: Prepare for Deployment**
```bash
# In frontend directory
npm run build
npm run preview  # Test production build locally
```

**Step 2: Create Vercel Account**
- Go to https://vercel.com
- Sign up with GitHub account
- Install Vercel CLI: `npm install -g vercel`

**Step 3: Deploy to Vercel**
```bash
cd frontend
vercel --prod
```

**Step 4: Configure Environment Variables**
1. In Vercel dashboard, go to Settings → Environment Variables
2. Add production variables:
   ```
   VITE_API_URL=https://api.clutchfitness.com/api
   VITE_ENVIRONMENT=production
   ```

**Step 5: Configure Custom Domain**
1. In Vercel, go to Settings → Domains
2. Add your custom domain: `clutchfitness.com`
3. Update DNS records (Vercel provides instructions)
4. SSL certificate auto-generated

**Vercel Benefits:**
- Automatic HTTPS
- Global CDN
- Automatic deployments on git push
- Built-in analytics
- Easy rollbacks

### Option 2: Netlify

**Step 1: Prepare Build**
```bash
npm run build
```

**Step 2: Create netlify.toml**
```toml
[build]
command = "npm run build"
publish = "dist"

[build.environment]
NODE_VERSION = "18.0.0"

[[redirects]]
from = "/*"
to = "/index.html"
status = 200
```

**Step 3: Deploy to Netlify**
```bash
npm install -g netlify-cli
netlify deploy --prod
```

**Step 4: Configure Environment Variables**
- Site settings → Build & deploy → Environment
- Add `VITE_API_URL` and `VITE_ENVIRONMENT`

### Option 3: Self-Hosted (AWS S3 + CloudFront)

**Step 1: Build Frontend**
```bash
npm run build
```

**Step 2: Create S3 Bucket**
```bash
# Using AWS CLI
aws s3 mb s3://clutch-fitness-frontend --region us-east-1

# Enable static website hosting
aws s3 website s3://clutch-fitness-frontend --index-document index.html --error-document index.html
```

**Step 3: Upload Files**
```bash
# Upload build files
aws s3 sync dist/ s3://clutch-fitness-frontend --delete

# Set permissions (public read)
aws s3api put-bucket-policy --bucket clutch-fitness-frontend --policy file://bucket-policy.json
```

**Step 4: Setup CloudFront (CDN)**
```bash
# Create distribution pointing to S3
aws cloudfront create-distribution --distribution-config file://cf-config.json
```

**Step 5: Connect Domain**
- Update Route53 records to point to CloudFront
- Request SSL certificate from ACM
- Configure in CloudFront settings

---

## Backend Deployment

### Option 1: Render.com (Recommended for Beginners)

**Step 1: Prepare Repository**
- Push code to GitHub
- Ensure `package.json` has start script: `"start": "node server.js"`
- Create `.gitignore` to exclude `.env`

**Step 2: Create Render Account**
- Go to https://render.com
- Sign up with GitHub
- Authorize repository access

**Step 3: Create New Web Service**
1. Click "New +" → "Web Service"
2. Select repository
3. Configure:
   - Name: `clutch-api`
   - Environment: `Node`
   - Build Command: `npm install`
   - Start Command: `node server.js`
   - Region: Choose closest to users

**Step 4: Add Environment Variables**
1. In Service settings → Environment
2. Add all variables from `.env`:
   ```
   NODE_ENV=production
   DB_HOST=...
   DB_USER=...
   DB_PASSWORD=...
   JWT_SECRET=...
   CORS_ORIGIN=https://clutchfitness.com
   ```

**Step 5: Connect Domain**
- Go to Settings → Custom Domains
- Add `api.clutchfitness.com`
- Update DNS records

### Option 2: Railway.app

**Step 1: Create Account**
- Go to https://railway.app
- Login with GitHub

**Step 2: Create New Project**
```bash
npm install -g @railway/cli
railway login
railway init
```

**Step 3: Configure Service**
```bash
railway add --service nodejs
```

**Step 4: Set Environment Variables**
```bash
railway variables set NODE_ENV=production
railway variables set DB_HOST=...
railway variables set DB_USER=...
# ... add all variables
```

**Step 5: Deploy**
```bash
railway up
```

### Option 3: DigitalOcean App Platform

**Step 1: Create DigitalOcean Account**
- Go to https://www.digitalocean.com
- Create account and add payment method

**Step 2: Create App**
1. Click "Create" → "Apps"
2. Connect GitHub repository
3. Configure:
   - Name: `clutch-api`
   - Build Command: `npm install`
   - Run Command: `node server.js`
   - HTTP Port: `5000`

**Step 3: Add Environment Variables**
- In App settings → Environment
- Add production variables

**Step 4: Configure Domain**
- Go to App settings → Domains
- Add `api.clutchfitness.com`
- Update DNS

---

## Database Deployment

### Option 1: AWS RDS (Recommended for Production)

**Step 1: Create RDS Instance**
```bash
aws rds create-db-instance \
  --db-instance-identifier clutch-mysql \
  --db-instance-class db.t3.micro \
  --engine mysql \
  --master-username admin_user \
  --master-user-password "StrongPassword123!@#" \
  --allocated-storage 20 \
  --storage-type gp2 \
  --engine-version 8.0.35
```

**Step 2: Configure Security Groups**
```bash
# Allow MySQL port from backend only
aws ec2 authorize-security-group-ingress \
  --group-id sg-xxxx \
  --protocol tcp \
  --port 3306 \
  --source-security-group-id sg-backend
```

**Step 3: Create Database and User**
```sql
CREATE DATABASE clutch_fitness;
CREATE USER 'clutch_user'@'%' IDENTIFIED BY 'SecurePassword123!@#';
GRANT ALL PRIVILEGES ON clutch_fitness.* TO 'clutch_user'@'%';
FLUSH PRIVILEGES;
```

**Step 4: Import Schema**
```bash
mysql -h clutch-mysql.region.rds.amazonaws.com -u admin_user -p clutch_fitness < 01_database_schema.sql
mysql -h clutch-mysql.region.rds.amazonaws.com -u admin_user -p clutch_fitness < 02_DROP_AND_RECREATE.sql
mysql -h clutch-mysql.region.rds.amazonaws.com -u admin_user -p clutch_fitness < 04_ADVANCED_ANALYTICS.sql
```

**Step 5: Enable Backups**
- AWS RDS automatically enables daily backups
- Set retention to 30 days minimum
- Enable automated backups to S3

### Option 2: Azure Database for MySQL

**Step 1: Create MySQL Server**
```bash
az mysql server create \
  --resource-group myResourceGroup \
  --name clutch-mysql \
  --location eastus \
  --admin-user admin_user \
  --admin-password "StrongPassword123!@#" \
  --sku-name B_Gen5_2 \
  --storage-size 51200
```

**Step 2: Create Database**
```bash
az mysql db create \
  --resource-group myResourceGroup \
  --server-name clutch-mysql \
  --name clutch_fitness
```

**Step 3: Configure Firewall**
```bash
az mysql server firewall-rule create \
  --resource-group myResourceGroup \
  --server-name clutch-mysql \
  --name AllowBackend \
  --start-ip-address 52.170.0.0 \
  --end-ip-address 52.170.255.255
```

**Step 4: Import Schema**
```bash
mysql -h clutch-mysql.mysql.database.azure.com -u admin_user@clutch-mysql -p clutch_fitness < 01_database_schema.sql
```

### Option 3: Google Cloud SQL

**Step 1: Create Instance**
```bash
gcloud sql instances create clutch-mysql \
  --database-version=MYSQL_8_0 \
  --region=us-central1 \
  --tier=db-f1-micro
```

**Step 2: Create Database**
```bash
gcloud sql databases create clutch_fitness --instance=clutch-mysql
```

**Step 3: Create User**
```bash
gcloud sql users create clutch_user \
  --instance=clutch-mysql \
  --password=SecurePassword123!@#
```

**Step 4: Import Data**
```bash
gcloud sql import sql clutch-mysql gs://my-bucket/01_database_schema.sql --database=clutch_fitness
```

### Option 4: Self-Hosted (Linode/Vultr)

**Step 1: Provision Server**
- Create Ubuntu 22.04 LTS server (2GB RAM minimum)
- SSH into server
- Update system:
```bash
sudo apt update && sudo apt upgrade -y
```

**Step 2: Install MySQL**
```bash
sudo apt install mysql-server mysql-client -y
sudo mysql_secure_installation
```

**Step 3: Create Database and User**
```sql
CREATE DATABASE clutch_fitness;
CREATE USER 'clutch_user'@'%' IDENTIFIED BY 'SecurePassword123!@#';
GRANT ALL PRIVILEGES ON clutch_fitness.* TO 'clutch_user'@'%';
FLUSH PRIVILEGES;
```

**Step 4: Configure for Remote Access**
```bash
sudo sed -i 's/^bind-address.*/bind-address = 0.0.0.0/' /etc/mysql/mysql.conf.d/mysqld.cnf
sudo systemctl restart mysql
```

**Step 5: Setup Firewall**
```bash
sudo ufw allow from api_server_ip to any port 3306
```

**Step 6: Import Schema**
```bash
mysql -u clutch_user -p clutch_fitness < 01_database_schema.sql
```

**Step 7: Setup Backups**
```bash
# Create backup script
cat > /home/user/backup-db.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/backups/mysql"
DATE=$(date +%Y%m%d_%H%M%S)
mysqldump -u clutch_user -p"$DB_PASSWORD" clutch_fitness > "$BACKUP_DIR/clutch_$DATE.sql"
# Keep only last 30 days
find $BACKUP_DIR -type f -mtime +30 -delete
EOF

chmod +x /home/user/backup-db.sh

# Add to crontab for daily backups at 2 AM
crontab -e
# 0 2 * * * /home/user/backup-db.sh
```

---

## Domain and SSL Setup

### Domain Configuration

**Step 1: Choose Domain Registrar**
- GoDaddy, Namecheap, Route53, etc.
- Register: `clutchfitness.com`

**Step 2: Create DNS Records**

For Vercel/Netlify frontend:
```
CNAME  www              clutch-fitness-frontend.vercel.app
CNAME  @                clutch-fitness-frontend.vercel.app
```

For custom backend:
```
CNAME  api              api.render.app
```

Or for self-hosted:
```
A      api              123.45.67.89
```

**Step 3: Email Setup (Optional)**
```
MX  10  mail.clutchfitness.com
```

### SSL/TLS Configuration

**Automatic (Recommended):**
- Vercel: Automatic
- Netlify: Automatic
- Render: Automatic
- Railway: Automatic

**Manual (Self-Hosted):**

Using Let's Encrypt with Certbot:
```bash
sudo apt install certbot python3-certbot-nginx -y

# Get certificate
sudo certbot certonly --standalone \
  -d clutchfitness.com \
  -d www.clutchfitness.com \
  -d api.clutchfitness.com

# Auto-renewal
sudo systemctl enable certbot.timer
sudo systemctl start certbot.timer
```

---

## Post-Deployment Verification

### Health Checks

**Frontend:**
```bash
curl https://clutchfitness.com
# Should return HTML with status 200

curl https://clutchfitness.com/api  
# Should fail gracefully (frontend can't serve /api)
```

**Backend:**
```bash
curl https://api.clutchfitness.com/health
# Should return: {"status": "ok"}

curl https://api.clutchfitness.com/api/auth/login \
  -X POST \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"SecurePass123"}'
# Should return authentication response
```

**Database:**
```bash
# From backend server
mysql -h clutch-mysql.example.com -u clutch_user -p -e "SELECT COUNT(*) FROM users;"
# Should return row count
```

### Performance Verification

**Frontend Lighthouse Score:**
```bash
# Install
npm install -g lighthouse

# Test
lighthouse https://clutchfitness.com

# Expected: >90 on Performance, Accessibility, Best Practices, SEO
```

**API Response Times:**
```bash
# Test 100 requests
for i in {1..100}; do
  curl -w "%{time_total}\n" -o /dev/null -s https://api.clutchfitness.com/api/workouts
done

# Expected: <500ms average for simple queries
```

**Database Query Performance:**
```sql
-- Check slow query log
SHOW VARIABLES LIKE 'slow_query_log';
SELECT * FROM mysql.slow_log;

-- Expected: All queries <1s for analytics queries
```

### Security Verification

**SSL/TLS:**
```bash
# Check certificate
openssl s_client -connect api.clutchfitness.com:443 -servername api.clutchfitness.com

# Expected: Verified OK
```

**CORS Configuration:**
```bash
curl -H "Origin: https://malicious.com" \
  -H "Access-Control-Request-Method: GET" \
  https://api.clutchfitness.com/api/users/profile

# Expected: No Access-Control-Allow-Origin header for malicious origin
```

**Authentication:**
```bash
# Test invalid token
curl -H "Authorization: Bearer invalid" \
  https://api.clutchfitness.com/api/users/profile

# Expected: 401 Unauthorized
```

---

## Monitoring and Maintenance

### Application Monitoring

**Recommended Tools:**
- **Error Tracking:** Sentry, Rollbar
- **Performance:** New Relic, Datadog
- **Uptime:** UptimeRobot, Pingdom
- **Logging:** ELK Stack, Splunk, Papertrail

### Setup Sentry (Error Tracking)

**Step 1: Create Account**
- Go to https://sentry.io
- Create project for Node.js

**Step 2: Install SDK**
```bash
npm install @sentry/node @sentry/tracing
```

**Step 3: Configure in Backend**
```javascript
// server.js
import * as Sentry from "@sentry/node";

Sentry.init({
  dsn: process.env.SENTRY_DSN,
  environment: process.env.NODE_ENV,
  tracesSampleRate: 1.0,
});

app.use(Sentry.Handlers.requestHandler());
app.use(Sentry.Handlers.errorHandler());
```

### Database Maintenance

**Daily Tasks:**
```sql
-- Check replication status (if using master-slave)
SHOW MASTER STATUS;
SHOW SLAVE STATUS;

-- Check for long-running queries
SELECT * FROM INFORMATION_SCHEMA.PROCESSLIST WHERE TIME > 300;

-- Check table sizes
SELECT table_name, ROUND(((data_length + index_length) / 1024 / 1024), 2) AS size_mb
FROM information_schema.TABLES
WHERE table_schema = 'clutch_fitness'
ORDER BY size_mb DESC;
```

**Weekly Tasks:**
```sql
-- Optimize tables
OPTIMIZE TABLE users;
OPTIMIZE TABLE workout_history;
OPTIMIZE TABLE progress;

-- Check index statistics
ANALYZE TABLE users;
ANALYZE TABLE workouts;

-- Review slow query log
SHOW VARIABLES LIKE 'slow_query_log_file';
```

**Monthly Tasks:**
```sql
-- Backup database (already automated)
-- Review and update statistics
-- Analyze slow query log patterns
-- Test disaster recovery procedures
-- Security audit of user permissions
```

### Monitoring Dashboard

Create a monitoring checklist:

| Component | Tool | Alert Threshold | Check Frequency |
|-----------|------|-----------------|-----------------|
| Frontend Uptime | UptimeRobot | 99.5% | Every 5 min |
| Backend Response Time | New Relic | >1000ms | Every 1 min |
| Error Rate | Sentry | >1% | Every 5 min |
| Database CPU | AWS CloudWatch | >80% | Every 1 min |
| Database Memory | AWS CloudWatch | >85% | Every 1 min |
| Disk Space | Custom | >80% | Every hour |
| SSL Certificate | Custom | <30 days to expiry | Daily |

### Incident Response

**When service is down:**

1. Check status page
2. Check monitoring alerts
3. Check logs:
   ```bash
   # Frontend errors
   tail -f /var/log/nginx/error.log
   
   # Backend errors
   pm2 logs clutch-api
   
   # Database errors
   tail -f /var/log/mysql/error.log
   ```

4. Implement fix
5. Test thoroughly
6. Document incident
7. Post-mortem analysis

---

## Deployment Checklist

- [ ] All code committed and pushed
- [ ] All environment variables configured
- [ ] Database backups created
- [ ] SSL certificates valid
- [ ] Monitoring enabled
- [ ] Health checks passing
- [ ] Performance benchmarks met
- [ ] Security tests passed
- [ ] Team notified of deployment
- [ ] Rollback plan documented

---

**Last Updated:** May 2024
**Status:** Complete
**Version:** 1.0.0
