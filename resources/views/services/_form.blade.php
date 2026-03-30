{{-- Shared form partial for create/edit --}}
<div x-data="serviceForm()" class="space-y-6">

    <!-- Name & Description -->
    <div class="glass rounded-xl p-6 space-y-4">
        <h2 class="text-sm font-semibold text-gray-300 uppercase tracking-wider mb-4">General</h2>

        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
                <label class="block text-sm text-gray-400 mb-1.5">Service Name <span class="text-red-400">*</span></label>
                <input type="text" name="name" value="{{ old('name', $service->name ?? '') }}"
                       class="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-blue-500 transition placeholder-gray-600"
                       placeholder="My API Service" required>
                @error('name') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
            </div>
            <div>
                <label class="block text-sm text-gray-400 mb-1.5">Description</label>
                <input type="text" name="description" value="{{ old('description', $service->description ?? '') }}"
                       class="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-blue-500 transition placeholder-gray-600"
                       placeholder="Optional description">
            </div>
        </div>
    </div>

    <!-- Endpoint -->
    <div class="glass rounded-xl p-6 space-y-4">
        <h2 class="text-sm font-semibold text-gray-300 uppercase tracking-wider mb-4">Endpoint</h2>

        <div class="flex gap-3">
            <div class="w-36">
                <label class="block text-sm text-gray-400 mb-1.5">Method <span class="text-red-400">*</span></label>
                <select name="method" x-model="method"
                        class="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-blue-500 transition">
                    @foreach(['GET','POST','PUT','PATCH','DELETE','HEAD'] as $m)
                    <option value="{{ $m }}" {{ old('method', $service->method ?? 'GET') === $m ? 'selected' : '' }}>{{ $m }}</option>
                    @endforeach
                </select>
            </div>
            <div class="flex-1">
                <label class="block text-sm text-gray-400 mb-1.5">URL <span class="text-red-400">*</span></label>
                <input type="url" name="url" value="{{ old('url', $service->url ?? '') }}"
                       class="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-blue-500 transition placeholder-gray-600 font-mono"
                       placeholder="https://api.example.com/health" required>
                @error('url') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
            </div>
        </div>

        <!-- Headers -->
        <div>
            <label class="block text-sm text-gray-400 mb-1.5">Headers <span class="text-gray-600 text-xs">(one per line: Key: Value)</span></label>
            <textarea name="headers_raw" rows="4"
                      class="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-blue-500 transition placeholder-gray-600 font-mono resize-y"
                      placeholder="Authorization: Bearer token123&#10;Content-Type: application/json">{{ old('headers_raw', isset($service) && $service->headers ? collect($service->headers)->map(fn($v,$k) => "$k: $v")->implode("\n") : '') }}</textarea>
        </div>

        <!-- Body (shown only for POST/PUT/PATCH) -->
        <div x-show="['POST','PUT','PATCH'].includes(method)" x-cloak>
            <div class="flex items-center gap-3 mb-2">
                <label class="block text-sm text-gray-400">Request Body</label>
                <div class="flex rounded-lg overflow-hidden border border-white/10">
                    @foreach(['json','form','raw'] as $bt)
                    <label class="cursor-pointer">
                        <input type="radio" name="body_type" value="{{ $bt }}" class="sr-only"
                               {{ old('body_type', $service->body_type ?? 'json') === $bt ? 'checked' : '' }}>
                        <span class="px-2.5 py-1 text-xs transition"
                              :class="bodyType === '{{ $bt }}' ? 'bg-blue-600 text-white' : 'text-gray-400 hover:bg-white/5'"
                              @click="bodyType = '{{ $bt }}'">{{ strtoupper($bt) }}</span>
                    </label>
                    @endforeach
                </div>
            </div>
            <textarea name="body" rows="6"
                      class="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-blue-500 transition placeholder-gray-600 font-mono resize-y"
                      :placeholder="bodyType === 'json' ? '{\"key\": \"value\"}' : bodyType === 'form' ? '{\"field\": \"value\"}' : 'Raw body content'">{{ old('body', $service->body ?? '') }}</textarea>
        </div>
        <input type="hidden" name="body_type" :value="bodyType" x-show="!['POST','PUT','PATCH'].includes(method)">
    </div>

    <!-- Expected Response -->
    <div class="glass rounded-xl p-6 space-y-4">
        <h2 class="text-sm font-semibold text-gray-300 uppercase tracking-wider mb-4">Expected Response <span class="text-gray-600 font-normal text-xs">(defines "Live" state)</span></h2>

        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
                <label class="block text-sm text-gray-400 mb-1.5">Expected Status Code <span class="text-red-400">*</span></label>
                <input type="number" name="expected_status_code" value="{{ old('expected_status_code', $service->expected_status_code ?? 200) }}"
                       class="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-blue-500 transition"
                       min="100" max="599" required>
                @error('expected_status_code') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
            </div>
            <div>
                <label class="block text-sm text-gray-400 mb-1.5">Body Contains <span class="text-gray-600 text-xs">(optional)</span></label>
                <input type="text" name="expected_body_contains" value="{{ old('expected_body_contains', $service->expected_body_contains ?? '') }}"
                       class="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-blue-500 transition placeholder-gray-600 font-mono"
                       placeholder='"status":"ok"'>
                <p class="text-xs text-gray-600 mt-1">Response must contain this string to be "Live"</p>
            </div>
        </div>

        <div class="p-3 rounded-lg bg-white/3 border border-white/5 text-xs text-gray-500 space-y-1">
            <p><span class="badge-live px-1.5 py-0.5 rounded text-xs font-semibold">LIVE</span> — Status code matches AND body contains expected string (if set)</p>
            <p><span class="badge-warning px-1.5 py-0.5 rounded text-xs font-semibold">WARNING</span> — Connected but response doesn't match expected criteria</p>
            <p><span class="badge-stopped px-1.5 py-0.5 rounded text-xs font-semibold">STOPPED</span> — Connection refused, timeout, or DNS error</p>
        </div>
    </div>

    <!-- Monitoring settings -->
    <div class="glass rounded-xl p-6 space-y-4">
        <h2 class="text-sm font-semibold text-gray-300 uppercase tracking-wider mb-4">Monitoring</h2>

        <div class="grid grid-cols-1 sm:grid-cols-3 gap-4">
            <div>
                <label class="block text-sm text-gray-400 mb-1.5">Check Interval (seconds) <span class="text-red-400">*</span></label>
                <input type="number" name="check_interval" value="{{ old('check_interval', $service->check_interval ?? 60) }}"
                       class="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-blue-500 transition"
                       min="10" max="86400" required>
                <p class="text-xs text-gray-600 mt-1">Min: 10s — for scheduler</p>
            </div>
            <div>
                <label class="block text-sm text-gray-400 mb-1.5">Timeout (seconds) <span class="text-red-400">*</span></label>
                <input type="number" name="timeout" value="{{ old('timeout', $service->timeout ?? 10) }}"
                       class="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-blue-500 transition"
                       min="1" max="60" required>
            </div>
            <div>
                <label class="block text-sm text-gray-400 mb-1.5">Sort Order</label>
                <input type="number" name="sort_order" value="{{ old('sort_order', $service->sort_order ?? 0) }}"
                       class="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-blue-500 transition">
            </div>
        </div>

        <div class="flex flex-wrap gap-6">
            <div class="flex items-center gap-3">
                <label class="relative inline-flex items-center cursor-pointer">
                    <input type="checkbox" name="is_active" value="1" class="sr-only peer"
                           {{ old('is_active', $service->is_active ?? true) ? 'checked' : '' }}>
                    <div class="w-10 h-5 bg-gray-700 peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-5 after:content-[''] after:absolute after:top-0.5 after:left-[2px] after:bg-white after:rounded-full after:h-4 after:w-4 after:transition-all peer-checked:bg-blue-600"></div>
                </label>
                <span class="text-sm text-gray-300">Active monitoring</span>
            </div>

            <div class="flex items-center gap-3">
                <label class="relative inline-flex items-center cursor-pointer">
                    <input type="checkbox" name="verify_ssl" value="1" class="sr-only peer"
                           {{ old('verify_ssl', $service->verify_ssl ?? true) ? 'checked' : '' }}>
                    <div class="w-10 h-5 bg-gray-700 peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-5 after:content-[''] after:absolute after:top-0.5 after:left-[2px] after:bg-white after:rounded-full after:h-4 after:w-4 after:transition-all peer-checked:bg-blue-600"></div>
                </label>
                <div>
                    <span class="text-sm text-gray-300">Verify SSL certificate</span>
                    <p class="text-xs text-gray-600 mt-0.5">Disable for self-signed certs or IP-based HTTPS endpoints</p>
                </div>
            </div>
        </div>
    </div>

    <!-- Submit -->
    <div class="flex justify-end gap-3">
        <a href="{{ route('dashboard') }}" class="px-5 py-2.5 rounded-xl text-sm text-gray-400 hover:text-white hover:bg-white/5 transition">Cancel</a>
        <button type="submit" class="px-6 py-2.5 rounded-xl text-sm bg-blue-600 hover:bg-blue-500 text-white font-medium transition">
            {{ isset($service) && $service->exists ? 'Save Changes' : 'Create Service' }}
        </button>
    </div>
</div>

@push('scripts')
<script>
function serviceForm() {
    return {
        method: '{{ old('method', $service->method ?? 'GET') }}',
        bodyType: '{{ old('body_type', $service->body_type ?? 'json') }}',
        init() {
            // sync radio buttons with bodyType
            document.querySelectorAll('input[name="body_type"]').forEach(r => {
                r.addEventListener('change', () => { if(r.checked) this.bodyType = r.value; });
            });
        }
    }
}
</script>
@endpush
