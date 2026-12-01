<?php

use App\Http\Controllers\Admin\DashboardController;
use App\Http\Controllers\Admin\ProductoController;
use App\Http\Controllers\Admin\UsuarioController;
use App\Http\Controllers\AuthController;
use Illuminate\Support\Facades\Route;

Route::redirect('/', '/login');

Route::middleware('guest')->group(function () {
    Route::get('/login', [AuthController::class, 'login'])->name('login');
    Route::post('/login', [AuthController::class, 'autenticar'])
        ->middleware('throttle:5,1')
        ->name('login.post');

    Route::get('/registro', [AuthController::class, 'registro'])->name('registro');
    Route::post('/registro', [AuthController::class, 'guardarRegistro'])->name('registro.guardar');
});

Route::post('/logout', [AuthController::class, 'logout'])
    ->middleware('auth')
    ->name('logout');

Route::middleware(['auth', 'rol:Comprador'])->group(function () {
    Route::view('/comprador', 'comprador.dashboard')->name('comprador.dashboard');
});

Route::middleware(['auth', 'rol:Productor'])->group(function () {
    Route::view('/productor', 'productor.dashboard')->name('productor.dashboard');
});

Route::middleware(['auth', 'rol:Administrador'])
    ->prefix('admin')
    ->name('admin.')
    ->group(function () {
        Route::get('/', [DashboardController::class, 'index'])->name('dashboard');
        Route::resource('usuarios', UsuarioController::class)->except('show');
        Route::resource('productos', ProductoController::class)->except('show');
        Route::patch('productos/{id}/visibilidad', [ProductoController::class, 'cambiarVisibilidad'])
            ->name('productos.visibilidad');
    });


