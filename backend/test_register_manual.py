import json
from app import app, USER_DATA

client = app.test_client()
payload = {'email': 'test@example.com', 'password': 'Secret123'}
response = client.post('/api/auth/register', data=json.dumps(payload), headers={'Content-Type': 'application/json'})
print('Status:', response.status_code)
print('Data:', response.data.decode())
