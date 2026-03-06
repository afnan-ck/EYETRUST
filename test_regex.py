import re

pattern = r'^(https?:\/\/)[\w\-]+(\.[\w\-]+)+([\w.,@?^=%&:/~+#-]*[\w@?^=%&/~+#-])?$'
url = "https://amzn.in/d/03mPEtv9"

match = re.match(pattern, url)
if match:
    print(f"MATCH: {url}")
else:
    print(f"NO MATCH: {url}")

# Test with trailing space
url_with_space = "https://amzn.in/d/03mPEtv9 "
match_space = re.match(pattern, url_with_space)
if match_space:
    print(f"MATCH (space): '{url_with_space}'")
else:
    print(f"NO MATCH (space): '{url_with_space}'")
