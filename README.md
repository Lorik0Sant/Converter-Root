# LorikoSant Converter Root

Bash-скрипт для автоматического включения входа по паролю для пользователя **root** на Ubuntu / cloud-серверах.

Скрипт предназначен для случаев, когда сервер принимает **только .pem (publickey)**, а вам нужно подключаться как `root` по паролю.

---

## ⚙️ Что делает скрипт

- Запрашивает **новый пароль для root** с подтверждением
- Устанавливает и разблокирует пользователя `root`
- Включает `PasswordAuthentication`
- Включает `PermitRootLogin yes`
- Исправляет ограничения из `sshd_config.d` (cloud-init)
- Перезапускает SSH
 ⚠️ Важно: скрипт интерактивный

Скрипт запрашивает пароль.  
Поэтому **НЕ ИСПОЛЬЗУЙТЕ** запуск через `curl | sudo bash`.

Правильный запуск:

```bash
curl -fsSL https://raw.githubusercontent.com/Lorik0Sant/Converter-Root/main/root_converterr.sh -o root_converterr.sh
chmod +x root_converterr.sh
sudo ./root_converterr.sh
