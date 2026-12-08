# Лабораторна робота № 5. CI/CD

Сторінка з попередньої лабораторної роботи. GitHub Actions перевіряє Dockerfile,
збирає образ і тестує відповіді nginx. Після перевірки образ публікується в
GitHub Container Registry, а перевірені HTML і CSS публікуються на GitHub Pages.

Локальний запуск:

```sh
docker build -t lab05-web .
docker run --rm -p 127.0.0.1:8080:80 lab05-web
```
