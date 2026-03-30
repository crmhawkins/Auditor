@extends('layouts.app')

@section('title', 'Dashboard')

@section('content')
<div x-data="auditor()" x-init="init()">

    <!-- Header -->
    <div class="flex items-center justify-between mb-8">
        <div>
            <h1 class="text-2xl font-bold text-white">Dashboard</h1>
            <p class="text-gray-500 text-sm mt-0.5">Real-time service monitoring</p>
        </div>
        <div class="flex items-center gap-3">
            <span class="text-xs text-gray-500" x-text="'Last refresh: ' + lastRefresh"></span>
            <button @click="checkAll()" :disabled="checking"
                    class="px-4 py-2 rounded-lg text-sm bg-blue-600 hover:bg-blue-500 disabled:opacity-50 text-white font-medium transition flex items-center gap-2">
                <svg class="w-4 h-4" :class="{ 'animate-spin': checking }" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"/>
                </svg>
                <span x-text="checking ? 'Checking...' : 'Check All'"></span>
            </button>
        </div>
    </div>

    <!-- Stats bar -->
    <div class="grid grid-cols-2 sm:grid-cols-4 gap-4 mb-8">
        <div class="glass rounded-xl p-4">
            <div class="text-2xl font-bold text-white" x-text="counts.total ?? {{ $stats['total'] }}"></div>
            <div class="text-xs text-gray-400 mt-0.5">Total Services</div>
        </div>
        <div class="glass rounded-xl p-4">
            <div class="text-2xl font-bold text-green-400" x-text="counts.live ?? {{ $stats['live'] }}"></div>
            <div class="text-xs text-gray-400 mt-0.5">Live</div>
            <div class="w-full bg-gray-800 rounded-full h-1 mt-2">
                <div class="bg-green-400 h-1 rounded-full transition-all duration-500"
                     :style="'width:' + (counts.total > 0 ? Math.round((counts.live / counts.total) * 100) : 0) + '%'"></div>
            </div>
        </div>
        <div class="glass rounded-xl p-4">
            <div class="text-2xl font-bold text-yellow-400" x-text="counts.warning ?? {{ $stats['warning'] }}"></div>
            <div class="text-xs text-gray-400 mt-0.5">Warning</div>
            <div class="w-full bg-gray-800 rounded-full h-1 mt-2">
                <div class="bg-yellow-400 h-1 rounded-full transition-all duration-500"
                     :style="'width:' + (counts.total > 0 ? Math.round((counts.warning / counts.total) * 100) : 0) + '%'"></div>
            </div>
        </div>
        <div class="glass rounded-xl p-4">
            <div class="text-2xl font-bold text-red-400" x-text="counts.stopped ?? {{ $stats['stopped'] }}"></div>
            <div class="text-xs text-gray-400 mt-0.5">Stopped</div>
            <div class="w-full bg-gray-800 rounded-full h-1 mt-2">
                <div class="bg-red-400 h-1 rounded-full transition-all duration-500"
                     :style="'width:' + (counts.total > 0 ? Math.round((counts.stopped / counts.total) * 100) : 0) + '%'"></div>
            </div>
        </div>
    </div>

    @if($services->isEmpty())
    <!-- Empty state -->
    <div class="glass rounded-2xl p-16 text-center">
        <div class="w-16 h-16 mx-auto mb-4 rounded-2xl bg-blue-500/10 flex items-center justify-center">
            <svg class="w-8 h-8 text-blue-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M9 3H5a2 2 0 00-2 2v4m6-6h10a2 2 0 012 2v4M9 3v18m0 0h10a2 2 0 002-2V9M9 21H5a2 2 0 01-2-2V9m0 0h18"/>
            </svg>
        </div>
        <h3 class="text-white font-semibold text-lg">No services configured</h3>
        <p class="text-gray-500 text-sm mt-1 mb-6">Add your first service endpoint to start monitoring</p>
        <a href="{{ route('services.create') }}" class="inline-flex items-center gap-2 px-6 py-2.5 rounded-xl bg-blue-600 hover:bg-blue-500 text-white text-sm font-medium transition">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"/></svg>
            Add First Service
        </a>
    </div>
    @else

    <!-- Filter tabs -->
    <div class="flex gap-2 mb-6 flex-wrap">
        <button @click="filter = 'all'"
                :class="filter === 'all' ? 'bg-white/10 text-white' : 'text-gray-400 hover:text-white hover:bg-white/5'"
                class="px-3 py-1.5 rounded-lg text-sm transition">All</button>
        <button @click="filter = 'live'"
                :class="filter === 'live' ? 'bg-green-500/20 text-green-400' : 'text-gray-400 hover:text-white hover:bg-white/5'"
                class="px-3 py-1.5 rounded-lg text-sm transition flex items-center gap-1.5">
            <span class="w-1.5 h-1.5 rounded-full bg-green-400"></span> Live
        </button>
        <button @click="filter = 'warning'"
                :class="filter === 'warning' ? 'bg-yellow-500/20 text-yellow-400' : 'text-gray-400 hover:text-white hover:bg-white/5'"
                class="px-3 py-1.5 rounded-lg text-sm transition flex items-center gap-1.5">
            <span class="w-1.5 h-1.5 rounded-full bg-yellow-400"></span> Warning
        </button>
        <button @click="filter = 'stopped'"
                :class="filter === 'stopped' ? 'bg-red-500/20 text-red-400' : 'text-gray-400 hover:text-white hover:bg-white/5'"
                class="px-3 py-1.5 rounded-lg text-sm transition flex items-center gap-1.5">
            <span class="w-1.5 h-1.5 rounded-full bg-red-400"></span> Stopped
        </button>
    </div>

    <!-- Services grid -->
    <div class="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
        @foreach($services as $service)
        <div class="glass glass-hover rounded-xl p-5 card-{{ $service->status }} transition-all duration-300"
             x-show="filter === 'all' || statuses['{{ $service->id }}'] === filter || (!statuses['{{ $service->id }}'] && '{{ $service->status }}' === filter)"
             :class="'card-' + (statuses['{{ $service->id }}'] ?? '{{ $service->status }}')"
             id="card-{{ $service->id }}">

            <!-- Top row: status dot + name + method badge -->
            <div class="flex items-start justify-between mb-3">
                <div class="flex items-center gap-2.5 min-w-0">
                    <div class="w-2.5 h-2.5 rounded-full flex-shrink-0 dot-{{ $service->status }} transition-all duration-500"
                         :class="'dot-' + (statuses['{{ $service->id }}'] ?? '{{ $service->status }}')"
                         :class="{ 'pulse-live': (statuses['{{ $service->id }}'] ?? '{{ $service->status }}') === 'live', 'pulse-warning': (statuses['{{ $service->id }}'] ?? '{{ $service->status }}') === 'warning' }">
                    </div>
                    <h3 class="font-semibold text-white truncate">{{ $service->name }}</h3>
                </div>
                <div class="flex items-center gap-2 flex-shrink-0 ml-2">
                    <span class="text-xs px-2 py-0.5 rounded-md bg-white/5 text-gray-400 font-mono">{{ $service->method }}</span>
                    <span class="text-xs px-2.5 py-0.5 rounded-full font-semibold badge-{{ $service->status }} transition-all duration-500"
                          :class="'badge-' + (statuses['{{ $service->id }}'] ?? '{{ $service->status }}')"
                          x-text="(statuses['{{ $service->id }}'] ?? '{{ $service->status }}').toUpperCase()">
                    </span>
                </div>
            </div>

            <!-- URL -->
            <div class="text-xs text-gray-500 truncate font-mono mb-3 bg-white/3 px-2 py-1 rounded">{{ $service->url }}</div>

            @if($service->description)
            <p class="text-xs text-gray-400 mb-3 line-clamp-2">{{ $service->description }}</p>
            @endif

            <!-- Metrics row -->
            <div class="grid grid-cols-3 gap-2 mb-4">
                <div class="bg-white/3 rounded-lg p-2 text-center">
                    <div class="text-xs text-gray-500">Status</div>
                    <div class="text-sm font-mono font-semibold text-gray-300 mt-0.5"
                         x-text="responseCodes['{{ $service->id }}'] ?? '{{ $service->last_response_code ?? '-' }}'">
                    </div>
                </div>
                <div class="bg-white/3 rounded-lg p-2 text-center">
                    <div class="text-xs text-gray-500">Response</div>
                    <div class="text-sm font-mono font-semibold text-gray-300 mt-0.5"
                         x-text="responseTimes['{{ $service->id }}'] ? responseTimes['{{ $service->id }}'] + 'ms' : '{{ $service->last_response_time ? round($service->last_response_time) . 'ms' : '-' }}'">
                    </div>
                </div>
                <div class="bg-white/3 rounded-lg p-2 text-center">
                    <div class="text-xs text-gray-500">Interval</div>
                    <div class="text-sm font-semibold text-gray-300 mt-0.5">{{ $service->check_interval >= 60 ? ($service->check_interval / 60) . 'm' : $service->check_interval . 's' }}</div>
                </div>
            </div>

            <!-- Error message (if any) -->
            <div x-show="errors['{{ $service->id }}']" x-cloak
                 class="text-xs text-red-400/80 bg-red-500/10 rounded-lg px-2 py-1.5 mb-3 font-mono truncate"
                 x-text="errors['{{ $service->id }}']">
            </div>
            @if($service->last_error && $service->status !== 'live')
            <div x-show="!errors['{{ $service->id }}']" class="text-xs text-red-400/80 bg-red-500/10 rounded-lg px-2 py-1.5 mb-3 font-mono truncate">
                {{ $service->last_error }}
            </div>
            @endif

            <!-- Footer: last checked + actions -->
            <div class="flex items-center justify-between pt-3 border-t border-white/5">
                <span class="text-xs text-gray-600"
                      x-text="lastChecked['{{ $service->id }}'] ?? '{{ $service->last_checked_at ? $service->last_checked_at->diffForHumans() : 'Never checked' }}'">
                </span>
                <div class="flex items-center gap-2">
                    <button @click="checkOne({{ $service->id }})"
                            :disabled="checking || singleChecking[{{ $service->id }}]"
                            class="text-xs px-2.5 py-1 rounded-lg bg-white/5 hover:bg-white/10 text-gray-300 transition disabled:opacity-40 flex items-center gap-1">
                        <svg class="w-3 h-3" :class="{ 'animate-spin': singleChecking[{{ $service->id }}] }" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"/>
                        </svg>
                        Check
                    </button>
                    <a href="{{ route('services.show', $service) }}" class="text-xs px-2.5 py-1 rounded-lg bg-white/5 hover:bg-white/10 text-gray-300 transition">Details</a>
                    <a href="{{ route('services.edit', $service) }}" class="text-xs px-2.5 py-1 rounded-lg bg-blue-500/10 hover:bg-blue-500/20 text-blue-400 transition">Edit</a>
                </div>
            </div>
        </div>
        @endforeach
    </div>
    @endif

