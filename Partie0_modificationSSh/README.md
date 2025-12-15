 Modification du serveur SSH

  1. Procédure correcte pour modifier la configuration SSH
1. Se connecter en tant que root.
2. Sauvegarder le fichier de configuration :  
   sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.backup
3. Éditer le fichier :  
   sudo nano /etc/ssh/sshd_config
4. Apporter les modifications de sécurité (ex. désactiver root login, changer le port, etc.)
5. Tester la configuration :  
   sudo sshd -t
6. Redémarrer le service SSH :  
   `sudo systemctl restart sshd`

    2. Risque principal
Si cette procédure n’est pas respectée, on peut perdre l’accès SSH au serveur ou créer des vulnérabilités exploitables par des attaquants.

    3. Paramètres de sécurité à modifier
- PermitRootLogin no` → empêche la connexion directe du root.
- PasswordAuthentication no` → force l’utilisation de clés SSH.
- Port 2222` → change le port par défaut pour réduire le risque de scans automatiques.
- AllowUsers <liste_utilisateurs>` → limite les connexions aux seuls utilisateurs autorisés.
- X11Forwarding no` → désactive le forwarding X pour limiter l’exposition.
