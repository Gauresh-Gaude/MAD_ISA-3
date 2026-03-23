import os
import re

dir_path = r"c:\Users\gaure\OneDrive\Desktop\MAD_ISA-3\restaurant_app\lib"

for filename in os.listdir(dir_path):
    if not filename.endswith('.dart'): continue
    
    path = os.path.join(dir_path, filename)
    with open(path, 'r', encoding='utf-8') as f:
        text = f.read()

    # Scaffold and AppBar background colors
    text = re.sub(r'\s*backgroundColor:\s*Colors\.white,', '', text)
    text = re.sub(r'\s*backgroundColor:\s*Colors\.grey\.shade50,', '', text)
    
    # Specific colors
    text = re.sub(r'color:\s*Colors\.white,', r'color: Theme.of(context).cardColor,', text)
    text = re.sub(r'color:\s*Colors\.white\)', r'color: Theme.of(context).cardColor)', text)
    
    # black text
    text = re.sub(r'color:\s*Colors\.black87,', r'color: Theme.of(context).textTheme.bodyMedium?.color,', text)
    text = re.sub(r'color:\s*Colors\.black,', r'color: Theme.of(context).iconTheme.color,', text)
    text = re.sub(r'color:\s*Colors\.black\)', r'color: Theme.of(context).iconTheme.color)', text)

    # withOpacity ones
    text = re.sub(r'Colors\.white\.withOpacity', r'Theme.of(context).cardColor.withOpacity', text)

    # Some fixes for widgets where Colors.white was explicitly correct
    # like foregroundColor in ElevetedButton which is not captured by 'color: Colors.white' because it says 'foregroundColor'
    # wait, what about text style colors in Payment and Cart?
    # 'Pay $38.49 & Place Order', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)
    # The regex `color:\s*Colors\.white,` will catch this because of the comma.
    # It will change it to `color: Theme.of(context).cardColor,`. If cardColor is dark, the text on deepOrange button will be dark! That's BAD.
    # Let's fix that back.
    text = re.sub(r'color:\s*Theme\.of\(context\)\.cardColor,\s*fontWeight:\s*FontWeight\.bold', r'color: Colors.white, fontWeight: FontWeight.bold', text)
    
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)

print("Done")
