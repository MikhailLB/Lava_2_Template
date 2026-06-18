# Lava Safe Islands — описание игры

## Краткое описание
Connect-пазл под iOS (Flutter). Поле из каменных островков над лавой. Игрок
проводит **один непрерывный мост** от стартового флага через **все безопасные
островки** к финишному тотему, не пересекая лавовые разломы и разрушенные мосты.

По типу это «one-line / Hamiltonian path» головоломка (в духе LinkedIn *Zip*):
правило объясняется за секунду, но сложность честно растёт от уровня к уровню.

## Механика

**Цель уровня**
- Соединить мостами **все** островки в одну непрерывную цепочку.
- Старт — всегда на островке с **флагом**, финиш — на островке с **тотемом**.
- Маршрут должен пройти через каждый островок **ровно один раз** и закончиться
  на тотеме.

**Управление**
- Тянем пальцем от флага к соседнему островку — между ними строится мост.
- Тянем дальше — мост продолжается по соседним островкам (вверх/вниз/влево/вправо).
- Тянем назад на предыдущий островок — последний сегмент убирается (undo).
- Хватаем островок в середине пути — хвост обрезается, можно перепроложить.
- Быстрый свайп через клетку — промежуточный островок достраивается сам.

**Ограничения (барьеры)**
- **Лавовый разлом** — нельзя соединять два островка через этот разлом.
- **Разрушенный мост** — то же ограничение, второй визуальный тип барьера.
- Нельзя ходить по диагонали и заходить на островок дважды.

**Победа**
- Путь покрывает все островки и заканчивается на тотеме → уровень пройден,
  totem подсвечивается, появляется панель «LEVEL CLEARED» со звёздами.

**Звёзды**
- 3★ — пройдено без подсказок и сбросов.
- 2★ — использована подсказка (≤1).
- 1★ — несколько подсказок/сбросов.

## Уровни и прогресс
- 40 уровней, плавная кривая сложности: сетка растёт 3×3 → 4×4 → 5×4 → 5×5 →
  6×5 → 6×6, плотность лавовых разломов повышается.
- Генерация — детерминированная (seed = номер уровня) через self-avoiding walk,
  поэтому **каждый уровень гарантированно решаем** (проверяется тестом).
- Сохраняются открытые уровни и звёзды (`shared_preferences`).

## Экраны
- **Home** — лого (тотем), название, кнопки PLAY / LEVELS.
- **Level Select** — сетка уровней с замками и звёздами, общий счётчик звёзд.
- **Game** — HUD (назад, номер уровня, подсказка, рестарт), прогресс-бар
  «X / N islands», поле, панель победы.

## Атмосфера / эффекты (в коде, без доп. ассетов)
- Плавающие угольки, мягкое свечение под островками, контактные тени.
- Пульсирующее кольцо на «голове» пути + точки-подсказки на доступных соседях.
- Win-анимация тотема (свечение + scale-pop), всплывающая панель со звёздами.

---

# Используемые ассеты и промты

Все спрайты — PNG с прозрачным фоном, вид сверху (top-down), единый
вулканический стиль: тёмный базальт + оранжево-красное свечение лавы.
В проекте лежат в `assets/` (обрезаны по альфе и уменьшены; оригиналы —
в `_assets_raw/`).

**Общий стиль (префикс/суффикс к каждому промту):**
```
stylized 2D mobile game asset, hand-painted semi-realistic, top-down orthographic view,
dark volcanic basalt stone, warm lava glow rim light (orange/red), readable clean silhouette,
soft baked ambient-occlusion shadow, cohesive volcano theme, high detail, centered composition,
isolated on transparent background, PNG with alpha, no text, no watermark, no UI
```

## Островки (узлы поля)

`island_round.png` — основной круглый островок.
```
round basalt rock island platform seen from top, flat mossy ashen top surface,
cracked stone edges with faint glowing lava seams, [+ общий стиль]
```

`island_hex.png` — гексагональный островок.
```
hexagonal volcanic stone island platform, top-down, flat top, chipped basalt edges,
subtle ember cracks, [+ общий стиль]
```

`island_small.png` — маленький одиночный «пятачок».
```
small single round stepping-stone island, top-down, simple basalt rock,
minimal glowing cracks, [+ общий стиль]
```

`island_long.png` — вытянутый островок (в паке, для вариаций).
```
elongated rectangular rock island bridge platform, top-down, weathered basalt,
two flat ends, glowing lava cracks on sides, [+ общий стиль]
```

`island_L.png` — угловой/L-образный островок (в паке).
```
L-shaped volcanic rock island platform, top-down view, flat top surface,
rough cooled-lava edges, faint orange glow, [+ общий стиль]
```

`island_hub.png` — большой узловой островок с 4 «рукавами» (в паке).
```
large hub volcanic island platform with four connection edges, top-down,
flat central plateau, massive basalt rock, glowing lava fissures around base, [+ общий стиль]
```

## Мосты

`bridge_straight.png` — прямой мост между двумя островками (вертикальный,
с каменными опорами по краям; в движке поворачивается под любое направление).
```
straight stone-and-wood plank bridge between two rock anchors, top-down vertical,
old wooden planks with rope rails and stone supports at both ends, symmetric,
warm side lighting, [+ общий стиль]
```

`bridge_corner.png` — угловой мост (в паке; поворачивает соединение на 90°).
```
90-degree corner bridge piece, top-down, stone-and-wood planks turning a right angle,
matches straight bridge width and style, rope rails, [+ общий стиль]
```

`bridge_broken.png` — разрушенный мост (барьер: соединение невозможно).
```
broken collapsed plank bridge segment, top-down vertical, splintered missing planks
with a gap, charred wood, dangling ropes, falling into glowing lava below, [+ общий стиль]
```

## Барьеры

`lava_rift.png` — лавовый разлом (горизонтальная трещина; в движке поворачивается
поперёк перекрываемого прохода).
```
glowing lava fissure crack barrier, top-down, bright molten orange-yellow core,
dark cracked cooled-lava edges, seamless along its length, emissive glow, [+ общий стиль]
```

## Старт / финиш

`flag_start.png` — стартовый флаг на каменной опоре.
```
start banner flag planted on a small rock base, slightly top-down 3/4,
weathered teal cloth flag on a wooden pole to contrast lava, small stone anchor base,
[+ общий стиль]
```

`totem_finish.png` — финишный тотем (цель + лого игры).
```
volcanic stone tiki totem idol as a goal marker, slightly top-down 3/4,
stacked carved basalt faces, glowing molten eyes and mouth, small rock base,
imposing readable silhouette, [+ общий стиль]
```

## Фон

`bg_lava.png` — фон лавовой пещеры/вулкана (сгенерирован под игру).
```
dramatic volcanic cavern background from a high angle, dark basalt rock floor,
deep lava abyss with glowing orange-red rivers and cracks, floating embers and smoke haze,
warm rim lighting, darker calmer centre to leave room for gameplay,
painterly stylized casual mobile game art, no text no UI
```

---

## Технические заметки
- Сетка поля: квадратная клетка, мост рисуется от центра к центру островка,
  опоры моста ложатся на островки, повороты «пивотят» на островке.
- Лавовый разлом/разрушенный мост рисуются на ребре между двумя островками.
- Иконка приложения собрана из `totem_finish` + `bg_lava` (все размеры iOS).
