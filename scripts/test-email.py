"""Verify SMTP authentication without sending an unrelated test email."""
import os
import smtplib
import ssl

sender = 'innovaconcre@gmail.com'
username = os.environ.get('EMAIL_USERNAME', '').strip()
password = ''.join(os.environ.get('EMAIL_PASSWORD', '').split())
if username.lower() != sender or not password:
    raise SystemExit('The Gmail sender and app password must be configured in demo secrets.')

try:
    with smtplib.SMTP('smtp.gmail.com', 587, timeout=30) as client:
        client.ehlo()
        client.starttls(context=ssl.create_default_context())
        client.ehlo()
        client.login(username, password)
        status, _ = client.noop()
        if status != 250:
            raise SystemExit('Gmail SMTP authentication could not be verified.')
except smtplib.SMTPAuthenticationError:
    raise SystemExit('Gmail rejected authentication. Check EMAIL_USERNAME and the Google app password in demo secrets.')
except (smtplib.SMTPException, OSError):
    raise SystemExit('The real SMTP test failed. Check Gmail connectivity and account sending restrictions.')
print('GMAIL_SMTP_AUTHENTICATION_VERIFIED')
