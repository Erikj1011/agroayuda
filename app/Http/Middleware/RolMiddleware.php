<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RolMiddleware
{
    public function handle(Request $request, Closure $next, string ...$roles): Response
    {
        $usuario = $request->user();

        if (! $usuario || $usuario->estado !== 'Activo' || ! $usuario->tieneRol(...$roles)) {
    abort(403, 'No tienes permiso para entrar a esta sección.');
}

        return $next($request);
    }
}