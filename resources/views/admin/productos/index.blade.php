@extends('layouts.admin')

@section('titulo', 'Productos')
@section('subtitulo', 'Administración y moderación de publicaciones')

@section('contenido')

<section class="productos-admin">

    {{-- Mensaje de confirmación --}}
    @if (session('success'))
        <div class="alerta-exito">
            {{ session('success') }}
        </div>
    @endif

    {{-- Encabezado --}}
    <div class="productos-encabezado">
        <div>
            <h2>Productos registrados</h2>
            <p>Consulta y administra las publicaciones de los productores.</p>
        </div>
    </div>

    {{-- Buscador y filtros --}}
    <form action="{{ route('admin.productos.index') }}" method="GET" class="productos-filtros">

        <input
            type="text"
            name="buscar"
            placeholder="Buscar producto..."
            value="{{ $buscar }}"
        >

        <select name="estado">
            <option value="">Todos los estados</option>
            <option value="Activo" {{ $estado === 'Activo' ? 'selected' : '' }}>Activo</option>
            <option value="Agotado" {{ $estado === 'Agotado' ? 'selected' : '' }}>Agotado</option>
            <option value="Inactivo" {{ $estado === 'Inactivo' ? 'selected' : '' }}>Inactivo</option>
        </select>

        <button type="submit">Buscar</button>

        <a href="{{ route('admin.productos.index') }}">Limpiar</a>

    </form>

    {{-- Tabla de productos --}}
    <div class="tabla-productos-contenedor">

        <table class="tabla-productos">

            <thead>
                <tr>
                    <th>Producto</th>
                    <th>Productor</th>
                    <th>Categoría</th>
                    <th>Precio</th>
                    <th>Stock</th>
                    <th>Estado</th>
                    <th>Acciones</th>
                </tr>
            </thead>

            <tbody>

                @forelse ($productos as $producto)

                    <tr>
                        <td>
                            <strong>{{ $producto->nombre }}</strong>
                            <small>{{ $producto->descripcion }}</small>
                        </td>

                        <td>
                            {{ $producto->productor->nombre ?? 'No disponible' }}
                        </td>

                        <td>
                            {{ $producto->categoria->nombre ?? 'Sin categoría' }}
                        </td>

                        <td>
                            ${{ number_format($producto->precio, 0, ',', '.') }}
                        </td>

                        <td>
                            {{ $producto->stock }} {{ $producto->unidad_medida }}
                        </td>

                        <td>
                            <span class="estado-producto estado-{{ strtolower($producto->estado) }}">
                                {{ $producto->estado }}
                            </span>
                        </td>

                        <td>
                            <form
                                action="{{ route('admin.productos.visibilidad', $producto->id_producto) }}"
                                method="POST"
                                onsubmit="return confirm('¿Estás seguro de cambiar la visibilidad de este producto?')"
                            >
                                @csrf
                                @method('PATCH')

                                <button
                                    type="submit"
                                    class="{{ $producto->estado === 'Inactivo' ? 'btn-restaurar' : 'btn-ocultar' }}"
                                >
                                    {{ $producto->estado === 'Inactivo' ? 'Restaurar' : 'Ocultar' }}
                                </button>
                            </form>
                        </td>
                    </tr>

                @empty

                    <tr>
                        <td colspan="7" class="productos-vacios">
                            No se encontraron productos registrados.
                        </td>
                    </tr>

                @endforelse

            </tbody>

        </table>

    </div>

    {{-- Paginación --}}
    <div class="productos-paginacion">
        {{ $productos->links() }}
    </div>

</section>

@endsection
