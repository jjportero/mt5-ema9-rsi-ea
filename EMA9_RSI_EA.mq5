//+------------------------------------------------------------------+
//|                                                   EMA9_RSI_EA.mq5 |
//|                                          Example EA by jjportero  |
//|                              https://github.com/jjportero         |
//+------------------------------------------------------------------+
#property copyright "jjportero"
#property link      "https://github.com/jjportero"
#property version   "1.00"

//--- Input parameters
input int      EMA_Period    = 9;       // EMA period
input int      RSI_Period    = 14;      // RSI period
input double   RSI_Oversold  = 35.0;   // RSI oversold threshold (buy signal)
input double   RSI_Overbought= 65.0;   // RSI overbought threshold (sell signal)
input double   RiskPercent   = 1.0;    // Risk per trade (% of balance)
input double   SL_Points     = 150;    // Stop Loss in points
input double   TP_Points     = 300;    // Take Profit in points (1:2 ratio)
input int      MagicNumber   = 123456; // Magic number

//--- Indicator handles
int emaHandle;
int rsiHandle;

//+------------------------------------------------------------------+
//| Expert initialization                                            |
//+------------------------------------------------------------------+
int OnInit()
{
   emaHandle = iMA(_Symbol, PERIOD_CURRENT, EMA_Period, 0, MODE_EMA, PRICE_CLOSE);
   rsiHandle = iRSI(_Symbol, PERIOD_CURRENT, RSI_Period, PRICE_CLOSE);

   if(emaHandle == INVALID_HANDLE || rsiHandle == INVALID_HANDLE)
   {
      Print("Error creating indicator handles");
      return INIT_FAILED;
   }

   Print("EMA9 RSI EA initialized on ", _Symbol);
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization                                          |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(emaHandle);
   IndicatorRelease(rsiHandle);
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
   // Only trade on new bar
   static datetime lastBar = 0;
   datetime currentBar = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(currentBar == lastBar) return;
   lastBar = currentBar;

   // Skip if already have an open position
   if(HasOpenPosition()) return;

   // Get indicator values
   double ema[], rsi[];
   ArraySetAsSeries(ema, true);
   ArraySetAsSeries(rsi, true);

   if(CopyBuffer(emaHandle, 0, 0, 3, ema) < 3) return;
   if(CopyBuffer(rsiHandle, 0, 0, 3, rsi) < 3) return;

   double closeNow  = iClose(_Symbol, PERIOD_CURRENT, 1);
   double closePrev = iClose(_Symbol, PERIOD_CURRENT, 2);
   double emaNow    = ema[1];
   double emaPrev   = ema[2];
   double rsiNow    = rsi[1];

   // BUY: price crosses above EMA9 + RSI was oversold
   bool bullishCross = (closePrev < emaPrev) && (closeNow > emaNow);
   bool rsiConfirmBuy = (rsiNow > RSI_Oversold && rsiNow < 50);

   // SELL: price crosses below EMA9 + RSI was overbought
   bool bearishCross = (closePrev > emaPrev) && (closeNow < emaNow);
   bool rsiConfirmSell = (rsiNow < RSI_Overbought && rsiNow > 50);

   if(bullishCross && rsiConfirmBuy)
      OpenTrade(ORDER_TYPE_BUY);

   if(bearishCross && rsiConfirmSell)
      OpenTrade(ORDER_TYPE_SELL);
}

//+------------------------------------------------------------------+
//| Check for open position with magic number                        |
//+------------------------------------------------------------------+
bool HasOpenPosition()
{
   for(int i = 0; i < PositionsTotal(); i++)
   {
      if(PositionGetSymbol(i) == _Symbol &&
         PositionGetInteger(POSITION_MAGIC) == MagicNumber)
         return true;
   }
   return false;
}

//+------------------------------------------------------------------+
//| Calculate lot size based on risk percentage                      |
//+------------------------------------------------------------------+
double CalculateLotSize(double slPoints)
{
   double balance    = AccountInfoDouble(ACCOUNT_BALANCE);
   double riskAmount = balance * RiskPercent / 100.0;
   double tickValue  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize   = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double pointValue = tickValue * (_Point / tickSize);

   double lots = riskAmount / (slPoints * pointValue);
   lots = MathFloor(lots / SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP))
          * SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   lots = MathMax(lots, SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN));
   lots = MathMin(lots, SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX));

   return lots;
}

//+------------------------------------------------------------------+
//| Open a trade                                                     |
//+------------------------------------------------------------------+
void OpenTrade(ENUM_ORDER_TYPE type)
{
   MqlTradeRequest request = {};
   MqlTradeResult  result  = {};

   double price = (type == ORDER_TYPE_BUY)
                  ? SymbolInfoDouble(_Symbol, SYMBOL_ASK)
                  : SymbolInfoDouble(_Symbol, SYMBOL_BID);

   double sl, tp;
   if(type == ORDER_TYPE_BUY)
   {
      sl = price - SL_Points * _Point;
      tp = price + TP_Points * _Point;
   }
   else
   {
      sl = price + SL_Points * _Point;
      tp = price - TP_Points * _Point;
   }

   double lots = CalculateLotSize(SL_Points);

   request.action   = TRADE_ACTION_DEAL;
   request.symbol   = _Symbol;
   request.volume   = lots;
   request.type     = type;
   request.price    = price;
   request.sl       = sl;
   request.tp       = tp;
   request.magic    = MagicNumber;
   request.comment  = "EMA9_RSI_EA";
   request.deviation= 10;

   if(!OrderSend(request, result))
      Print("OrderSend failed: ", result.retcode, " - ", result.comment);
   else
      Print("Trade opened: ", EnumToString(type), " | Lots: ", lots,
            " | SL: ", sl, " | TP: ", tp);
}
//+------------------------------------------------------------------+
