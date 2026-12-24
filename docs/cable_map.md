# Схема подключения кабелей

Назначение выходных портов USB хаба и кабели, идущие к приборам.
Размеры разъёмов - docs/usb_hub.md; модели кабелей - frame/power_cable.scad, frame/data_cable.scad.

## Выходные порты USB хаба (торец Y = usbhub_w)

Нумерация: порт 1 = Type-C, далее по порядку три Type-A (#1, #2, #3).
X - координата оси разъёма от края A (тот же край, что и DC 5V на входе; см. docs/usb_hub.md).

| Порт | Разъём    | X (мм) | Кабель                       | Другой конец кабеля      |
|------|-----------|--------|------------------------------|--------------------------|
| 1    | Type-C    | 16.5   | power_cable.scad             | разъём питания LibreVNA  |
| 2    | Type-A #1 | 36.5   | data_cable.scad              | USB Type-C LibreVNA      |
| 3    | Type-A #2 | 56.5   | (свободен)                   | -                        |
| 4    | Type-A #3 | 76.5   | data_cable.scad              | USB Type-C LibreCAL      |

## Примечания

- Порт 1: питание. power_cable.scad: конец Type-C в порт хаба, конец Barrel jack 3.5 mm в разъём питания LibreVNA (docs/librevna_b6l.md).
- Порт 2: данные VNA (ближайший к порту питания). data_cable.scad: конец Type-A в порт хаба, конец Type-C в USB разъём LibreVNA (docs/librevna_b6l.md).
- Порт 3: свободен (резерв).
- Порт 4: LibreCAL (крайний от края A). data_cable.scad: конец Type-A в порт хаба, конец Type-C в USB разъём LibreCAL (docs/librecal.md).
- Вход хаба DATA IN (Type-C, X = usbhub_l - 18.5 по docs/usb_hub.md): data_cable.scad: конец Type-C в DATA IN хаба, конец Type-A в выходной разъём USB Isolator (docs/usb_isolator.md). Вход DC 5V остаётся занятым кабелем питания (порт 1).

## Открытые вопросы

- [ ] Роль USB Isolator в цепи данных не зафиксирована (docs/usb_isolator.md). Включать ли его между хабом и LibreVNA/LibreCAL?
