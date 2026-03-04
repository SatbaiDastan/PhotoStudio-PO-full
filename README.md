# Photo Studio Management System

Полнофункциональная система управления фотостудией:
- `back/` — Node.js + Express + MongoDB API
- `front/` — Flutter-клиент (Android/iOS/Web/Desktop)

`web-site/` намеренно не описывается в этом README.

## Возможности

### Роли
- `client`: создание заказов, просмотр заказов, отзывы, просмотр shared gallery
- `photographer`: работа с назначенными заказами, расписание, галереи, отзывы
- `admin`: пользователи, услуги, заказы, отчеты, отзывы, выплаты фотографам

### Галереи (актуально)
- приватные галереи фотографа с загрузкой фото в Cloudinary
- публичная ссылка: `/gallery/:galleryId` (через Flutter web routing)
- настройки дизайна галереи (обложка, отступы, схема, типографика, раскладка)
- избранное клиента в публичной галерее (хранится в backend)
- отзывы из публичной галереи:
  - в адрес фотографа
  - в адрес студии/админа

## Технологии

### Backend (`back`)
- Node.js, Express 5
- MongoDB + Mongoose
- JWT auth (access + refresh)
- multer + Cloudinary (фото)
- nodemailer (email)
- PDFKit + csv-writer (экспорт отчетов)

### Frontend (`front`)
- Flutter 3 + Provider
- Dio/http
- fl_chart, table_calendar, intl
- shared_preferences, url_launcher, file_picker

## Структура проекта

```text
.
├─ back/
│  ├─ config/
│  ├─ controllers/
│  ├─ middleware/
│  ├─ models/
│  ├─ routes/
│  ├─ services/
│  ├─ utils/
│  └─ server.js
├─ front/
│  ├─ lib/
│  │  ├─ config/
│  │  ├─ models/
│  │  ├─ providers/
│  │  ├─ screens/
│  │  ├─ services/
│  │  ├─ theme/
│  │  └─ widgets/
│  └─ pubspec.yaml
└─ README.md
```

## Быстрый старт

## 1) Backend

```bash
cd back
npm install
```

Создай `back/.env`:

```env
PORT=5001
MONGO_URI=mongodb://localhost:27017/photostudio

JWT_SECRET=your_jwt_secret
JWT_REFRESH_SECRET=your_jwt_refresh_secret

CLOUDINARY_CLOUD_NAME=...
CLOUDINARY_API_KEY=...
CLOUDINARY_API_SECRET=...

SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=your@email.com
SMTP_PASSWORD=your_password_or_app_password
SMTP_FROM_NAME=Photo Studio
```

Запуск:

```bash
npm run dev
# или
npm start
```

Проверка:

```bash
curl http://localhost:5001/health
```

## 2) Frontend (Flutter)

```bash
cd front
flutter pub get
```

Проверь API URL в `front/lib/config/api_config.dart`:

```dart
static const String baseUrl = 'http://localhost:5001/api';
```

Запуск:

```bash
flutter run -d chrome
# или любая доступная платформа
```

## Основные API-модули

- `/api/auth` — регистрация, вход, refresh, forgot/reset password, me
- `/api/users` — управление пользователями (admin)
- `/api/services` — CRUD услуг (admin)
- `/api/orders` — CRUD заказов по ролям
- `/api/schedule` — расписание фотографов
- `/api/reviews` — отзывы по заказам
- `/api/reports` — summary/statistics, PDF/CSV, photographer-payments
- `/api/galleries` — галереи, фото, публичная галерея, избранное, feedback

### Важные gallery endpoints

- `GET /api/galleries/public/:galleryId`
- `GET /api/galleries/public/:galleryId/favorites?clientToken=...`
- `POST /api/galleries/public/:galleryId/favorites`
- `POST /api/galleries/public/:galleryId/feedback`
- `GET /api/galleries/feedback/photographer` (auth + photographer)
- `GET /api/galleries/feedback/admin` (auth + admin)

## Экранная карта Flutter (кратко)

- `screens/client/*` — кабинет клиента
- `screens/photographer/*` — кабинет фотографа (заказы, отзывы, галереи)
- `screens/admin/*` — админ-панель
- `screens/public/shared_gallery_screen.dart` — публичная галерея

## Скрипты

### Backend

```bash
cd back
npm run dev
npm start
```

### Frontend

```bash
cd front
flutter pub get
flutter run
flutter test
```  

## Примечания

- Для работы shared gallery и новых feedback/favorites обязательно перезапускай backend после изменений роутов.
- Если видишь `404` на `/api/galleries/public/.../feedback` или `/favorites` — почти всегда запущен старый backend-процесс.
