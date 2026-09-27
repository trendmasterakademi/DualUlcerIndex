//+------------------------------------------------------------------+
//|                                             Dual_UlcerIndex.mq5  |
//|           Forex Pro Version (Long & Short Stress) - Gemini       |
//+------------------------------------------------------------------+
#property copyright "Gemini AI"
#property version   "1.00"

#property indicator_separate_window
#property indicator_buffers 11
#property indicator_plots   6

//--- 1. Histogram: Net Stress
#property indicator_label1  "Net Stress"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrMediumSeaGreen,clrOrangeRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- 2. Çizgi: Long UI (Alıcıların Stresi)
#property indicator_label2  "Long Stres (UI)"
#property indicator_type2   DRAW_COLOR_LINE
#property indicator_color2  clrDodgerBlue,clrSkyBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

//--- 3. Çizgi: Short UI (Satıcıların Stresi)
#property indicator_label3  "Short Stres (Inv UI)"
#property indicator_type3   DRAW_COLOR_LINE
#property indicator_color3  clrCrimson,clrLightPink
#property indicator_style3  STYLE_SOLID
#property indicator_width3  2

//--- 4. Sinyal Çizgisi
#property indicator_label4  "Signal"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrGold
#property indicator_style4  STYLE_SOLID
#property indicator_width4  1

//--- 5. Dinamik Bant (Üst)
#property indicator_label5  "Upper Band"
#property indicator_type5   DRAW_LINE
#property indicator_color5  clrDimGray
#property indicator_style5  STYLE_DASH
#property indicator_width5  1

//--- 6. Dinamik Bant (Alt)
#property indicator_label6  "Lower Band"
#property indicator_type6   DRAW_LINE
#property indicator_color6  clrDimGray
#property indicator_style6  STYLE_DASH
#property indicator_width6  1

//--- Referans Çizgisi (Kusursuz Trend Hattı)
#property indicator_level1  0.0
#property indicator_levelcolor clrGray
#property indicator_levelstyle STYLE_DASH

//--- Girdi Parametreleri
input ENUM_TIMEFRAMES InpTimeFrame = PERIOD_CURRENT; // Timeframe (MTF)
input ENUM_APPLIED_PRICE InpSource = PRICE_CLOSE; // Kaynak Fiyat (Genelde Close kullanılır)
input int InpLength = 14;                         // Hesaplama Periyodu
input int InpSignalPeriod = 9;                    // Sinyal Periyodu (SMA)
input int InpBandsPeriod = 20;                    // Dinamik Bant Periyodu
input double InpBandsDev = 2.0;                   // Bant Sapması

input bool InpAlertPopup = true;                  // Pop-up Alarm
input bool InpAlertPush = false;                  // Push Bildirim
input bool InpAlertEmail = false;                 // Email Gönder

//--- Bufferlar (Hafıza Dizileri)
double bufNetStress[];
double bufNetStressColor[];
double bufLongUI[];
double bufLongUIColor[];
double bufShortUI[];
double bufShortUIColor[];
double bufSignal[];
double bufUpperBand[];
double bufLowerBand[];
double bufSqDD[];
double bufSqDU[];

