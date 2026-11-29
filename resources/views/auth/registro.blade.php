<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AgroAyuda - Registro</title>
    <link rel="stylesheet" href="{{ asset('css/estilos.css') }}">
</head>
<body>
<div class="tarjeta">
    <div class="izquierda">
        <img src="{{ asset('imagenes/imagendeinicioconlogo.jpg') }}" alt="AgroAyuda - Del campo a tu mesa">
    </div>
    <div class="derecha">
        <h2>Registro</h2>
        <p class="gris">Crea tu cuenta para comprar o vender en AgroAyuda</p>

        @if ($errors->any())
            <div style="color: red;">
                @foreach ($errors->all() as $error)
                    <p>{{ $error }}</p>
                @endforeach
            </div>
        @endif

        <form action="{{ route('registro.guardar') }}" method="POST">
            @csrf
            <label>Nombre</label>
            <input type="text" name="nombre" value="{{ old('nombre') }}" required>

            <label>Apellido</label>
            <input type="text" name="apellido" value="{{ old('apellido') }}" required>

            <label>Documento</label>
            <input type="text" name="documento" value="{{ old('documento') }}" required>

            <label>Correo electrónico</label>
            <input type="email" name="correo" value="{{ old('correo') }}" required>

            <label>Contraseña (mínimo 8 caracteres)</label>
            <div class="pass"><input type="password" name="password" required></div>

            <label>Confirmar contraseña</label>
            <div class="pass"><input type="password" name="password_confirmation" required></div>

            <label>Tipo de cuenta</label>
            <select name="rol" required>
                <option value="">Selecciona tu tipo de cuenta</option>
                <option value="Comprador" @selected(old('rol') == 'Comprador')>Comprador</option>
                <option value="Productor" @selected(old('rol') == 'Productor')>Productor</option>
            </select>

            <button type="submit" class="verde">Registrarse</button>
        </form>

        <p class="centro">¿Ya tienes cuenta? <a href="{{ route('login') }}">Inicia sesión</a></p>
    </div>
</div>
</body>
</html>