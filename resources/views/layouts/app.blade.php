<!DOCTYPE html>
<html lang="en" class="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>@yield('title', 'Service Auditor') — Auditor</title>

    <!-- Tailwind CSS CDN -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            darkMode: 'class',
            theme: {
                extend: {
                    colors: {
                        live:    '#22c55e',
                        warning: '#f59e0b',
                        stopped: '#ef4444',
                        unknown: '#6b7280',
                    },
                    animation: {
                        'pulse-slow': 'pulse 3s cubic-bezier(0.4, 0, 0.6, 1) infinite',
                    }
                }
            }
        }
    </script>

    <!-- Alpine.js -->
    <script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3.x.x/dist/cdn.min.js"></script>

    <style>
        [x-cloak] { display: none !important; }

        .status-live    { color: #22c55e; }
        .status-warning { color: #f59e0b; }
        .status-stopped { color: #ef4444; }
        .status-unknown { color: #6b7280; }

        .card-live    { border-left: 4px solid #22c55e; }
        .card-warning { border-left: 4px solid #f59e0b; }
        .card-stopped { border-left: 4px solid #ef4444; }
        .card-unknown { border-left: 4px solid #6b7280; }

        .dot-live    { background: #22c55e; box-shadow: 0 0 8px #22c55e; }
        .dot-warning { background: #f59e0b; box-shadow: 0 0 8px #f59e0b; }
        .dot-stopped { background: #ef4444; box-shadow: 0 0 8px #ef4444; }
        .dot-unknown { background: #6b7280; }

        .badge-live    { background: rgba(34,197,94,0.15);  color: #22c55e;  border: 1px solid rgba(34,197,94,0.3); }
        .badge-warning { background: rgba(245,158,11,0.15); color: #f59e0b;  border: 1px solid rgba(245,158,11,0.3); }
        .badge-stopped { background: rgba(239,68,68,0.15);  color: #ef4444;  border: 1px solid rgba(239,68,68,0.3); }
        .badge-unknown { background: rgba(107,114,128,0.15);color: #9ca3af; border: 1px solid rgba(107,114,128,0.3); }

        .pulse-live    { animation: pulse-live 2s infinite; }
        .pulse-warning { animation: pulse-warning 2s infinite; }
        @keyframes pulse-live    { 0%,100% { box-shadow: 0 0 4px #22c55e; } 50% { box-shadow: 0 0 12px #22c55e, 0 0 20px #22c55e; } }
        @keyframes pulse-warning { 0%,100% { box-shadow: 0 0 4px #f59e0b; } 50% { box-shadow: 0 0 12px #f59e0b, 0 0 20px #f59e0b; } }

        body { background: #0f1117; }
        .glass { background: rgba(255,255,255,0.03); backdrop-filter: blur(10px); border: 1px solid rgba(255,255,255,0.06); }
        .glass-hover:hover { background: rgba(255,255,255,0.06); transition: background 0.2s; }

        ::-webkit-scrollbar { width: 6px; }
        ::-webkit-scrollbar-track { background: #1a1d27; }
        ::-webkit-scrollbar-thumb { background: #374151; border-radius: 3px; }
    </style>
</head>
<body class="text-gray-100 min-h-screen font-sans">

    <!-- Navbar -->
    <nav class="glass sticky top-0 z-50 px-6 py-4 flex items-center justify-between border-b border-white/5">
        <div class="flex items-center gap-3">
            <div class="w-8 h-8 rounded-lg bg-gradient-to-br from-blue-500 to-purple-600 flex items-center justify-center text-white font-bold text-sm">A</div>
            <a href="{{ route('dashboard') }}" class="text-white font-semibold text-lg tracking-tight">Service Auditor</a>
        </div>
        <div class="flex items-center gap-3">
            <a href="{{ route('dashboard') }}"
               class="px-3 py-1.5 rounded-lg text-sm {{ request()->routeIs('dashboard') ? 'bg-white/10 text-white' : 'text-gray-400 hover:text-white hover:bg-white/5' }} transition">
                Dashboard
            </a>
            <a href="{{ route('services.index') }}"
               class="px-3 py-1.5 rounded-lg text-sm {{ request()->routeIs('services.*') ? 'bg-white/10 text-white' : 'text-gray-400 hover:text-white hover:bg-white/5' }} transition">
                Services
            </a>
            <a href="{{ route('services.create') }}"
               class="px-4 py-1.5 rounded-lg text-sm bg-blue-600 hover:bg-blue-500 text-white font-medium transition flex items-center gap-1.5">
                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"/></svg>
                Add Service
            </a>
        </div>
    </nav>

    <!-- Flash messages -->
    @if(session('success'))
    <div x-data="{ show: true }" x-show="show" x-init="setTimeout(() => show = false, 4000)"
         class="mx-6 mt-4 p-3 rounded-lg bg-green-500/10 border border-green-500/20 text-green-400 text-sm flex items-center justify-between">
        <span>{{ session('success') }}</span>
        <button @click="show = false" class="text-green-400/60 hover:text-green-400">✕</button>
    </div>
    @endif

    <!-- Main content -->
    <main class="px-6 py-8 max-w-screen-xl mx-auto">
        @yield('content')
    </main>

    <!-- Footer -->
    <footer class="mt-16 px-6 py-4 border-t border-white/5 text-center text-gray-600 text-xs">
        Service Auditor — Real-time monitoring dashboard
    </footer>

    @stack('scripts')
</body>
</html>
