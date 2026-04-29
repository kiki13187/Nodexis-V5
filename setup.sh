#!/bin/bash

# Visual Bot Panel Setup Script
# Version 1.1.0 (Cloudflare Optimized)

# Configuration
APP_NAME="nodexis"
APP_DIR="/opt/nodexis"
PORT=2083 # Port compatible Cloudflare (HTTPS)

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Banner
clear
echo -e "${PURPLE}"
echo "  _   _           _             _      "
echo " | \ | |         | |           (_)     "
echo " |  \| | ___   __| | _____  ___ _ ___  "
echo " | . \` |/ _ \ / _\` |/ _ \ \/ / / __| "
echo " | |\  | (_) | (_| |  __/>  <| \__ \ "
echo " |_| \_|\___/ \__,_|\___/_/\_\_|___/ "
echo -e "${NC}"
echo -e "${CYAN} >>> Nodexis Professional Installation System <<< ${NC}"
echo -e "${YELLOW} >>> Cloudflare Optimized (Port $PORT) <<< ${NC}"
echo ""

# Functions
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check root
if [ "$EUID" -ne 0 ]; then
  print_error "S'il vous plaît, lancez ce script en tant que root ou avec sudo."
  exit 1
fi

# Step 1: Dependencies
print_status "Mise à jour des paquets et installation des dépendances..."
apt-get update -y > /dev/null
apt-get install -y curl build-essential python3 python3-pip python3-venv git ufw > /dev/null

# Step 2: Node.js (v20)
if ! command -v node &> /dev/null; then
    print_status "Installation de Node.js v20..."
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash - > /dev/null
    apt-get install -y nodejs > /dev/null
fi

# Step 3: PM2
if ! command -v pm2 &> /dev/null; then
    print_status "Installation de PM2..."
    npm install -g pm2 > /dev/null
fi

# Step 4: Firewall Setup
print_status "Configuration du Pare-feu (Port $PORT)..."
ufw allow $PORT/tcp > /dev/null
ufw --force enable > /dev/null

# Step 5: App Setup
print_status "Configuration de l'application..."
mkdir -p $APP_DIR
cp -r . $APP_DIR/
cd $APP_DIR

# Install npm packages
print_status "Installation des modules Node.js (cela peut prendre du temps)..."
npm install --include=dev > /dev/null

# Step 6: Build the Frontend
print_status "Build du Frontend (React)..."
npm run build > /dev/null

# Step 7: Environment Variables
if [ ! -f ".env" ]; then
    print_status "Configuration du fichier .env..."
    read -p "Entrez le mot de passe Admin voulu: " admin_pass
    
    echo -e "${YELLOW}Choisissez votre Base de Données:${NC}"
    echo "1) SQLite (Local sur le VPS - Recommandé pour débuter)"
    echo "2) Firebase (Cloud Google - Nécessite firebase-applet-config.json)"
    read -p "Votre choix [1-2]: " db_choice
    
    DB_TYPE="sqlite"
    if [ "$db_choice" == "2" ]; then
        DB_TYPE="firebase"
    fi
    
    cat > .env << EOF
ADMIN_USERNAME="admin"
ADMIN_PASSWORD="$admin_pass"
SESSION_SECRET="$(cat /dev/urandom | tr -dc 'a-zA-Z0-9' | fold -w 32 | head -n 1)"
ENCRYPTION_KEY="$(cat /dev/urandom | tr -dc 'a-f0-9' | fold -w 32 | head -n 1)"
PORT=$PORT
NODE_ENV=production
TRUST_PROXY=true
DB_TYPE=$DB_TYPE
EOF
fi

# Step 8: SSL (Optional for Cloudflare Full Strict)
if [ ! -f "cert.pem" ]; then
    echo -e "${CYAN}Voulez-vous générer un certificat SSL auto-signé pour Cloudflare 'Full Strict'?${NC}"
    read -p "Générer? (y/n) [n]: " gen_ssl
    if [ "$gen_ssl" == "y" ]; then
        print_status "Génération du certificat..."
        openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -sha256 -days 365 -nodes -subj "/C=FR/ST=Paris/L=Paris/O=Nodexis/OU=Prod/CN=localhost" > /dev/null 2>&1
        echo -e "${YELLOW}Note: Vous devrez configurer Node.js pour utiliser ces fichiers si vous voulez du HTTPS direct.${NC}"
    fi
fi

# Step 9: Start with PM2
print_status "Démarrage de l'application avec PM2..."
pm2 delete $APP_NAME &> /dev/null
# Use tsx to run server.ts in production if staying with .ts, or compile to .js
# For stability, we use tsx as it is already in the project
pm2 start "npx tsx server.ts" --name $APP_NAME
pm2 save > /dev/null
pm2 startup | tail -n 1 | bash > /dev/null

# Final Message
echo ""
echo -e "${GREEN}====================================================${NC}"
echo -e "         INSTALLATION TERMINÉE AVEC SUCCÈS"
echo -e "${GREEN}====================================================${NC}"
echo ""
if [ "$DB_TYPE" == "sqlite" ]; then
    echo -e "Base de donnée: ${YELLOW}SQLite (Locale)${NC}"
else
    echo -e "Base de donnée: ${YELLOW}Firebase (Cloud)${NC}"
fi
echo ""
echo -e "Accès au Panel (Cloudflare): ${CYAN}https://votre-domaine.com:$PORT${NC}"
echo -e "Accès Direct IP: ${CYAN}http://$(curl -s https://ifconfig.me):$PORT${NC}"
echo ""
echo -e "Identifiants: ${YELLOW}admin / (celui que vous avez choisi)${NC}"
echo ""
echo -e "Commandes utiles:"
echo -e "- Status: ${CYAN}pm2 status${NC}"
echo -e "- Logs: ${CYAN}pm2 logs $APP_NAME${NC}"
echo -e "- Restart: ${CYAN}pm2 restart $APP_NAME${NC}"
echo ""
echo -e "${PURPLE}Merci d'avoir choisi Nodexis !${NC}"
