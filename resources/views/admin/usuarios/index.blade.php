@extends('layouts.admin')

@section('titulo', 'Usuarios')
@section('subtitulo', 'Gestión de usuarios del sistema')

@section('contenido')
<section class="card">

    <div class="barra">
        <form action="{{ route('admin.usuarios.index') }}" method="GET">
            <input type="text" name="q" value="{{ $buscar }}" placeholder="Buscar por nombre, correo o documento">
            <button class="btn" type="submit">Buscar</button>
        </form>

        <a href="{{ route('admin.usuarios.create') }}" class="btn">+ Nuevo usuario</a>
    </div>

    <div class="tabla-wrap">
        <table class="tabla">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Nombre</th>
                    <th>Documento</th>
                    <th>Correo</th>
                    <th>Rol</th>
                    <th>Estado</th>
                    <th>Acciones</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($usuarios as $u)
                    <tr>
                        <td>{{ $u->id_usuario }}</td>
                        <td>{{ $u->nombre }} {{ $u->apellido }}</td>
                        <td>{{ $u->documento }}</td>
                        <td>{{ $u->correo }}</td>
                        <td>{{ $u->roles->pluck('nombre')->implode(', ') }}</td>
                        <td><span class="estado {{ $u->estado }}">{{ $u->estado }}</span></td>
                        <td>
                            <a class="btn chico gris" href="{{ route('admin.usuarios.edit', $u) }}">Editar</a>

                            <form action="{{ route('admin.usuarios.destroy', $u) }}" method="POST"
                                  onsubmit="return confirm('¿Seguro que quieres eliminar este usuario?')">
                                @csrf
                                @method('DELETE')
                                <button class="btn chico rojo" type="submit">Eliminar</button>
                            </form>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="7">No hay usuarios para mostrar.</td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>

</section>
@endsection