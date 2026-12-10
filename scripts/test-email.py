"""Send one real SMTP smoke-test email to the project's own mailbox, never customers."""
import os
import smtplib
import ssl
from email.message import EmailMessage
from email.utils import make_msgid, formatdate

sender = 'innovaconcre@gmail.com'
username = os.environ.get('EMAIL_USERNAME', '').strip()
password = ''.join(os.environ.get('EMAIL_PASSWORD', '').split())
if username.lower() != sender or not password:
    raise SystemExit('The Gmail sender and app password must be configured in demo secrets.')

message = EmailMessage()
message['From'] = f'Concre Innova <{sender}>'
message['To'] = sender
message['Subject'] = 'Prueba SMTP de Concre Innova'
message['Date'] = formatdate(localtime=False)
message['Message-ID'] = make_msgid(domain='gmail.com')
message.set_content('El envio real de correos de Concre Innova fue configurado con Gmail.\n'
                    'Este mensaje es una prueba del deploy; no contiene un codigo de recuperacion.\n')
try:
    with smtplib.SMTP('smtp.gmail.com', 587, timeout=30) as client:
        client.ehlo()
        client.starttls(context=ssl.create_default_context())
        client.ehlo()
        client.login(username, password)
        refused = client.send_message(message)
        if refused:
            raise SystemExit('Gmail refused the project test recipient.')
except smtplib.SMTPAuthenticationError:
    raise SystemExit('Gmail rejected authentication. Check EMAIL_USERNAME and the Google app password in demo secrets.')
except (smtplib.SMTPException, OSError):
    raise SystemExit('The real SMTP test failed. Check Gmail connectivity and account sending restrictions.')
print('GMAIL_SMTP_TEST_ACCEPTED: test message accepted for the project mailbox.')
