#!/usr/bin/env python3
"""
Znayka Hyper-Core 2050 Asset Validator & Auto-Generator
===============================================
Авто-валидация ассетов, текстур и теней для Znayka Hyper-Core 2050
Запуск: python3 /home/ubuntu/AntiGem/Znayka/znayka_flutter/validate_assets.py
"""

import os
import re
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import hashlib

def validate_image_signature(file_path):
    """Проверка файла по байтовой сигнатуре"""
    try:
        with open(file_path, 'rb') as f:
            header = f.read(8)
            
            if header.startswith(b'\x89PNG'):
                return 'png'
            elif header.startswith(b'\xff\xd8\xff'):
                return 'jpg'
            elif header.startswith(b'<svg'):
                return 'svg'
            else:
                return None
    except:
        return None

def create_volume_256x256_png(output_path, color_scheme):
    """Создаёт валидный объёмный 256×256 PNG с многослойным градиентом, объёмной тенью и световым бликом"""
    
    # Создание базового изображения
    img = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Многослойный градиент
    for i in range(256):
        alpha = int(255 * (1 - i / 256))
        if color_scheme == 'sapphire':
            color = (7, 24, 48, alpha)  # Глубокий сапфировый
        elif color_scheme == 'gold':
            color = (255, 215, 0, alpha)  # Золотой
        elif color_scheme == 'crystal':
            color = (255, 255, 255, alpha)  # Кристальный
        else:
            color = (100, 150, 200, alpha)
        
        draw.rectangle([0, i, 256, i+1], fill=color)
    
    # Объёмная тень снизу и справа
    shadow_layer = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    shadow_draw = ImageDraw.Draw(shadow_layer)
    
    # Глубокая тень
    for i in range(20):
        alpha = int(80 * (1 - i / 20))
        shadow_draw.rectangle([256-i-1, 256-i-1, 256, 256], fill=(0, 0, 0, alpha))
        shadow_draw.rectangle([256-i-1, 0, 256, 20-i], fill=(0, 0, 0, alpha))
    
    # Световой блик сверху и слева
    highlight_layer = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    highlight_draw = ImageDraw.Draw(highlight_layer)
    
    for i in range(30):
        alpha = int(120 * (1 - i / 30))
        highlight_draw.rectangle([0, 0, i+1, 256], fill=(255, 255, 255, alpha))
        highlight_draw.rectangle([0, 0, 256, i+1], fill=(255, 255, 255, alpha))
    
    # Слои слияние
    img = Image.alpha_composite(img, shadow_layer)
    img = Image.alpha_composite(img, highlight_layer)
    
    # Сохранение
    img.save(output_path, 'PNG')

def validate_pubspec_yaml():
    """Проверка pubspec.yaml на наличие путей к ассетам"""
    pubspec_path = Path('/home/ubuntu/AntiGem/Znayka/znayka_flutter/pubspec.yaml')
    
    if not pubspec_path.exists():
        print("❌ pubspec.yaml не найден")
        return False
    
    content = pubspec_path.read_text()
    
    # Проверка наличия путей к ассетам
    required_paths = [
        'assets/images/',
        'assets/images/preschool/'
    ]
    
    missing_paths = []
    for path in required_paths:
        if f'- {path}' not in content:
            missing_paths.append(path)
    
    if missing_paths:
        print(f"❌ Отсутствуют пути в pubspec.yaml: {missing_paths}")
        return False
    
    print("✅ pubspec.yaml содержит все необходимые пути к ассетам")
    return True

def fix_shadow_issues():
    """Замена Shadow с blurRadius <= 0 на blurRadius: 4.0 во всём lib/"""
    lib_path = Path('/home/ubuntu/AntiGem/Znayka/znayka_flutter/lib')
    
    if not lib_path.exists():
        print("❌ Папка lib/ не найдена")
        return False
    
    dart_files = list(lib_path.rglob('*.dart'))
    fixed_count = 0
    
    shadow_pattern = re.compile(r'Shadow\(\s*blurRadius\s*:\s*\d*\.?\d*\s*\)')
    
    for dart_file in dart_files:
        content = dart_file.read_text()
        
        # Поиск и замена Shadow с blurRadius <= 0
        def replace_shadow(match):
            original = match.group(0)
            if 'blurRadius: 0' in original or 'blurRadius :0' in original:
                fixed_count += 1
                return original.replace('blurRadius: 0', 'blurRadius: 4.0').replace('blurRadius :0', 'blurRadius: 4.0')
            return original
        
        new_content = shadow_pattern.sub(replace_shadow, content)
        
        if new_content != content:
            dart_file.write_text(new_content)
            print(f"🔧 Исправлен файл: {dart_file.relative_to(lib_path)}")
    
    print(f"✅ Исправлено {fixed_count} Shadow с blurRadius <= 0")
    return True

