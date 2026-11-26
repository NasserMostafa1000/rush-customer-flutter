# Features

كل مجلد هنا يمثل Feature مستقلاً باتباع Clean Architecture:

```
<feature>/
  data/datasources|models|repositories
  domain/entities|repositories|usecases
  presentation/pages|widgets|providers
```

المجلدات محفوظة بـ `.gitkeep` حتى يبدأ تنفيذ الـ Feature.

راجع [CONTRIBUTING.md](../../CONTRIBUTING.md) و [README.md](../../README.md) لطريقة الإضافة.
