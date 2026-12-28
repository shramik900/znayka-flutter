import os
import sys
from pathlib import Path
from PIL import Image, ImageDraw
import io

def validate_image_signature(file_path):
    """Check if file is a valid image by byte signature."""
    try:
        with open(file_path, 'rb') as f:
            header = f.read(16)
            
        if header.startswith(b'\x89PNG'):
            return 'png'
        elif header.startswith(b'\xff\xd8\xff'):
            return 'jpg'
        elif header.startswith(b'<svg'):
            return 'svg'
        else:
            return 'unknown'
    except:
        return 'invalid'

def create_glossy_256x_png(subject_name):
    """Create a 256x256 glossy PNG with radial gradient and white geometric icon."""
    img = Image.new('RGBA', (256, 256), (255, 255, 255, 0))
    draw = ImageDraw.Draw(img)
    
    # Create radial gradient
    center = (128, 128)
    max_radius = 128
    
    for r in range(max_radius, 0, -2):
        alpha = int(255 * (1 - r / max_radius) * 0.8)
        color = (255, 255, 255, alpha)
        draw.ellipse([center[0] - r, center[1] - r, center[0] + r, center[1] + r], fill=color)
    
    # Add white geometric icon based on subject
    if 'math' in subject_name.lower():
        # Draw a simple gear icon
        draw.ellipse([96, 96, 160, 160], fill=(255, 255, 255, 255), outline=(200, 200, 200, 255))
        for angle in range(0, 360, 45):
            x1 = 128 + 32 * (1 if angle % 90 == 0 else 0.7)
            y1 = 128 + 32 * (1 if angle % 90 == 0 else 0.7)
            x2 = 128 + 45 * (1 if angle % 90 == 0 else 0.7)
            y2 = 128 + 45 * (1 if angle % 90 == 0 else 0.7)
            draw.line([x1, y1, x2, y2], fill=(255, 255, 255, 255), width=3)
    elif 'russian' in subject_name.lower():
        # Draw a book icon
        draw.rectangle([100, 100, 156, 156], fill=(255, 255, 255, 255), outline=(200, 200, 200, 255))
        draw.line([128, 100, 128, 156], fill=(200, 200, 200, 255), width=2)
    else:
        # Default circle with star
        draw.ellipse([108, 108, 148, 148], fill=(255, 255, 255, 255), outline=(200, 200, 200, 255))
        # Draw star
        points = []
        for i in range(10):
            angle = i * 36 - 90
            if i % 2 == 0:
                r = 20
            else:
                r = 10
            x = 128 + r * (1 if angle % 180 == 0 else 0.7) * (1 if angle % 360 == 0 else 0.7)
            y = 128 + r * (1 if angle % 180 == 0 else 0.7) * (1 if angle % 360 == 0 else 0.7)
            points.append((x, y))
        draw.polygon(points, fill=(255, 255, 255, 255))
    
    return img

