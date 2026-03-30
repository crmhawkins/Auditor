@extends('layouts.app')

@section('title', 'Edit ' . $service->name)

@section('content')
<div class="max-w-3xl mx-auto">
    <div class="mb-8">
        <a href="{{ route('dashboard') }}" class="text-gray-500 hover:text-gray-300 text-sm flex items-center gap-1.5 mb-3">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"/></svg>
            Back to Dashboard
        </a>
        <div class="flex items-center justify-between">
            <div>
                <h1 class="text-2xl font-bold text-white">Edit: {{ $service->name }}</h1>
                <p class="text-gray-500 text-sm mt-0.5">Update service configuration</p>
            </div>
            <span class="text-xs px-3 py-1 rounded-full font-semibold badge-{{ $service->status }}">
                {{ strtoupper($service->status) }}
            </span>
        </div>
    </div>

    <form action="{{ route('services.update', $service) }}" method="POST">
        @csrf @method('PUT')
        @include('services._form')
    </form>

    <!-- Danger zone -->
    <div class="mt-6 glass rounded-xl p-5 border border-red-500/10">
        <h3 class="text-sm font-semibold text-red-400 mb-3">Danger Zone</h3>
        <form action="{{ route('services.destroy', $service) }}" method="POST"
              onsubmit="return confirm('Are you sure you want to delete {{ $service->name }}? This will also delete all check history.')">
            @csrf @method('DELETE')
            <button type="submit" class="px-4 py-2 rounded-lg text-sm bg-red-500/10 hover:bg-red-500/20 text-red-400 transition">
                Delete this service
            </button>
        </form>
    </div>
</div>
@endsection
