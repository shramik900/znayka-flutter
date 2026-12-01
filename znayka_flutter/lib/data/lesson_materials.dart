class LessonMaterial {
  const LessonMaterial({
    required this.introduction,
    required this.rule,
    required this.example,
    required this.practiceHint,
  });

  final String introduction;
  final String rule;
  final String example;
  final String practiceHint;
}

LessonMaterial? lessonMaterialFor(String subject, String topic, int schoolClass) {
  if (subject == 'Математика') {
    if (topic.toLowerCase().contains('сложение и вычитание')) {
      final example = schoolClass == 1
          ? '4 + 3 = 7. Проверка: 7 − 3 = 4.'
          : schoolClass == 2
              ? '28 + 14 = 42. При сложении сначала складываем единицы, затем десятки.'
              : '8 + 5 = 13. При вычитании можно проверить результат обратным действием.';
      return LessonMaterial(
        introduction: 'Сложение помогает объединять количества, а вычитание — находить разность.',
        rule: 'При сложении числа называют слагаемыми, результат — суммой. При вычитании из уменьшаемого вычитают вычитаемое.',
        example: example,
        practiceHint: 'Реши пример и проверь его обратным действием.',
      );
    }
    if (topic.toLowerCase().contains('умножение') || topic.toLowerCase().contains('деление')) {
      return const LessonMaterial(
        introduction: 'Умножение — это удобная запись сложения одинаковых слагаемых. Деление помогает разделить количество на равные части.',
        rule: '3 × 4 означает взять число 4 три раза: 4 + 4 + 4 = 12. Деление проверяют умножением.',
        example: '6 × 7 = 42. Значит, 42 ÷ 7 = 6.',
        practiceHint: 'Назови произведение, а затем составь два связанных с ним примера на деление.',
      );
    }
    if (topic.toLowerCase().contains('дол') || topic.toLowerCase().contains('дроб')) {
      return const LessonMaterial(
        introduction: 'Дробь показывает, сколько равных частей целого мы рассматриваем.',
        rule: 'Знаменатель показывает, на сколько равных частей разделили целое, а числитель — сколько частей взяли.',
        example: '1/4 + 1/4 = 2/4 = 1/2. При одинаковых знаменателях складываем числители.',
        practiceHint: 'Нарисуй целое, раздели его на четыре равные части и закрась две.',
      );
    }
    if (topic.toLowerCase().contains('уравнен')) {
      return const LessonMaterial(
        introduction: 'Уравнение — равенство, содержащее неизвестное число.',
        rule: 'Чтобы найти неизвестное слагаемое, из суммы вычитают известное слагаемое. Обе части равенства должны оставаться равными.',
        example: 'x + 3 = 8. Тогда x = 8 − 3 = 5. Проверка: 5 + 3 = 8.',
        practiceHint: 'Найди неизвестное число и обязательно выполни проверку.',
      );
    }
  }

  if (subject == 'Русский язык') {
    if (topic.toLowerCase().contains('части речи') ||
        topic.toLowerCase().contains('имя существительное')) {
      return const LessonMaterial(
        introduction: 'Слова в русском языке распределяются по группам в зависимости от их значения и грамматических признаков.',
        rule: 'Имя существительное называет предмет и отвечает на вопросы «кто?» или «что?». Глагол обозначает действие, имя прилагательное — признак.',
        example: 'Книга (что?) — существительное; читать (что делать?) — глагол; интересная (какая?) — прилагательное.',
        practiceHint: 'Найди в предложении существительное, глагол и прилагательное.',
      );
    }
    if (topic.toLowerCase().contains('состав слова') ||
        topic.toLowerCase().contains('морфем') ||
        topic.toLowerCase().contains('корень')) {
      return const LessonMaterial(
        introduction: 'Слова могут состоять из значимых частей — морфем.',
        rule: 'Корень — главная общая часть родственных слов. Приставка стоит перед корнем, суффикс — после корня, окончание изменяет форму слова.',
        example: 'Лесной, лесник, перелесок — родственные слова с общим корнем -лес-.',
        practiceHint: 'Подбери два однокоренных слова и выдели в них общую часть.',
      );
    }
    if (topic.toLowerCase().contains('правописан') ||
        topic.toLowerCase().contains('орфограф')) {
      return const LessonMaterial(
        introduction: 'Орфография изучает правила правильного написания слов.',
        rule: 'В сочетаниях ЖИ–ШИ пишется И, а в сочетаниях ЧА–ЩА пишется А. Орфограмму нужно объяснять правилом.',
        example: 'ЖИВОТ, МАШИНА, ЧАЩА.',
        practiceHint: 'Найди орфограмму в слове и объясни, какое правило помогает написать его правильно.',
      );
    }
    if (topic.toLowerCase().contains('предложен')) {
      return const LessonMaterial(
        introduction: 'Предложение выражает законченную мысль. Слова в нём связаны по смыслу и грамматически.',
        rule: 'В конце предложения ставят точку, вопросительный или восклицательный знак. Грамматическую основу составляют главные члены предложения.',
        example: '«Ребята читают книгу.» Основа: ребята читают.',
        practiceHint: 'Составь предложение, подчеркни подлежащее и сказуемое.',
      );
    }
  }
  return null;
}
