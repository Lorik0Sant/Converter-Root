#!/bin/bash

set -e

if [[ "$EUID" -ne 0 ]]; then
  echo "ОШИБКА: запустите скрипт от root"
  exit 1
fi

clear
echo "=========================================="
echo "        LorikoSant Converter Root          "
echo "=========================================="
echo

# ---- Ввод пароля root ----
while true; do
  read -s -p "Введите новый пароль для root: " PASS1
  echo
  read -s -p "Подтвердите пароль: " PASS2
  echo

  if [[ -z "$PASS1" ]]; then
    echo "Пароль не может быть пустым."
    continue
  fi

  if [[ "$PASS1" != "$PASS2" ]]; then
    echo "Пароли не совпадают."
    continue
  fi

  break
done

echo "Установка пароля root..."
echo "root:$PASS1" | chpasswd

passwd -u root >/dev/null 2>&1 || true

SSHD_MAIN="/etc/ssh/sshd_config"

sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' "$SSHD_MAIN"
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' "$SSHD_MAIN"
sed -i 's/^#\?UsePAM.*/UsePAM yes/' "$SSHD_MAIN"

grep -q "^PasswordAuthentication" "$SSHD_MAIN" || echo "PasswordAuthentication yes" >> "$SSHD_MAIN"
grep -q "^PermitRootLogin" "$SSHD_MAIN" || echo "PermitRootLogin yes" >> "$SSHD_MAIN"

SSHD_DIR="/etc/ssh/sshd_config.d"

if [[ -d "$SSHD_DIR" ]]; then
  for file in "$SSHD_DIR"/*.conf; do
    [[ -f "$file" ]] || continue
    sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' "$file"
    sed -i 's/^PermitRootLogin prohibit-password/PermitRootLogin yes/' "$file"
    sed -i 's/^PermitRootLogin no/PermitRootLogin yes/' "$file"
  done
fi

echo
echo "Проверка конфигурации SSH:"
sshd -T | grep -E "passwordauthentication|permitrootlogin"

systemctl restart ssh || systemctl restart sshd

echo
echo "=========================================="
echo " ГОТОВО"
echo " Теперь можно подключаться:"
echo " ssh root@IP_СЕРВЕРА"
echo "=========================================="
