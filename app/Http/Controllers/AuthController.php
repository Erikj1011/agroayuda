<?php

namespace App\Http\Controllers;

use App\Models\Rol;
use App\Models\Usuario;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function login()
    {
        return view('auth.login');
    }

    public function registro()
    {
        return view('auth.registro');
    }

    public function guardarRegistro(Request $request)
    {
        $datos = $request->validate([
            'nombre'    => 'required|string|max:60',
            'apellido'  => 'required|string|max:60',
            'documento' => 'required|string|max:20|unique:usuario,documento',
            'correo'    => 'required|email|max:100|unique:usuario,correo',
            'password'  => 'required|string|min:8|confirmed',
            'rol'       => 'required|in:Comprador,Productor',
        ]);

        DB::transaction(function () use ($datos) {
            $usuario = Usuario::create([
                'nombre'        => $datos['nombre'],
                'apellido'      => $datos['apellido'],
                'documento'     => $datos['documento'],
                'correo'        => $datos['correo'],
                'password_hash' => Hash::make($datos['password']),
                'estado'        => 'Activo',
            ]);

            $rol = Rol::where('nombre', $datos['rol'])->firstOrFail();
            $usuario->roles()->attach($rol->id_rol);
        });

        return redirect()->route('login')
            ->with('mensaje', 'Cuenta creada correctamente. Ya puedes iniciar sesión.');
    }

    public function autenticar(Request $request)
{
    $datos = $request->validate([
        'correo'   => 'required|email',
        'password' => 'required|string',
    ]);

    $credenciales = [
        'correo'   => $datos['correo'],
        'password' => $datos['password'],
        'estado'   => 'Activo',
    ];

    if (Auth::attempt($credenciales)) {
        $request->session()->regenerate();

        /** @var \App\Models\Usuario $usuario */
        $usuario = Auth::user();

        return redirect($usuario->rutaInicio());
    }

    return back()
        ->withErrors(['correo' => 'Correo o contraseña incorrectos, o cuenta no activa.'])
        ->onlyInput('correo');
}
    public function logout(Request $request)
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('login');
    }
}