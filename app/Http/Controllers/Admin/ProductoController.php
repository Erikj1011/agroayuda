<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Producto;
use Illuminate\Http\Request;

class ProductoController extends Controller
{
    // Mostrar los productos registrados
    public function index(Request $request)
    {
        $buscar = $request->input('buscar');
        $estado = $request->input('estado');

        // Consultar productos y sus relaciones
        $consulta = Producto::with([
            'categoria',
            'productor'
        ]);

        // Buscador por nombre o descripción
        if ($buscar) {
            $consulta->where(function ($query) use ($buscar) {
                $query->where('nombre', 'LIKE', "%{$buscar}%")
                      ->orWhere('descripcion', 'LIKE', "%{$buscar}%");
            });
        }

        // Filtro por estado
        if (in_array($estado, ['Activo', 'Agotado', 'Inactivo'])) {
            $consulta->where('estado', $estado);
        }

        // Obtener productos paginados
        $productos = $consulta
            ->orderByDesc('id_producto')
            ->paginate(10)
            ->withQueryString();

        return view('admin.productos.index', compact(
            'productos',
            'buscar',
            'estado'
        ));
    }

    // Ocultar o volver a mostrar un producto
    public function cambiarVisibilidad($id)
    {
        $producto = Producto::findOrFail($id);

        if ($producto->estado === 'Inactivo') {

            // Volver a publicar según el stock
            $producto->estado = $producto->stock > 0
                ? 'Activo'
                : 'Agotado';

            $mensaje = 'El producto vuelve a estar visible.';

        } else {

            // Ocultar publicación
            $producto->estado = 'Inactivo';

            $mensaje = 'El producto ha sido ocultado correctamente.';
        }

        $producto->save();

        return redirect()
            ->route('admin.productos.index')
            ->with('success', $mensaje);
    }
}
