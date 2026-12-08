/// Все пользовательские строки в одном месте (задел под локализацию).
abstract final class AppStrings {
  static const appTitle = 'Flashcards';

  // Общие
  static const save = 'Сохранить';
  static const cancel = 'Отмена';
  static const delete = 'Удалить';
  static const edit = 'Редактировать';
  static const retry = 'Повторить';
  static const toHome = 'На главный экран';
  static const statistics = 'Статистика';
  static const leave = 'Выйти';
  static const stay = 'Остаться';

  // Колоды
  static const myDecks = 'Мои колоды';
  static const newDeck = 'Новая колода';
  static const editDeck = 'Редактирование колоды';
  static const deckTitleLabel = 'Название';
  static const deckDescriptionLabel = 'Описание (необязательно)';
  static const emptyDecksTitle = 'Колод пока нет';
  static const emptyDecksMessage = 'Создайте первую колоду, чтобы начать учиться.';
  static const createFirstDeck = 'Создать первую колоду';
  static const deleteDeckTitle = 'Удалить колоду?';
  static String deleteDeckMessage(String title) =>
      'Колода «$title», все её карточки и прогресс будут удалены без возможности восстановления.';
  static const mastered = 'освоено';

  // Карточки
  static const newCard = 'Новая карточка';
  static const editCard = 'Редактирование карточки';
  static const addCard = 'Добавить карточку';
  static const frontLabel = 'Лицевая сторона (вопрос)';
  static const backLabel = 'Обратная сторона (ответ)';
  static const noCardsTitle = 'В колоде нет карточек';
  static const noCardsMessage = 'Добавьте карточки, чтобы начать обучение.';
  static const deleteCardTitle = 'Удалить карточку?';
  static const deleteCardMessage = 'Карточка и её прогресс будут удалены.';
  static const startStudy = 'Начать обучение';

  // Несохранённые изменения
  static const unsavedTitle = 'Выйти без сохранения?';
  static const unsavedMessage = 'Внесённые изменения будут потеряны.';

  // Ошибки и валидация
  static const errTitleEmpty = 'Введите название колоды';
  static const errTitleTooLong = 'Название не длиннее 100 символов';
  static const errDescriptionTooLong = 'Описание не длиннее 500 символов';
  static const errSideEmpty = 'Поле не может быть пустым';
  static const errSideTooLong = 'Не длиннее 1000 символов';
  static const errDeckNotFound = 'Колода не найдена';
  static const errCardNotFound = 'Карточка не найдена';
  static const errPageNotFound = 'Страница не найдена';
  static const errStorage = 'Не удалось прочитать или сохранить данные';
  static const errUnknown = 'Что-то пошло не так. Попробуйте ещё раз';

  // Заглушки следующих этапов
  static const comingSoon = 'Этот экран появится на следующем этапе';
}
