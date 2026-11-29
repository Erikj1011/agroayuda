<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Rol;
use App\Models\Usuario;
use Illuminate\Database\QueryException;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class UsuarioController extends Controller
{
    // READ: lista con búsqueda
    public function index(Request $request)
    {
        $buscar = $request->query('q');

        $usuarios = Usuario::with('roles')
            ->when($buscar, function ($consulta) use ($buscar) {
                $consulta->where(function ($q) use ($buscar) {
                    $q->where('nombre', 'like', "%{$buscar}%")
                      ->orWhere('apellido', 'like', "%{$buscar}%")
                      ->orWhere('correo', 'like', "%{$buscar}%")
                      ->orWhere('documento', 'like', "%{$buscar}%");
                });
            })
            ->orderBy('id_usuario')
            ->get();

        return view('admin.usuarios.index', compact('usuarios', 'buscar'));
    }

    // CREATE: muestra el formulario
    public function create()
    {
        return view('admin.usuarios.create', [
            'roles' => Rol::orderBy('nombre')->get(),
        ]);
    }

    // CREATE: guarda el usuario nuevo
    public function store(Request $request)
    {
        $datos = $request->validate([
            'nombre'    => 'required|string|max:60',
            'apellido'  => 'required|string|max:60',
            'documento' => 'required|string|max:20|unique:usuario,documento',
            'correo'    => 'required|email|max:100|unique:usuario,correo',
            'telefono'  => 'nullable|string|max:20',
            'direccion' => 'nullable|string|max:150',
            'ciudad'    => 'nullable|string|max:60',
            'password'  => 'required|string|min:8|confirmed',
            'estado'    => 'required|in:Activo,Inactivo,Bloqueado',
            'roles'     => 'required|array|min:1',
            'roles.*'   => 'exists:rol,id_rol',
        ]);

        DB::transaction(function () use ($datos) {
            $usuario = Usuario::create(
                Arr::except($datos, ['password', 'roles']) + [
                    'password_hash' => Hash::make($datos['password']),
                ]
            );

            $usuario->roles()->attach($datos['roles']);
        });

        return redirect()->route('admin.usuarios.index')
            ->with('mensaje', 'Usuario creado correctamente.');
    }

    // UPDATE: muestra el formulario con los datos actuales
    public function edit(Usuario $usuario)
    {
        $usuario->load('roles');

        return view('admin.usuarios.edit', [
            'usuario' => $usuario,
            'roles'   => Rol::orderBy('nombre')->get(),
        ]);
    }

    // UPDATE: guarda los cambios
    public function update(Request $request, Usuario $usuario)
    {
        $datos = $request->validate([
            'nombre'    => 'required|string|max:60',
            'apellido'  => 'required|string|max:60',
            'documento' => ['required', 'string', 'max:20',
                Rule::unique('usuario', 'documento')->ignore($usuario->id_usuario, 'id_usuario')],
            'correo'    => ['required', 'email', 'max:100',
                Rule::unique('usuario', 'correo')->ignore($usuario->id_usuario, 'id_usuario')],
            'telefono'  => 'nullable|string|max:20',
            'direccion' => 'nullable|string|max:150',
            'ciudad'    => 'nullable|string|max:60',
            'password'  => 'nullable|string|min:8|confirmed',
            'estado'    => 'required|in:Activo,Inactivo,Bloqueado',
            'roles'     => 'required|array|min:1',
            'roles.*'   => 'exists:rol,id_rol',
        ]);

        // El administrador no puede quitarse su propio acceso
        if ($usuario->id_usuario == Auth::id()) {
            $sigueAdmin = Rol::whereIn('id_rol', $datos['roles'])
                ->where('nombre', 'Administrador')
                ->exists();

            if ($datos['estado'] !== 'Activo' || ! $sigueAdmin) {
                return back()->withInput()
                    ->with('error', 'No puedes desactivar tu cuenta ni quitarte el rol Administrador.');
            }
        }

        DB::transaction(function () use ($datos, $usuario) {
            $usuario->fill(Arr::except($datos, ['password', 'roles']));

            // Solo cambia la contraseña si escribieron una nueva
            if (! empty($datos['password'])) {
                $usuario->password_hash = Hash::make($datos['password']);
            }

            $usuario->save();
            $usuario->roles()->sync($datos['roles']);
        });

        return redirect()->route('admin.usuarios.index')
            ->with('mensaje', 'Usuario actualizado correctamente.');
    }

    // DELETE: elimina el usuario
    public function destroy(Usuario $usuario)
    {
        if ($usuario->id_usuario == Auth::id()) {
            return back()->with('error', 'No puedes eliminar tu propia cuenta.');
        }

        try {
            $usuario->delete();
        } catch (QueryException $e) {
            // 23000 = la base de datos protege registros relacionados
            if ($e->getCode() === '23000') {
                return back()->with('error',
                    'No se puede eliminar: el usuario tiene productos o pedidos asociados. Cámbialo a Inactivo.');
            }
            throw $e;
        }

        return redirect()->route('admin.usuarios.index')
            ->with('mensaje', 'Usuario eliminado correctamente.');
    }
}