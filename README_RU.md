# Heartgram — настоящее Flutter-приложение

Это **нативный мобильный проект Flutter**, не сайт и не PWA. Один код предназначен для Android и iOS. В стартовой версии реализованы:
- регистрация и вход по email/паролю через Firebase Authentication;
- создание профиля с отображаемым именем;
- поиск пользователя по точному username;
- личные чаты и сообщения в реальном времени через Cloud Firestore.

Фото, голосовые сообщения, группы, звонки и push-уведомления — следующие этапы, их здесь пока нет.

## Важно для запуска

Архив содержит исходный Flutter-проект, но не содержит сгенерированные папки `android/` и `ios/`, а также не содержит секретов/настроек вашего Firebase-проекта. Эти платформенные папки создаются командой `flutter create`.

### 1. Создать платформенные файлы
На компьютере или в облачной среде с установленным Flutter:
```bash
flutter create --platforms=android,ios .
```

### 2. Установить зависимости
```bash
flutter pub get
```

### 3. Подключить Firebase
Нужны Firebase-проект и зарегистрированные Android/iOS приложения. В корне проекта:
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```
Выбери свой Firebase-проект, затем Android и iOS. FlutterFire CLI создаст `lib/firebase_options.dart` с настоящими параметрами. Он заменит файл-заглушку в архиве.

В Firebase Console включи:
- Authentication → Sign-in method → Email/Password;
- Firestore Database → Create database.

Затем опубликуй правила из `firestore.rules` в Firestore → Rules.

### 4. Собрать Android APK
```bash
flutter build apk --release
```
APK появится в `build/app/outputs/flutter-apk/app-release.apk`.

### 5. Собрать iOS
iOS-сборка требует macOS и Xcode:
```bash
flutter build ios --release
```

## Если у тебя только Android-телефон
Flutter-проект можно редактировать как исходники, но стандартная Android-сборка Flutter требует Flutter SDK, Android SDK и Gradle. На одном телефоне это сложнее и не гарантировано. Практичный путь — облачная среда разработки/сборки, поддерживающая Flutter и Android SDK, либо компьютер. Не вводи пароли Firebase/Google в неизвестные сайты.

## Структура
- `lib/main.dart` — запуск приложения и тема.
- `lib/screens/` — экраны входа, списка чатов и переписки.
- `lib/services/` — Firebase Authentication и Firestore.
- `lib/firebase_options.dart` — заглушка, которую создаст FlutterFire CLI.
- `firestore.rules` — правила доступа к данным.

Не публикуй service account JSON или приватные ключи. Перед публичным запуском нужно усилить антиспам-защиту, добавить блокировки/жалобы, ограничения регистрации и проверить правила безопасности.
