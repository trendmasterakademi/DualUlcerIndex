//+------------------------------------------------------------------+
//|                                             Dual_UlcerIndex.mq5  |
//|           Forex Pro Version (Long & Short Stress) - Gemini       |
//+------------------------------------------------------------------+
#property copyright "Gemini AI"
#property version   "1.00"

#property indicator_separate_window
#property indicator_buffers 4
#property indicator_plots   2

//--- 1. Çizgi: Long UI (Alıcıların Stresi)
#property indicator_label1  "Long Stres (UI)"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- 2. Çizgi: Short UI (Satıcıların Stresi)
#property indicator_label2  "Short Stres (Inv UI)"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrCrimson
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

//--- Referans Çizgisi (Kusursuz Trend Hattı)
#property indicator_level1  0.0
#property indicator_levelcolor clrGray
#property indicator_levelstyle STYLE_DASH

//--- Girdi Parametreleri
input ENUM_APPLIED_PRICE InpSource = PRICE_CLOSE; // Kaynak Fiyat (Genelde Close kullanılır)
input int InpLength = 14;                         // Hesaplama Periyodu

//--- Bufferlar (Hafıza Dizileri)
double bufLongUI[];   // Ekrana çizilen Mavi Çizgi
double bufShortUI[];  // Ekrana çizilen Kırmızı Çizgi
double bufSqDD[];     // Arka plan: Long için Drawdown (Düşüş) kareleri
double bufSqDU[];     // Arka plan: Short için Draw-up (Yükseliş) kareleri

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   SetIndexBuffer(0, bufLongUI, INDICATOR_DATA);
   SetIndexBuffer(1, bufShortUI, INDICATOR_DATA);
   SetIndexBuffer(2, bufSqDD, INDICATOR_CALCULATIONS);
   SetIndexBuffer(3, bufSqDU, INDICATOR_CALCULATIONS);
   
   IndicatorSetInteger(INDICATOR_DIGITS, 2);
   IndicatorSetString(INDICATOR_SHORTNAME, "Dual UI (" + IntegerToString(InpLength) + ")");

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
{
   if(rates_total < (InpLength * 2)) return(0);

   int start = prev_calculated - 1;
   if(start < InpLength - 1) start = InpLength - 1;

   // 1. AŞAMA: Drawdown (Long) ve Draw-up (Short) Karelerinin Hesaplanması
   for(int i = start; i < rates_total; i++)
   {
      double highest = price[i];
      double lowest  = price[i];
      
      // Son 'InpLength' periyodundaki en yüksek (Highest) ve en düşük (Lowest) fiyatı bul
      for(int j = 0; j < InpLength; j++)
      {
         if(price[i - j] > highest) highest = price[i - j];
         if(price[i - j] < lowest)  lowest  = price[i - j];
      }
      
      // LONG STRESİ (Geleneksel UI): Zirveden ne kadar düştük?
      if(highest > 0)
      {
         // Düşüşü pozitif bir stres değeri olarak ölçüyoruz
         double drawdown = ((highest - price[i]) / highest) * 100.0;
         bufSqDD[i] = drawdown * drawdown; 
      }
      else bufSqDD[i] = 0.0;
      
      // SHORT STRESİ (Ters UI): Dipten ne kadar sekti?
      if(lowest > 0)
      {
         // Yükselişi pozitif bir stres değeri olarak ölçüyoruz
         double drawup = ((price[i] - lowest) / lowest) * 100.0;
         bufSqDU[i] = drawup * drawup;
      }
      else bufSqDU[i] = 0.0;
   }

   // 2. AŞAMA: Ortalama Karekök (RMS) Hesabı - İndikatör Çizgilerinin Oluşturulması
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
   }

   return(rates_total);
}
//+------------------------------------------------------------------+