
import os

file_path = 'c:/Users/Acer/affiliate_app/dfd_diagrams.html'

with open(file_path, 'r', encoding='utf-8') as f:
    lines = f.readlines()

new_lines = []
found = False
for line in lines:
    if '<!-- 7. DESIGN IMPLEMENTATION SECTION -->' in line:
        found = True
        break
    new_lines.append(line)

if found:
    # Ensure closing tags are present
    new_lines.append('\n</body>\n</html>')
    
    with open(file_path, 'w', encoding='utf-8') as f:
        f.writelines(new_lines)
    print("Section removed successfully.")
else:
    print("Section not found.")
