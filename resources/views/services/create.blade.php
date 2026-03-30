@extends('layouts.app')

@section('title', 'Add Service')

@section('content')
<div class="max-w-3xl mx-auto">
    <div class="mb-8">
        <a href="{{ route('dashboard') }}" class="text-gray-500 hover:text-gray-300 text-sm flex items-center gap-1.5 mb-3">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"/></svg>
            Back to Dashboard
        </a>
        <h1 class="text-2xl font-bold text-white">Add Service</h1>
        <p class="text-gray-500 text-sm mt-0.5">Configure a new endpoint to monitor</p>
    </div>

    <form action="{{ route('services.store') }}" method="POST">
        @csrf
        @include('services._form')
    </form>
</div>
@endsection
