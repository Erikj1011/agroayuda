<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Producto;
use App\Models\Usuario;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function index()
    {
        // Ventas de los últimos 7 días (para el gráfico)
        $inicio = now()->subDays(6)->startOfDay();

        $ventasPorDia = DB::table('venta')
            ->where('fecha_venta', '>=', $inicio)
            ->selectRaw('DATE(fecha_venta) as dia, SUM(total) as total')
            ->groupBy('dia')
            ->pluck('total', 'dia');

        $nombresDias = ['Dom', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb'];
        $dias = [];

        for ($i = 6; $i >= 0; $i--) {
            $fecha = now()->subDays($i);
            $dias[] = [
                'etiqueta' => $nombresDias[$fecha->dayOfWeek],
                'valor'    => (float) ($ventasPorDia[$fecha->toDateString()] ?? 0),
            ];
        }

        $maximo = max(array_column($dias, 'valor'));

        foreach ($dias as &$dia) {
            $dia['porcentaje'] = $maximo > 0 ? round($dia['valor'] / $maximo * 100) : 0;
        }
        unset($dia);

        $ejeY = [];
        for ($i = 5; $i >= 0; $i--) {
            $ejeY[] = $this->abreviar($maximo * $i / 5);
        }

        // Cantidad de usuarios por rol
        $contarRol = fn (string $rol) => Usuario::whereHas(
            'roles', fn ($q) => $q->where('nombre', $rol)
        )->count();

        // Últimos 5 pedidos con el nombre del comprador
        $pedidosRecientes = DB::table('pedido')
            ->join('usuario', 'usuario.id_usuario', '=', 'pedido.id_comprador_FK')
            ->select('pedido.id_pedido', 'pedido.total', 'pedido.estado',
                     'pedido.fecha_pedido', 'usuario.nombre', 'usuario.apellido')
            ->orderByDesc('pedido.fecha_pedido')
            ->orderByDesc('pedido.id_pedido')
            ->limit(5)
            ->get();

        return view('admin.dashboard', [
            'totalUsuarios'     => Usuario::count(),
            'usuariosActivos'   => Usuario::where('estado', 'Activo')->count(),
            'totalPedidos'      => DB::table('pedido')->count(),
            'pedidosPendientes' => DB::table('pedido')->where('estado', 'Pendiente de pago')->count(),
            'totalVentas'       => DB::table('venta')->sum('total'),
            'numeroVentas'      => DB::table('venta')->count(),
            'productosActivos'  => Producto::where('estado', 'Activo')->count(),
            'dias'              => $dias,
            'ejeY'              => $ejeY,
            'productores'       => $contarRol('Productor'),
            'compradores'       => $contarRol('Comprador'),
            'transportistas'    => $contarRol('Conductor'),
            'pedidosRecientes'  => $pedidosRecientes,
        ]);
    }

    private function abreviar(float $valor): string
    {
        if ($valor >= 1000000) {
            return '$' . round($valor / 1000000, 1) . 'M';
        }
        if ($valor >= 1000) {
            return '$' . round($valor / 1000) . 'k';
        }
        return '$' . round($valor);
    }
}