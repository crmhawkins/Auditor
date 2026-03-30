@extends('layouts.app')

@section('title', 'Services')

@section('content')
<div class="flex items-center justify-between mb-8">
    <div>
        <h1 class="text-2xl font-bold text-white">Services</h1>
        <p class="text-gray-500 text-sm mt-0.5">Manage your monitored endpoints</p>
    </div>
    <a href="{{ route('services.create') }}"
       class="px-4 py-2 rounded-lg text-sm bg-blue-600 hover:bg-blue-500 text-white font-medium transition flex items-center gap-2">
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"/></svg>
        Add Service
    </a>
</div>

@if($services->isEmpty())
<div class="glass rounded-2xl p-16 text-center">
    <p class="text-gray-400">No services configured yet.</p>
    <a href="{{ route('services.create') }}" class="inline-block mt-4 px-6 py-2.5 rounded-xl bg-blue-600 hover:bg-blue-500 text-white text-sm transition">Add your first service</a>
</div>
@else
<div class="glass rounded-xl overflow-hidden">
    <table class="w-full text-sm">
        <thead>
            <tr class="border-b border-white/5 text-gray-500 text-xs uppercase tracking-wider">
                <th class="px-5 py-3 text-left">Status</th>
                <th class="px-5 py-3 text-left">Name</th>
                <th class="px-5 py-3 text-left">URL</th>
                <th class="px-5 py-3 text-left">Method</th>
                <th class="px-5 py-3 text-left">Interval</th>
                <th class="px-5 py-3 text-left">Last Check</th>
                <th class="px-5 py-3 text-right">Actions</th>
            </tr>
        </thead>
        <tbody class="divide-y divide-white/5">
            @foreach($services as $service)
            <tr class="hover:bg-white/2 transition">
                <td class="px-5 py-3.5">
                    <span class="inline-flex items-center gap-1.5 text-xs px-2.5 py-0.5 rounded-full font-semibold badge-{{ $service->status }}">
                        <span class="w-1.5 h-1.5 rounded-full dot-{{ $service->status }}"></span>
                        {{ strtoupper($service->status) }}
                    </span>
                </td>
                <td class="px-5 py-3.5">
                    <div class="font-medium text-white">{{ $service->name }}</div>
                    @if($service->description)
                    <div class="text-gray-500 text-xs truncate max-w-xs">{{ $service->description }}</div>
                    @endif
                </td>
                <td class="px-5 py-3.5 font-mono text-gray-400 max-w-xs truncate">{{ $service->url }}</td>
                <td class="px-5 py-3.5">
                    <span class="px-2 py-0.5 rounded-md bg-white/5 text-gray-300 font-mono text-xs">{{ $service->method }}</span>
                </td>
                <td class="px-5 py-3.5 text-gray-400">
                    {{ $service->check_interval >= 60 ? ($service->check_interval / 60) . 'm' : $service->check_interval . 's' }}
                </td>
                <td class="px-5 py-3.5 text-gray-500 text-xs">
                    {{ $service->last_checked_at ? $service->last_checked_at->diffForHumans() : 'Never' }}
                </td>
                <td class="px-5 py-3.5 text-right">
                    <div class="flex items-center justify-end gap-2">
                        <a href="{{ route('services.show', $service) }}" class="text-xs px-2.5 py-1 rounded-lg bg-white/5 hover:bg-white/10 text-gray-300 transition">Details</a>
                        <a href="{{ route('services.edit', $service) }}" class="text-xs px-2.5 py-1 rounded-lg bg-blue-500/10 hover:bg-blue-500/20 text-blue-400 transition">Edit</a>
                        <form action="{{ route('services.destroy', $service) }}" method="POST"
                              onsubmit="return confirm('Delete this service?')">
                            @csrf @method('DELETE')
                            <button type="submit" class="text-xs px-2.5 py-1 rounded-lg bg-red-500/10 hover:bg-red-500/20 text-red-400 transition">Delete</button>
                        </form>
                    </div>
                </td>
            </tr>
            @endforeach
        </tbody>
    </table>
</div>
@endif
@endsection
