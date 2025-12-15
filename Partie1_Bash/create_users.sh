#!/bin/bash

# 1. Vérifier que le script est exécuté en root
if [[ $EUID -ne 0 ]]; then
    echo "Ce script doit être exécuté en root."
    exit 1
fi

# 2. Récupérer les paramètres
GROUP="$1"
USERS_FILE="$2"

# 3. Vérifier que les paramètres existent
if [[ -z "$GROUP" || -z "$USERS_FILE" ]]; then
    echo "Utilisation : ./create_users.sh nom_du_groupe users.txt"
    exit 1
fi

# 4. Vérifier que users.txt existe réellement
if [[ ! -f "$USERS_FILE" ]]; then
    echo "Erreur : le fichier $USERS_FILE n'existe pas."
    exit 1
fi

# 5. Créer un fichier de log
LOG="/var/log/create_users.log"
touch $LOG
echo "[START] Début d'exécution $(date)" >> $LOG

###############################################
# 6. Créer le groupe s'il n'existe pas
###############################################
if getent group "$GROUP" > /dev/null 2>&1; then
    echo "Le groupe $GROUP existe déjà." | tee -a $LOG
else
    groupadd "$GROUP"
    echo "Groupe $GROUP créé." | tee -a $LOG
fi


###############################################
# 7. Empêcher utilisation de su
###############################################
if getent group wheel >/dev/null 2>&1; then
    chown root:wheel /bin/su
else
    groupadd wheel
    chown root:wheel /bin/su
fi

chmod 4750 /bin/su
echo "Restriction su configurée." >> $LOG


###############################################
# 8. Préparer message WELCOME dans /etc/skel
###############################################
cat > /etc/skel/WELCOME.txt << 'EOF'
********************************************
Bienvenue sur la machine INF-361 !
Veuillez respecter les consignes du cours.
********************************************
EOF

echo "WELCOME ajouté dans /etc/skel." >> $LOG


###############################################
# 9. Lire users.txt et créer les utilisateurs
###############################################
while IFS=';' read -r username password fullname phone email shell
do
    # Ignorer les lignes vides
    if [[ -z "$username" ]]; then
        continue
    fi

    echo "------- Création utilisateur : $username -------" | tee -a $LOG

    # Shell par défaut si vide
    if [[ -z "$shell" ]]; then
        shell="/bin/bash"
    fi

    ################################################
    # 9.1 Vérifier si le shell existe, sinon installer
    ################################################
    if ! grep -q "$shell" /etc/shells; then

        pkg=$(basename "$shell")

        if command -v apt > /dev/null; then
            apt install -y "$pkg"
        elif command -v yum > /dev/null; then
            yum install -y "$pkg"
        fi

        if ! grep -q "$shell" /etc/shells; then
            echo "Shell $shell introuvable → utilisation de /bin/bash" | tee -a $LOG
            shell="/bin/bash"
        fi
    fi

    ################################################
    # 9.2 Hachage SHA-512 du mot de passe
    ################################################
    hashed=$(openssl passwd -6 "$password")

    ################################################
    # 9.3 Créer l’utilisateur
    ################################################
    useradd -m -c "$fullname,$phone,$email" -s "$shell" -g "$GROUP" -p "$hashed" "$username"
    echo "Utilisateur $username créé." | tee -a $LOG

    ################################################
    # 9.4 Forcer le changement du mot de passe
    ################################################
    chage -d 0 "$username"

    echo "Fin configuration pour $username." | tee -a $LOG
    echo "" >> $LOG

done < "$USERS_FILE"

echo "[END] Script terminé $(date)" >> $LOG
