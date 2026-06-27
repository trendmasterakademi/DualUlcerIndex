# Dual Ulcer Index (MQL5)
### Multi-Directional Market Stress Indicator for MetaTrader 5

[TR] **Çift Yönlü Piyasa Stresi İndikatörü (MQL5)** - Alıcılar ve satıcılar için piyasa stresini ve riskini aynı anda ölçen yenilikçi MetaTrader 5 indikatörü.

---

## 📌 Overview / Genel Bakış

The **Ulcer Index (UI)** was originally created by Peter Martin in 1987 to measure downside risk (drawdown) and volatility of mutual funds. The traditional Ulcer Index only measures **downside stress** (risk for buyers/longs), completely ignoring the stress experienced by short sellers during strong bullish runs.

This **Dual Ulcer Index** is an advanced Forex Pro version developed for MetaTrader 5. It calculates and plots both **Long Stress (Downside Drawdown)** and **Short Stress (Upside Draw-up)** simultaneously in a separate window. 

*   **Long Stress (Blue Line):** Measures the stress level for buyers, representing how deep and long the price has fallen from its rolling peak.
*   **Short Stress (Red Line):** Measures the stress level for short sellers, representing how high the price has surged from its rolling bottom (short-squeeze stress).

---

## 📈 Mathematical Logic & Formula / Matematiksel Mantık

Traditional volatility indicators (like ATR or Standard Deviation) treat upward and downward price movements the same. The Dual Ulcer Index separates them and applies a **Root Mean Square (RMS)** calculation, which penalizes larger, rapid price movements more heavily (as stress increases quadratically with drawdown/draw-up size).

### 1. Long Stress (Buyer Drawdown)
For a lookback period $N$ (default: 14):
1.  Find the highest price in the last $N$ periods: $HighestHigh_N$
2.  Calculate the percentage drawdown from that peak:
    $$\text{Drawdown}_t = \left(\frac{HighestHigh_N - Price_t}{HighestHigh_N}\right) \times 100$$
3.  Calculate the quadratic mean (RMS) over the period $N$:
    $$\text{Long UI} = \sqrt{\frac{1}{N} \sum_{i=0}^{N-1} \text{Drawdown}_{t-i}^2}$$

### 2. Short Stress (Seller Draw-up)
For a lookback period $N$ (default: 14):
1.  Find the lowest price in the last $N$ periods: $LowestLow_N$
2.  Calculate the percentage draw-up from that bottom:
    $$\text{Drawup}_t = \left(\frac{Price_t - LowestLow_N}{LowestLow_N}\right) \times 100$$
3.  Calculate the quadratic mean (RMS) over the period $N$:
    $$\text{Short UI} = \sqrt{\frac{1}{N} \sum_{i=0}^{N-1} \text{Drawup}_{t-i}^2}$$

---

## 🛠️ Input Parameters / Girdi Parametreleri

*   **InpSource (Applied Price):** The price source used for calculation (Default: `PRICE_CLOSE`).
*   **InpLength (Period):** The lookback period for finding peaks and bottoms (Default: `14`).

---

## 💡 How to Trade with Dual Ulcer Index / Pratik Kullanım Rehberi

1.  **Spotting Market Bottoms (Panik Satış Tespiti):** 
    When the **Long Stress (Blue Line)** spikes to extreme highs, it indicates intense panic selling. A subsequent decline in the blue line from extreme levels often signals a high-probability reversal bottom.
2.  **Spotting Short Squeezes & Tops (Kısa Pozisyon Sıkışması Tespiti):** 
    When the **Short Stress (Red Line)** spikes sharply, it indicates that short sellers are under heavy stress due to a rapid price surge. Extreme peaks in the red line can signal overbought exhaustion or short squeeze tops.
3.  **Low Volatility / Consolidation Zones (Sıkışma Bölgeleri):** 
    When both the blue and red lines lay flat near `0.0`, it indicates a tight consolidation range or a perfect unilateral trend with zero retracements. Watch for a breakout!

---

## 📁 Repository Structure / Klasör Yapısı

*   `DualUlcerIndex.mq5`: The main MQL5 source code file for MetaTrader 5.
*   `.gitignore`: Prevents compiled `.ex5` binaries from cluttering the repository.
*   `README.md`: Technical documentation (this file).

---

## ⚖️ License
This project is open-source and available under the [MIT License](LICENSE).
