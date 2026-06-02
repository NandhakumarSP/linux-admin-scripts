#!/bin/bash
#
# Configure Postfix as a send-only relay (SASL auth to an upstream SMTP smarthost),
# with sender canonical rewriting and sender-dependent relay maps.
#
# Usage: sudo ./postfix_relay_setup.sh
#
# NOTE: fill in the variables below with your own values before running.

# ====== CONFIG - EDIT BEFORE RUNNING ======
MYORIGIN="example.com"              # the domain to appear in the 'From' address
RELAYHOST="smtp.example.com"        # upstream SMTP smarthost
RELAYPORT="587"
MAILID="your-smtp-username"         # SMTP auth username
PASS="your-smtp-password"           # SMTP auth password
# ==========================================

SENDER_CANONICAL_PATH="/etc/postfix/sender_canonical"
SENDER_RELAY_PATH="/etc/postfix/sender_relay"
SASL_PASSWD_PATH="/etc/postfix/sasl_passwd"

echo "==> Installing mailutils..."
apt update
apt install -y mailutils

echo "==> Configuring /etc/postfix/main.cf..."
bash -c "cat <<EOL >> /etc/postfix/main.cf
# Origin domain for the 'From' address
myorigin = $MYORIGIN

# SASL authentication for outbound mail
smtp_sasl_auth_enable = yes
smtp_sasl_password_maps = hash:/etc/postfix/sasl_passwd
smtp_sasl_security_options = noanonymous
smtp_sasl_tls_security_options = noanonymous

# Relay host
relayhost = [$RELAYHOST]:$RELAYPORT

# Sender canonicalization
sender_canonical_maps = hash:/etc/postfix/sender_canonical

# Sender-dependent relay hosts (optional)
sender_dependent_relayhost_maps = hash:/etc/postfix/sender_relay
EOL"

echo "==> Writing SASL credentials..."
echo "[$RELAYHOST]:$RELAYPORT $MAILID:$PASS" | tee "$SASL_PASSWD_PATH" > /dev/null
chmod 600 "$SASL_PASSWD_PATH"
postmap "$SASL_PASSWD_PATH"

echo "==> Configuring sender_canonical..."
[ -f "$SENDER_CANONICAL_PATH" ] || touch "$SENDER_CANONICAL_PATH"
bash -c "cat <<EOL >> $SENDER_CANONICAL_PATH
root@ubuntu      $MAILID
user@ubuntu      $MAILID
EOL"
postmap "$SENDER_CANONICAL_PATH"

echo "==> Configuring sender_relay..."
[ -f "$SENDER_RELAY_PATH" ] || touch "$SENDER_RELAY_PATH"
bash -c "cat <<EOL >> $SENDER_RELAY_PATH
root@ubuntu      [$RELAYHOST]:$RELAYPORT
user@ubuntu      [$RELAYHOST]:$RELAYPORT
EOL"
postmap "$SENDER_RELAY_PATH"

echo "==> Reloading Postfix..."
systemctl reload postfix

echo "[+] Postfix relay configuration complete."
echo "    Test with: echo 'test body' | mail -s 'test subject' you@example.com"
