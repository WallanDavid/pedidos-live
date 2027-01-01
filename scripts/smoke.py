"""Confere a demo de ponta a ponta. Uso: python scripts/smoke.py URL_DA_API"""

import json
import sys
import time
import urllib.error
import urllib.request
from datetime import date, timedelta

BASE = sys.argv[1].rstrip("/")
WAKE_UP = 120  # segundos; planos gratuitos demoram a acordar


def call(path, body=None):
    request = urllib.request.Request(
        BASE + path,
        data=json.dumps(body).encode() if body is not None else None,
        headers={"Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return response.status, json.load(response)
    except urllib.error.HTTPError as error:
        return error.code, None


def check(name, condition, detail=""):
    if not condition:
        sys.exit(f"FALHOU {name}: {detail}")
    print(f"OK {name}")


deadline = time.monotonic() + WAKE_UP
while True:
    try:
        status, clients = call("/clientes")
        if status == 200:
            break
        reason = f"HTTP {status}"
    except (OSError, ValueError) as error:
        reason = error
    if time.monotonic() > deadline:
        sys.exit(f"FALHOU: a API não respondeu em {WAKE_UP}s: {reason}")
    time.sleep(3)
check("clientes", clients)

_, products = call("/produtos")
product = next((p for p in products if p["estoque"] > 0), None)
check("produtos", product)

order = {"clienteId": clients[0]["id"], "itens": [{"produtoId": product["id"], "quantidade": 1}]}
status, created = call("/pedidos", order)
check("criar pedido", status == 201, f"HTTP {status}")
status, found = call(f"/pedidos/{created['id']}")
check("consultar pedido", status == 200 and found["id"] == created["id"], f"HTTP {status}")

order["itens"][0]["quantidade"] = product["estoque"] + 1
status, _ = call("/pedidos", order)
check("recusar pedido sem estoque", status == 422, f"HTTP {status}")

today = date.today()
period = f"dataInicio={today - timedelta(days=90)}&dataFim={today + timedelta(days=1)}"
status, ranking = call(f"/relatorios/top-clientes?{period}")
check("relatório", status == 200 and len(ranking) == 5, f"HTTP {status}: {ranking}")
