@if ($errors->any())
    <div class="errores">
        @foreach ($errors->all() as $error)
            <p>{{ $error }}</p>
        @endforeach
    </div>
@endif

@php
    $marcados = old('roles', $usuario ? $usuario->roles->pluck('id_rol')->all() : []);
@endphp

<div class="form-admin">

    <div>
        <label>Nombre</label>
        <input type="text" name="nombre" value="{{ old('nombre', $usuario?->nombre) }}" required>
    </div>

    <div>
        <label>Apellido</label>
        <input type="text" name="apellido" value="{{ old('apellido', $usuario?->apellido) }}" required>
    </div>

    <div>
        <label>Documento</label>
        <input type="text" name="documento" value="{{ old('documento', $usuario?->documento) }}" required>
    </div>

    <div>
        <label>Correo</label>
        <input type="email" name="correo" value="{{ old('correo', $usuario?->correo) }}" required>
    </div>

    <div>
        <label>Teléfono</label>
        <input type="text" name="telefono" value="{{ old('telefono', $usuario?->telefono) }}">
    </div>

    <div>
        <label>Ciudad</label>
        <input type="text" name="ciudad" value="{{ old('ciudad', $usuario?->ciudad) }}">
    </div>

    <div class="completo">
        <label>Dirección</label>
        <input type="text" name="direccion" value="{{ old('direccion', $usuario?->direccion) }}">
    </div>

    <div>
        <label>Contraseña {{ $usuario ? '(déjala vacía para no cambiarla)' : '' }}</label>
        <input type="password" name="password" {{ $usuario ? '' : 'required' }}>
    </div>

    <div>
        <label>Confirmar contraseña</label>
        <input type="password" name="password_confirmation" {{ $usuario ? '' : 'required' }}>
    </div>

    <div>
        <label>Estado</label>
        <select name="estado" required>
            @foreach (['Activo', 'Inactivo', 'Bloqueado'] as $op)
                <option value="{{ $op }}" @selected(old('estado', $usuario?->estado ?? 'Activo') == $op)>
                    {{ $op }}
                </option>
            @endforeach
        </select>
    </div>

    <div class="completo">
        <label>Roles</label>
        <div class="checks">
            @foreach ($roles as $rol)
                <label>
                    <input type="checkbox" name="roles[]" value="{{ $rol->id_rol }}"
                           @checked(in_array($rol->id_rol, $marcados))>
                    {{ $rol->nombre }}
                </label>
            @endforeach
        </div>
    </div>

</div>