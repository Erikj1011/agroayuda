<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>@yield('titulo') | Agro Ayuda Administrador</title>
    <link rel="stylesheet" href="{{ asset('css/admin.css') }}">
    <link rel="stylesheet" href="{{ asset('css/crud.css') }}">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.12.1/css/jquery.dataTables.min.css">
<link rel="stylesheet" href="https://cdn.datatables.net/buttons/2.2.3/css/buttons.dataTables.min.css">
<script src="https://code.jquery.com/jquery-3.5.1.js"></script>
<script src="https://cdn.datatables.net/1.12.1/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/buttons/2.2.3/js/dataTables.buttons.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jszip/3.1.3/jszip.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/pdfmake/0.1.53/pdfmake.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/pdfmake/0.1.53/vfs_fonts.js"></script>
<script src="https://cdn.datatables.net/buttons/2.2.3/js/buttons.html5.min.js"></script>
<script src="https://cdn.datatables.net/buttons/2.2.3/js/buttons.print.min.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
</head>
<body>

<div class="dashboard">

    <!-- MENU LATERAL -->
    <aside class="sidebar">

        <div class="logo">
            <img src="{{ asset('imagenes/logoagroayuda.jpeg') }}" width="50" alt="Logo">
            <div class="logo-text">
                <h2>AGRO AYUDA</h2>
                <small>Panel administrativo</small>
            </div>
        </div>

        <div class="admin-profile">
            <img src="https://media.istockphoto.com/id/2190962052/es/foto/retrato-de-una-mujer-agr%C3%B3noma-adulta-media-usando-una-tableta-digital-en-el-campo-agr%C3%ADcola.jpg?s=612x612&w=0&k=20&c=I4izbVGLwZUGaIOMGYsXobBdcwGNkIcBfToQQWdZQ3A=" alt="Administrador">
            <div>
                <h3>{{ Auth::user()->nombre }} {{ Auth::user()->apellido }}</h3>
                <p>{{ Auth::user()->roles->pluck('nombre')->implode(', ') }}</p>
            </div>
        </div>

        <nav class="menu">
            <p class="menu-title">MENÚ PRINCIPAL</p>

            <a href="{{ route('admin.dashboard') }}"
               class="{{ request()->routeIs('admin.dashboard') ? 'active' : '' }}">
                <span class="icon">▦</span> Dashboard
            </a>

            <a href="{{ route('admin.usuarios.index') }}"
               class="{{ request()->routeIs('admin.usuarios.*') ? 'active' : '' }}">
                <span class="icon">♙</span> Usuarios
            </a>

            <a href="{{ route('admin.productos.index') }}"
               class="{{ request()->routeIs('admin.productos.*') ? 'active' : '' }}">
                <span class="icon">🌱</span> Productos
            </a>

            <a href="#"><span class="icon">▣</span> Categorías</a>
            <a href="#"><span class="icon">🛒</span> Pedidos</a>
            <a href="#"><span class="icon">🚚</span> Transportes</a>
            <a href="#"><span class="icon">📊</span> Reportes</a>
            <a href="#"><span class="icon">⚠</span> Reclamaciones</a>
            <a href="#"><span class="icon">⚙</span> Configuración</a>
        </nav>

        <div class="sidebar-footer">
            <div class="mini-banner">
                <img src="https://images.unsplash.com/photo-1500382017468-9049fed747ef?auto=format&fit=crop&w=600&q=80" alt="Campo agrícola">
                <div class="banner-text">
                    <h3>Apoyamos el campo colombiano</h3>
                    <p>Conectando productores y consumidores.</p>
                </div>
            </div>
        </div>

    </aside>

    <!-- CONTENIDO PRINCIPAL -->
    <main class="main-content">

        <header class="topbar">
            <div>
                <h1>@yield('titulo')</h1>
                <p>@yield('subtitulo')</p>
            </div>

            <div class="top-actions">
                <span class="nombre-admin">{{ Auth::user()->nombre }}</span>
                <form action="{{ route('logout') }}" method="POST" class="form-salir">
                    @csrf
                    <button type="submit" class="btn-salir">Cerrar sesión</button>
                </form>
            </div>
        </header>

        @if (session('mensaje'))
            <div class="alerta ok">{{ session('mensaje') }}</div>
        @endif
        @if (session('error'))
            <div class="alerta error">{{ session('error') }}</div>
        @endif

        @yield('contenido')

        <footer class="footer">
            <p>© {{ date('Y') }} Agro Ayuda | Sistema de comercialización agrícola</p>
        </footer>

    </main>

</div>
@stack('scripts')

</body>
</html>