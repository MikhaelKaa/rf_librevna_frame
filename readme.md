# Корпус (рама) для LibreVNA

Рама для векторного анализатора цепей LibreVNA.

## Структура проекта

```
+-- readme.md                 # этот файл
+-- .clinerules               # правила проектирования корпуса и процесса
+-- LICENSE                   # лицензия проекта
+-- frame/                    # CAD-проект рамы: пластины, сборка, кабели, компоненты
+-- docs/                     # спеки размеров компонентов, компоновка, схема кабелей, рекомендации по печати
+-- scripts/                  # build.ps1 - генерация STL для 3D-печати (build/)
+-- foto/                     # фото прототипов
```

## Сборка STL

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1
```

Рендерит plate0/plate1/plate2 в `build/*.stl` через OpenSCAD.

## Прототип

Первая сборка:

![first_build](foto/first_build.jpg)

## Статус

Смоделированы 3 пластины с углублениями и опорными столбиками, сборка с компонентами
и кабелями (frame/main.scad), превью отдельных деталей (frame/previews.scad).

