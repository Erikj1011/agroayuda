<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Producto extends Model
{
    protected $table = 'producto';
    protected $primaryKey = 'id_producto';
    public $timestamps = false;

    protected $fillable = [
        'id_productor_FK', 'id_categoria_FK', 'nombre', 'descripcion',
        'unidad_medida', 'precio', 'stock', 'stock_minimo',
        'fecha_cosecha', 'imagen_url', 'estado',
    ];

    public function productor(): BelongsTo
    {
        return $this->belongsTo(Usuario::class, 'id_productor_FK', 'id_usuario');
    }

    public function categoria(): BelongsTo
    {
        return $this->belongsTo(Categoria::class, 'id_categoria_FK', 'id_categoria');
    }
}