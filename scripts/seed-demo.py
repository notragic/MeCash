#!/usr/bin/env python3
"""Create synthetic demo data only, and refuse to overwrite any existing ledger."""
from pathlib import Path
from datetime import datetime, timezone, timedelta
import argparse, calendar, json, uuid

parser = argparse.ArgumentParser()
parser.add_argument('directory', help='Parent of the synthetic MeCash data folder')
args = parser.parse_args()
root = Path(args.directory).expanduser().resolve() / 'MeCash'
root.mkdir(parents=True, exist_ok=True)
ledger = root / 'ledger.json'
if ledger.exists():
    parser.error('Demo files already exist; choose a fresh directory.')
now = datetime.now().astimezone()
month = now.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
previous = (month - timedelta(days=1)).replace(day=1)
reference = datetime(2001, 1, 1, tzinfo=timezone.utc)
def stamp(date): return (date - reference).total_seconds()
def identifier(name): return str(uuid.uuid5(uuid.NAMESPACE_URL, 'https://mecash.example/demo/' + name)).upper()
# Synthetic cache only. The preview fetches real official rates when possible.
rates = dict(USD=90, EUR=100, RUB=1, GBP=120, CNY=12.5, INR=1.05, BRL=17,
             JPY=0.6, AUD=60, CAD=65, CHF=105, KRW=0.067, KZT=0.18, TRY=2.6, AED=24.5)
entries = []
def add(date, title, amount, kind, currency='RUB'):
    entries.append(dict(id=identifier(date.isoformat() + title), title=title, amount=amount,
        currency=currency, rubleAmount=round(amount*rates[currency], 2), exchangeRate=rates[currency],
        kind=kind, date=stamp(date), note='Synthetic demo entry'))
for day in range(1, calendar.monthrange(previous.year, previous.month)[1]+1):
    date = previous.replace(day=day, hour=13)
    title, amount = ('Rent', 32000) if day == 1 else ('Groceries', 4200) if day % 7 == 0 else ('Coffee and lunch', 480 + day % 5 * 170)
    add(date, title, amount, 'expense')
    if day in [2, 5, 9, 17, 25, 29]:
        add(date.replace(hour=17), 'Client project', [180, 320, 650, 420, 550, 160][[2,5,9,17,25,29].index(day)], 'income', 'USD')
    if day == 13: add(date.replace(hour=17), 'Consultation', 85, 'income', 'EUR')
for day in range(1, min(now.day, 7)+1):
    date = month.replace(day=day, hour=9)
    add(date, 'Coffee and lunch', 980, 'expense')
    add(date.replace(hour=10), 'Client project', 120 + day*30, 'income', 'USD')
entries.sort(key=lambda e: e['date'], reverse=True)
ledger_data = dict(entries=entries, exchangeRate=dict(rates=rates, updatedAt=stamp(month), fetchedAt=None))
with ledger.open('x', encoding='utf-8') as file: json.dump(ledger_data, file, ensure_ascii=False)
print(f'Created {len(entries)} synthetic entries in {root}')
