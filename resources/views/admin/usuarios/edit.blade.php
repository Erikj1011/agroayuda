@extends('layouts.admin')

@section('titulo', 'Editar usuario')
@section('subtitulo', 'Modifica los datos del usuario')

@section('contenido')
<section class="card">

    <form action="{{ route('admin.usuarios.update', $usuario) }}" method="POST">
        @csrf
        @method('PUT')

        @include('admin.usuarios._form', ['usuario' => $usuario])

        <p style="margin-top:16px;">
            <button class="btn" type="submit">Actualizar</button>
            <a class="btn gris" href="{{ route('admin.usuarios.index') }}">Cancelar</a>
        </p>
    </form>

</section>
@endsection