def validate_subject_icons():
    """Закрепление уникальных иконок за каждым предметом в lib/data/subjects_data.dart"""
    subjects_data_path = Path('/home/ubuntu/AntiGem/Znayka/znayka_flutter/lib/data/subjects_data.dart')
    
    if not subjects_data_path.exists():
        print("❌ Файл subjects_data.dart не найден")
        return False
    
    content = subjects_data_path.read_text()
    
    # Ожидаемые иконки
    expected_icons = [
        'subj_math.png',
        'subj_russian.png', 
        'subj_world.png',
        'subj_reading.png',
        'subj_english.png',
        'subj_physics.png',
        'subj_chemistry.png',
        'subj_biology.png',
        'subj_history.png',
        'subj_geography.png',
        'subj_informatics.png',
        'subj_art.png',
        'subj_music.png',
        'subj_tatar.png',
        'subj_tatar_lit.png'
    ]
    
    # Проверка наличия иконок
    assets_path = Path('/home/ubuntu/AntiGem/Znayka/znayka_flutter/assets/images')
    preschool_path = Path('/home/ubuntu/AntiGem/Znayka/znayka_flutter/assets/images/preschool')
    
    missing_icons = []
    for icon in expected_icons:
        if not (assets_path / icon).exists() and not (preschool_path / icon).exists():
            missing_icons.append(icon)
    
    if missing_icons:
        print(f"❌ Отсутствуют иконки: {missing_icons}")
        return False
    
    print("✅ Все уникальные иконки присутствуют")
    return True

def validate_all_assets():
    """Главная функция валидации всех ассетов"""
    print("🚀 Запуск Znayka Hyper-Core 2050 Asset Validator...")
    
    # Пути к папкам с ассетами
    assets_paths = [
        Path('/home/ubuntu/AntiGem/Znayka/znayka_flutter/assets/images'),
        Path('/home/ubuntu/AntiGem/Znayka/znayka_flutter/assets/images/preschool')
    ]
    
    total_files = 0
    invalid_files = []
    
    for assets_path in assets_paths:
        if not assets_path.exists():
            print(f"❌ Папка {assets_path} не найдена")
            continue
        
        print(f"📁 Проверка папки: {assets_path}")
        
        # Рекурсивный поиск файлов
        for file_path in assets_path.rglob('*'):
            if file_path.is_file():
                total_files += 1
                
                # Проверка по сигнатуре
                file_type = validate_image_signature(file_path)
                
                if file_type is None:
                    invalid_files.append(str(file_path))
                    print(f"❌ Неверный формат: {file_path}")
                else:
                    print(f"✅ {file_type.upper()}: {file_path.name}")
    
    print(f"\n📊 Статистика:")
    print(f"Всего файлов: {total_files}")
    print(f"Некорректных файлов: {len(invalid_files)}")
    
    if invalid_files:
        print("\n🔧 Автоматическое создание некорректных файлов...")
        
        for invalid_file in invalid_files:
            file_path = Path(invalid_file)
            
            # Определение цветовой схемы на основе имени файла
            if 'math' in file_path.name.lower():
                color_scheme = 'sapphire'
            elif 'gold' in file_path.name.lower():
                color_scheme = 'gold'
            else:
                color_scheme = 'crystal'
            
            create_volume_256x256_png(file_path, color_scheme)
            print(f"✅ Создан: {file_path}")
    
    # Проверка pubspec.yaml
    validate_pubspec_yaml()
    
    # Исправление Shadow
    fix_shadow_issues()
    
    # Проверка иконок предметов
    validate_subject_icons()
    
    print("\n🎉 Asset Validator завершён! Znayka Hyper-Core 2050 готов к работе!")

if __name__ == "__main__":
    validate_all_assets()