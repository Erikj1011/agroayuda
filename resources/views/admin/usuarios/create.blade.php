@extends('layouts.admin')

@section('titulo', 'Nuevo usuario')
@section('subtitulo', 'Registra un usuario en el sistema')

@section('contenido')
<section class="card">

    <form action="{{ route('admin.usuarios.store') }}" method="POST">
        @csrf

        @include('admin.usuarios._form', ['usuario' => null])

        <p style="margin-top:16px;">
            <button class="btn" type="submit">Guardar</button>
            <a class="btn gris" href="{{ route('admin.usuarios.index') }}">Cancelar</a>
        </p>
    </form>

</section>
@endsection