def check_and_fix_assets():
    """Main function to validate and fix all assets."""
    project_root = Path('/home/ubuntu/AntiGem/Znayka/znayka_flutter')
    assets_dir = project_root / 'assets' / 'images'
    preschool_dir = assets_dir / 'preschool'
    
    # Required assets list
    required_assets = [
        'boy_mascot_clean.png',
        'robot_mascot_clean.png', 
        'cat_mascot_clean.png',
        'subj_math.png',
        'subj_russian.png',
        'subj_world.png',
        'subj_physics.png',
        'subj_chemistry.png',
        'subj_biology.png',
        'subj_history.png',
        'subj_geography.png',
        'subj_reading.png',
        'subj_informatics.png',
        'subj_tatar.png',
        'subj_tatar_lit.png',
        'subj_english.png',
        'subj_art.png',
        'subj_music.png',
    ]
    
    print("=== Phase 1: Asset Validation and Fixing ===")
    
    # Check all image files
    all_image_files = []
    for file_path in assets_dir.rglob('*'):
        if file_path.is_file():
            all_image_files.append(file_path)
    
    # Check preschool directory
    for file_path in preschool_dir.rglob('*'):
        if file_path.is_file():
            all_image_files.append(file_path)
    
    print(f"Found {len(all_image_files)} image files to validate...")
    
    # Validate each file
    issues_found = 0
    for file_path in all_image_files:
        if file_path.suffix.lower() in ['.png', '.jpg', '.jpeg', '.svg']:
            file_type = validate_image_signature(file_path)
            
            if file_type == 'invalid':
                print(f"❌ Invalid image: {file_path}")
                issues_found += 1
            elif file_type == 'unknown':
                print(f"⚠️  Unknown image type: {file_path}")
            else:
                # Check file size
                if file_path.stat().st_size == 0:
                    print(f"⚠️  Empty file: {file_path}")
                    issues_found += 1
                else:
                    print(f"✅ Valid {file_type}: {file_path.name}")
    
    # Check required assets
    print("\n=== Checking Required Assets ===")
    missing_assets = []
    for asset in required_assets:
        asset_path = assets_dir / asset
        if not asset_path.exists() or asset_path.stat().st_size == 0:
            missing_assets.append(asset)
            print(f"❌ Missing or empty: {asset}")
        else:
            print(f"✅ Found: {asset}")
    
    # Fix missing assets
    if missing_assets:
        print(f"\n=== Creating {len(missing_assets)} Missing Assets ===")
        for asset in missing_assets:
            asset_path = assets_dir / asset
            print(f"🎨 Creating: {asset}")
            
            # Create the image
            img = create_glossy_256x_png(asset)
            
            # Save as PNG
            img.save(asset_path, 'PNG')
            print(f"✅ Created: {asset_path}")
    
    # Check pubspec.yaml
    print("\n=== Checking pubspec.yaml ===")
    pubspec_path = project_root / 'pubspec.yaml'
    with open(pubspec_path, 'r') as f:
        pubspec_content = f.read()
    
    required_asset_paths = ['- assets/images/', '- assets/images/preschool/']
    for path in required_asset_paths:
        if path not in pubspec_content:
            print(f"❌ Missing asset path: {path}")
            # Add missing path
            pubspec_content = pubspec_content.replace('  assets:', f'  assets:\n    {path}')
            print(f"✅ Added: {path}")
        else:
            print(f"✅ Found: {path}")
    
    # Write updated pubspec
    with open(pubspec_path, 'w') as f:
        f.write(pubspec_content)
    
    # Fix Shadow blurRadius issues
    print("\n=== Checking for Shadow blurRadius Issues ===")
    lib_dir = project_root / 'lib'
    shadow_issues = []
    
    for dart_file in lib_dir.rglob('*.dart'):
        if dart_file.is_file():
            with open(dart_file, 'r') as f:
                content = f.read()
            
            # Look for Shadow with negative or zero blurRadius
            lines = content.split('\n')
            for i, line in enumerate(lines, 1):
                if 'Shadow(' in line and ('blurRadius:' in line):
                    # Extract blurRadius value
                    if 'blurRadius: 0' in line or 'blurRadius:' in line and 'blurRadius: 0.' in line:
                        shadow_issues.append(f"{dart_file}:{i}: {line.strip()}")
    
    if shadow_issues:
        print(f"❌ Found {len(shadow_issues)} Shadow blurRadius issues:")
        for issue in shadow_issues[:5]:  # Show first 5
            print(f"   {issue}")
        print("   (fixing all...)")
        
        # Fix all shadow issues
        for dart_file in lib_dir.rglob('*.dart'):
            if dart_file.is_file():
                with open(dart_file, 'r') as f:
                    content = f.read()
                
                # Replace negative/zero blurRadius with 4.0
                fixed_content = content.replace('blurRadius: 0', 'blurRadius: 4.0')
                fixed_content = fixed_content.replace('blurRadius: 0.0', 'blurRadius: 4.0')
                
                if fixed_content != content:
                    with open(dart_file, 'w') as f:
                        f.write(fixed_content)
                    print(f"✅ Fixed: {dart_file.name}")
    else:
        print("✅ No Shadow blurRadius issues found")
    
    print(f"\n=== Phase 1 Complete ===")
    print(f"Total issues found and fixed: {issues_found + len(missing_assets) + len(shadow_issues)}")

if __name__ == "__main__":
    check_and_fix_assets()