int handle_ma; // Kaynak fiyatı çekmek için kullanılacak Indicator Handle
int handle_mtf = INVALID_HANDLE; // MTF modunda kullanılacak Indicator Handle

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   SetIndexBuffer(0, bufNetStress, INDICATOR_DATA);
   SetIndexBuffer(1, bufNetStressColor, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, bufLongUI, INDICATOR_DATA);
   SetIndexBuffer(3, bufLongUIColor, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(4, bufShortUI, INDICATOR_DATA);
   SetIndexBuffer(5, bufShortUIColor, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(6, bufSignal, INDICATOR_DATA);
   SetIndexBuffer(7, bufUpperBand, INDICATOR_DATA);
   SetIndexBuffer(8, bufLowerBand, INDICATOR_DATA);
   SetIndexBuffer(9, bufSqDD, INDICATOR_CALCULATIONS);
   SetIndexBuffer(10, bufSqDU, INDICATOR_CALCULATIONS);
   
   IndicatorSetInteger(INDICATOR_DIGITS, 2);

   if(InpTimeFrame == PERIOD_CURRENT)
   {
      IndicatorSetString(INDICATOR_SHORTNAME, "Dual UI Pro (" + IntegerToString(InpLength) + ")");
      // Kaynak fiyatı okumak için 1 periyotluk SMA kullanıyoruz (InpSource uyumluluğu)
      handle_ma = iMA(_Symbol, PERIOD_CURRENT, 1, 0, MODE_SMA, InpSource);
      if(handle_ma == INVALID_HANDLE) return(INIT_FAILED);
   }
   else
   {
      string tf_str = EnumToString(InpTimeFrame);
      IndicatorSetString(INDICATOR_SHORTNAME, "Dual UI Pro MTF " + tf_str + " (" + IntegerToString(InpLength) + ")");
      // MTF Modu: İndikatörün kendisini çağırarak MTF verilerini background'da hazırlamasını sağlarız
      handle_mtf = iCustom(_Symbol, InpTimeFrame, "DualUlcerIndex", PERIOD_CURRENT, InpSource, InpLength, InpSignalPeriod, InpBandsPeriod, InpBandsDev, false, false, false);
      if(handle_mtf == INVALID_HANDLE) return(INIT_FAILED);
   }

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   if(handle_ma != INVALID_HANDLE) IndicatorRelease(handle_ma);
   if(handle_mtf != INVALID_HANDLE) IndicatorRelease(handle_mtf);
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[], const double &open[], const double &high[], const double &low[], const double &close[], const long &tick_volume[], const long &volume[], const int &spread[])
{
   if(rates_total < (InpLength * 2)) return(0);

   int start = prev_calculated - 1;
   if(start < InpLength - 1) start = InpLength - 1;

   // --- MULTI-TIMEFRAME MODU (BACKGROUND iCUSTOM) ---
   if(InpTimeFrame != PERIOD_CURRENT && handle_mtf != INVALID_HANDLE)
   {
      int to_copy = rates_total - start;
      if(to_copy <= 0) return(rates_total);

      // MTF verilerini saklamak için geçici diziler
      double t_net[], t_long[], t_short[], t_sig[], t_up[], t_dn[];
      ArraySetAsSeries(t_net, true); ArraySetAsSeries(t_long, true); ArraySetAsSeries(t_short, true);
      ArraySetAsSeries(t_sig, true); ArraySetAsSeries(t_up, true); ArraySetAsSeries(t_dn, true);

      // MTF'den son InpLength kadar veriyi çekmek yeterli olacaktır
      int mtf_copy_amount = to_copy + (InpLength * 5); // Güvenli marj

      if(CopyBuffer(handle_mtf, 0, 0, mtf_copy_amount, t_net) <= 0) return(0);
      CopyBuffer(handle_mtf, 2, 0, mtf_copy_amount, t_long);
      CopyBuffer(handle_mtf, 4, 0, mtf_copy_amount, t_short);
      CopyBuffer(handle_mtf, 6, 0, mtf_copy_amount, t_sig);
      CopyBuffer(handle_mtf, 7, 0, mtf_copy_amount, t_up);
      CopyBuffer(handle_mtf, 8, 0, mtf_copy_amount, t_dn);

      for(int i = start; i < rates_total; i++)
      {
         int mtf_shift = iBarShift(_Symbol, InpTimeFrame, time[i], false);

         if(mtf_shift >= 0 && mtf_shift < ArraySize(t_net))
         {
            bufNetStress[i] = t_net[mtf_shift];
            bufLongUI[i] = t_long[mtf_shift];
            bufShortUI[i] = t_short[mtf_shift];
            bufSignal[i] = t_sig[mtf_shift];
            bufUpperBand[i] = t_up[mtf_shift];
            bufLowerBand[i] = t_dn[mtf_shift];

            if(i > 0)
            {
               bufNetStressColor[i] = (bufNetStress[i] >= 0.0) ? 0 : 1;
               bufLongUIColor[i] = (bufLongUI[i] >= bufLongUI[i-1]) ? 0 : 1;
               bufShortUIColor[i] = (bufShortUI[i] >= bufShortUI[i-1]) ? 0 : 1;
            }
         }
      }
      return(rates_total);
   }
   // --- LOCAL TIMEFRAME MODU (NORMAL HESAPLAMA) ---

   double p_arr[]; // Fiyat dizisi
   ArraySetAsSeries(p_arr, true);
   int to_copy = rates_total - start;

   if(to_copy > 0 && CopyBuffer(handle_ma, 0, 0, to_copy, p_arr) < to_copy)
   {
      return(0); // Veri henüz hazır değil
   }

   // 1. AŞAMA: Drawdown (Long) ve Draw-up (Short) Karelerinin Hesaplanması
   for(int i = start; i < rates_total; i++)
   {
      double highest = -1.0;
      double lowest  = 99999999.0;
      
      // Kullanılan fiyat dizisi için doğru indexi hesapla
      int idx_p = rates_total - 1 - i;
      if (idx_p < 0 || idx_p >= to_copy) continue;

      double current_price = p_arr[idx_p];

      for(int j = 0; j < InpLength; j++)
      {
         if(high[i - j] > highest) highest = high[i - j];
         if(low[i - j] < lowest)  lowest  = low[i - j];
      }
      
      // LONG STRESİ (Geleneksel UI): Zirveden ne kadar düştük?
      if(highest > 0)
      {
         double drawdown = ((highest - current_price) / highest) * 100.0;
         bufSqDD[i] = drawdown * drawdown; 
      }
      else bufSqDD[i] = 0.0;
      
      // SHORT STRESİ (Ters UI): Dipten ne kadar sekti?
      if(lowest > 0 && lowest != 99999999.0)
      {
         double drawup = ((current_price - lowest) / lowest) * 100.0;
         bufSqDU[i] = drawup * drawup;
      }
      else bufSqDU[i] = 0.0;
   }

   // 2. AŞAMA: Ortalama Karekök (RMS) Hesabı, Net Stres ve Renkler
   int start_ui = prev_calculated - 1;
   if(start_ui < (InpLength * 2) - 2) start_ui = (InpLength * 2) - 2;

   for(int i = start_ui; i < rates_total; i++)
   {
      double sum_sq_dd = 0.0;
      double sum_sq_du = 0.0;
      
      for(int j = 0; j < InpLength; j++)
      {
         sum_sq_dd += bufSqDD[i - j];
         sum_sq_du += bufSqDU[i - j];
      }
      
      bufLongUI[i]  = MathSqrt(sum_sq_dd / (double)InpLength);
      bufShortUI[i] = MathSqrt(sum_sq_du / (double)InpLength);

      // Net Stress (Long - Short)
      bufNetStress[i] = bufLongUI[i] - bufShortUI[i];

      // Renk Atamaları (Trende göre koyu/açık)
      if(i > 0)
      {
         // Net Stress Histogram Rengi (0'ın üstüyse Yeşil, altıysa Kırmızı)
         bufNetStressColor[i] = (bufNetStress[i] >= 0.0) ? 0 : 1;

         // Long UI Çizgi Rengi (Artıyorsa koyu, azalıyorsa açık)
         bufLongUIColor[i] = (bufLongUI[i] >= bufLongUI[i-1]) ? 0 : 1;

         // Short UI Çizgi Rengi (Artıyorsa koyu, azalıyorsa açık)
         bufShortUIColor[i] = (bufShortUI[i] >= bufShortUI[i-1]) ? 0 : 1;
      }
      else
      {
         bufNetStressColor[i] = 0;
         bufLongUIColor[i] = 0;
         bufShortUIColor[i] = 0;
      }
   }

   // 3. AŞAMA: Sinyal (SMA) ve Dinamik Bantlar (Bollinger) Hesaplaması
   int start_bands = prev_calculated - 1;
   if(start_bands < (InpLength * 2) - 2 + MathMax(InpSignalPeriod, InpBandsPeriod))
      start_bands = (InpLength * 2) - 2 + MathMax(InpSignalPeriod, InpBandsPeriod);

   for(int i = start_bands; i < rates_total; i++)
   {
      // Sinyal Çizgisi (SMA of Net Stress)
      double sum_signal = 0.0;
      for(int j = 0; j < InpSignalPeriod; j++)
      {
         sum_signal += bufNetStress[i - j];
      }
      bufSignal[i] = sum_signal / (double)InpSignalPeriod;

      // Dinamik Bantlar (SMA & StdDev of Net Stress)
      double sum_bands = 0.0;
      for(int j = 0; j < InpBandsPeriod; j++)
      {
         sum_bands += bufNetStress[i - j];
      }
      double sma_bands = sum_bands / (double)InpBandsPeriod;

      double sum_sq_dev = 0.0;
      for(int j = 0; j < InpBandsPeriod; j++)
      {
         double dev = bufNetStress[i - j] - sma_bands;
         sum_sq_dev += (dev * dev);
      }
      double std_dev = MathSqrt(sum_sq_dev / (double)InpBandsPeriod);

      bufUpperBand[i] = sma_bands + (std_dev * InpBandsDev);
      bufLowerBand[i] = sma_bands - (std_dev * InpBandsDev);
   }

   // 4. AŞAMA: Alarm ve Bildirim Sistemi
   static datetime last_alert_time = 0;
   if(rates_total > 2 && (InpAlertPopup || InpAlertPush || InpAlertEmail))
   {
      // Yalnızca yeni bar açıldığında alarm kontrolü yap (Kapanmış bar üzerinden)
      if(time[rates_total - 1] > last_alert_time)
      {
         int last = rates_total - 2; // Son kapanmış bar
         int prev = rates_total - 3; // Ondan önceki bar

         string alert_msg = "";
         bool do_alert = false;

         // Kural 1: Long ve Short UI kesişimi
         if(bufLongUI[last] > bufShortUI[last] && bufLongUI[prev] <= bufShortUI[prev])
         {
            alert_msg = _Symbol + " [" + EnumToString(Period()) + "] Dual UI: Long Stress > Short Stress (Alıcılar baskı altında)";
            do_alert = true;
         }
         else if(bufShortUI[last] > bufLongUI[last] && bufShortUI[prev] <= bufLongUI[prev])
         {
            alert_msg = _Symbol + " [" + EnumToString(Period()) + "] Dual UI: Short Stress > Long Stress (Satıcılar baskı altında)";
            do_alert = true;
         }

         // Kural 2: Net Stress Bant Kırılımı (Aşırı Alım / Aşırı Satım)
         if(bufNetStress[last] > bufUpperBand[last] && bufNetStress[prev] <= bufUpperBand[prev])
         {
            alert_msg = _Symbol + " [" + EnumToString(Period()) + "] Dual UI: Net Stress Üst Bandı Kırdı! (Aşırı Alıcı Stresi)";
            do_alert = true;
         }
         else if(bufNetStress[last] < bufLowerBand[last] && bufNetStress[prev] >= bufLowerBand[prev])
         {
            alert_msg = _Symbol + " [" + EnumToString(Period()) + "] Dual UI: Net Stress Alt Bandı Kırdı! (Aşırı Satıcı Stresi)";
            do_alert = true;
         }

         if(do_alert)
         {
            if(InpAlertPopup) Alert(alert_msg);
            if(InpAlertPush)  SendNotification(alert_msg);
            if(InpAlertEmail) SendMail("Dual UI Alert", alert_msg);

            last_alert_time = time[rates_total - 1];
         }
      }
   }

   return(rates_total);
}
//+------------------------------------------------------------------+