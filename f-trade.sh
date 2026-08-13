#!/data/data/com.termux/files/usr/bin/bash
# F-Trade Installer for Termux
# Renamed and refreshed version of X-Trade

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}   F-Trade Terminal Installer          ${NC}"
echo -e "${GREEN}========================================${NC}"

if [[ ! -d /data/data/com.termux ]]; then
    echo -e "${RED}This script is intended for Termux only.${NC}"
    exit 1
fi

echo -e "${YELLOW}Updating packages...${NC}"
pkg update -y
pkg install -y python 

INSTALL_DIR="$HOME/f-trade"
echo -e "${YELLOW}Creating directory: $INSTALL_DIR${NC}"
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR"

echo -e "${YELLOW}Writing F-Trade HTML file...${NC}"
cat > index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>F-Trade | Next-Gen Trading Terminal</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lightweight-charts@4.1.0/dist/lightweight-charts.standalone.production.js"></script>
    <script src="https://js.stripe.com/v3/"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&family=JetBrains+Mono:wght@400;500;600;700&display=swap" rel="stylesheet">
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        x: {
                            bg: '#050a14',
                            card: '#0a111f',
                            surface: '#0f1829',
                            border: '#1a2744',
                            borderHover: '#243656',
                            cyan: '#00f0ff',
                            cyanDim: 'rgba(0,240,255,0.1)',
                            cyanGlow: 'rgba(0,240,255,0.3)',
                            teal: '#00d4c8',
                            danger: '#ff3860',
                            dangerDim: 'rgba(255,56,96,0.1)',
                            warning: '#ffaa00',
                            purple: '#a855f7',
                            text: '#e2e8f0',
                            muted: '#64748b'
                        }
                    },
                    fontFamily: {
                        sans: ['Inter', 'system-ui', 'sans-serif'],
                        mono: ['JetBrains Mono', 'monospace']
                    }
                }
            }
        }
    </script>
    <style>
        * { scrollbar-width: thin; scrollbar-color: #1a2744 #050a14; }
        *::-webkit-scrollbar { width: 5px; height: 5px; }
        *::-webkit-scrollbar-track { background: #050a14; }
        *::-webkit-scrollbar-thumb { background: #1a2744; border-radius: 3px; }
        *::-webkit-scrollbar-thumb:hover { background: #243656; }
        body { font-family: 'Inter', sans-serif; background: #050a14; color: #e2e8f0; }
        .font-mono { font-family: 'JetBrains Mono', monospace; }

        .glass { background: rgba(10,17,31,0.85); backdrop-filter: blur(16px); border: 1px solid rgba(26,39,68,0.6); }
        .glass-hover:hover { border-color: rgba(0,240,255,0.3); box-shadow: 0 0 20px rgba(0,240,255,0.05); }

        .nav-item { transition: all 0.25s ease; border-left: 2px solid transparent; position: relative; }
        .nav-item::before { content: ''; position: absolute; left: 0; top: 50%; transform: translateY(-50%); width: 3px; height: 0; background: #00f0ff; transition: height 0.25s ease; border-radius: 0 2px 2px 0; }
        .nav-item:hover, .nav-item.active { background: rgba(0,240,255,0.04); color: #00f0ff; }
        .nav-item:hover::before, .nav-item.active::before { height: 60%; }

        .glow-text { text-shadow: 0 0 20px rgba(0,240,255,0.3); }
        .glow-border { box-shadow: 0 0 0 1px rgba(0,240,255,0.1), 0 0 20px rgba(0,240,255,0.05); }
        .glow-border-hover:hover { box-shadow: 0 0 0 1px rgba(0,240,255,0.2), 0 0 30px rgba(0,240,255,0.08); }

        .price-up { color: #00f0ff; }
        .price-down { color: #ff3860; }

        .pulse-dot { animation: pulse 2.5s cubic-bezier(0.4, 0, 0.6, 1) infinite; }
        @keyframes pulse { 0%, 100% { opacity: 1; box-shadow: 0 0 0 0 rgba(0,240,255,0.4); } 50% { opacity: 0.7; box-shadow: 0 0 0 6px rgba(0,240,255,0); } }

        .fade-in { animation: fadeIn 0.35s ease-out; }
        @keyframes fadeIn { from { opacity: 0; transform: translateY(12px); } to { opacity: 1; transform: translateY(0); } }

        .slide-up { animation: slideUp 0.4s ease-out; }
        @keyframes slideUp { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: translateY(0); } }

        .toast { animation: toastIn 0.35s cubic-bezier(0.16, 1, 0.3, 1); }
        @keyframes toastIn { from { transform: translateX(120%); opacity: 0; } to { transform: translateX(0); opacity: 1; } }

        .switch { position: relative; display: inline-block; width: 44px; height: 24px; }
        .switch input { opacity: 0; width: 0; height: 0; }
        .slider { position: absolute; cursor: pointer; inset: 0; background: #1a2744; transition: .3s; border-radius: 24px; }
        .slider::before { position: absolute; content: ""; height: 18px; width: 18px; left: 3px; bottom: 3px; background: #64748b; transition: .3s; border-radius: 50%; }
        input:checked + .slider { background: rgba(0,240,255,0.2); }
        input:checked + .slider::before { transform: translateX(20px); background: #00f0ff; box-shadow: 0 0 10px rgba(0,240,255,0.5); }

        .btn-cyan { background: linear-gradient(135deg, #00f0ff, #00d4c8); color: #050a14; font-weight: 700; transition: all 0.2s; }
        .btn-cyan:hover { transform: translateY(-1px); box-shadow: 0 4px 20px rgba(0,240,255,0.3); }
        .btn-cyan:active { transform: scale(0.98); }

        .btn-danger { background: linear-gradient(135deg, #ff3860, #ff6b8a); color: white; font-weight: 700; transition: all 0.2s; }
        .btn-danger:hover { transform: translateY(-1px); box-shadow: 0 4px 20px rgba(255,56,96,0.3); }

        input:focus, select:focus, textarea:focus { border-color: #00f0ff !important; outline: none !important; box-shadow: 0 0 0 3px rgba(0,240,255,0.1) !important; }

        .metric-glow { background: linear-gradient(135deg, rgba(0,240,255,0.03) 0%, rgba(10,17,31,0.8) 100%); }

        .tab-active { border-bottom: 2px solid #00f0ff; color: #00f0ff; text-shadow: 0 0 10px rgba(0,240,255,0.3); }

        .scanline { position: relative; overflow: hidden; }
        .scanline::after { content: ''; position: absolute; top: 0; left: 0; right: 0; height: 2px; background: rgba(0,240,255,0.1); animation: scan 4s linear infinite; pointer-events: none; }
        @keyframes scan { 0% { top: -2px; } 100% { top: 100%; } }

        .grid-bg { background-image: radial-gradient(circle at 1px 1px, rgba(0,240,255,0.03) 1px, transparent 0); background-size: 40px 40px; }
    </style>
</head>
<body class="bg-x-bg text-x-text min-h-screen overflow-hidden grid-bg">
    <div id="app" class="flex h-screen">
        <!-- Sidebar -->
        <aside id="sidebar" class="w-64 bg-x-card border-r border-x-border flex flex-col transition-all duration-300 z-50">
            <div class="p-5 border-b border-x-border flex items-center gap-3">
                <div class="w-9 h-9 rounded-lg bg-gradient-to-br from-x-cyan to-x-teal flex items-center justify-center font-black text-x-bg text-lg shadow-lg shadow-x-cyan/20">F</div>
                <span class="font-bold text-xl tracking-tight glow-text">F-Trade</span>
                <div class="ml-auto w-2 h-2 rounded-full bg-x-cyan pulse-dot"></div>
            </div>
            <nav class="flex-1 py-4 space-y-0.5 overflow-y-auto">
                <a href="#" onclick="go('dashboard');return false;" class="nav-item active flex items-center gap-3 px-5 py-3 text-sm font-medium text-x-muted" data-page="dashboard">
                    <i class="fas fa-chart-line w-5 text-center"></i> Dashboard
                </a>
                <a href="#" onclick="go('trade');return false;" class="nav-item flex items-center gap-3 px-5 py-3 text-sm font-medium text-x-muted" data-page="trade">
                    <i class="fas fa-exchange-alt w-5 text-center"></i> Trade
                </a>
                <a href="#" onclick="go('bots');return false;" class="nav-item flex items-center gap-3 px-5 py-3 text-sm font-medium text-x-muted" data-page="bots">
                    <i class="fas fa-robot w-5 text-center"></i> Bots
                </a>
                <a href="#" onclick="go('analysis');return false;" class="nav-item flex items-center gap-3 px-5 py-3 text-sm font-medium text-x-muted" data-page="analysis">
                    <i class="fas fa-microscope w-5 text-center"></i> Analysis
                </a>
                <a href="#" onclick="go('history');return false;" class="nav-item flex items-center gap-3 px-5 py-3 text-sm font-medium text-x-muted" data-page="history">
                    <i class="fas fa-history w-5 text-center"></i> History
                </a>
                <a href="#" onclick="go('funds');return false;" class="nav-item flex items-center gap-3 px-5 py-3 text-sm font-medium text-x-muted" data-page="funds">
                    <i class="fas fa-wallet w-5 text-center"></i> Funds
                </a>
                <a href="#" onclick="go('billing');return false;" class="nav-item flex items-center gap-3 px-5 py-3 text-sm font-medium text-x-muted" data-page="billing">
                    <i class="fas fa-credit-card w-5 text-center"></i> Billing
                </a>
                <a href="#" onclick="go('settings');return false;" class="nav-item flex items-center gap-3 px-5 py-3 text-sm font-medium text-x-muted" data-page="settings">
                    <i class="fas fa-cog w-5 text-center"></i> Settings
                </a>
            </nav>
            <div class="p-4 border-t border-x-border">
                <div class="glass rounded-lg p-3">
                    <div class="flex items-center justify-between mb-2">
                        <span class="text-xs text-x-muted">API</span>
                        <span id="apiStatus" class="text-xs font-medium text-x-cyan flex items-center gap-1"><span class="w-1.5 h-1.5 rounded-full bg-x-cyan pulse-dot"></span>Connected</span>
                    </div>
                    <div class="flex items-center justify-between">
                        <span class="text-xs text-x-muted">Latency</span>
                        <span id="latency" class="text-xs font-mono text-x-text">18ms</span>
                    </div>
                </div>
            </div>
        </aside>

        <!-- Main -->
        <main class="flex-1 flex flex-col min-w-0">
            <!-- Header -->
            <header class="h-16 bg-x-card/80 backdrop-blur-xl border-b border-x-border flex items-center justify-between px-6">
                <div class="flex items-center gap-4">
                    <button onclick="toggleSidebar()" class="lg:hidden text-x-muted hover:text-x-text"><i class="fas fa-bars"></i></button>
                    <div class="hidden md:flex items-center gap-6">
                        <div class="flex items-center gap-2">
                            <span class="text-sm text-x-muted">R_100</span>
                            <span id="hPrice100" class="text-lg font-mono font-bold text-x-cyan">--.--</span>
                            <span id="hChange100" class="text-xs px-2 py-0.5 rounded bg-x-cyanDim text-x-cyan">+0.00%</span>
                        </div>
                        <div class="h-6 w-px bg-x-border"></div>
                        <div class="flex items-center gap-2">
                            <span class="text-sm text-x-muted">R_75</span>
                            <span id="hPrice75" class="text-lg font-mono font-bold text-x-text">--.--</span>
                        </div>
                    </div>
                </div>
                <div class="flex items-center gap-4">
                    <div class="hidden sm:flex items-center gap-2 px-3 py-1.5 rounded-lg bg-x-surface border border-x-border">
                        <i class="fas fa-wallet text-x-cyan text-sm"></i>
                        <span class="text-sm font-mono font-medium" id="hBal">$10,000.00</span>
                    </div>
                    <button class="relative p-2 text-x-muted hover:text-x-text transition-colors">
                        <i class="fas fa-bell"></i>
                        <span class="absolute top-1 right-1 w-2 h-2 bg-x-danger rounded-full"></span>
                    </button>
                    <div class="flex items-center gap-2 cursor-pointer hover:bg-x-surface rounded-lg p-1.5 transition-colors" onclick="go('settings')">
                        <div id="hAvatar" class="w-8 h-8 rounded-full bg-gradient-to-br from-x-cyan to-x-purple flex items-center justify-center text-sm font-black text-x-bg">U</div>
                        <span id="hName" class="hidden md:block text-sm font-medium">User</span>
                    </div>
                </div>
            </header>

            <!-- Content -->
            <div id="content" class="flex-1 overflow-y-auto p-6"></div>
        </main>
    </div>

    <!-- Toasts -->
    <div id="toasts" class="fixed top-20 right-6 z-50 space-y-2 max-w-sm"></div>

    <script>
    // ==================== STATE (F-Trade) ====================
    const S = {
        page: 'dashboard',
        balance: 10000,
        trades: JSON.parse(localStorage.getItem('f_trades') || '[]'),
        transactions: JSON.parse(localStorage.getItem('f_tx') || '[]'),
        bots: JSON.parse(localStorage.getItem('f_bots') || '[]'),
        settings: JSON.parse(localStorage.getItem('f_settings') || JSON.stringify({
            theme: 'dark', notifications: true, autoTrade: false,
            riskPerTrade: 2, defaultStake: 10, soundEnabled: true,
            profile: { name: 'Trader', email: 'trader@f-trade.app', mobile: '' }
        })),
        ticks: {},
        priceHistory: {},   // asset -> array of {price, time}
        charts: {},
        ws: null,
        appId: '1089',
        botInterval: null   // for auto runner
    };

    // ==================== PERSISTENCE ====================
    function save(key, data) { localStorage.setItem('f_' + key, JSON.stringify(data)); }
    function load(key, def) { try { return JSON.parse(localStorage.getItem('f_' + key)) || def; } catch(e) { return def; } }

    // ==================== BALANCE & P&L ====================
    function getBalance() {
        const dep = S.transactions.filter(t => t.type === 'deposit' && t.status === 'completed').reduce((s,t) => s + t.amount, 0);
        const wit = S.transactions.filter(t => t.type === 'withdrawal' && t.status === 'completed').reduce((s,t) => s + t.amount, 0);
        const tradePL = S.trades.reduce((s,t) => s + (t.profit || 0), 0);
        return S.balance + dep - wit + tradePL;
    }

    function getEquity() { return getBalance(); }

    function getStats() {
        const closed = S.trades.filter(t => t.status !== 'open');
        const wins = closed.filter(t => t.status === 'won');
        const losses = closed.filter(t => t.status === 'lost');
        const totalPL = closed.reduce((s,t) => s + (t.profit || 0), 0);
        return {
            total: S.trades.length,
            open: S.trades.filter(t => t.status === 'open').length,
            wins: wins.length,
            losses: losses.length,
            winRate: closed.length ? Math.round((wins.length / closed.length) * 100) : 0,
            totalPL: totalPL,
            avgWin: wins.length ? wins.reduce((s,t) => s + (t.profit || 0), 0) / wins.length : 0,
            avgLoss: losses.length ? losses.reduce((s,t) => s + (t.profit || 0), 0) / losses.length : 0,
            bestTrade: closed.length ? Math.max(...closed.map(t => t.profit || 0)) : 0,
            worstTrade: closed.length ? Math.min(...closed.map(t => t.profit || 0)) : 0
        };
    }

    function updateHeader() {
        const bal = getBalance();
        const el = document.getElementById('hBal');
        if (el) el.textContent = '$' + bal.toFixed(2);
        const name = S.settings.profile?.name || 'User';
        const initial = name.charAt(0).toUpperCase();
        const av = document.getElementById('hAvatar');
        const nm = document.getElementById('hName');
        if (av) av.textContent = initial;
        if (nm) nm.textContent = name;
    }

    // ==================== TOASTS ====================
    function toast(msg, type = 'info') {
        const c = document.getElementById('toasts');
        const d = document.createElement('div');
        const styles = {
            success: 'border-x-cyan/30 bg-x-cyanDim text-x-cyan',
            error: 'border-x-danger/30 bg-x-dangerDim text-x-danger',
            warning: 'border-x-warning/30 bg-x-warning/10 text-x-warning',
            info: 'border-x-purple/30 bg-x-purple/10 text-x-purple'
        };
        const icons = { success: 'fa-check-circle', error: 'fa-exclamation-circle', warning: 'fa-exclamation-triangle', info: 'fa-info-circle' };
        d.className = `toast glass px-4 py-3 rounded-lg border ${styles[type]} flex items-center gap-3 min-w-[280px]`;
        d.innerHTML = `<i class="fas ${icons[type]}"></i><span class="text-sm font-medium">${msg}</span>`;
        c.appendChild(d);
        setTimeout(() => { d.style.opacity = '0'; d.style.transform = 'translateX(100%)'; setTimeout(() => d.remove(), 300); }, 4000);
    }

    // ==================== NAVIGATION ====================
    function go(page) {
        S.page = page;
        document.querySelectorAll('.nav-item').forEach(el => {
            el.classList.toggle('active', el.dataset.page === page);
            el.classList.toggle('text-x-cyan', el.dataset.page === page);
            el.classList.toggle('text-x-muted', el.dataset.page !== page);
        });
        const c = document.getElementById('content');
        c.innerHTML = '';
        c.className = 'flex-1 overflow-y-auto p-6 fade-in';
        switch(page) {
            case 'dashboard': renderDashboard(); break;
            case 'trade': renderTrade(); break;
            case 'bots': renderBots(); break;
            case 'analysis': renderAnalysis(); break;
            case 'history': renderHistory(); break;
            case 'funds': renderFunds(); break;
            case 'billing': renderBilling(); break;
            case 'settings': renderSettings(); break;
        }
        updateHeader();
    }

    function toggleSidebar() {
        const sb = document.getElementById('sidebar');
        sb.classList.toggle('-translate-x-full');
        sb.classList.toggle('absolute');
        sb.classList.toggle('h-full');
    }

    // ==================== CHART UTILS ====================
    function makeCandles(n, startPrice) {
        const data = [];
        let p = startPrice || 5000;
        const now = Math.floor(Date.now() / 1000);
        for (let i = 0; i < n; i++) {
            const change = (Math.random() - 0.48) * 15;
            const o = p;
            const c = p + change;
            const h = Math.max(o, c) + Math.random() * 8;
            const l = Math.min(o, c) - Math.random() * 8;
            p = c;
            data.push({ time: now - (n - i) * 60, open: o, high: h, low: l, close: c });
        }
        return data;
    }

    function ma(data, period) {
        const out = [];
        for (let i = period - 1; i < data.length; i++) {
            let s = 0;
            for (let j = 0; j < period; j++) s += data[i - j].close;
            out.push({ time: data[i].time, value: s / period });
        }
        return out;
    }

    function initChart(elId, candles, extras) {
        const el = document.getElementById(elId);
        if (!el) return null;
        const chart = LightweightCharts.createChart(el, {
            layout: { background: { color: 'transparent' }, textColor: '#64748b', fontFamily: 'JetBrains Mono' },
            grid: { vertLines: { color: '#0f1829' }, horzLines: { color: '#0f1829' } },
            crosshair: { mode: LightweightCharts.CrosshairMode.Normal, vertLine: { color: '#00f0ff', width: 1, style: 2, labelBackgroundColor: '#00f0ff' }, horzLine: { color: '#00f0ff', width: 1, style: 2 } },
            rightPriceScale: { borderColor: '#1a2744' },
            timeScale: { borderColor: '#1a2744', timeVisible: true },
            handleScroll: true, handleScale: true
        });
        const cs = chart.addCandlestickSeries({
            upColor: '#00f0ff', downColor: '#ff3860', borderUpColor: '#00f0ff', borderDownColor: '#ff3860',
            wickUpColor: '#00f0ff', wickDownColor: '#ff3860'
        });
        cs.setData(candles);
        if (extras) {
            if (extras.ma20) { const s = chart.addLineSeries({ color: '#00d4c8', lineWidth: 1, title: 'MA20' }); s.setData(ma(candles, 20)); }
            if (extras.ma50) { const s = chart.addLineSeries({ color: '#a855f7', lineWidth: 1, title: 'MA50' }); s.setData(ma(candles, 50)); }
            if (extras.vol) {
                const v = chart.addHistogramSeries({ color: '#00f0ff', priceFormat: { type: 'volume' }, priceScaleId: '' });
                v.priceScale().applyOptions({ scaleMargins: { top: 0.85, bottom: 0 } });
                v.setData(candles.map((d, i) => ({ time: d.time, value: Math.floor(Math.random() * 800 + 200), color: d.close >= d.open ? '#00f0ff30' : '#ff386030' })));
            }
        }
        chart.timeScale().fitContent();
        return chart;
    }

    // ==================== DASHBOARD ====================
    function renderDashboard() {
        const stats = getStats();
        const bal = getBalance();
        const eq = getEquity();
        document.getElementById('content').innerHTML = `
            <div class="space-y-6">
                <!-- Stats -->
                <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
                    <div class="metric-glow glass rounded-xl p-5 border border-x-border glow-border-hover transition-all cursor-pointer" onclick="go('funds')">
                        <div class="flex items-center justify-between mb-3">
                            <span class="text-sm text-x-muted">Balance</span>
                            <div class="w-8 h-8 rounded-lg bg-x-cyanDim flex items-center justify-center"><i class="fas fa-wallet text-x-cyan text-sm"></i></div>
                        </div>
                        <div class="text-2xl font-bold font-mono glow-text">$${bal.toFixed(2)}</div>
                        <div class="flex items-center gap-1 mt-2 text-xs text-x-cyan"><i class="fas fa-arrow-up"></i><span>Live</span></div>
                    </div>
                    <div class="metric-glow glass rounded-xl p-5 border border-x-border glow-border-hover transition-all">
                        <div class="flex items-center justify-between mb-3">
                            <span class="text-sm text-x-muted">Open Positions</span>
                            <div class="w-8 h-8 rounded-lg bg-x-purple/10 flex items-center justify-center"><i class="fas fa-chart-bar text-x-purple text-sm"></i></div>
                        </div>
                        <div class="text-2xl font-bold font-mono">${stats.open}</div>
                        <div class="flex items-center gap-1 mt-2 text-xs text-x-muted"><span>${stats.wins}W / ${stats.losses}L total</span></div>
                    </div>
                    <div class="metric-glow glass rounded-xl p-5 border border-x-border glow-border-hover transition-all">
                        <div class="flex items-center justify-between mb-3">
                            <span class="text-sm text-x-muted">Win Rate</span>
                            <div class="w-8 h-8 rounded-lg bg-x-cyanDim flex items-center justify-center"><i class="fas fa-trophy text-x-cyan text-sm"></i></div>
                        </div>
                        <div class="text-2xl font-bold font-mono">${stats.winRate}%</div>
                        <div class="flex items-center gap-1 mt-2 text-xs ${stats.totalPL >= 0 ? 'text-x-cyan' : 'text-x-danger'}"><span>${stats.totalPL >= 0 ? '+' : ''}$${stats.totalPL.toFixed(2)} P&L</span></div>
                    </div>
                    <div class="metric-glow glass rounded-xl p-5 border border-x-border glow-border-hover transition-all">
                        <div class="flex items-center justify-between mb-3">
                            <span class="text-sm text-x-muted">Active Bots</span>
                            <div class="w-8 h-8 rounded-lg bg-x-purple/10 flex items-center justify-center"><i class="fas fa-robot text-x-purple text-sm"></i></div>
                        </div>
                        <div class="text-2xl font-bold font-mono">${S.bots.filter(b => b.active).length}</div>
                        <div class="flex items-center gap-1 mt-2 text-xs text-x-muted"><span>of ${S.bots.length} total</span></div>
                    </div>
                </div>

                <!-- Charts Row -->
                <div class="grid grid-cols-1 lg:grid-cols-3 gap-4">
                    <div class="lg:col-span-2 glass rounded-xl border border-x-border p-4 scanline">
                        <div class="flex items-center justify-between mb-4">
                            <h3 class="font-semibold text-x-cyan"><i class="fas fa-chart-area mr-2"></i>Equity Curve</h3>
                            <div class="flex gap-2">
                                ${['1H','1D','1W','1M'].map(t => `<button class="px-3 py-1 text-xs rounded bg-x-surface border border-x-border hover:border-x-cyan transition-colors ${t==='1D'?'text-x-cyan border-x-cyan/50':''}">${t}</button>`).join('')}
                            </div>
                        </div>
                        <div id="dashChart" class="h-72"></div>
                    </div>
                    <div class="glass rounded-xl border border-x-border p-4">
                        <h3 class="font-semibold text-x-cyan mb-4"><i class="fas fa-pie-chart mr-2"></i>Distribution</h3>
                        <div id="distChart" class="h-48 flex items-end justify-center gap-6 pb-2">
                            <div class="flex flex-col items-center gap-2"><div class="w-14 bg-gradient-to-t from-x-cyan to-x-teal rounded-t-lg transition-all hover:opacity-80" style="height:140px"></div><span class="text-xs text-x-muted">V100</span><span class="text-xs font-mono">45%</span></div>
                            <div class="flex flex-col items-center gap-2"><div class="w-14 bg-gradient-to-t from-x-purple to-x-cyan rounded-t-lg transition-all hover:opacity-80" style="height:95px"></div><span class="text-xs text-x-muted">V75</span><span class="text-xs font-mono">30%</span></div>
                            <div class="flex flex-col items-center gap-2"><div class="w-14 bg-gradient-to-t from-x-warning to-x-cyan rounded-t-lg transition-all hover:opacity-80" style="height:75px"></div><span class="text-xs text-x-muted">V50</span><span class="text-xs font-mono">25%</span></div>
                        </div>
                    </div>
                </div>

                <!-- Recent & Quick -->
                <div class="grid grid-cols-1 lg:grid-cols-3 gap-4">
                    <div class="lg:col-span-2 glass rounded-xl border border-x-border p-4">
                        <div class="flex items-center justify-between mb-4">
                            <h3 class="font-semibold text-x-cyan"><i class="fas fa-list mr-2"></i>Recent Trades</h3>
                            <button onclick="go('history')" class="text-xs text-x-cyan hover:underline">View All</button>
                        </div>
                        <div class="overflow-x-auto">
                            <table class="w-full text-sm">
                                <thead><tr class="text-x-muted border-b border-x-border"><th class="text-left py-2 font-medium">Asset</th><th class="text-left py-2 font-medium">Type</th><th class="text-left py-2 font-medium">Stake</th><th class="text-left py-2 font-medium">P&L</th><th class="text-left py-2 font-medium">Status</th><th class="text-left py-2 font-medium">Time</th></tr></thead>
                                <tbody>${S.trades.slice(0,6).map(t => `
                                    <tr class="border-b border-x-border/40 hover:bg-x-surface/40 transition-colors">
                                        <td class="py-3 font-mono text-x-cyan">${t.asset}</td>
                                        <td class="py-3"><span class="px-2 py-0.5 rounded text-xs ${t.type==='CALL'?'bg-x-cyanDim text-x-cyan':'bg-x-dangerDim text-x-danger'}">${t.type==='CALL'?'Rise':'Fall'}</span></td>
                                        <td class="py-3 font-mono">$${t.stake.toFixed(2)}</td>
                                        <td class="py-3 font-mono ${(t.profit||0)>=0?'text-x-cyan':'text-x-danger'}">${(t.profit||0)>=0?'+':''}$${(t.profit||0).toFixed(2)}</td>
                                        <td class="py-3"><span class="px-2 py-0.5 rounded text-xs ${t.status==='won'?'bg-x-cyanDim text-x-cyan':t.status==='lost'?'bg-x-dangerDim text-x-danger':'bg-x-warning/10 text-x-warning'}">${t.status}</span></td>
                                        <td class="py-3 text-x-muted text-xs">${new Date(t.time).toLocaleTimeString()}</td>
                                    </tr>`).join('') || '<tr><td colspan="6" class="py-8 text-center text-x-muted">No trades yet</td></tr>'}</tbody>
                            </table>
                        </div>
                    </div>
                    <div class="glass rounded-xl border border-x-border p-4">
                        <h3 class="font-semibold text-x-cyan mb-4"><i class="fas fa-bolt mr-2"></i>Quick Trade</h3>
                        <div class="space-y-3">
                            <div><label class="text-xs text-x-muted block mb-1">Asset</label>
                                <select id="qAsset" class="w-full rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border">${['R_100','R_75','R_50','R_25','R_10'].map(a => `<option value="${a}">${a}</option>`).join('')}</select>
                            </div>
                            <div><label class="text-xs text-x-muted block mb-1">Stake ($)</label><input type="number" id="qStake" value="10" min="1" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div>
                            <div><label class="text-xs text-x-muted block mb-1">Duration</label>
                                <div class="grid grid-cols-3 gap-2">${[1,5,10].map(d => `<button onclick="qDur=${d}" class="q-dur-btn py-2 rounded-lg bg-x-surface border border-x-border text-xs hover:border-x-cyan transition-colors ${d===5?'border-x-cyan/50 text-x-cyan':''}" data-dur="${d}">${d} Tick${d>1?'s':''}</button>`).join('')}</div>
                            </div>
                            <div class="grid grid-cols-2 gap-2 pt-2">
                                <button onclick="qTrade('CALL')" class="btn-cyan py-3 rounded-lg text-sm"><i class="fas fa-arrow-up mr-1"></i>Rise</button>
                                <button onclick="qTrade('PUT')" class="btn-danger py-3 rounded-lg text-sm"><i class="fas fa-arrow-down mr-1"></i>Fall</button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>`;

        setTimeout(() => {
            const data = makeCandles(100, 5000);
            S.charts.dash = initChart('dashChart', data, { ma20: true, ma50: true });
        }, 50);
    }

    let qDur = 5;
    document.addEventListener('click', e => {
        if (e.target.classList.contains('q-dur-btn')) {
            qDur = parseInt(e.target.dataset.dur);
            document.querySelectorAll('.q-dur-btn').forEach(b => {
                b.classList.toggle('border-x-cyan/50', parseInt(b.dataset.dur) === qDur);
                b.classList.toggle('text-x-cyan', parseInt(b.dataset.dur) === qDur);
            });
        }
    });

    function qTrade(type) {
        const asset = document.getElementById('qAsset').value;
        const stake = parseFloat(document.getElementById('qStake').value) || 10;
        const bal = getBalance();
        if (stake > bal) { toast('Insufficient balance', 'error'); return; }

        const trade = { id: Date.now(), asset, type, stake, duration: qDur, durationUnit: 't', time: Date.now(), status: 'open', entryPrice: S.ticks[asset]?.price || (5000 + Math.random()*100) };
        S.trades.unshift(trade);
        save('trades', S.trades);
        toast(`${type==='CALL'?'Rise':'Fall'} opened on ${asset}`, 'success');
        if (S.page === 'dashboard') renderDashboard();

        setTimeout(() => {
            const won = Math.random() > 0.45;
            trade.status = won ? 'won' : 'lost';
            trade.profit = won ? stake * 0.95 : -stake;
            trade.exitPrice = trade.entryPrice * (1 + (Math.random()-0.5)*0.02);
            trade.closeTime = Date.now();
            save('trades', S.trades);
            updateHeader();
            if (S.page === 'dashboard') renderDashboard();
            if (S.page === 'history') renderHistory();
            toast(`Closed: ${won?'Won +':'Lost '}$${Math.abs(trade.profit).toFixed(2)}`, won?'success':'error');
        }, qDur * 600);
    }

    // ==================== TRADE ====================
    function renderTrade() {
        document.getElementById('content').innerHTML = `
            <div class="grid grid-cols-1 lg:grid-cols-3 gap-4 h-full">
                <div class="lg:col-span-2 glass rounded-xl border border-x-border flex flex-col scanline">
                    <div class="flex items-center justify-between p-4 border-b border-x-border">
                        <div class="flex items-center gap-4">
                            <select id="tSym" onchange="tChangeSym()" class="rounded-lg px-3 py-1.5 text-sm font-mono font-medium bg-x-bg border border-x-border">
                                ${['R_100','R_75','R_50','R_25','R_10'].map(s => `<option value="${s}">${s}</option>`).join('')}
                            </select>
                            <div class="flex items-center gap-2">
                                <span id="tPrice" class="text-2xl font-mono font-bold text-x-cyan glow-text">--.--</span>
                                <span id="tChange" class="text-xs px-2 py-0.5 rounded bg-x-cyanDim text-x-cyan">+0.00%</span>
                            </div>
                        </div>
                        <div class="flex gap-2">
                            ${['1m','5m','15m','1h'].map((tf,i) => `<button onclick="tTF='${tf}'" class="tf-btn px-2 py-1 text-xs rounded border transition-colors ${i===1?'bg-x-cyan text-x-bg border-x-cyan font-bold':'bg-x-surface border-x-border text-x-muted hover:text-x-text'}" data-tf="${tf}">${tf}</button>`).join('')}
                        </div>
                    </div>
                    <div id="tChart" class="flex-1 min-h-[420px]"></div>
                    <div class="p-3 border-t border-x-border flex gap-6 text-xs text-x-muted font-mono">
                        <span>O: <span id="tO" class="text-x-text">--</span></span>
                        <span>H: <span id="tH" class="text-x-text">--</span></span>
                        <span>L: <span id="tL" class="text-x-text">--</span></span>
                        <span>C: <span id="tC" class="text-x-text">--</span></span>
                        <span class="ml-auto">Vol: <span class="text-x-text">--</span></span>
                    </div>
                </div>

                <div class="glass rounded-xl border border-x-border p-4 space-y-4">
                    <div class="flex gap-2 border-b border-x-border pb-3">
                        <button class="flex-1 py-2 text-sm font-medium text-x-cyan border-b-2 border-x-cyan">Rise/Fall</button>
                        <button class="flex-1 py-2 text-sm font-medium text-x-muted hover:text-x-text">Higher/Lower</button>
                        <button class="flex-1 py-2 text-sm font-medium text-x-muted hover:text-x-text">Touch</button>
                    </div>

                    <div class="space-y-3">
                        <div><label class="text-xs text-x-muted block mb-1">Market</label>
                            <select id="oSym" class="w-full rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border">${['R_100','R_75','R_50'].map(s => `<option value="${s}">${s}</option>`).join('')}</select>
                        </div>
                        <div><label class="text-xs text-x-muted block mb-1">Direction</label>
                            <div class="grid grid-cols-2 gap-2">
                                <button onclick="setDir('CALL')" id="dirCall" class="py-2 rounded-lg bg-x-cyanDim border border-x-cyan text-x-cyan text-sm font-bold">Rise</button>
                                <button onclick="setDir('PUT')" id="dirPut" class="py-2 rounded-lg bg-x-surface border border-x-border text-x-muted text-sm font-medium hover:text-x-text">Fall</button>
                            </div>
                        </div>
                        <div><label class="text-xs text-x-muted block mb-1">Stake ($)</label>
                            <div class="flex gap-2">
                                <input type="number" id="oStake" value="10" min="1" class="flex-1 rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border" oninput="updateOPay()">
                                <button onclick="adjStake(-1)" class="px-3 py-2 rounded-lg bg-x-surface border border-x-border hover:border-x-cyan text-xs">-</button>
                                <button onclick="adjStake(1)" class="px-3 py-2 rounded-lg bg-x-surface border border-x-border hover:border-x-cyan text-xs">+</button>
                            </div>
                        </div>
                        <div><label class="text-xs text-x-muted block mb-1">Duration</label>
                            <div class="grid grid-cols-2 gap-2">
                                <input type="number" id="oDur" value="5" min="1" class="rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border">
                                <select id="oDurU" class="rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border"><option value="t">Ticks</option><option value="s">Seconds</option><option value="m">Minutes</option></select>
                            </div>
                        </div>
                        <div class="bg-x-surface rounded-lg p-3 space-y-2 border border-x-border">
                            <div class="flex justify-between text-sm"><span class="text-x-muted">Payout</span><span class="font-mono text-x-cyan">$<span id="oPay">19.50</span></span></div>
                            <div class="flex justify-between text-sm"><span class="text-x-muted">Profit</span><span class="font-mono text-x-cyan">+$<span id="oProf">9.50</span></span></div>
                            <div class="flex justify-between text-sm"><span class="text-x-muted">Return</span><span class="font-mono text-x-cyan">95%</span></div>
                        </div>
                        <button onclick="placeOrder()" id="oBtn" class="w-full py-3 rounded-lg btn-cyan text-sm"><i class="fas fa-lock mr-2"></i>Place Order</button>
                    </div>

                    <div class="pt-4 border-t border-x-border">
                        <h4 class="text-sm font-medium mb-2 text-x-cyan">Open Positions (${S.trades.filter(t => t.status === 'open').length})</h4>
                        <div id="openList" class="space-y-2 max-h-52 overflow-y-auto">${renderOpenList()}</div>
                    </div>
                </div>
            </div>`;

        setTimeout(() => {
            const data = makeCandles(200, 5000);
            S.charts.trade = initChart('tChart', data, { ma20: true, ma50: true, vol: true });
            if (S.charts.trade) {
                S.charts.trade.subscribeCrosshairMove(p => {
                    if (p.time) {
                        const d = data.find(x => x.time === p.time);
                        if (d) { document.getElementById('tO').textContent = d.open.toFixed(2); document.getElementById('tH').textContent = d.high.toFixed(2); document.getElementById('tL').textContent = d.low.toFixed(2); document.getElementById('tC').textContent = d.close.toFixed(2); }
                    }
                });
            }
        }, 50);
    }

    let tDir = 'CALL';
    function setDir(d) {
        tDir = d;
        document.getElementById('dirCall').className = `py-2 rounded-lg border text-sm font-bold ${d==='CALL'?'bg-x-cyanDim border-x-cyan text-x-cyan':'bg-x-surface border-x-border text-x-muted hover:text-x-text'}`;
        document.getElementById('dirPut').className = `py-2 rounded-lg border text-sm font-bold ${d==='PUT'?'bg-x-dangerDim border-x-danger text-x-danger':'bg-x-surface border-x-border text-x-muted hover:text-x-text'}`;
        document.getElementById('oBtn').className = `w-full py-3 rounded-lg text-sm font-bold transition-all ${d==='CALL'?'btn-cyan':'btn-danger'}`;
        document.getElementById('oBtn').innerHTML = `<i class="fas fa-${d==='CALL'?'arrow-up':'arrow-down'} mr-2"></i>${d==='CALL'?'Buy Rise':'Buy Fall'}`;
    }

    function adjStake(d) { const el = document.getElementById('oStake'); el.value = Math.max(1, parseFloat(el.value) + d); updateOPay(); }
    function updateOPay() { const s = parseFloat(document.getElementById('oStake')?.value) || 10; document.getElementById('oPay').textContent = (s*1.95).toFixed(2); document.getElementById('oProf').textContent = (s*0.95).toFixed(2); }

    function placeOrder() {
        const sym = document.getElementById('oSym').value;
        const stake = parseFloat(document.getElementById('oStake').value) || 10;
        const dur = parseInt(document.getElementById('oDur').value) || 5;
        const durU = document.getElementById('oDurU').value;
        const bal = getBalance();
        if (stake > bal) { toast('Insufficient balance', 'error'); return; }

        const trade = { id: Date.now(), asset: sym, type: tDir, stake, duration: dur, durationUnit: durU, time: Date.now(), status: 'open', entryPrice: S.ticks[sym]?.price || (5000 + Math.random()*100) };
        S.trades.unshift(trade);
        save('trades', S.trades);
        toast(`Order placed: ${tDir==='CALL'?'Rise':'Fall'} $${stake}`, 'success');
        document.getElementById('openList').innerHTML = renderOpenList();

        const delay = durU === 't' ? dur * 600 : dur * 1000;
        setTimeout(() => {
            const won = Math.random() > 0.45;
            trade.status = won ? 'won' : 'lost';
            trade.profit = won ? stake * 0.95 : -stake;
            trade.exitPrice = trade.entryPrice * (1 + (Math.random()-0.5)*0.02);
            trade.closeTime = Date.now();
            save('trades', S.trades);
            updateHeader();
            if (S.page === 'trade') document.getElementById('openList').innerHTML = renderOpenList();
            if (S.page === 'history') renderHistory();
            toast(`Closed: ${won?'Won +':'Lost '}$${Math.abs(trade.profit).toFixed(2)}`, won?'success':'error');
        }, Math.min(delay, 8000));
    }

    function renderOpenList() {
        const open = S.trades.filter(t => t.status === 'open');
        if (!open.length) return '<div class="text-center text-x-muted text-xs py-4">No open positions</div>';
        return open.map(p => `
            <div class="bg-x-surface rounded-lg p-3 border border-x-border">
                <div class="flex items-center justify-between mb-1">
                    <span class="text-sm font-mono font-medium text-x-cyan">${p.asset}</span>
                    <span class="text-xs px-2 py-0.5 rounded ${p.type==='CALL'?'bg-x-cyanDim text-x-cyan':'bg-x-dangerDim text-x-danger'}">${p.type==='CALL'?'Rise':'Fall'}</span>
                </div>
                <div class="flex items-center justify-between text-xs text-x-muted">
                    <span>Stake: $${p.stake.toFixed(2)}</span>
                    <span>${p.duration}${p.durationUnit}</span>
                </div>
                <div class="mt-2 h-1 bg-x-border rounded-full overflow-hidden"><div class="h-full bg-gradient-to-r from-x-cyan to-x-teal rounded-full animate-pulse" style="width:60%"></div></div>
            </div>`).join('');
    }

    function tChangeSym() { toast('Symbol changed', 'info'); }

    // ==================== BOTS ====================
    function renderBots() {
        document.getElementById('content').innerHTML = `
            <div class="space-y-6">
                <div class="flex items-center justify-between">
                    <div>
                        <h2 class="text-2xl font-bold glow-text">Trading Bots</h2>
                        <p class="text-sm text-x-muted mt-1">Automated strategies that run 24/7</p>
                    </div>
                    <button onclick="showBotBuilder()" class="px-4 py-2 rounded-lg btn-cyan text-sm"><i class="fas fa-plus mr-2"></i>Create Bot</button>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-4 gap-4">
                    <div class="metric-glow glass rounded-xl p-4 border border-x-border">
                        <div class="text-sm text-x-muted">Total Bots</div>
                        <div class="text-2xl font-bold mt-1 font-mono">${S.bots.length}</div>
                    </div>
                    <div class="metric-glow glass rounded-xl p-4 border border-x-border">
                        <div class="text-sm text-x-muted">Active</div>
                        <div class="text-2xl font-bold mt-1 font-mono text-x-cyan">${S.bots.filter(b => b.active).length}</div>
                    </div>
                    <div class="metric-glow glass rounded-xl p-4 border border-x-border">
                        <div class="text-sm text-x-muted">Bot Profit</div>
                        <div class="text-2xl font-bold mt-1 font-mono ${S.bots.reduce((s,b) => s + (b.profit || 0), 0) >= 0 ? 'text-x-cyan' : 'text-x-danger'}">${S.bots.reduce((s,b) => s + (b.profit || 0), 0) >= 0 ? '+' : ''}$${S.bots.reduce((s,b) => s + (b.profit || 0), 0).toFixed(2)}</div>
                    </div>
                    <div class="metric-glow glass rounded-xl p-4 border border-x-border">
                        <div class="text-sm text-x-muted">Trades</div>
                        <div class="text-2xl font-bold mt-1 font-mono">${S.bots.reduce((s,b) => s + (b.trades || 0), 0)}</div>
                    </div>
                </div>

                <div class="grid grid-cols-1 lg:grid-cols-2 gap-4" id="botGrid">
                    ${S.bots.length === 0 ? '<div class="lg:col-span-2 text-center py-16 text-x-muted"><i class="fas fa-robot text-5xl mb-4 opacity-20"></i><p>No bots yet. Create your first strategy.</p></div>' : S.bots.map((bot, i) => `
                        <div class="glass rounded-xl border border-x-border p-5 glow-border-hover transition-all">
                            <div class="flex items-start justify-between mb-4">
                                <div class="flex items-center gap-3">
                                    <div class="w-10 h-10 rounded-lg ${bot.active ? 'bg-x-cyanDim' : 'bg-x-surface'} flex items-center justify-center">
                                        <i class="fas fa-robot ${bot.active ? 'text-x-cyan' : 'text-x-muted'}"></i>
                                    </div>
                                    <div>
                                        <h4 class="font-medium">${bot.name}</h4>
                                        <p class="text-xs text-x-muted">${bot.strategy} • ${bot.asset}</p>
                                    </div>
                                </div>
                                <label class="switch">
                                    <input type="checkbox" ${bot.active ? 'checked' : ''} onchange="toggleBot(${i})">
                                    <span class="slider"></span>
                                </label>
                            </div>
                            <div class="grid grid-cols-3 gap-3 mb-4">
                                <div class="bg-x-surface rounded-lg p-2 text-center border border-x-border">
                                    <div class="text-xs text-x-muted">Stake</div>
                                    <div class="text-sm font-mono font-medium">$${bot.stake}</div>
                                </div>
                                <div class="bg-x-surface rounded-lg p-2 text-center border border-x-border">
                                    <div class="text-xs text-x-muted">Trades</div>
                                    <div class="text-sm font-mono font-medium">${bot.trades || 0}</div>
                                </div>
                                <div class="bg-x-surface rounded-lg p-2 text-center border border-x-border">
                                    <div class="text-xs text-x-muted">Profit</div>
                                    <div class="text-sm font-mono font-medium ${(bot.profit || 0) >= 0 ? 'text-x-cyan' : 'text-x-danger'}">${(bot.profit || 0) >= 0 ? '+' : ''}$${(bot.profit || 0).toFixed(2)}</div>
                                </div>
                            </div>
                            <div class="flex gap-2">
                                <button onclick="runBotNow(${i})" class="flex-1 py-2 rounded-lg bg-x-cyanDim border border-x-cyan/30 text-x-cyan text-xs hover:bg-x-cyan/20 transition-colors"><i class="fas fa-play mr-1"></i>Run Now</button>
                                <button onclick="editBot(${i})" class="flex-1 py-2 rounded-lg bg-x-surface border border-x-border text-xs hover:border-x-cyan transition-colors">Edit</button>
                                <button onclick="deleteBot(${i})" class="flex-1 py-2 rounded-lg bg-x-surface border border-x-border text-xs text-x-danger hover:border-x-danger transition-colors">Delete</button>
                            </div>
                        </div>
                    `).join('')}
                </div>

                <div class="glass rounded-xl border border-x-border p-5">
                    <h3 class="font-semibold mb-4 text-x-cyan"><i class="fas fa-magic mr-2"></i>Strategy Templates</h3>
                    <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                        ${[
                            {id:'martingale',icon:'fa-layer-group',color:'x-purple',title:'Martingale',desc:'Double stake after loss'},
                            {id:'macd',icon:'fa-wave-square',color:'x-cyan',title:'MACD Crossover',desc:'Signal line crosses'},
                            {id:'rsi',icon:'fa-tachometer-alt',color:'x-warning',title:'RSI Reversal',desc:'Overbought/oversold'}
                        ].map(t => `
                            <div class="bg-x-surface rounded-lg p-4 border border-x-border cursor-pointer hover:border-x-cyan/50 transition-all group" onclick="createBotFromTemplate('${t.id}')">
                                <div class="w-10 h-10 rounded-lg bg-${t.color}/10 flex items-center justify-center mb-3 group-hover:scale-110 transition-transform">
                                    <i class="fas ${t.icon} text-${t.color}"></i>
                                </div>
                                <h4 class="font-medium">${t.title}</h4>
                                <p class="text-xs text-x-muted">${t.desc}</p>
                            </div>
                        `).join('')}
                    </div>
                </div>
            </div>`;
    }

    function showBotBuilder() {
        document.getElementById('content').innerHTML = `
            <div class="max-w-3xl mx-auto">
                <div class="flex items-center gap-3 mb-6">
                    <button onclick="go('bots')" class="text-x-muted hover:text-x-text"><i class="fas fa-arrow-left"></i></button>
                    <h2 class="text-2xl font-bold glow-text">Create Bot</h2>
                </div>
                <div class="glass rounded-xl border border-x-border p-6 space-y-6">
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                        <div><label class="text-sm text-x-muted block mb-2">Bot Name</label><input type="text" id="bName" placeholder="Alpha Bot" class="w-full rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border"></div>
                        <div><label class="text-sm text-x-muted block mb-2">Strategy</label>
                            <select id="bStrat" class="w-full rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border" onchange="updateBotParams()">
                                <option value="martingale">Martingale</option><option value="macd">MACD Crossover</option><option value="rsi">RSI Reversal</option><option value="trend">Trend Follow</option><option value="custom">Custom JS</option>
                            </select>
                        </div>
                    </div>
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                        <div><label class="text-sm text-x-muted block mb-2">Asset</label>
                            <select id="bAsset" class="w-full rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border">${['R_100','R_75','R_50','R_25'].map(a => `<option value="${a}">${a}</option>`).join('')}</select>
                        </div>
                        <div><label class="text-sm text-x-muted block mb-2">Initial Stake ($)</label><input type="number" id="bStake" value="10" min="1" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div>
                    </div>
                    <div id="bParams" class="space-y-4"></div>
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                        <div><label class="text-sm text-x-muted block mb-2">Duration</label>
                            <div class="flex gap-2"><input type="number" id="bDur" value="5" min="1" class="flex-1 rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"><select id="bDurU" class="rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border"><option value="t">Ticks</option><option value="m">Minutes</option></select></div>
                        </div>
                        <div><label class="text-sm text-x-muted block mb-2">Max Daily Loss ($)</label><input type="number" id="bMaxLoss" value="100" min="10" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div>
                    </div>
                    <div class="flex items-center gap-3 p-4 bg-x-surface rounded-lg border border-x-border">
                        <label class="switch"><input type="checkbox" id="bAuto"><span class="slider"></span></label>
                        <span class="text-sm">Auto-start after creation</span>
                    </div>
                    <div class="flex gap-3">
                        <button onclick="saveBot()" class="flex-1 py-3 rounded-lg btn-cyan text-sm">Create Bot</button>
                        <button onclick="go('bots')" class="px-6 py-3 rounded-lg bg-x-surface border border-x-border text-sm hover:border-x-cyan transition-colors">Cancel</button>
                    </div>
                </div>
            </div>`;
        updateBotParams();
    }

    function updateBotParams() {
        const s = document.getElementById('bStrat').value;
        const el = document.getElementById('bParams');
        const params = {
            martingale: `<div class="grid grid-cols-2 gap-4"><div><label class="text-xs text-x-muted block mb-1">Multiplier</label><input type="number" id="pMult" value="2" step="0.1" min="1.1" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div><div><label class="text-xs text-x-muted block mb-1">Max Losses</label><input type="number" id="pMaxL" value="4" min="1" max="10" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div></div>`,
            macd: `<div class="grid grid-cols-3 gap-4"><div><label class="text-xs text-x-muted block mb-1">Fast</label><input type="number" id="pFast" value="12" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div><div><label class="text-xs text-x-muted block mb-1">Slow</label><input type="number" id="pSlow" value="26" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div><div><label class="text-xs text-x-muted block mb-1">Signal</label><input type="number" id="pSig" value="9" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div></div>`,
            rsi: `<div class="grid grid-cols-2 gap-4"><div><label class="text-xs text-x-muted block mb-1">Period</label><input type="number" id="pPer" value="14" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div><div><label class="text-xs text-x-muted block mb-1">Overbought</label><input type="number" id="pOB" value="70" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div></div>`,
            trend: `<div class="grid grid-cols-2 gap-4"><div><label class="text-xs text-x-muted block mb-1">MA Period</label><input type="number" id="pMAP" value="20" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div><div><label class="text-xs text-x-muted block mb-1">Strength</label><select id="pStr" class="w-full rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border"><option>Weak</option><option selected>Medium</option><option>Strong</option></select></div></div>`,
            custom: `<div><label class="text-xs text-x-muted block mb-1">Logic (JS)</label><textarea id="pCode" rows="4" class="w-full rounded-lg px-3 py-2 text-sm font-mono text-xs bg-x-bg border border-x-border" placeholder="function decide(tick) { return tick > 5000 ? 'CALL' : 'PUT'; }"></textarea></div>`
        };
        el.innerHTML = params[s] || '';
    }

    function saveBot() {
        const bot = {
            name: document.getElementById('bName').value || 'Bot ' + (S.bots.length + 1),
            strategy: document.getElementById('bStrat').value,
            asset: document.getElementById('bAsset').value,
            stake: parseFloat(document.getElementById('bStake').value) || 10,
            duration: parseInt(document.getElementById('bDur').value) || 5,
            durationUnit: document.getElementById('bDurU').value,
            maxLoss: parseFloat(document.getElementById('bMaxLoss').value) || 100,
            active: document.getElementById('bAuto').checked,
            profit: 0, trades: 0, created: Date.now(), params: {},
            // internal state for martingale
            consecutiveLosses: 0,
            currentStake: parseFloat(document.getElementById('bStake').value) || 10,
            lastTradeTime: 0,
            lastTradeResult: null
        };
        const strat = bot.strategy;
        if (strat === 'martingale') bot.params = { mult: parseFloat(document.getElementById('pMult')?.value) || 2, maxLosses: parseInt(document.getElementById('pMaxL')?.value) || 4 };
        else if (strat === 'macd') bot.params = { fast: parseInt(document.getElementById('pFast')?.value) || 12, slow: parseInt(document.getElementById('pSlow')?.value) || 26, signal: parseInt(document.getElementById('pSig')?.value) || 9 };
        else if (strat === 'rsi') bot.params = { period: parseInt(document.getElementById('pPer')?.value) || 14, overbought: parseInt(document.getElementById('pOB')?.value) || 70 };
        else if (strat === 'trend') bot.params = { maPeriod: parseInt(document.getElementById('pMAP')?.value) || 20, strength: document.getElementById('pStr')?.value || 'Medium' };
        else if (strat === 'custom') bot.params = { code: document.getElementById('pCode')?.value || '' };
        S.bots.push(bot);
        save('bots', S.bots);
        toast('Bot created', 'success');
        go('bots');
    }

    function toggleBot(i) { S.bots[i].active = !S.bots[i].active; save('bots', S.bots); toast(`Bot ${S.bots[i].active ? 'activated' : 'stopped'}`, 'info'); go('bots'); }
    function deleteBot(i) { if (confirm('Delete this bot?')) { S.bots.splice(i, 1); save('bots', S.bots); toast('Bot deleted', 'info'); go('bots'); } }
    function createBotFromTemplate(t) { showBotBuilder(); setTimeout(() => { document.getElementById('bStrat').value = t; document.getElementById('bName').value = t.charAt(0).toUpperCase() + t.slice(1) + ' Bot'; updateBotParams(); }, 50); }
    function editBot(i) { const b = S.bots[i]; showBotBuilder(); setTimeout(() => { document.getElementById('bName').value = b.name; document.getElementById('bStrat').value = b.strategy; document.getElementById('bAsset').value = b.asset; document.getElementById('bStake').value = b.stake; document.getElementById('bDur').value = b.duration; document.getElementById('bDurU').value = b.durationUnit; document.getElementById('bMaxLoss').value = b.maxLoss; updateBotParams(); }, 50); }

    // Manual run
    function runBotNow(i) {
        const bot = S.bots[i];
        const won = Math.random() > 0.45;
        const profit = won ? bot.stake * 0.95 : -bot.stake;
        bot.profit = (bot.profit || 0) + profit;
        bot.trades = (bot.trades || 0) + 1;
        save('bots', S.bots);

        const trade = { id: Date.now(), asset: bot.asset, type: won ? 'CALL' : 'PUT', stake: bot.stake, duration: bot.duration, durationUnit: bot.durationUnit, time: Date.now(), status: won ? 'won' : 'lost', profit, entryPrice: 5000, exitPrice: 5000, closeTime: Date.now(), botName: bot.name };
        S.trades.unshift(trade);
        save('trades', S.trades);
        updateHeader();
        toast(`Bot ${bot.name}: ${won ? 'Won +' : 'Lost '}$${Math.abs(profit).toFixed(2)}`, won ? 'success' : 'error');
        if (S.page === 'bots') go('bots');
    }

    // ==================== BOT AUTO RUNNER ====================
    function startBotRunner() {
        if (S.botInterval) return;
        S.botInterval = setInterval(runBots, 10000); // every 10 seconds
        console.log('Bot runner started');
    }

    function stopBotRunner() {
        if (S.botInterval) {
            clearInterval(S.botInterval);
            S.botInterval = null;
            console.log('Bot runner stopped');
        }
    }

    function runBots() {
        if (!S.settings.autoTrade) {
            stopBotRunner();
            return;
        }
        const activeBots = S.bots.filter(b => b.active);
        if (!activeBots.length) return;

        activeBots.forEach((bot, idx) => {
            const now = Date.now();
            if (now - (bot.lastTradeTime || 0) < 15000) return;

            const bal = getBalance();
            if (bal < bot.stake) {
                toast(`Bot ${bot.name} insufficient balance`, 'error');
                return;
            }

            let direction = null;
            const price = S.ticks[bot.asset]?.price || 5000;
            const history = S.priceHistory[bot.asset] || [];
            const maPeriod = 20;

            switch (bot.strategy) {
                case 'martingale': {
                    if (bot.lastTradeResult === 'lost') {
                        bot.consecutiveLosses = (bot.consecutiveLosses || 0) + 1;
                        const mult = bot.params.mult || 2;
                        bot.currentStake = Math.min(bot.stake * Math.pow(mult, bot.consecutiveLosses), bal);
                    } else {
                        bot.consecutiveLosses = 0;
                        bot.currentStake = bot.stake;
                    }
                    const ma = history.length >= maPeriod ? history.slice(-maPeriod).reduce((s, p) => s + p.price, 0) / maPeriod : price;
                    direction = price > ma ? 'CALL' : 'PUT';
                    break;
                }
                case 'macd':
                case 'rsi':
                case 'trend':
                default: {
                    const ma = history.length >= maPeriod ? history.slice(-maPeriod).reduce((s, p) => s + p.price, 0) / maPeriod : price;
                    direction = price > ma ? 'CALL' : 'PUT';
                    break;
                }
                case 'custom': {
                    try {
                        const fn = new Function('price', 'history', 'return ' + bot.params.code);
                        const result = fn(price, history);
                        direction = (result === 'CALL' || result === 'PUT') ? result : null;
                    } catch (e) {
                        console.warn('Custom bot error:', e);
                        direction = 'CALL';
                    }
                    break;
                }
            }

            if (!direction) return;

            const stake = (bot.strategy === 'martingale') ? (bot.currentStake || bot.stake) : bot.stake;
            const trade = {
                id: Date.now() + Math.random(),
                asset: bot.asset,
                type: direction,
                stake: Math.min(stake, bal),
                duration: bot.duration || 5,
                durationUnit: bot.durationUnit || 't',
                time: Date.now(),
                status: 'open',
                entryPrice: price,
                botName: bot.name
            };
            S.trades.unshift(trade);
            save('trades', S.trades);

            bot.lastTradeTime = Date.now();

            const delay = trade.durationUnit === 't' ? trade.duration * 600 : trade.duration * 1000;
            setTimeout(() => {
                const won = Math.random() > 0.45;
                const profit = won ? trade.stake * 0.95 : -trade.stake;
                const found = S.trades.find(t => t.id === trade.id);
                if (found) {
                    found.status = won ? 'won' : 'lost';
                    found.profit = profit;
                    found.exitPrice = found.entryPrice * (1 + (Math.random() - 0.5) * 0.02);
                    found.closeTime = Date.now();
                    save('trades', S.trades);
                }
                const b = S.bots.find(b => b.name === trade.botName && b.asset === trade.asset);
                if (b) {
                    b.profit = (b.profit || 0) + profit;
                    b.trades = (b.trades || 0) + 1;
                    b.lastTradeResult = won ? 'won' : 'lost';
                    if (b.strategy === 'martingale') {
                        if (won) {
                            b.consecutiveLosses = 0;
                            b.currentStake = b.stake;
                        } else {
                            b.consecutiveLosses = (b.consecutiveLosses || 0) + 1;
                            const mult = b.params.mult || 2;
                            b.currentStake = Math.min(b.stake * Math.pow(mult, b.consecutiveLosses), getBalance());
                        }
                    }
                    save('bots', S.bots);
                }
                updateHeader();
                if (S.page === 'dashboard' || S.page === 'history' || S.page === 'bots') {
                    go(S.page);
                }
                toast(`Bot ${trade.botName}: ${won ? 'Won +' : 'Lost '}$${Math.abs(profit).toFixed(2)}`, won ? 'success' : 'error');
            }, Math.min(delay, 8000));
        });
    }

    // ==================== ANALYSIS ====================
    function renderAnalysis() {
        document.getElementById('content').innerHTML = `
            <div class="space-y-6">
                <div class="flex items-center justify-between">
                    <div><h2 class="text-2xl font-bold glow-text">Technical Analysis</h2><p class="text-sm text-x-muted mt-1">Indicators & pattern recognition</p></div>
                    <select class="rounded-lg px-3 py-1.5 text-sm bg-x-bg border border-x-border"><option>R_100</option><option>R_75</option><option>R_50</option></select>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                    <div class="glass rounded-xl border border-x-border p-5 scanline">
                        <div class="flex items-center justify-between mb-4"><h4 class="font-medium">RSI (14)</h4><span class="text-xs px-2 py-1 rounded bg-x-cyanDim text-x-cyan">Neutral</span></div>
                        <div class="relative h-32 flex items-end gap-1">${Array(30).fill(0).map(() => `<div class="flex-1 bg-x-cyan/30 rounded-t" style="height:${20 + Math.random()*60}%"></div>`).join('')}</div>
                        <div class="flex justify-between text-xs text-x-muted mt-2"><span>30</span><span class="font-mono text-x-text">52.4</span><span>70</span></div>
                    </div>
                    <div class="glass rounded-xl border border-x-border p-5 scanline">
                        <div class="flex items-center justify-between mb-4"><h4 class="font-medium">MACD</h4><span class="text-xs px-2 py-1 rounded bg-x-dangerDim text-x-danger">Bearish</span></div>
                        <div class="relative h-32 flex items-end gap-1">${Array(30).fill(0).map(() => `<div class="flex-1 ${Math.random()>0.5?'bg-x-cyan/30':'bg-x-danger/30'} rounded-t" style="height:${30 + Math.random()*40}%"></div>`).join('')}</div>
                        <div class="flex justify-between text-xs text-x-muted mt-2"><span>MACD: <span class="text-x-text font-mono">-0.45</span></span><span>Signal: <span class="text-x-text font-mono">0.12</span></span></div>
                    </div>
                    <div class="glass rounded-xl border border-x-border p-5">
                        <div class="flex items-center justify-between mb-4"><h4 class="font-medium">Bollinger Bands</h4><span class="text-xs px-2 py-1 rounded bg-x-cyanDim text-x-cyan">Squeeze</span></div>
                        <div class="space-y-3">
                            ${[{l:'Upper',v:'5024.50'},{l:'Middle',v:'5012.30'},{l:'Lower',v:'5000.10'},{l:'Bandwidth',v:'0.48%',c:'text-x-cyan'}].map(r => `
                                <div class="flex justify-between text-sm"><span class="text-x-muted">${r.l}</span><span class="font-mono ${r.c || ''}">${r.v}</span></div>
                            `).join('')}
                        </div>
                    </div>
                </div>

                <div class="glass rounded-xl border border-x-border p-5">
                    <h3 class="font-semibold mb-4 text-x-cyan"><i class="fas fa-search mr-2"></i>Pattern Recognition</h3>
                    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
                        ${[{n:'Doji',s:'active',t:'Reversal'},{n:'Engulfing',s:'weak',t:'Weak signal'},{n:'Hammer',s:'none',t:'No signal'},{n:'Support',s:'active',t:'Strong bounce'}].map(p => `
                            <div class="bg-x-surface rounded-lg p-4 border border-x-border hover:border-x-cyan/30 transition-all cursor-pointer">
                                <div class="flex items-center gap-2 mb-2"><div class="w-2 h-2 rounded-full ${p.s==='active'?'bg-x-cyan shadow-lg shadow-x-cyan/50':p.s==='weak'?'bg-x-warning':'bg-x-muted'}"></div><span class="text-sm font-medium">${p.n}</span></div>
                                <p class="text-xs text-x-muted">${p.s==='none'?'Not detected':'Last: 3 candles ago'}</p>
                                <p class="text-xs ${p.s==='active'?'text-x-cyan':p.s==='weak'?'text-x-warning':'text-x-muted'} mt-1">${p.t}</p>
                            </div>
                        `).join('')}
                    </div>
                </div>

                <div class="glass rounded-xl border border-x-border p-5">
                    <h3 class="font-semibold mb-4 text-x-cyan"><i class="fas fa-signal mr-2"></i>Signal Strength</h3>
                    <div class="space-y-4">
                        ${[{l:'Buy Signal',v:65,c:'x-cyan'},{l:'Sell Signal',v:35,c:'x-danger'},{l:'Trend Strength',v:72,c:'x-purple'}].map(s => `
                            <div>
                                <div class="flex justify-between text-sm mb-1"><span>${s.l}</span><span class="font-mono text-${s.c}">${s.v}%</span></div>
                                <div class="h-2 bg-x-surface rounded-full overflow-hidden border border-x-border">
                                    <div class="h-full bg-gradient-to-r from-x-cyan to-${s.c==='x-danger'?'x-danger':s.c==='x-purple'?'x-purple':'x-teal'} rounded-full shadow-lg shadow-x-cyan/20" style="width:${s.v}%"></div>
                                </div>
                            </div>
                        `).join('')}
                    </div>
                </div>
            </div>`;
    }

    // ==================== HISTORY ====================
    function renderHistory() {
        const stats = getStats();
        document.getElementById('content').innerHTML = `
            <div class="space-y-6">
                <div class="flex items-center justify-between">
                    <div><h2 class="text-2xl font-bold glow-text">Trade History</h2><p class="text-sm text-x-muted mt-1">${S.trades.length} total trades • ${stats.winRate}% win rate</p></div>
                    <div class="flex gap-2">
                        <button onclick="exportHistory()" class="px-4 py-2 rounded-lg bg-x-surface border border-x-border text-sm hover:border-x-cyan transition-colors"><i class="fas fa-download mr-2"></i>Export</button>
                        <button onclick="clearHistory()" class="px-4 py-2 rounded-lg bg-x-surface border border-x-border text-sm text-x-danger hover:border-x-danger transition-colors"><i class="fas fa-trash mr-2"></i>Clear</button>
                    </div>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-4 gap-4">
                    <div class="metric-glow glass rounded-xl p-4 border border-x-border"><div class="text-sm text-x-muted">Total</div><div class="text-2xl font-bold mt-1 font-mono">${stats.total}</div></div>
                    <div class="metric-glow glass rounded-xl p-4 border border-x-border"><div class="text-sm text-x-muted">Wins</div><div class="text-2xl font-bold mt-1 font-mono text-x-cyan">${stats.wins}</div></div>
                    <div class="metric-glow glass rounded-xl p-4 border border-x-border"><div class="text-sm text-x-muted">Losses</div><div class="text-2xl font-bold mt-1 font-mono text-x-danger">${stats.losses}</div></div>
                    <div class="metric-glow glass rounded-xl p-4 border border-x-border"><div class="text-sm text-x-muted">Net P&L</div><div class="text-2xl font-bold mt-1 font-mono ${stats.totalPL>=0?'text-x-cyan':'text-x-danger'}">${stats.totalPL>=0?'+':''}$${stats.totalPL.toFixed(2)}</div></div>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                    <div class="metric-glow glass rounded-xl p-4 border border-x-border"><div class="text-sm text-x-muted">Best Trade</div><div class="text-xl font-bold mt-1 font-mono text-x-cyan">+$${stats.bestTrade.toFixed(2)}</div></div>
                    <div class="metric-glow glass rounded-xl p-4 border border-x-border"><div class="text-sm text-x-muted">Worst Trade</div><div class="text-xl font-bold mt-1 font-mono text-x-danger">$${stats.worstTrade.toFixed(2)}</div></div>
                </div>

                <div class="glass rounded-xl border border-x-border overflow-hidden">
                    <div class="overflow-x-auto">
                        <table class="w-full text-sm">
                            <thead><tr class="text-x-muted border-b border-x-border bg-x-surface/50"><th class="text-left py-3 px-4 font-medium">ID</th><th class="text-left py-3 px-4 font-medium">Asset</th><th class="text-left py-3 px-4 font-medium">Type</th><th class="text-left py-3 px-4 font-medium">Stake</th><th class="text-left py-3 px-4 font-medium">Entry</th><th class="text-left py-3 px-4 font-medium">Exit</th><th class="text-left py-3 px-4 font-medium">P&L</th><th class="text-left py-3 px-4 font-medium">Status</th><th class="text-left py-3 px-4 font-medium">Time</th></tr></thead>
                            <tbody>${S.trades.length === 0 ? '<tr><td colspan="9" class="py-12 text-center text-x-muted">No trades yet</td></tr>' : S.trades.map((t, i) => `
                                <tr class="border-b border-x-border/40 hover:bg-x-surface/30 transition-colors">
                                    <td class="py-3 px-4 font-mono text-xs text-x-muted">#${1000 + i}</td>
                                    <td class="py-3 px-4 font-mono text-x-cyan">${t.asset}</td>
                                    <td class="py-3 px-4"><span class="px-2 py-0.5 rounded text-xs ${t.type==='CALL'?'bg-x-cyanDim text-x-cyan':'bg-x-dangerDim text-x-danger'}">${t.type==='CALL'?'Rise':'Fall'}</span></td>
                                    <td class="py-3 px-4 font-mono">$${t.stake.toFixed(2)}</td>
                                    <td class="py-3 px-4 font-mono text-xs">${t.entryPrice?.toFixed(2) || '--'}</td>
                                    <td class="py-3 px-4 font-mono text-xs">${t.exitPrice?.toFixed(2) || '--'}</td>
                                    <td class="py-3 px-4 font-mono ${(t.profit||0)>=0?'text-x-cyan':'text-x-danger'}">${(t.profit||0)>=0?'+':''}$${(t.profit||0).toFixed(2)}</td>
                                    <td class="py-3 px-4"><span class="px-2 py-0.5 rounded text-xs ${t.status==='won'?'bg-x-cyanDim text-x-cyan':t.status==='lost'?'bg-x-dangerDim text-x-danger':'bg-x-warning/10 text-x-warning'}">${t.status}</span></td>
                                    <td class="py-3 px-4 text-x-muted text-xs">${new Date(t.time).toLocaleString()}</td>
                                </tr>
                            `).join('')}</tbody>
                        </table>
                    </div>
                </div>
            </div>`;
    }

    function exportHistory() {
        const csv = [['ID','Asset','Type','Stake','Entry','Exit','Profit','Status','Time'].join(','), ...S.trades.map((t,i) => [i+1,t.asset,t.type,t.stake,t.entryPrice||'',t.exitPrice||'',t.profit||'',t.status,new Date(t.time).toISOString()].join(','))].join('\n');
        const blob = new Blob([csv], {type:'text/csv'});
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a'); a.href = url; a.download = 'f-trade-history.csv'; a.click(); URL.revokeObjectURL(url);
        toast('History exported', 'success');
    }

    function clearHistory() {
        if (confirm('Clear all trade history?')) {
            S.trades = []; save('trades', S.trades);
            toast('History cleared', 'info');
            renderHistory();
            updateHeader();
        }
    }

    // ==================== FUNDS ====================
    function renderFunds() {
        const bal = getBalance();
        const pendDep = S.transactions.filter(t => t.type === 'deposit' && t.status === 'pending').reduce((s,t) => s + t.amount, 0);
        const pendWit = S.transactions.filter(t => t.type === 'withdrawal' && t.status === 'pending').reduce((s,t) => s + t.amount, 0);
        const totalDep = S.transactions.filter(t => t.type === 'deposit' && t.status === 'completed').reduce((s,t) => s + t.amount, 0);
        const totalWit = S.transactions.filter(t => t.type === 'withdrawal' && t.status === 'completed').reduce((s,t) => s + t.amount, 0);

        document.getElementById('content').innerHTML = `
            <div class="space-y-6">
                <div class="flex items-center justify-between">
                    <div><h2 class="text-2xl font-bold glow-text">Funds</h2><p class="text-sm text-x-muted mt-1">Deposit, withdraw, manage capital</p></div>
                    <span class="px-3 py-1.5 rounded-lg bg-x-surface border border-x-border text-xs text-x-muted"><i class="fas fa-shield-alt mr-1 text-x-cyan"></i>Secured</span>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-4 gap-4">
                    <div class="md:col-span-2 metric-glow glass rounded-xl p-5 border border-x-border bg-gradient-to-br from-x-cyan/5 to-transparent">
                        <div class="text-sm text-x-muted mb-1">Available Balance</div>
                        <div class="text-4xl font-bold font-mono glow-text">$${bal.toFixed(2)}</div>
                        <div class="flex items-center gap-4 mt-3 text-xs">
                            ${pendDep > 0 ? `<span class="text-x-cyan"><i class="fas fa-clock mr-1"></i>+$${pendDep.toFixed(2)} pending</span>` : ''}
                            ${pendWit > 0 ? `<span class="text-x-warning"><i class="fas fa-clock mr-1"></i>-$${pendWit.toFixed(2)} pending</span>` : ''}
                        </div>
                    </div>
                    <div class="metric-glow glass rounded-xl p-5 border border-x-border">
                        <div class="text-sm text-x-muted">Total Deposited</div>
                        <div class="text-2xl font-bold mt-1 font-mono text-x-cyan">+$${totalDep.toFixed(2)}</div>
                        <div class="text-xs text-x-muted mt-2">${S.transactions.filter(t => t.type === 'deposit' && t.status === 'completed').length} txns</div>
                    </div>
                    <div class="metric-glow glass rounded-xl p-5 border border-x-border">
                        <div class="text-sm text-x-muted">Total Withdrawn</div>
                        <div class="text-2xl font-bold mt-1 font-mono text-x-danger">-$${totalWit.toFixed(2)}</div>
                        <div class="text-xs text-x-muted mt-2">${S.transactions.filter(t => t.type === 'withdrawal' && t.status === 'completed').length} txns</div>
                    </div>
                </div>

                <div class="glass rounded-xl border border-x-border overflow-hidden">
                    <div class="flex border-b border-x-border">
                        <button onclick="fTab('deposit')" id="ftab-deposit" class="flex-1 py-3 text-sm font-medium tab-active">Deposit</button>
                        <button onclick="fTab('withdraw')" id="ftab-withdraw" class="flex-1 py-3 text-sm font-medium text-x-muted hover:text-x-text">Withdraw</button>
                        <button onclick="fTab('history')" id="ftab-history" class="flex-1 py-3 text-sm font-medium text-x-muted hover:text-x-text">History</button>
                    </div>
                    <div class="p-6">
                        <div id="fpanel-deposit">
                            <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
                                <div class="space-y-3">
                                    <h4 class="font-medium text-sm text-x-cyan">Payment Method</h4>
                                    <label class="flex items-center gap-4 p-4 rounded-lg bg-x-surface border border-x-cyan cursor-pointer transition-all hover:bg-x-cyan/5">
                                        <input type="radio" name="depMethod" value="card" checked onchange="updateDepForm()" class="accent-x-cyan">
                                        <div class="w-10 h-6 bg-gradient-to-r from-blue-600 to-indigo-600 rounded flex items-center justify-center"><i class="fab fa-cc-visa text-white text-xs"></i></div>
                                        <div class="flex-1"><div class="text-sm font-medium">Credit / Debit Card</div><div class="text-xs text-x-muted">Visa, Mastercard</div></div>
                                        <span class="text-xs text-x-cyan">Instant</span>
                                    </label>
                                    <label class="flex items-center gap-4 p-4 rounded-lg bg-x-surface border border-x-border cursor-pointer transition-all hover:border-x-cyan/50">
                                        <input type="radio" name="depMethod" value="crypto" onchange="updateDepForm()" class="accent-x-cyan">
                                        <div class="w-10 h-6 bg-gradient-to-r from-orange-500 to-yellow-500 rounded flex items-center justify-center"><i class="fab fa-bitcoin text-white text-xs"></i></div>
                                        <div class="flex-1"><div class="text-sm font-medium">Crypto</div><div class="text-xs text-x-muted">BTC, ETH, USDT</div></div>
                                        <span class="text-xs text-x-muted">~10m</span>
                                    </label>
                                    <label class="flex items-center gap-4 p-4 rounded-lg bg-x-surface border border-x-border cursor-pointer transition-all hover:border-x-cyan/50">
                                        <input type="radio" name="depMethod" value="bank" onchange="updateDepForm()" class="accent-x-cyan">
                                        <div class="w-10 h-6 bg-gradient-to-r from-green-600 to-emerald-700 rounded flex items-center justify-center"><i class="fas fa-university text-white text-xs"></i></div>
                                        <div class="flex-1"><div class="text-sm font-medium">Bank Transfer</div><div class="text-xs text-x-muted">Wire / SEPA</div></div>
                                        <span class="text-xs text-x-muted">1-3d</span>
                                    </label>
                                </div>
                                <div class="space-y-4">
                                    <h4 class="font-medium text-sm text-x-cyan">Deposit Details</h4>
                                    <div>
                                        <label class="text-xs text-x-muted block mb-1">Amount (USD)</label>
                                        <div class="relative">
                                            <span class="absolute left-3 top-1/2 -translate-y-1/2 text-x-muted">$</span>
                                            <input type="number" id="depAmt" value="100" min="10" step="10" class="w-full rounded-lg px-3 py-3 text-sm font-mono pl-8 bg-x-bg border border-x-border" oninput="updateDepSummary()">
                                        </div>
                                        <div class="flex gap-2 mt-2">
                                            ${[50,100,500,1000].map(a => `<button onclick="setDepAmt(${a})" class="px-3 py-1 rounded bg-x-surface border border-x-border text-xs hover:border-x-cyan transition-colors">$${a}</button>`).join('')}
                                        </div>
                                    </div>
                                    <div id="depCardFields">
                                        <div><label class="text-xs text-x-muted block mb-1">Card Number</label><div class="relative"><input type="text" id="depCard" placeholder="4242 4242 4242 4242" class="w-full rounded-lg px-3 py-2 text-sm font-mono pl-10 bg-x-bg border border-x-border"><i class="fab fa-cc-visa absolute left-3 top-1/2 -translate-y-1/2 text-x-muted"></i></div></div>
                                        <div class="grid grid-cols-2 gap-3 mt-2"><div><label class="text-xs text-x-muted block mb-1">Expiry</label><input type="text" id="depExp" placeholder="MM/YY" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div><div><label class="text-xs text-x-muted block mb-1">CVC</label><input type="text" id="depCvc" placeholder="123" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div></div>
                                    </div>
                                    <div id="depCryptoFields" class="hidden">
                                        <div class="bg-x-surface rounded-lg p-4 border border-x-border text-center">
                                            <div class="text-xs text-x-muted mb-2">Send USDT (TRC20)</div>
                                            <div class="font-mono text-sm bg-x-bg rounded p-2 break-all select-all cursor-pointer hover:border-x-cyan border border-transparent transition-colors" onclick="copyAddr('TX1234567890ABCDEF')">TX1234567890ABCDEF <i class="fas fa-copy ml-2 text-x-muted"></i></div>
                                            <div class="w-24 h-24 bg-white rounded-lg mx-auto mt-2 p-1"><div class="w-full h-full bg-x-bg rounded flex items-center justify-center text-xs text-x-muted">QR</div></div>
                                        </div>
                                    </div>
                                    <div id="depBankFields" class="hidden">
                                        <div class="bg-x-surface rounded-lg p-4 border border-x-border space-y-2 text-sm">
                                            ${[{k:'Bank',v:'Chase Bank NA'},{k:'Account Name',v:'F-Trade LLC'},{k:'Account',v:'****1234'},{k:'Routing',v:'021000021'},{k:'SWIFT',v:'CHASUS33'}].map(r => `<div class="flex justify-between"><span class="text-x-muted">${r.k}</span><span class="font-mono">${r.v}</span></div>`).join('')}
                                        </div>
                                    </div>
                                    <div class="bg-x-surface rounded-lg p-4 border border-x-border space-y-2">
                                        <div class="flex justify-between text-sm"><span class="text-x-muted">Amount</span><span class="font-mono" id="depSumAmt">$100.00</span></div>
                                        <div class="flex justify-between text-sm"><span class="text-x-muted">Fee</span><span class="font-mono" id="depSumFee">$2.90</span></div>
                                        <div class="border-t border-x-border pt-2 flex justify-between font-bold"><span>Total</span><span class="font-mono text-x-cyan" id="depSumTotal">$102.90</span></div>
                                    </div>
                                    <button onclick="doDeposit()" class="w-full py-3 rounded-lg btn-cyan text-sm"><i class="fas fa-lock mr-2"></i>Deposit Now</button>
                                </div>
                            </div>
                        </div>

                        <div id="fpanel-withdraw" class="hidden">
                            <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
                                <div class="space-y-3">
                                    <h4 class="font-medium text-sm text-x-cyan">Withdrawal Method</h4>
                                    <label class="flex items-center gap-4 p-4 rounded-lg bg-x-surface border border-x-cyan cursor-pointer transition-all hover:bg-x-cyan/5">
                                        <input type="radio" name="witMethod" value="bank" checked onchange="updateWitForm()" class="accent-x-cyan">
                                        <div class="w-10 h-6 bg-gradient-to-r from-green-600 to-emerald-700 rounded flex items-center justify-center"><i class="fas fa-university text-white text-xs"></i></div>
                                        <div class="flex-1"><div class="text-sm font-medium">Bank Transfer</div><div class="text-xs text-x-muted">1-3 business days</div></div>
                                        <span class="text-xs text-x-muted">$5 fee</span>
                                    </label>
                                    <label class="flex items-center gap-4 p-4 rounded-lg bg-x-surface border border-x-border cursor-pointer transition-all hover:border-x-cyan/50">
                                        <input type="radio" name="witMethod" value="crypto" onchange="updateWitForm()" class="accent-x-cyan">
                                        <div class="w-10 h-6 bg-gradient-to-r from-orange-500 to-yellow-500 rounded flex items-center justify-center"><i class="fab fa-bitcoin text-white text-xs"></i></div>
                                        <div class="flex-1"><div class="text-sm font-medium">Crypto</div><div class="text-xs text-x-muted">USDT, BTC, ETH</div></div>
                                        <span class="text-xs text-x-muted">$2 fee</span>
                                    </label>
                                    <label class="flex items-center gap-4 p-4 rounded-lg bg-x-surface border border-x-border cursor-pointer transition-all hover:border-x-cyan/50">
                                        <input type="radio" name="witMethod" value="card" onchange="updateWitForm()" class="accent-x-cyan">
                                        <div class="w-10 h-6 bg-gradient-to-r from-blue-600 to-indigo-600 rounded flex items-center justify-center"><i class="fab fa-cc-visa text-white text-xs"></i></div>
                                        <div class="flex-1"><div class="text-sm font-medium">Card Refund</div><div class="text-xs text-x-muted">Original card</div></div>
                                        <span class="text-xs text-x-muted">$3 fee</span>
                                    </label>
                                    <div class="bg-x-surface/50 rounded-lg p-4 border border-x-border">
                                        <div class="text-sm text-x-muted mb-2"><i class="fas fa-info-circle text-x-cyan mr-1"></i>Limits</div>
                                        <div class="space-y-1 text-xs text-x-muted">
                                            <div class="flex justify-between"><span>Min</span><span>$10.00</span></div>
                                            <div class="flex justify-between"><span>Daily</span><span>$10,000.00</span></div>
                                            <div class="flex justify-between"><span>Monthly</span><span>$50,000.00</span></div>
                                        </div>
                                    </div>
                                </div>
                                <div class="space-y-4">
                                    <h4 class="font-medium text-sm text-x-cyan">Withdrawal Details</h4>
                                    <div>
                                        <label class="text-xs text-x-muted block mb-1">Amount (USD)</label>
                                        <div class="relative">
                                            <span class="absolute left-3 top-1/2 -translate-y-1/2 text-x-muted">$</span>
                                            <input type="number" id="witAmt" value="100" min="10" class="w-full rounded-lg px-3 py-3 text-sm font-mono pl-8 bg-x-bg border border-x-border" oninput="updateWitSummary()">
                                        </div>
                                        <div class="flex justify-between mt-1"><span class="text-xs text-x-muted">Available: $${bal.toFixed(2)}</span><button onclick="document.getElementById('witAmt').value=Math.floor(bal);updateWitSummary();" class="text-xs text-x-cyan hover:underline">Max</button></div>
                                    </div>
                                    <div id="witBankFields">
                                        <div><label class="text-xs text-x-muted block mb-1">Account Name</label><input type="text" id="witBankName" placeholder="John Doe" class="w-full rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border"></div>
                                        <div><label class="text-xs text-x-muted block mb-1">Account / IBAN</label><input type="text" id="witAccNum" placeholder="US123456789" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div>
                                        <div class="grid grid-cols-2 gap-3"><div><label class="text-xs text-x-muted block mb-1">Bank</label><input type="text" id="witBank" placeholder="Chase" class="w-full rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border"></div><div><label class="text-xs text-x-muted block mb-1">SWIFT</label><input type="text" id="witSwift" placeholder="CHASUS33" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div></div>
                                    </div>
                                    <div id="witCryptoFields" class="hidden">
                                        <div><label class="text-xs text-x-muted block mb-1">Crypto</label><select class="w-full rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border"><option>USDT (TRC20)</option><option>BTC</option><option>ETH</option></select></div>
                                        <div><label class="text-xs text-x-muted block mb-1">Wallet Address</label><input type="text" id="witCryptoAddr" placeholder="Address" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div>
                                        <div class="text-xs text-x-warning bg-x-surface rounded p-2 border border-x-border"><i class="fas fa-exclamation-triangle mr-1"></i>Double-check. Crypto cannot be reversed.</div>
                                    </div>
                                    <div id="witCardFields" class="hidden">
                                        <div class="bg-x-surface rounded-lg p-4 border border-x-border text-center"><i class="fas fa-credit-card text-2xl text-x-muted mb-2"></i><div class="text-sm">Refund to card ending in 4242</div><div class="text-xs text-x-muted">Original deposit method</div></div>
                                    </div>
                                    <div class="bg-x-surface rounded-lg p-4 border border-x-border space-y-2">
                                        <div class="flex justify-between text-sm"><span class="text-x-muted">Amount</span><span class="font-mono" id="witSumAmt">$100.00</span></div>
                                        <div class="flex justify-between text-sm"><span class="text-x-muted">Fee</span><span class="font-mono" id="witSumFee">$5.00</span></div>
                                        <div class="border-t border-x-border pt-2 flex justify-between font-bold"><span>You Receive</span><span class="font-mono text-x-cyan" id="witSumTotal">$95.00</span></div>
                                    </div>
                                    <button onclick="doWithdrawal()" class="w-full py-3 rounded-lg btn-danger text-sm"><i class="fas fa-paper-plane mr-2"></i>Request Withdrawal</button>
                                </div>
                            </div>
                        </div>

                        <div id="fpanel-history" class="hidden">
                            <div class="overflow-x-auto">
                                <table class="w-full text-sm">
                                    <thead><tr class="text-x-muted border-b border-x-border"><th class="text-left py-3 px-4 font-medium">ID</th><th class="text-left py-3 px-4 font-medium">Type</th><th class="text-left py-3 px-4 font-medium">Method</th><th class="text-left py-3 px-4 font-medium">Amount</th><th class="text-left py-3 px-4 font-medium">Fee</th><th class="text-left py-3 px-4 font-medium">Net</th><th class="text-left py-3 px-4 font-medium">Status</th><th class="text-left py-3 px-4 font-medium">Date</th></tr></thead>
                                    <tbody>${S.transactions.length === 0 ? '<tr><td colspan="8" class="py-12 text-center text-x-muted">No transactions yet</td></tr>' : S.transactions.map(tx => `
                                        <tr class="border-b border-x-border/40 hover:bg-x-surface/30 transition-colors">
                                            <td class="py-3 px-4 font-mono text-xs text-x-muted">${tx.id}</td>
                                            <td class="py-3 px-4"><span class="px-2 py-0.5 rounded text-xs ${tx.type==='deposit'?'bg-x-cyanDim text-x-cyan':'bg-x-dangerDim text-x-danger'}">${tx.type==='deposit'?'Deposit':'Withdrawal'}</span></td>
                                            <td class="py-3 px-4 text-x-muted capitalize">${tx.method}</td>
                                            <td class="py-3 px-4 font-mono ${tx.type==='deposit'?'text-x-cyan':'text-x-danger'}">${tx.type==='deposit'?'+':'-'}$${tx.amount.toFixed(2)}</td>
                                            <td class="py-3 px-4 font-mono text-x-muted">$${(tx.fee||0).toFixed(2)}</td>
                                            <td class="py-3 px-4 font-mono">${tx.type==='deposit'?'+':'-'}$${(tx.amount-(tx.fee||0)).toFixed(2)}</td>
                                            <td class="py-3 px-4"><span class="px-2 py-0.5 rounded text-xs ${tx.status==='completed'?'bg-x-cyanDim text-x-cyan':tx.status==='pending'?'bg-x-warning/10 text-x-warning':'bg-x-dangerDim text-x-danger'}">${tx.status}</span></td>
                                            <td class="py-3 px-4 text-x-muted text-xs">${new Date(tx.time).toLocaleString()}</td>
                                        </tr>
                                    `).join('')}</tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </div>`;
    }

    function fTab(t) {
        ['deposit','withdraw','history'].forEach(x => {
            document.getElementById('ftab-'+x).classList.toggle('tab-active', x===t);
            document.getElementById('ftab-'+x).classList.toggle('text-x-muted', x!==t);
            document.getElementById('ftab-'+x).classList.toggle('text-x-cyan', x===t);
            document.getElementById('fpanel-'+x).classList.toggle('hidden', x!==t);
        });
    }

    function updateDepForm() {
        const m = document.querySelector('input[name="depMethod"]:checked').value;
        document.getElementById('depCardFields').classList.toggle('hidden', m !== 'card');
        document.getElementById('depCryptoFields').classList.toggle('hidden', m !== 'crypto');
        document.getElementById('depBankFields').classList.toggle('hidden', m !== 'bank');
        updateDepSummary();
    }

    function updateWitForm() {
        const m = document.querySelector('input[name="witMethod"]:checked').value;
        document.getElementById('witBankFields').classList.toggle('hidden', m !== 'bank');
        document.getElementById('witCryptoFields').classList.toggle('hidden', m !== 'crypto');
        document.getElementById('witCardFields').classList.toggle('hidden', m !== 'card');
        updateWitSummary();
    }

    function setDepAmt(a) { document.getElementById('depAmt').value = a; updateDepSummary(); }

    function updateDepSummary() {
        const m = document.querySelector('input[name="depMethod"]:checked').value;
        const rates = { card: 0.029, crypto: 0.005, bank: 0 };
        const fixed = { card: 0.30, crypto: 1, bank: 0 };
        const amt = parseFloat(document.getElementById('depAmt')?.value) || 0;
        const fee = (amt * rates[m]) + fixed[m];
        document.getElementById('depSumAmt').textContent = '$' + amt.toFixed(2);
        document.getElementById('depSumFee').textContent = '$' + fee.toFixed(2);
        document.getElementById('depSumTotal').textContent = '$' + (amt + fee).toFixed(2);
    }

    function updateWitSummary() {
        const m = document.querySelector('input[name="witMethod"]:checked').value;
        const fees = { bank: 5, crypto: 2, card: 3 };
        const amt = parseFloat(document.getElementById('witAmt')?.value) || 0;
        const fee = fees[m] || 0;
        document.getElementById('witSumAmt').textContent = '$' + amt.toFixed(2);
        document.getElementById('witSumFee').textContent = '$' + fee.toFixed(2);
        document.getElementById('witSumTotal').textContent = '$' + Math.max(0, amt - fee).toFixed(2);
    }

    function doDeposit() {
        const m = document.querySelector('input[name="depMethod"]:checked').value;
        const amt = parseFloat(document.getElementById('depAmt').value) || 0;
        if (amt < 10) { toast('Minimum $10', 'error'); return; }
        const rates = { card: 0.029, crypto: 0.005, bank: 0 };
        const fixed = { card: 0.30, crypto: 1, bank: 0 };
        const fee = (amt * rates[m]) + fixed[m];
        const tx = { id: 'TX' + Date.now().toString(36).toUpperCase(), type: 'deposit', amount: amt, method: m, fee, status: 'pending', time: Date.now() };
        S.transactions.unshift(tx); save('tx', S.transactions);
        if (m === 'card') { toast('Processing card...', 'info'); setTimeout(() => completeTx(tx.id), 2000); }
        else if (m === 'crypto') { toast('Awaiting blockchain...', 'info'); setTimeout(() => completeTx(tx.id), 4000); }
        else { toast('Bank transfer initiated', 'info'); setTimeout(() => completeTx(tx.id), 3000); }
        if (S.page === 'funds') renderFunds();
    }

    function doWithdrawal() {
        const m = document.querySelector('input[name="witMethod"]:checked').value;
        const amt = parseFloat(document.getElementById('witAmt').value) || 0;
        const fees = { bank: 5, crypto: 2, card: 3 };
        const fee = fees[m] || 0;
        const bal = getBalance();
        if (amt < 10) { toast('Minimum $10', 'error'); return; }
        if (amt > bal) { toast('Insufficient balance', 'error'); return; }
        if (amt > 10000) { toast('Daily limit $10,000', 'error'); return; }
        const tx = { id: 'TX' + Date.now().toString(36).toUpperCase(), type: 'withdrawal', amount: amt, method: m, fee, status: 'pending', time: Date.now() };
        S.transactions.unshift(tx); save('tx', S.transactions);
        updateHeader();
        toast('Withdrawal submitted', 'success');
        setTimeout(() => { completeTx(tx.id); if (S.page === 'funds') renderFunds(); }, 3000);
    }

    function completeTx(id) {
        const tx = S.transactions.find(t => t.id === id);
        if (tx) { tx.status = 'completed'; tx.completedAt = Date.now(); save('tx', S.transactions); updateHeader(); toast(`${tx.type === 'deposit' ? 'Deposit' : 'Withdrawal'} completed`, 'success'); }
    }

    function copyAddr(t) { navigator.clipboard.writeText(t).then(() => toast('Copied', 'success')); }

    // ==================== BILLING ====================
    function renderBilling() {
        document.getElementById('content').innerHTML = `
            <div class="space-y-6">
                <div><h2 class="text-2xl font-bold glow-text">Billing & Plans</h2><p class="text-sm text-x-muted mt-1">Manage subscription and payments</p></div>

                <div class="glass rounded-xl border border-x-cyan/20 p-6 bg-gradient-to-r from-x-cyan/5 to-transparent">
                    <div class="flex items-center justify-between">
                        <div>
                            <div class="text-sm text-x-cyan font-medium mb-1">Current Plan</div>
                            <h3 class="text-3xl font-bold glow-text">Pro Trader</h3>
                            <p class="text-sm text-x-muted mt-1">$49/month • Renews Aug 15, 2026</p>
                        </div>
                        <div class="text-right">
                            <div class="text-sm text-x-muted">Status</div>
                            <div class="flex items-center gap-2 mt-1"><span class="w-2 h-2 rounded-full bg-x-cyan pulse-dot"></span><span class="text-x-cyan font-medium">Active</span></div>
                        </div>
                    </div>
                    <div class="grid grid-cols-2 md:grid-cols-4 gap-4 mt-6">
                        ${['Unlimited Bots','Real-time Data','Priority Support','Advanced Analytics'].map(f => `<div class="text-center"><div class="text-lg font-bold text-x-cyan">${f.split(' ')[0]}</div><div class="text-xs text-x-muted">${f.split(' ').slice(1).join(' ')}</div></div>`).join('')}
                    </div>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                    ${[{name:'Starter',price:'$19',feat:['3 Bots','Basic Charts','Email Support'],btn:'Downgrade',current:false},{name:'Pro Trader',price:'$49',feat:['Unlimited Bots','Advanced Charts','Priority Support','Analytics'],btn:'Current',current:true},{name:'Enterprise',price:'$149',feat:['Everything','API Access','Custom Bots','Manager'],btn:'Upgrade',current:false}].map(plan => `
                        <div class="glass rounded-xl border ${plan.current ? 'border-2 border-x-cyan' : 'border-x-border'} p-5 hover:border-x-cyan/50 transition-all relative">
                            ${plan.current ? '<div class="absolute -top-3 left-1/2 -translate-x-1/2 px-3 py-1 bg-x-cyan text-x-bg text-xs font-bold rounded-full">CURRENT</div>' : ''}
                            <div class="text-sm text-x-muted mb-2">${plan.name}</div>
                            <div class="text-3xl font-bold">${plan.price}<span class="text-sm text-x-muted font-normal">/mo</span></div>
                            <ul class="space-y-2 mt-4 text-sm text-x-text">
                                ${plan.feat.map(f => `<li class="flex items-center gap-2"><i class="fas fa-check text-x-cyan text-xs"></i>${f}</li>`).join('')}
                            </ul>
                            <button onclick="${plan.current ? '' : `checkout('${plan.name.toLowerCase().replace(' ','')}')`}" class="w-full mt-4 py-2 rounded-lg ${plan.current ? 'bg-x-cyan text-x-bg font-bold cursor-default' : 'bg-x-surface border border-x-border hover:border-x-cyan transition-colors'} text-sm">${plan.btn}</button>
                        </div>
                    `).join('')}
                </div>

                <div class="glass rounded-xl border border-x-border p-5">
                    <div class="flex items-center justify-between mb-4"><h3 class="font-semibold text-x-cyan">Payment Methods</h3><button class="text-sm text-x-cyan hover:underline">+ Add Card</button></div>
                    <div class="flex items-center justify-between p-3 bg-x-surface rounded-lg border border-x-cyan/30">
                        <div class="flex items-center gap-3">
                            <div class="w-10 h-6 bg-gradient-to-r from-blue-600 to-indigo-600 rounded flex items-center justify-center"><i class="fab fa-cc-visa text-white text-xs"></i></div>
                            <div><div class="text-sm font-medium">Visa ending in 4242</div><div class="text-xs text-x-muted">Expires 12/27</div></div>
                        </div>
                        <span class="text-xs px-2 py-1 rounded bg-x-cyanDim text-x-cyan">Default</span>
                    </div>
                </div>

                <div class="glass rounded-xl border border-x-border p-5">
                    <h3 class="font-semibold mb-4 text-x-cyan">Invoices</h3>
                    <div class="space-y-2">
                        ${[{m:'Aug 2026',amt:'$49.00'},{m:'Jul 2026',amt:'$49.00'}].map(inv => `
                            <div class="flex items-center justify-between p-3 hover:bg-x-surface rounded-lg transition-colors cursor-pointer">
                                <div class="flex items-center gap-3"><i class="fas fa-file-invoice text-x-muted"></i><div><div class="text-sm">Pro Trader - ${inv.m}</div><div class="text-xs text-x-muted">${inv.m.split(' ')[0]} 1, 2026</div></div></div>
                                <div class="flex items-center gap-4"><span class="font-mono text-sm">${inv.amt}</span><span class="text-xs px-2 py-1 rounded bg-x-cyanDim text-x-cyan">Paid</span></div>
                            </div>
                        `).join('')}
                    </div>
                </div>
            </div>`;
    }

    function checkout(plan) {
        toast('Redirecting to Stripe...', 'info');
        // Stripe integration placeholder
    }

    // ==================== SETTINGS ====================
    function renderSettings() {
        const p = S.settings.profile || { name: 'Trader', email: 'trader@f-trade.app', mobile: '' };
        document.getElementById('content').innerHTML = `
            <div class="max-w-3xl mx-auto space-y-6">
                <div><h2 class="text-2xl font-bold glow-text">Settings</h2><p class="text-sm text-x-muted mt-1">Configure your environment</p></div>

                <div class="glass rounded-xl border border-x-border p-5">
                    <h3 class="font-semibold mb-4 flex items-center gap-2 text-x-cyan"><i class="fas fa-key"></i> Deriv API</h3>
                    <div class="space-y-4">
                        <div><label class="text-sm text-x-muted block mb-2">API Token</label>
                            <div class="flex gap-2">
                                <input type="password" id="sApiToken" value="${localStorage.getItem('f_deriv_token') || ''}" placeholder="Enter token" class="flex-1 rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border">
                                <button onclick="toggleVis('sApiToken')" class="px-3 py-2 rounded-lg bg-x-surface border border-x-border hover:border-x-cyan transition-colors"><i class="fas fa-eye text-x-muted"></i></button>
                            </div>
                            <p class="text-xs text-x-muted mt-1">Get from <a href="https://app.deriv.com/account/api-token" target="_blank" class="text-x-cyan hover:underline">Deriv</a></p>
                        </div>
                        <div><label class="text-sm text-x-muted block mb-2">App ID</label><input type="text" id="sAppId" value="${S.appId}" class="w-full rounded-lg px-3 py-2 text-sm font-mono bg-x-bg border border-x-border"></div>
                        <button onclick="saveApi()" class="px-4 py-2 rounded-lg btn-cyan text-sm">Connect & Save</button>
                    </div>
                </div>

                <div class="glass rounded-xl border border-x-border p-5">
                    <h3 class="font-semibold mb-4 flex items-center gap-2 text-x-cyan"><i class="fas fa-user"></i> Account Profile</h3>
                    <div class="flex items-center gap-4 mb-4">
                        <div id="sAvatar" class="w-16 h-16 rounded-full bg-gradient-to-br from-x-cyan to-x-purple flex items-center justify-center text-2xl font-black text-x-bg">${(p.name || 'T').charAt(0).toUpperCase()}</div>
                        <div>
                            <div id="sNameDisplay" class="font-medium">${p.name || 'Trader'}</div>
                            <div id="sEmailDisplay" class="text-sm text-x-muted">${p.email || 'trader@f-trade.app'}</div>
                            <div id="sMobileDisplay" class="text-sm text-x-muted">${p.mobile ? '<i class="fas fa-phone mr-1 text-xs"></i>' + p.mobile : ''}</div>
                        </div>
                        <button class="ml-auto px-3 py-1.5 rounded-lg bg-x-surface border border-x-border text-xs hover:border-x-cyan transition-colors">Change Avatar</button>
                    </div>
                    <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                        <div><label class="text-sm text-x-muted block mb-2">Display Name</label><input type="text" id="sName" value="${p.name || 'Trader'}" class="w-full rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border"></div>
                        <div><label class="text-sm text-x-muted block mb-2">Email</label><input type="email" id="sEmail" value="${p.email || 'trader@f-trade.app'}" class="w-full rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border"></div>
                        <div><label class="text-sm text-x-muted block mb-2">Mobile</label><input type="tel" id="sMobile" value="${p.mobile || ''}" placeholder="+1 234 567 8900" class="w-full rounded-lg px-3 py-2 text-sm bg-x-bg border border-x-border"></div>
                    </div>
                </div>

                <div class="glass rounded-xl border border-x-border p-5">
                    <h3 class="font-semibold mb-4 flex items-center gap-2 text-x-cyan"><i class="fas fa-sliders-h"></i> Trading Preferences</h3>
                    <div class="space-y-4">
                        <div class="flex items-center justify-between"><div><div class="text-sm font-medium">Default Stake</div><div class="text-xs text-x-muted">Initial trade amount</div></div><input type="number" id="sStake" value="${S.settings.defaultStake}" class="w-24 rounded-lg px-3 py-2 text-sm font-mono text-right bg-x-bg border border-x-border"></div>
                        <div class="flex items-center justify-between"><div><div class="text-sm font-medium">Risk Per Trade (%)</div><div class="text-xs text-x-muted">Max risk percentage</div></div><input type="number" id="sRisk" value="${S.settings.riskPerTrade}" min="1" max="100" class="w-24 rounded-lg px-3 py-2 text-sm font-mono text-right bg-x-bg border border-x-border"></div>
                        <div class="flex items-center justify-between"><div><div class="text-sm font-medium">Sound Effects</div><div class="text-xs text-x-muted">Trade event sounds</div></div><label class="switch"><input type="checkbox" id="sSound" ${S.settings.soundEnabled ? 'checked' : ''}><span class="slider"></span></label></div>
                        <div class="flex items-center justify-between"><div><div class="text-sm font-medium">Auto-Trade</div><div class="text-xs text-x-muted">Bots trade automatically</div></div><label class="switch"><input type="checkbox" id="sAuto" ${S.settings.autoTrade ? 'checked' : ''} onchange="toggleAutoTrade(this.checked)"><span class="slider"></span></label></div>
                        <div class="flex items-center justify-between"><div><div class="text-sm font-medium">Notifications</div><div class="text-xs text-x-muted">Price & trade alerts</div></div><label class="switch"><input type="checkbox" id="sNotify" ${S.settings.notifications ? 'checked' : ''}><span class="slider"></span></label></div>
                    </div>
                </div>

                <div class="glass rounded-xl border border-x-danger/30 p-5">
                    <h3 class="font-semibold mb-4 text-x-danger flex items-center gap-2"><i class="fas fa-exclamation-triangle"></i> Danger Zone</h3>
                    <div class="flex items-center justify-between"><div><div class="text-sm font-medium">Reset All Data</div><div class="text-xs text-x-muted">Clear everything permanently</div></div><button onclick="resetAll()" class="px-4 py-2 rounded-lg bg-x-dangerDim border border-x-danger text-x-danger text-sm hover:bg-x-danger/20 transition-colors">Reset</button></div>
                </div>

                <div class="flex justify-end"><button onclick="saveSettings()" class="px-6 py-3 rounded-lg btn-cyan text-sm">Save All Changes</button></div>
            </div>`;
    }

    function toggleVis(id) { const el = document.getElementById(id); el.type = el.type === 'password' ? 'text' : 'password'; }

    function saveApi() {
        const token = document.getElementById('sApiToken').value;
        const appId = document.getElementById('sAppId').value;
        if (token) localStorage.setItem('f_deriv_token', token);
        if (appId) { S.appId = appId; localStorage.setItem('f_app_id', appId); }
        toast('API settings saved', 'success');
    }

    function toggleAutoTrade(enabled) {
        S.settings.autoTrade = enabled;
        save('settings', S.settings);
        if (enabled) {
            startBotRunner();
            toast('Auto‑trade enabled', 'success');
        } else {
            stopBotRunner();
            toast('Auto‑trade disabled', 'info');
        }
    }

    function saveSettings() {
        const newAuto = document.getElementById('sAuto').checked;
        S.settings = {
            ...S.settings,
            defaultStake: parseFloat(document.getElementById('sStake').value) || 10,
            riskPerTrade: parseFloat(document.getElementById('sRisk').value) || 2,
            soundEnabled: document.getElementById('sSound').checked,
            autoTrade: newAuto,
            notifications: document.getElementById('sNotify').checked,
            profile: {
                name: document.getElementById('sName').value || 'Trader',
                email: document.getElementById('sEmail').value || 'trader@f-trade.app',
                mobile: document.getElementById('sMobile').value || ''
            }
        };
        save('settings', S.settings);
        updateHeader();
        if (newAuto) startBotRunner();
        else stopBotRunner();
        toast('Settings saved', 'success');
        if (S.page === 'settings') renderSettings();
    }

    function resetAll() {
        if (confirm('WARNING: Permanently delete all data?')) {
            ['f_trades','f_tx','f_bots','f_settings','f_deriv_token','f_app_id'].forEach(k => localStorage.removeItem(k));
            location.reload();
        }
    }

    // ==================== TICK SIMULATION ====================
    function simTicks() {
        ['R_100','R_75','R_50','R_25','R_10'].forEach(sym => {
            if (!S.ticks[sym]) S.ticks[sym] = { price: 5000 + Math.random() * 500, time: Date.now(), prev: 5000 };
            S.ticks[sym].prev = S.ticks[sym].price;
            S.ticks[sym].price += (Math.random() - 0.48) * 3;
            S.ticks[sym].time = Date.now();

            if (!S.priceHistory[sym]) S.priceHistory[sym] = [];
            S.priceHistory[sym].push({ price: S.ticks[sym].price, time: Date.now() });
            if (S.priceHistory[sym].length > 50) S.priceHistory[sym].shift();

            const map = { 'R_100': 'hPrice100', 'R_75': 'hPrice75' };
            const id = map[sym];
            if (id) {
                const el = document.getElementById(id);
                const ch = document.getElementById(id.replace('Price', 'Change'));
                if (el) {
                    const diff = S.ticks[sym].price - S.ticks[sym].prev;
                    el.textContent = S.ticks[sym].price.toFixed(2);
                    el.className = `text-lg font-mono font-bold ${diff >= 0 ? 'text-x-cyan glow-text' : 'text-x-danger'}`;
                    if (ch) {
                        const pct = S.ticks[sym].prev ? ((diff / S.ticks[sym].prev) * 100).toFixed(2) : '0.00';
                        ch.textContent = (diff >= 0 ? '+' : '') + pct + '%';
                        ch.className = `text-xs px-2 py-0.5 rounded ${diff >= 0 ? 'bg-x-cyanDim text-x-cyan' : 'bg-x-dangerDim text-x-danger'}`;
                    }
                }
            }
        });
    }

    // ==================== INIT ====================
    document.addEventListener('DOMContentLoaded', () => {
        updateHeader();
        go('dashboard');
        setInterval(simTicks, 1200);
        setInterval(() => { const el = document.getElementById('latency'); if (el) el.textContent = Math.floor(12 + Math.random() * 25) + 'ms'; }, 3000);

        if (S.settings.autoTrade) {
            startBotRunner();
        }
    });
    </script>
</body>
</html>
EOF

echo -e "${GREEN}Installation complete!${NC}"
echo -e "File location: $INSTALL_DIR/index.html"

echo -e "${YELLOW}How would you like to open the app?${NC}"
echo "1) Open directly with termux-open (uses default browser)"
echo "2) Start a local HTTP server and open (Python required)"
read -p "Choose (1 or 2): " choice

if [[ "$choice" == "2" ]]; then
    echo -e "${YELLOW}Starting HTTP server on port 8080...${NC}"
    termux-open "http://localhost:8080"
    python -m http.server 8080
else
    echo -e "${YELLOW}Opening file with termux-open...${NC}"
    termux-open "$INSTALL_DIR/index.html"
fi
