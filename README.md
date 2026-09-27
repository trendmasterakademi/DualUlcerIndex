# Dual Ulcer Index (MQL5)
### Multi-Directional Market Stress Indicator for MetaTrader 5

[TR] **Çift Yönlü Piyasa Stresi İndikatörü (MQL5)** - Alıcılar ve satıcılar için piyasa stresini ve riskini aynı anda ölçen yenilikçi MetaTrader 5 indikatörü.

---

## 📌 Overview / Genel Bakış

The **Ulcer Index (UI)** was originally created by Peter Martin in 1987 to measure downside risk (drawdown) and volatility of mutual funds. The traditional Ulcer Index only measures **downside stress** (risk for buyers/longs), completely ignoring the stress experienced by short sellers during strong bullish runs.

This **Dual Ulcer Index (Pro Version)** is an advanced indicator developed for MetaTrader 5. It calculates and plots **Long Stress (Downside Drawdown)** and **Short Stress (Upside Draw-up)** simultaneously, while providing advanced visualization and alerting features to quickly identify market extremes and exhaustion points.

### 🔥 NEW Pro Features (Yeni Özellikler)
*   **Net Stress Histogram:** A color-coded histogram showing the net difference between Long and Short stress. (Green = Long stress dominates, Red = Short stress dominates).
*   **Color-Changing Lines:** The Long (Blue) and Short (Red) UI lines dynamically change to a lighter shade when stress is decreasing, providing an instant visual cue of momentum shift.
*   **Signal Line:** A smoothing Moving Average (SMA) applied to the Net Stress histogram to filter out noise and confirm trend changes.
*   **Dynamic Bollinger Bands:** Adaptive upper and lower bands applied to the Net Stress to mathematically identify overbought (extreme short stress) and oversold (extreme long stress) conditions without relying on fixed levels.
*   **Multi-Timeframe (MTF) Support:** Calculate and display the stress of a higher timeframe (e.g., H4 or D1) directly on your current lower timeframe chart without freezing the terminal.
*   **Advanced Alert System:** Get instant Pop-up, Push, or Email notifications when Long/Short lines cross or when the Net Stress breaks out of the Dynamic Bands.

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

### 3. Net Stress & Bands
*   **Net Stress** = `Long UI - Short UI`
*   **Signal Line** = `SMA(Net Stress, SignalPeriod)`
*   **Dynamic Bands** = `SMA(Net Stress, BandsPeriod) ± (StdDev(Net Stress) * BandsDev)`

---

## 🛠️ Input Parameters / Girdi Parametreleri

*   **InpTimeFrame:** The specific timeframe to calculate the indicator on (e.g. PERIOD_H4). Default is current timeframe.
*   **InpSource (Applied Price):** The price source used for calculation (Default: `PRICE_CLOSE`).
*   **InpLength (Period):** The lookback period for finding peaks and bottoms (Default: `14`).
*   **InpSignalPeriod:** Lookback period for the Signal Line SMA (Default: `9`).
*   **InpBandsPeriod:** Lookback period for Dynamic Bollinger Bands (Default: `20`).
*   **InpBandsDev:** Standard Deviation multiplier for the Bands (Default: `2.0`).
*   **InpAlertPopup / InpAlertPush / InpAlertEmail:** Toggle to enable/disable specific alert types.

---

## 💡 How to Trade with Dual Ulcer Index / Pratik Kullanım Rehberi

1.  **Spotting Market Bottoms (Panik Satış Tespiti):** 
    When the **Long Stress (Blue Line)** spikes to extreme highs and crosses above the Short Stress line, it indicates intense panic selling. The Net Stress Histogram will spike heavily into the green zone, often breaking the **Upper Dynamic Band**. A subsequent decline (Blue line turning light blue, or Histogram crossing below the Signal line) signals a high-probability reversal bottom.
2.  **Spotting Short Squeezes & Tops (Kısa Pozisyon Sıkışması Tespiti):** 
    When the **Short Stress (Red Line)** spikes sharply, it indicates short sellers are under heavy stress. Extreme peaks (Net Stress breaking the **Lower Dynamic Band**) can signal overbought exhaustion or short squeeze tops. Look for the Red line to turn pink as a sign the stress is easing.
3.  **Low Volatility / Consolidation Zones (Sıkışma Bölgeleri):** 
    When both the blue and red lines lay flat near `0.0` (and the histogram is flat), it indicates a tight consolidation range or a perfect unilateral trend with zero retracements. Watch for a breakout!

---

## 📁 Repository Structure / Klasör Yapısı

*   `DualUlcerIndex.mq5`: The main MQL5 source code file for MetaTrader 5.
*   `.gitignore`: Prevents compiled `.ex5` binaries from cluttering the repository.
*   `README.md`: Technical documentation (this file).

---

## ⚖️ License
This project is open-source and available under the [MIT License](LICENSE).
