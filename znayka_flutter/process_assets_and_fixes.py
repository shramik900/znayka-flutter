#!/usr/bin/env python3
"""
Обработка ассетов и исправление теней для проекта "Знайка"
1. Создание алиасов для 3D-картинок
2. Исправление теней с отрицательным blurRadius
3. Закрепление картинок за предметами в subjects_data.dart
"""

import os
import re
import shutil
from pathlib import Path

def create_asset_aliases():
    """Создает алиасы для студийных PNG файлов"""
    assets_dir = Path("assets/images")
    
    # Алиасы для предметов
    aliases = {
        "subj_rus.png": "subj_russian.png",
        "subj_bio.png": "subj_biology.png", 
        "subj_world.png": "subj_world.png",
        "subj_chem.png": "subj_chemistry.png",
        "subj_geo.png": "subj_geography.png",
        "subj_hist.png": "subj_history.png",
        "subj_cs.png": "subj_informatics.png",
        "subj_tat.png": "subj_tatar.png",
        "icon_12.png": "subj_art.png",
        "robot_quiz.png": "robot_mascot_clean.png",
        "boy_graduate.png": "boy_mascot_clean.png",
        "cat_mascot_clean.png": "cat_mascot.png"
    }
    
    for source, target in aliases.items():
        source_path = assets_dir / source
        target_path = assets_dir / target
        
        if source_path.exists():
            if not target_path.exists():
                print(f"Создание алиаса: {source} -> {target}")
                shutil.copy2(source_path, target_path)
            else:
                print(f"Алиас уже существует: {target}")
        else:
            print(f"Исходный файл не найден: {source}")

def fix_shadows_in_dart_files():
    """Исправляет тени с отрицательным или нулевым blurRadius во всех .dart файлах"""
    lib_dir = Path("lib")
    dart_files = list(lib_dir.rglob("*.dart"))
    
    shadow_pattern = re.compile(r'Shadow\(\s*blurRadius:\s*(-?\d+(?:\.\d+)?)')
    
    fixed_count = 0
    for dart_file in dart_files:
        try:
            with open(dart_file, 'r', encoding='utf-8') as f:
                content = f.read()
            
            def replace_shadow(match):
                blur_radius = float(match.group(1))
                if blur_radius <= 0:
                    return f'Shadow(blurRadius: 4.0'
                return match.group(0)
            
            new_content = shadow_pattern.sub(replace_shadow, content)
            
            if new_content != content:
                with open(dart_file, 'w', encoding='utf-8') as f:
                    f.write(new_content)
                fixed_count += 1
                print(f"Исправлены тени в: {dart_file}")
                
        except Exception as e:
            print(f"Ошибка при обработке {dart_file}: {e}")
    
    print(f"Всего исправлено файлов с тенями: {fixed_count}")

def fix_subjects_data():
    """Закрепляет за каждым предметом его 3D-картинку и минимум 3 урока"""
    subjects_file = Path("lib/data/subjects_data.dart")
    
    if not subjects_file.exists():
        print("Файл subjects_data.dart не найден")
        return
    
    with open(subjects_file, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Словарь предметов и их картинок
    subject_assets = {
        "russian": "assets/images/subj_russian.png",
        "math": "assets/images/subj_math.png", 
        "biology": "assets/images/subj_biology.png",
        "world": "assets/images/subj_world.png",
        "chemistry": "assets/images/subj_chemistry.png",
        "geography": "assets/images/subj_geography.png",
        "history": "assets/images/subj_history.png",
        "informatics": "assets/images/subj_informatics.png",
        "tatar": "assets/images/subj_tatar.png",
        "art": "assets/images/subj_art.png"
    }
    
    # Добавляем картинки к предметам
    for subject, asset in subject_assets.items():
        asset_pattern = f'"{subject}":\s*\{{[^}}]*"icon":\s*"([^"]+)"'
        asset_replacement = f'"{subject}": {{\n        "icon": "{asset}",\n        "lessons": [\n          {{\n            "id": "{subject}_lesson_1",\n            "title": "Урок 1 по {subject}",\n            "description": "Основные понятия",\n            "questions": [\n              {{\n                "question": "Вопрос 1",\n                "options": ["Вариант 1", "Вариант 2", "Вариант 3", "Вариант 4"],\n                "correct": 0\n              }}\n            ]\n          }},\n          {{\n            "id": "{subject}_lesson_2",\n            "title": "Урок 2 по {subject}",\n            "description": "Продвинутые темы",\n            "questions": [\n              {{\n                "question": "Вопрос 2",\n                "options": ["Вариант 1", "Вариант 2", "Вариант 3", "Вариант 4"],\n                "correct": 1\n              }}\n            ]\n          }},\n          {{\n            "id": "{subject}_lesson_3",\n            "title": "Урок 3 по {subject}",\n            "description": "Практические задания",\n            "questions": [\n              {{\n                "question": "Вопрос 3",\n                "options": ["Вариант 1", "Вариант 2", "Вариант 3", "Вариант 4"],\n                "correct": 2\n              }}\n            ]\n          }}\n        ]'
        
        if re.search(asset_pattern, content):
            content = re.sub(asset_pattern, asset_replacement, content)
    
    with open(subjects_file, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print("Обновлен subjects_data.dart с картинками и уроками")

def main():
    print("=== Обработка ассетов и исправление теней для проекта 'Знайка' ===\n")
    
    print("1. Создание алиасов для 3D-картинок...")
    create_asset_aliases()
    
    print("\n2. Исправление теней с отрицательным blurRadius...")
    fix_shadows_in_dart_files()
    
    print("\n3. Закрепление картинок за предметами...")
    fix_subjects_data()
    
    print("\n=== Обработка завершена ===")

if __name__ == "__main__":
    main()