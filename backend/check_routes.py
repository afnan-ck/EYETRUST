from app import app

print("Checking Routes...")
found = False
for rule in app.url_map.iter_rules():
    if 'api/affiliate/join' in str(rule):
        print(f"FOUND: {rule}")
        found = True

if not found:
    print("NOT FOUND: api/affiliate/join")
else:
    print("Route check passed.")
