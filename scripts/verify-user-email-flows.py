"""Manual end-to-end test of Azure registration/recovery using only a project-owned Gmail alias.

Reads only messages addressed to the new test alias, without marking them read.
Passwords, codes, tokens and message bodies are never printed or saved.
"""
import email
import imaplib
import json
import os
import re
import secrets
import time
import urllib.error
import urllib.request
from email.policy import default

api = os.environ['API_BASE_URL'].rstrip('/')
username = os.environ['EMAIL_USERNAME'].strip()
mail_password = ''.join(os.environ['EMAIL_PASSWORD'].split())
if username.lower() != 'innovaconcre@gmail.com':
    raise SystemExit('This test is restricted to the project-owned mailbox.')
if not api.startswith('https://'):
    raise SystemExit('An HTTPS production API URL is required.')
test_email = f'innovaconcre+flujo-{secrets.token_hex(6)}@gmail.com'
old_password = 'Aa1!' + secrets.token_urlsafe(20)
new_password = 'Bb2!' + secrets.token_urlsafe(20)


def request(path, payload, expect=200):
    req = urllib.request.Request(api + path, data=json.dumps(payload).encode(),
                                 headers={'Content-Type': 'application/json'}, method='POST')
    try:
        with urllib.request.urlopen(req, timeout=120) as response:
            if response.status != expect:
                raise SystemExit(f'Unexpected HTTP status at {path}: {response.status}')
            data = response.read()
            return json.loads(data) if data else None
    except urllib.error.HTTPError as error:
        if error.code == expect:
            return None
        raise SystemExit(f'API test failed at {path}: HTTP {error.code}') from None
    except (urllib.error.URLError, TimeoutError):
        raise SystemExit(f'API connection failed at {path}') from None


def wait_for_mail(client, subject):
    deadline = time.monotonic() + 120
    while time.monotonic() < deadline:
        client.noop()
        status, result = client.uid('SEARCH', None, 'TO', f'"{test_email}"')
        if status == 'OK':
            for uid in reversed(result[0].split()):
                status, data = client.uid('FETCH', uid, '(BODY.PEEK[])')
                if status != 'OK':
                    continue
                for entry in data:
                    if not isinstance(entry, tuple):
                        continue
                    message = email.message_from_bytes(entry[1], policy=default)
                    if str(message['Subject']) == subject:
                        body = message.get_body(preferencelist=('plain',)) if message.is_multipart() else message
                        return body.get_content()
        time.sleep(5)
    raise SystemExit(f'The application email did not arrive in the test inbox: {subject}')


try:
    with imaplib.IMAP4_SSL('imap.gmail.com', 993, timeout=30) as inbox:
        inbox.login(username, mail_password)
        status, _ = inbox.select('INBOX', readonly=True)
        if status != 'OK':
            raise SystemExit('Cannot open the project test inbox in read-only mode.')
        registered = request('/api/Auth/register-client', {
            'nombre': 'Prueba', 'apellido': 'Correo Concre Innova', 'correo': test_email,
            'telefono': '00000000', 'direccion': 'Cuenta temporal para comprobar correos. No entregar.',
            'contrasena': old_password,
        }, expect=201)
        if registered.get('codigo') != 1:
            raise SystemExit('Test account registration failed.')
        welcome = wait_for_mail(inbox, 'Bienvenido a Concre Innova')
        if 'Prueba' not in welcome:
            raise SystemExit('The welcome email does not match the new test customer.')
        print('WELCOME_DELIVERED_TO_REGISTERED_USER', flush=True)
        requested = request('/api/Auth/generate-recovery-token', {'correo': test_email})
        if requested.get('codigo') != 1:
            raise SystemExit('The application did not accept the recovery request.')
        recovery = wait_for_mail(inbox, 'Código de recuperación de contraseña')
        code = re.search(r'código de verificacion es:\s*(\d{6})', recovery, re.I)
        if not code:
            raise SystemExit('The recovery email does not contain its verification code.')
        print('RECOVERY_CODE_DELIVERED_TO_REGISTERED_USER', flush=True)
        verified = request('/api/Auth/verify-recovery-code', {'correo': test_email, 'codigo': code[1]})
        if verified.get('codigo') != 1 or not verified.get('recoveryToken'):
            raise SystemExit('The application rejected the code received by email.')
        print('RECEIVED_CODE_VERIFIED_BY_APPLICATION', flush=True)
        changed = request('/api/Auth/reset-password', {
            'recoveryToken': verified['recoveryToken'], 'nuevaContrasena': new_password})
        if changed.get('codigo') != 1:
            raise SystemExit('The temporary test password could not be reset.')
        logged_in = request('/api/Auth/login', {'correo': test_email, 'contrasena': new_password})
        if logged_in.get('codigo') != 1 or not logged_in.get('token'):
            raise SystemExit('Cannot log in to the test account after password recovery.')
        request('/api/Auth/login', {'correo': test_email, 'contrasena': old_password}, expect=401)
        print('PASSWORD_RECOVERY_AND_NEW_LOGIN_VERIFIED', flush=True)
        print('TEST_RECIPIENT=' + test_email, flush=True)
except (imaplib.IMAP4.error, OSError):
    raise SystemExit('The project mailbox could not be read for this delivery verification.') from None
