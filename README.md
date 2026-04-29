# 🚀 Nodexis Panel - v1.0.0
> **Le futur de l'hébergement de bots Discord, propulsé par l'IA.**
> **Readme by kiki**

---

## 💎 Présentation
Nodexis est une alternative légère et ultra-rapide à Pterodactyl, spécialisée pour les instances de bots Discord. Il inclut un générateur de code intelligent utilisant l'IA Gemini et une console en temps réel via WebSockets.

## 🛠️ Installation automatique (VPS Ubuntu)
Lancez la commande suivante pour tout installer automatiquement en moins de 2 minutes :

```bash
chmod +x setup.sh && sudo ./setup.sh
```

## ⚙️ Spécifications Techniques
- **Backend :** Node.js 20 (Express)
- **Frontend :** React 18 + Tailwind CSS (Style Dark-Night)
- **Base de données :** Google Firestore Cloud
- **Port par défaut VPS :** `2344`
- **Isolation :** Processus gérés par PM2 et Spawn System

## 🛡️ Support Cloudflare & Proxy
Nodexis est compatible avec **Cloudflare**. Cependant, vous devez utiliser des ports compatibles :
- **Ports HTTPS supportés :** 443, 2053, 2083, 2087, 2096, 8443.
- **Port par défaut Nodexis :** `2083`.

### ⚠️ Erreur 502 Bad Gateway ?
Si vous voyez une erreur 502 : 
1. Vérifiez que vous utilisez le port `2083` (ou un autre port compatible Cloudflare).
2. Assurez-vous que votre pare-feu autorise le port : `ufw allow 2083/tcp`.
3. Désactivez le "Proxy" (nuage orange) temporairement pour tester si l'accès direct IP fonctionne.

## 🏠 Déploiement Localhost
Si vous utilisez Nodexis sur votre PC personnel :
- Utilisez Node.js 20+.
- Installez les dépendances : `npm install`.
- Lancez en dev : `npm run dev`.
- Accès : `http://localhost:2083`.

## 🆘 Dépannage (Troubleshooting)

### Error 502 Bad Gateway (Cloudflare)
Si vous obtenez cette erreur :
1. **Pare-feu :** Vérifiez que le port `2344` est ouvert (`ufw allow 2344`).
2. **Statut :** Lancez `systemctl status bot-panel` pour voir si le service tourne.
3. **Logs :** Regardez `journalctl -u bot-panel -f` pour les erreurs internes.

### Problème de Base de Données
Assurez-vous que votre fichier `firebase-applet-config.json` est valide et que les permissions Firestore sont correctes.

## 👮 Crédits & Support
- **Développeur :** kiki
- **Licence :** Nodexis Open Source

*Pour toute erreur, vérifiez les logs avec `journalctl -u bot-panel -f`*
