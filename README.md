# Previsão do Tempo — Flutter

App em Flutter que permite **buscar uma cidade** e exibir a **previsão do tempo** usando as APIs públicas da [Open-Meteo](https://open-meteo.com/) (sem chave de API).

Atividade avaliativa — Aula 9 · APIs remotas.

## Funcionalidades

- Busca de cidades por nome (API de Geocoding, até 10 resultados, em português)
- Condições atuais: temperatura, umidade relativa, precipitação, chuva e velocidade do vento
- Previsão hora a hora das próximas 24h: temperatura, probabilidade de precipitação e precipitação
- Previsão diária (7 dias): máxima, mínima, soma de precipitação e probabilidade máxima de chuva
- Estados de carregamento, erro (com "Tentar novamente") e lista vazia
- Puxar para atualizar (pull-to-refresh) e tema claro/escuro

## APIs utilizadas

```
https://geocoding-api.open-meteo.com/v1/search?name={cidade}&count=10&language=pt&format=json

https://api.open-meteo.com/v1/forecast?latitude={lat}&longitude={lon}
  &current=temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m
  &hourly=temperature_2m,precipitation_probability,precipitation,rain
  &daily=temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max
  &timezone=auto
```

> `timezone=auto` usa o fuso da cidade pesquisada (para cidades brasileiras do Sudeste é o mesmo que `America/Sao_Paulo`).

## Estrutura

```
lib/
├── main.dart                        # MaterialApp / tema
├── models/
│   ├── city.dart                    # Modelo da cidade (geocoding)
│   └── forecast.dart                # Modelos current / hourly / daily
├── services/
│   └── open_meteo_service.dart      # Chamadas HTTP às APIs
├── screens/
│   ├── search_screen.dart           # Tela de busca
│   └── forecast_screen.dart         # Tela de previsão
└── utils/
    └── format.dart                  # Formatação de datas e números
```

## Como executar

```bash
flutter pub get
flutter run
```

Plataformas: Android e Web (Chrome).

## Prints

| Tela inicial | Previsão |
|--------------|----------|
| ![Tela inicial](prints/inicio.png) | ![Previsão](prints/previsao.png) |
