<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>AgroAyuda - Comprador</title>
    <link rel="stylesheet" href="{{ asset('css/estilos.css') }}">
</head>
<body>
    <div class="tarjeta" style="padding:40px; flex-direction:column; gap:12px;">
        <h2>Panel del Comprador</h2>
        <p>Hola, {{ Auth::user()->nombre }}. Aquí irá el inicio del comprador.</p>
        <form action="{{ route('logout') }}" method="POST">
            @csrf
            <button type="submit" class="verde">Cerrar sesión</button>
        </form>
    </div>
</body>
</html>