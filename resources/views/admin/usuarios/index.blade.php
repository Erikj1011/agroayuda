@extends('layouts.admin')

@section('titulo', 'Usuarios')
@section('subtitulo', 'Gestión de usuarios del sistema')

@section('contenido')
<section class="card">

    <div class="barra">
        <a href="{{ route('admin.usuarios.create') }}" class="btn">+ Nuevo usuario</a>
    </div>

    <div class="tabla-wrap">
        <table id="t-all" class="tabla data-table display nowrap" width="100%">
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
                @foreach ($usuarios as $u)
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
                @endforeach
            </tbody>
        </table>
    </div>

</section>
@endsection

@push('scripts')
<script>
$(document).ready(function () {
    $('.data-table').DataTable({
        dom: 'Bfrtip',
        language: { url: 'https://cdn.datatables.net/plug-ins/1.11.3/i18n/es_es.json' },
        pageLength: 50,
        scrollX: true,
        columnDefs: [{ orderable: false, targets: -1 }],
        buttons: [
            'copy',
            'csv',
            { extend: 'excel', exportOptions: { columns: ':not(:last-child)' } },
            { extend: 'pdf',   exportOptions: { columns: ':not(:last-child)' } },
            { extend: 'print', exportOptions: { columns: ':not(:last-child)' } }
        ]
    });
});
</script>
@endpush