</div>
@endsection

@push('scripts')
<script>
function auditor() {
    return {
        checking: false,
        filter: 'all',
        lastRefresh: 'Never',
        statuses: {},
        responseCodes: {},
        responseTimes: {},
        lastChecked: {},
        errors: {},
        singleChecking: {},
        counts: {
            total: {{ $stats['total'] }},
            live: {{ $stats['live'] }},
            warning: {{ $stats['warning'] }},
            stopped: {{ $stats['stopped'] }},
        },
        autoRefreshInterval: null,

        init() {
            this.startAutoRefresh();
        },

        startAutoRefresh() {
            // Poll statuses every 15 seconds (no rechecking, just fetching current DB state)
            this.autoRefreshInterval = setInterval(() => this.pollStatuses(), 15000);
        },

        async pollStatuses() {
            try {
                const res = await fetch('/api/statuses', { headers: { 'X-CSRF-TOKEN': document.querySelector('meta[name=csrf-token]').content } });
                const data = await res.json();
                this.updateFromData(data);
                this.lastRefresh = new Date().toLocaleTimeString();
            } catch(e) {}
        },

        async checkAll() {
            this.checking = true;
            try {
                const res = await fetch('/api/check-all', {
                    method: 'POST',
                    headers: {
                        'X-CSRF-TOKEN': document.querySelector('meta[name=csrf-token]').content,
                        'Content-Type': 'application/json'
                    }
                });
                const data = await res.json();
                this.updateFromData(data);
                this.lastRefresh = new Date().toLocaleTimeString();
            } catch(e) {
                console.error(e);
            } finally {
                this.checking = false;
            }
        },

        async checkOne(id) {
            this.singleChecking[id] = true;
            try {
                const res = await fetch(`/api/check/${id}`, {
                    method: 'POST',
                    headers: {
                        'X-CSRF-TOKEN': document.querySelector('meta[name=csrf-token]').content,
                        'Content-Type': 'application/json'
                    }
                });
                const s = await res.json();
                this.statuses[s.id]      = s.status;
                this.responseCodes[s.id] = s.last_response_code;
                this.responseTimes[s.id] = s.last_response_time ? Math.round(s.last_response_time) : null;
                this.lastChecked[s.id]   = s.last_checked_at;
                this.errors[s.id]        = s.last_error;
                this.recalcCounts();
            } catch(e) {
                console.error(e);
            } finally {
                this.singleChecking[id] = false;
            }
        },

        updateFromData(data) {
            data.forEach(s => {
                this.statuses[s.id]      = s.status;
                this.responseCodes[s.id] = s.last_response_code;
                this.responseTimes[s.id] = s.last_response_time ? Math.round(s.last_response_time) : null;
                this.lastChecked[s.id]   = s.last_checked_at;
                this.errors[s.id]        = s.last_error;
            });
            this.recalcCounts();
        },

        recalcCounts() {
            const vals = Object.values(this.statuses);
            this.counts.total   = vals.length || {{ $stats['total'] }};
            this.counts.live    = vals.filter(s => s === 'live').length;
            this.counts.warning = vals.filter(s => s === 'warning').length;
            this.counts.stopped = vals.filter(s => s === 'stopped').length;
        }
    }
}
</script>
@endpush
