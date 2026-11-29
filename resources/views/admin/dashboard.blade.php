@extends('layouts.admin')

@section('titulo', 'Dashboard')
@section('subtitulo', 'Bienvenido al panel de administración de Agro Ayuda')

@section('contenido')

    <!-- TARJETAS ESTADISTICAS -->
    <section class="stats">

        <div class="stat-card">
            <div class="stat-icon green">♙</div>
            <div>
                <p>Total de usuarios</p>
                <h2>{{ $totalUsuarios }}</h2>
                <small class="positive">{{ $usuariosActivos }} activos</small>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon orange">🛒</div>
            <div>
                <p>Total de pedidos</p>
                <h2>{{ $totalPedidos }}</h2>
                <small class="positive">{{ $pedidosPendientes }} pendientes de pago</small>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon blue">💰</div>
            <div>
                <p>Total de ventas</p>
                <h2>${{ number_format($totalVentas, 0, ',', '.') }}</h2>
                <small class="positive">{{ $numeroVentas }} ventas</small>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon purple">🌱</div>
            <div>
                <p>Productos activos</p>
                <h2>{{ $productosActivos }}</h2>
                <small class="positive">Disponibles</small>
            </div>
        </div>

    </section>

    <!-- GRAFICO Y RESUMEN -->
    <section class="content-grid">

        <!-- GRAFICO -->
        <div class="card chart-card">

            <div class="card-header">
                <div>
                    <h2>Ventas</h2>
                    <p>Resumen de ventas de los últimos 7 días</p>
                </div>
            </div>

            <div class="chart">

                <div class="y-axis">
                    @foreach ($ejeY as $etiqueta)
                        <span>{{ $etiqueta }}</span>
                    @endforeach
                </div>

                <div class="chart-area">

                    <div class="grid-lines">
                        <span></span>
                        <span></span>
                        <span></span>
                        <span></span>
                        <span></span>
                        <span></span>
                    </div>

                    <div class="bars">
                        @foreach ($dias as $dia)
                            <div class="bar-container">
                                <div class="bar"
                                     @style(['height: ' . $dia['porcentaje'] . '%'])
                                     title="${{ number_format($dia['valor'], 0, ',', '.') }}"></div>
                                <small>{{ $dia['etiqueta'] }}</small>
                            </div>
                        @endforeach
                    </div>

                </div>

            </div>

        </div>

        <!-- RESUMEN -->
        <div class="card summary-card">

            <div class="card-header">
                <div>
                    <h2>Resumen del sistema</h2>
                    <p>Estado general de Agro Ayuda</p>
                </div>
            </div>

            <div class="summary-item">
                <div class="summary-icon">♙</div>
                <div class="summary-info">
                    <p>Productores</p>
                    <h3>{{ $productores }} usuarios</h3>
                </div>
                <span class="badge green-badge">Activos</span>
            </div>

            <div class="summary-item">
                <div class="summary-icon">🛒</div>
                <div class="summary-info">
                    <p>Compradores</p>
                    <h3>{{ $compradores }} usuarios</h3>
                </div>
                <span class="badge green-badge">Activos</span>
            </div>

            <div class="summary-item">
                <div class="summary-icon">🚚</div>
                <div class="summary-info">
                    <p>Transportistas</p>
                    <h3>{{ $transportistas }} usuarios</h3>
                </div>
                <span class="badge green-badge">Activos</span>
            </div>

            <div class="summary-item">
                <div class="summary-icon">📦</div>
                <div class="summary-info">
                    <p>Pedidos pendientes</p>
                    <h3>{{ $pedidosPendientes }} pedidos</h3>
                </div>
                <span class="badge orange-badge">Pendientes</span>
            </div>

        </div>

    </section>

    <!-- PEDIDOS RECIENTES -->
    <section class="card orders-card">

        <div class="card-header">
            <div>
                <h2>Pedidos recientes</h2>
                <p>Últimos pedidos registrados en el sistema</p>
            </div>

            <a href="#" class="view-all">Ver todos →</a>
        </div>

        <div class="table-container">

            <table>
                <thead>
                    <tr>
                        <th>Pedido</th>
                        <th>Cliente</th>
                        <th>Fecha</th>
                        <th>Valor</th>
                        <th>Estado</th>
                    </tr>
                </thead>

                <tbody>
                    @forelse ($pedidosRecientes as $p)
                        @php
                            $clase = match ($p->estado) {
                                'Entregado'                           => 'green-badge',
                                'En camino', 'Pagado'                 => 'blue-badge',
                                'En preparacion', 'Pendiente de pago' => 'orange-badge',
                                'Cancelado'                           => 'red-badge',
                                default                               => 'green-badge',
                            };
                        @endphp

                        <tr>
                            <td><strong>#{{ $p->id_pedido }}</strong></td>
                            <td>{{ $p->nombre }} {{ $p->apellido }}</td>
                            <td>{{ \Carbon\Carbon::parse($p->fecha_pedido)->format('d/m/Y') }}</td>
                            <td>${{ number_format($p->total, 0, ',', '.') }}</td>
                            <td><span class="badge {{ $clase }}">{{ $p->estado }}</span></td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="5">Aún no hay pedidos registrados.</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>

        </div>

    </section>

@endsection