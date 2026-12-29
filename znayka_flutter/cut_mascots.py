#!/usr/bin/env python3
import cv2
import numpy as np
from rembg import remove
import os

def clean_alpha_channel(image_path, output_path):
    """
    Удаляет белые пятна внутри контура персонажа
    """
    # Загружаем изображение с альфа-каналом
    img = cv2.imread(image_path, cv2.IMREAD_UNCHANGED)
    
    if img.shape[2] == 4:  # Есть альфа-канал
        # Преобразуем в HSV для лучшего определения светлых областей
        hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
        
        # Создаем маску для светлых областей с низкой насыщенностью
        light_mask = cv2.inRange(hsv, np.array([0, 0, 200]), np.array([180, 30, 255]))
        
        # Находим границы альфа-канала
        alpha_channel = img[:, :, 3]
        _, alpha_binary = cv2.threshold(alpha_channel, 127, 255, cv2.THRESH_BINARY)
        
        # Находим контуры
        contours, _ = cv2.findContours(alpha_binary, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
        
        # Для каждого контура удаляем внутренние светлые пятна
        for contour in contours:
            # Создаем маску для области внутри контура
            mask = np.zeros_like(alpha_binary)
            cv2.drawContours(mask, [contour], -1, 255, -1)
            
            # Находим внутренние светлые области
            inner_light = cv2.bitwise_and(light_mask, mask)
            
            # Делаем эти области прозрачными
            img[:, :, 3][inner_light > 0] = 0
    
    # Сохраняем результат
    cv2.imwrite(output_path, img)
    print(f"Сохранено: {output_path}")

def process_mascots():
    # Пути к файлам
    input_image = "/home/ubuntu/AntiGem/references/1.webp"
    output_dir = "/tmp/znayka_merge/znayka_flutter/assets/images"
    
    # Создаем директорию, если не существует
    os.makedirs(output_dir, exist_ok=True)
    
    # Вырезаем мальчика
    print("Обработка мальчика...")
    boy_img = cv2.imread(input_image)
    boy_result = remove(boy_img, alpha_matting=True)
    
    # Вырезаем область мальчика
    boy_height, boy_width = boy_result.shape[:2]
    boy_cropped = boy_result[int(boy_height*0.1):int(boy_height*0.9), int(boy_width*0.1):int(boy_width*0.9)]
    cv2.imwrite(f"{output_dir}/boy_mascot_clean.png", boy_cropped)
    
    # Очищаем белые пятна
    clean_alpha_channel(f"{output_dir}/boy_mascot_clean.png", f"{output_dir}/boy_mascot_clean.png")
    
    # Вырезаем робота
    print("Обработка робота...")
    robot_img = cv2.imread(input_image)
    robot_result = remove(robot_img, alpha_matting=True)
    
    # Вырезаем область робота
    robot_height, robot_width = robot_result.shape[:2]
    robot_cropped = robot_result[int(robot_height*0.15):int(robot_height*0.85), int(robot_width*0.4):int(robot_width*0.7)]
    cv2.imwrite(f"{output_dir}/robot_mascot_clean.png", robot_cropped)
    
    # Очищаем белые пятна
    clean_alpha_channel(f"{output_dir}/robot_mascot_clean.png", f"{output_dir}/robot_mascot_clean.png")
    
    # Вырезаем котёнка
    print("Обработка котёнка...")
    cat_img = cv2.imread(input_image)
    cat_result = remove(cat_img, alpha_matting=True)
    
    # Вырезаем область котёнка со свитком
    cat_height, cat_width = cat_result.shape[:2]
    cat_cropped = cat_result[int(cat_height*0.65):int(cat_height*0.94), int(cat_width*0.82):int(cat_width*0.995)]
    cv2.imwrite(f"{output_dir}/cat_mascot_clean.png", cat_cropped)
    
    # Очищаем белые пятна
    clean_alpha_channel(f"{output_dir}/cat_mascot_clean.png", f"{output_dir}/cat_mascot_clean.png")
    
    print("Все персонажи обработаны!")

if __name__ == "__main__":
    process_mascots()