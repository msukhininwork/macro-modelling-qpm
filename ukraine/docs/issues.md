# Журнал помилок і запусків

Сюди кожен записує знайдені помилки й результати запусків з нуля. Новий запис — зверху. Хто виправив, дописує рядок «Виправлено».

## Шаблон запису

    ## [дата] [що робили], [хто], коміт [перші 7 символів]
    - Середовище: MATLAB Online [версія], IRIS [версія]
    - Результат: [пройшло за N с / впало]
    - Помилка: [текст із Command Window]
    - Де: [файл, рядок]
    - Що пробували: [...]
    - Передано: [кому, дата]
    - Виправлено: [хто, коміт]

## Записи

## 2026-12-15 Model checks (a_checks.m), Sukhinin
- Result: all checks pass except the IRF sign of fuel inflation after an oil price shock (largest response negative)
- Where: `models/ua_model.model`, fuel equation (`- o5*l_roil_gap`)
- Checked with B: the minus follows NBU QPM eq. 4 (p. 15); the shock is temporary, so y-o-y fuel inflation turns negative after the peak
- Known limitation: fuel expectations are own fuel inflation, not headline inflation as in the NBU, which makes the negative part stronger
- Decision: equation not changed (scenario has `oilShock = 0`); explained in `docs/checks.md`

