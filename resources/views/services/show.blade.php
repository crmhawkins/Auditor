@extends('layouts.app')

@section('title', $service->name)

@section('content')
<div x-data="serviceDetail()" x-init="init()">

    <!-- Header -->
    <div class="flex items-start justify-between mb-8">
        <div>
            <a href="{{ route('dashboard') }}" class="text-gray-500 hover:text-gray-300 text-sm flex items-center gap-1.5 mb-3">
                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"/></svg>
                Back to Dashboard
            </a>
            <div class="flex items-center gap-3">
                <div class="w-3 h-3 rounded-full dot-{{ $service->status }}"
                     :class="'dot-' + currentStatus"
                     :class="{ 'pulse-live': currentStatus === 'live', 'pulse-warning': currentStatus === 'warning' }">
                </div>
                <h1 class="text-2xl font-bold text-white">{{ $service->name }}</h1>
                <span class="text-xs px-3 py-1 rounded-full font-semibold badge-{{ $service->status }} transition-all"
                      :class="'badge-' + currentStatus"
                      x-text="currentStatus.toUpperCase()">
                </span>
            </div>
            <p class="text-gray-500 text-sm mt-1 ml-6 font-mono">{{ $service->url }}</p>
        </div>
        <div class="flex gap-2">
            <button @click="checkNow()" :disabled="checking"
                    class="px-4 py-2 rounded-lg text-sm bg-blue-600 hover:bg-blue-500 disabled:opacity-50 text-white font-medium transition flex items-center gap-2">
                <svg class="w-4 h-4" :class="{ 'animate-spin': checking }" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"/>
                </svg>
                <span x-text="checking ? 'Checking...' : 'Check Now'"></span>
            </button>
            <a href="{{ route('services.edit', $service) }}"
               class="px-4 py-2 rounded-lg text-sm bg-white/5 hover:bg-white/10 text-white transition">
                Edit
            </a>
        </div>
    </div>

    <!-- Config cards -->
    <div class="grid grid-cols-2 sm:grid-cols-4 gap-4 mb-6">
        <div class="glass rounded-xl p-4">
            <div class="text-xs text-gray-500 mb-1">Method</div>
            <div class="font-mono font-bold text-white">{{ $service->method }}</div>
        </div>
        <div class="glass rounded-xl p-4">
            <div class="text-xs text-gray-500 mb-1">Expected Code</div>
            <div class="font-mono font-bold text-white">{{ $service->expected_status_code }}</div>
        </div>
        <div class="glass rounded-xl p-4">
            <div class="text-xs text-gray-500 mb-1">Check Interval</div>
            <div class="font-bold text-white">{{ $service->check_interval >= 60 ? ($service->check_interval / 60) . 'm' : $service->check_interval . 's' }}</div>
        </div>
        <div class="glass rounded-xl p-4">
            <div class="text-xs text-gray-500 mb-1">Timeout</div>
            <div class="font-bold text-white">{{ $service->timeout }}s</div>
        </div>
    </div>

    <!-- Last result -->
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-6">
        <div class="glass rounded-xl p-5">
            <h3 class="text-sm font-semibold text-gray-300 mb-4">Last Check Result</h3>
            <div class="space-y-3">
                <div class="flex justify-between text-sm">
                    <span class="text-gray-500">Response Code</span>
                    <span class="font-mono text-white" x-text="lastCode ?? '{{ $service->last_response_code ?? '-' }}'"></span>
                </div>
                <div class="flex justify-between text-sm">
                    <span class="text-gray-500">Response Time</span>
                    <span class="font-mono text-white"
                          x-text="lastTime ? lastTime + ' ms' : '{{ $service->last_response_time ? round($service->last_response_time) . ' ms' : '-' }}'"></span>
                </div>
                <div class="flex justify-between text-sm">
                    <span class="text-gray-500">Checked</span>
                    <span class="text-white" x-text="lastCheckedAt ?? '{{ $service->last_checked_at ? $service->last_checked_at->diffForHumans() : 'Never' }}'"></span>
                </div>
                @if($service->expected_body_contains)
                <div class="flex justify-between text-sm">
                    <span class="text-gray-500">Expects in body</span>
                    <span class="font-mono text-gray-300 text-xs">{{ $service->expected_body_contains }}</span>
                </div>
                @endif
            </div>
            @if($service->last_error)
            <div class="mt-3 p-2 rounded-lg bg-red-500/10 text-red-400 text-xs font-mono" x-show="!lastError">
                {{ $service->last_error }}
            </div>
            @endif
            <div class="mt-3 p-2 rounded-lg bg-red-500/10 text-red-400 text-xs font-mono" x-show="lastError" x-cloak x-text="lastError"></div>
        </div>

        <div class="glass rounded-xl p-5">
            <h3 class="text-sm font-semibold text-gray-300 mb-4">Configuration</h3>
            <div class="space-y-3 text-sm">
                @if($service->headers)
                <div>
                    <div class="text-gray-500 mb-1">Headers</div>
                    <pre class="font-mono text-xs text-gray-300 bg-white/3 rounded-lg p-2 overflow-auto max-h-24">{{ json_encode($service->headers, JSON_PRETTY_PRINT) }}</pre>
                </div>
                @endif
                @if($service->body)
                <div>
                    <div class="text-gray-500 mb-1">Request Body ({{ $service->body_type }})</div>
                    <pre class="font-mono text-xs text-gray-300 bg-white/3 rounded-lg p-2 overflow-auto max-h-24">{{ $service->body }}</pre>
                </div>
                @endif
                @if(!$service->headers && !$service->body)
                <p class="text-gray-600 text-xs">No headers or body configured.</p>
                @endif
            </div>
        </div>
    </div>

    <!-- Check History -->
    <div class="glass rounded-xl p-5">
        <h3 class="text-sm font-semibold text-gray-300 mb-4">Recent Check History <span class="text-gray-600 font-normal">(last 50)</span></h3>

        @if($checks->isEmpty())
        <p class="text-gray-600 text-sm">No checks recorded yet.</p>
        @else
        <div class="overflow-x-auto">
            <table class="w-full text-xs">
                <thead>
                    <tr class="text-gray-600 text-left border-b border-white/5">
                        <th class="pb-2 pr-4">Time</th>
                        <th class="pb-2 pr-4">Status</th>
                        <th class="pb-2 pr-4">HTTP</th>
                        <th class="pb-2 pr-4">Response Time</th>
                        <th class="pb-2">Error</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-white/3">
                    @foreach($checks as $check)
                    <tr class="hover:bg-white/2 transition">
                        <td class="py-2 pr-4 text-gray-500 whitespace-nowrap">{{ $check->created_at->format('Y-m-d H:i:s') }}</td>
                        <td class="py-2 pr-4">
                            <span class="px-2 py-0.5 rounded-full font-semibold badge-{{ $check->status }}">
                                {{ strtoupper($check->status) }}
                            </span>
                        </td>
                        <td class="py-2 pr-4 font-mono text-gray-300">{{ $check->response_code ?? '-' }}</td>
                        <td class="py-2 pr-4 font-mono text-gray-300">{{ $check->response_time ? round($check->response_time) . ' ms' : '-' }}</td>
                        <td class="py-2 text-red-400/70 font-mono truncate max-w-xs">{{ $check->error ?? '' }}</td>
                    </tr>
                    @endforeach
                </tbody>
            </table>
        </div>
        @endif
    </div>

</div>
@endsection

@push('scripts')
<script>
function serviceDetail() {
    return {
        checking: false,
        currentStatus: '{{ $service->status }}',
        lastCode: null,
        lastTime: null,
        lastCheckedAt: null,
        lastError: null,

        init() {},

        async checkNow() {
            this.checking = true;
            try {
                const res = await fetch('/api/check/{{ $service->id }}', {
                    method: 'POST',
                    headers: {
                        'X-CSRF-TOKEN': document.querySelector('meta[name=csrf-token]').content,
                        'Content-Type': 'application/json'
                    }
                });
                const data = await res.json();
                this.currentStatus  = data.status;
                this.lastCode       = data.last_response_code;
                this.lastTime       = data.last_response_time ? Math.round(data.last_response_time) : null;
                this.lastCheckedAt  = data.last_checked_at;
                this.lastError      = data.last_error;
                // Reload page after 1s to refresh history table
                setTimeout(() => window.location.reload(), 1200);
            } catch(e) {
                console.error(e);
            } finally {
                this.checking = false;
            }
        }
    }
}
</script>
@endpush
