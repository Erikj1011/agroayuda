<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AgroAyuda - Iniciar sesión</title>
    <link rel="stylesheet" href="{{ asset('css/estilos.css') }}">
</head>
<body>
<div class="tarjeta">
    <div class="izquierda">
        <img src="{{ asset('imagenes/imagendeinicioconlogo.jpg') }}" alt="AgroAyuda - Del campo a tu mesa">
    </div>
    <div class="derecha">
        <h2>Iniciar sesión</h2>
        <p class="gris">Ingresa con tus datos para continuar</p>

        @if (session('mensaje'))
            <p style="color: green;">{{ session('mensaje') }}</p>
        @endif
        @if ($errors->any())
            <div style="color: red;">
                @foreach ($errors->all() as $error)
                    <p>{{ $error }}</p>
                @endforeach
            </div>
        @endif

        <form action="{{ route('login.post') }}" method="POST">
            @csrf
            <label>Correo electrónico</label>
            <input type="email" name="correo" placeholder="ejemplo@correo.com" value="{{ old('correo') }}" required>

            <label>Contraseña</label>
            <div class="pass">
                <input type="password" name="password" placeholder="••••••••" required>
            </div>

            <button type="submit" class="verde">Iniciar sesión</button>
        </form>

        <p class="centro">¿No tienes una cuenta? <a href="{{ route('registro') }}">Regístrate</a></p>
    </div>
</div>
</body>
</html>