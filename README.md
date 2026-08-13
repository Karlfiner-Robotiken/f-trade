F‑Trade – Next‑Gen Trading Terminal

F‑Trade is a powerful, browser‑based trading terminal designed for Termux on Android.
It combines a sleek dark‑mode interface with simulated price feeds, manual trading, and fully automated trading bots that run right in your browser.

https://via.placeholder.com/800x400?text=F-Trade+Terminal

---

🚀 Features

· 📊 Real‑time Dashboard – Balance, open positions, win rate, and bot stats at a glance.
· 📈 Interactive Charts – Powered by Lightweight Charts with candlesticks, moving averages, and volume.
· 🤖 Trading Bots – Create and run automated strategies:
  · Martingale (double after loss)
  · MACD Crossover
  · RSI Reversal
  · Trend Following (MA)
  · Custom JavaScript logic
· ⚡ Auto‑Trade – Enable once, and your active bots will trade every 10 seconds.
· 💰 Funds Management – Deposit / withdraw simulation (with Stripe placeholder).
· 📜 Trade History – Full audit trail with export to CSV.
· 🔧 Settings – Customise default stake, risk, notifications, and API tokens.
· 💾 Local Storage – All data (trades, bots, settings) stays on your device – no cloud, no tracking.

---

📦 Installation (Termux)

1. Update packages and install dependencies:
   ```bash
   pkg update && pkg install python termux-open
   ```
2. Download and run the installer:
   ```bash
   curl -O https://raw.githubusercontent.com/yourusername/f-trade/main/install_f-trade.sh
   bash install_f-trade.sh
   ```
   Replace the URL with your actual script location if you host it elsewhere.
3. Choose how to open the app:
   · Option 1: Open directly in your default browser (termux-open).
   · Option 2: Start a local HTTP server (Python) – useful for accessing from other devices.
4. The app will open automatically in your browser.

---

🎮 Usage

Manual Trading

· Go to the Trade page.
· Select an asset (R_100, R_75, etc.), direction (Rise/Fall), stake, and duration.
· Click Place Order – the trade will settle after the chosen duration.

Creating a Bot

· Navigate to Bots → Create Bot.
· Give it a name, choose a strategy, set the asset, stake, duration, and optional parameters.
· Toggle Auto‑start to activate it immediately.
· Save – your bot will appear in the list.

Enabling Auto‑Trade

· Go to Settings → Trading Preferences.
· Toggle Auto‑Trade to ON.
· All active bots will now execute trades automatically every 10 seconds (with a 15‑second cooldown between trades per bot).

Viewing History

· The History page shows all closed trades with P&L, status, and timestamps.
· Use Export to download a CSV file of your entire trade history.

Managing Funds

· The Funds page lets you simulate deposits and withdrawals – useful for testing risk management.

---

🤖 Bot Strategies

Strategy Description
Martingale Doubles the stake after each loss; resets after a win. Configurable multiplier and max consecutive losses.
MACD Uses a simplified trend‑following logic (price vs. MA) – placeholder for full MACD calculation.
RSI Also uses price vs. MA – placeholder for RSI implementation.
Trend Follows the 20‑period simple moving average – CALL when price > MA, PUT when price < MA.
Custom Write your own decide(price, history) function in JavaScript.

All strategies use simulated price data – perfect for learning and testing without real money.

---

🗄️ Data Storage

F‑Trade stores everything in your browser’s localStorage using the f_ prefix:

· f_trades – all trade records
· f_bots – your bot configurations
· f_tx – deposit / withdrawal history
· f_settings – user preferences and profile
· f_deriv_token / f_app_id – API credentials (optional)

To reset all data, go to Settings → Danger Zone → Reset All Data.

---

🧹 Uninstall

To completely remove F‑Trade from your Termux:

```bash
rm -rf ~/f-trade
```

Your local storage data will persist in the browser until you clear it via the browser’s settings or the app’s reset function.

---

📄 License

MIT License – free to use, modify, and distribute.

---

❤️ Credits

· Built with Tailwind CSS, Lightweight Charts, and Font Awesome.
· Inspired by modern trading platforms and built for the Termux community.

---

🆘 Support

For issues, feature requests, or contributions, please open an issue on the GitHub repository.

Happy trading! 🚀
