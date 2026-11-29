<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Foundation\Auth\User as Authenticatable;

class Usuario extends Authenticatable
{
    protected $table = 'usuario';
    protected $primaryKey = 'id_usuario';
    public $timestamps = false;

    protected $fillable = [
        'nombre', 'apellido', 'documento', 'correo',
        'telefono', 'direccion', 'ciudad',
        'password_hash', 'estado',
    ];

    protected $hidden = ['password_hash'];

    public function getAuthPassword()
    {
        return $this->password_hash;
    }

    public function getAuthPasswordName()
    {
        return 'password_hash';
    }

    public function roles(): BelongsToMany
    {
        return $this->belongsToMany(Rol::class, 'usuario_rol', 'id_usuario_FK', 'id_rol_FK');
    }

    public function tieneRol(string ...$nombres): bool
    {
        return $this->roles->whereIn('nombre', $nombres)->isNotEmpty();
    }

    public function rutaInicio(): string
    {
        if ($this->tieneRol('Administrador')) {
            return route('admin.dashboard');
        }
        if ($this->tieneRol('Productor')) {
            return route('productor.dashboard');
        }
        return route('comprador.dashboard');
    }
}