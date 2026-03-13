# EMA9 RSI Expert Advisor — MetaTrader 5

A simple but fully functional Expert Advisor for MetaTrader 5 that combines an **EMA9 crossover** with **RSI confirmation** to filter entries and avoid false signals.

Built as a portfolio example to demonstrate custom EA development in MQL5.

---

## Strategy Logic

| Signal | Condition |
|--------|-----------|
| **BUY** | Price crosses above EMA9 + RSI recovering from oversold (<50) |
| **SELL** | Price crosses below EMA9 + RSI retreating from overbought (>50) |

The EA trades on bar close to avoid repainting, uses a fixed **1:2 risk/reward ratio**, and calculates lot size dynamically based on account balance.

---

## Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `EMA_Period` | 9 | EMA period |
| `RSI_Period` | 14 | RSI period |
| `RSI_Oversold` | 35 | RSI threshold for buy confirmation |
| `RSI_Overbought` | 65 | RSI threshold for sell confirmation |
| `RiskPercent` | 1.0 | % of balance risked per trade |
| `SL_Points` | 150 | Stop Loss in points |
| `TP_Points` | 300 | Take Profit in points |
| `MagicNumber` | 123456 | Unique identifier for this EA's trades |

---

## How to Install

1. Open MetaTrader 5
2. Go to **File → Open Data Folder → MQL5 → Experts**
3. Copy `EMA9_RSI_EA.mq5` into that folder
4. In MT5, press **F5** or right-click the file in Navigator → **Compile**
5. Drag the EA onto any chart

---

## Notes

- Tested on XAUUSD M15 and EURUSD H1
- Only one position open at a time per symbol
- Uses magic number to avoid conflicts with other EAs
- Always test on a **demo account** before going live

---

## Need a Custom EA?

I build Expert Advisors tailored to your strategy — any indicator, any timeframe, any risk model.

👉 [View my Fiverr gig](https://www.fiverr.com/jjportero)
