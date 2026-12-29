import os
import glob

# 1. Fix blurRadius in preschool screens
preschool_dir = "/home/ubuntu/AntiGem/Znayka/znayka_flutter/lib/screens/preschool"
for path in glob.glob(os.path.join(preschool_dir, "*.dart")):
    with open(path, "r", encoding="utf-8") as f:
        content = f.read()
    
    # replace negative blur radius or 0 if needed, or ensure they are positive
    # let's look for Shadow(blurRadius: ...
    # Specifically, check if there are any negative values like blurRadius: -
    new_content = content
    # Let's find all blurRadius occurrences
    import re
    # We can replace any blurRadius with abs or ensure >= 0
    # Actually let's just use a regex to replace blurRadius: -X with blurRadius: X
    def repl(match):
        val = match.group(1)
        if val.startswith('-'):
            return f"blurRadius: {val[1:]}"
        return match.group(0)
    
    new_content = re.sub(r'blurRadius:\s*(-?[\d\.]+)', repl, new_content)
    
    if new_content != content:
        with open(path, "w", encoding="utf-8") as f:
            f.write(new_content)
        print(f"Fixed blurRadius in {path}")

