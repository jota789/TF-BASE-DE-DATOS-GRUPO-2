/* =====================================================================
   AgroScan - Base de datos no relacional (MongoDB)
   Creacion de colecciones con validacion $jsonSchema, indices y carga
   de datos de ejemplo. Ejecutar con mongosh:  mongosh AgroScan_mongodb.js
   ===================================================================== */
use("AgroScan");

/* Reinicio idempotente: elimina las colecciones si ya existen */
[
  "usuarios",
  "ubigeo",
  "parcelas",
  "registros_climaticos",
  "cultivos",
  "plagas",
  "tratamientos",
  "insumos",
  "comercios",
  "campanas",
  "capturas",
  "alertas",
  "auditoria_detecciones",
].forEach((c) => db.getCollection(c).drop());

/* ---------------------------------------------------------------------
   1. CREACION DE COLECCIONES CON VALIDACION DE ESQUEMA
   --------------------------------------------------------------------- */
db.createCollection("usuarios", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "usuarios",
      required: ["rol", "nombres", "apellidos", "correo", "clave_hash", "fecha_registro"],
      properties: {
        _id: { bsonType: "objectId" },
        rol: {
          bsonType: "object",
          required: ["nombre"],
          properties: {
            nombre: { bsonType: "string", enum: ["Agricultor", "Agronomo", "Comerciante"] },
            descripcion: { bsonType: "string" },
          },
          additionalProperties: false,
        },
        nombres: { bsonType: "string" },
        apellidos: { bsonType: "string" },
        correo: { bsonType: "string", pattern: "^.+@.+[.].+$" },
        clave_hash: { bsonType: "string" },
        telefono: { bsonType: "string" },
        fecha_registro: { bsonType: "date" },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

db.createCollection("ubigeo", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "ubigeo",
      required: ["departamento", "provincias"],
      properties: {
        _id: { bsonType: "objectId" },
        departamento: { bsonType: "string" },
        provincias: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["nombre", "distritos"],
            properties: {
              nombre: { bsonType: "string" },
              distritos: {
                bsonType: "array",
                items: { bsonType: "string" },
              },
            },
            additionalProperties: false,
          },
        },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

db.createCollection("parcelas", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "parcelas",
      required: [
        "propietario_id",
        "propietario_nombre",
        "nombre",
        "ubicacion",
        "ubicacion_gps",
        "area_ha",
        "tipo_suelo",
      ],
      properties: {
        _id: { bsonType: "objectId" },
        propietario_id: { bsonType: "objectId" },
        propietario_nombre: { bsonType: "string" },
        nombre: { bsonType: "string" },
        ubicacion: {
          bsonType: "object",
          required: ["departamento", "provincia", "distrito"],
          properties: {
            departamento: { bsonType: "string" },
            provincia: { bsonType: "string" },
            distrito: { bsonType: "string" },
            referencia: { bsonType: "string" },
          },
          additionalProperties: false,
        },
        ubicacion_gps: {
          bsonType: "object",
          required: ["type", "coordinates"],
          properties: {
            type: { bsonType: "string", enum: ["Point"] },
            coordinates: {
              bsonType: "array",
              items: { bsonType: "number" },
              minItems: 2,
              maxItems: 2,
            },
          },
          additionalProperties: false,
        },
        area_ha: { bsonType: "number", minimum: 0 },
        tipo_suelo: {
          bsonType: "object",
          required: ["nombre"],
          properties: {
            nombre: { bsonType: "string" },
            ph_promedio: { bsonType: "number", minimum: 0, maximum: 14 },
            descripcion: { bsonType: "string" },
          },
          additionalProperties: false,
        },
        visitas_tecnicas: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["tecnico_id", "tecnico_nombre", "fecha", "diagnostico"],
            properties: {
              tecnico_id: { bsonType: "objectId" },
              tecnico_nombre: { bsonType: "string" },
              fecha: { bsonType: "date" },
              diagnostico: { bsonType: "string" },
            },
            additionalProperties: false,
          },
        },
        campana_activa: {
          bsonType: "object",
          required: ["campana_id", "cultivo", "fecha_inicio"],
          properties: {
            campana_id: { bsonType: "objectId" },
            cultivo: { bsonType: "string" },
            fecha_inicio: { bsonType: "date" },
          },
          additionalProperties: false,
        },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

db.createCollection("registros_climaticos", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "registros_climaticos",
      required: ["parcela_id", "fecha", "lecturas", "resumen"],
      properties: {
        _id: { bsonType: "objectId" },
        parcela_id: { bsonType: "objectId" },
        fecha: { bsonType: "date" },
        lecturas: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["hora", "temperatura_c", "humedad_relativa"],
            properties: {
              hora: { bsonType: "date" },
              temperatura_c: { bsonType: "number" },
              humedad_relativa: { bsonType: "number", minimum: 0, maximum: 100 },
            },
            additionalProperties: false,
          },
        },
        resumen: {
          bsonType: "object",
          required: ["temp_min", "temp_max", "temp_prom", "hum_prom", "n_lecturas"],
          properties: {
            temp_min: { bsonType: "number" },
            temp_max: { bsonType: "number" },
            temp_prom: { bsonType: "number" },
            hum_prom: { bsonType: "number", minimum: 0, maximum: 100 },
            n_lecturas: { bsonType: "int", minimum: 1 },
          },
          additionalProperties: false,
        },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

db.createCollection("cultivos", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "cultivos",
      required: ["nombre_comun", "categoria", "plagas_susceptibles"],
      properties: {
        _id: { bsonType: "objectId" },
        nombre_comun: { bsonType: "string" },
        nombre_cientifico: { bsonType: "string" },
        descripcion: { bsonType: "string" },
        categoria: {
          bsonType: "object",
          required: ["nombre"],
          properties: {
            nombre: { bsonType: "string" },
            descripcion: { bsonType: "string" },
          },
          additionalProperties: false,
        },
        plagas_susceptibles: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["plaga_id", "nombre", "nivel_riesgo"],
            properties: {
              plaga_id: { bsonType: "objectId" },
              nombre: { bsonType: "string" },
              nivel_riesgo: { bsonType: "string", enum: ["Bajo", "Medio", "Alto"] },
            },
            additionalProperties: false,
          },
        },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

db.createCollection("plagas", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "plagas",
      required: ["nombre_comun", "tratamientos_validos"],
      properties: {
        _id: { bsonType: "objectId" },
        nombre_comun: { bsonType: "string" },
        nombre_cientifico: { bsonType: "string" },
        descripcion: { bsonType: "string" },
        sintomas: { bsonType: "string" },
        tratamientos_validos: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["tratamiento_id", "nombre", "tipo"],
            properties: {
              tratamiento_id: { bsonType: "objectId" },
              nombre: { bsonType: "string" },
              tipo: { bsonType: "string" },
            },
            additionalProperties: false,
          },
        },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

db.createCollection("tratamientos", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "tratamientos",
      required: ["nombre", "tipo", "insumos"],
      properties: {
        _id: { bsonType: "objectId" },
        nombre: { bsonType: "string" },
        tipo: { bsonType: "string", enum: ["Quimico", "Biologico", "Cultural", "Organico"] },
        descripcion: { bsonType: "string" },
        indicaciones: { bsonType: "string" },
        insumos: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["insumo_id", "nombre_comercial", "ingrediente_activo", "dosis_por_hectarea"],
            properties: {
              insumo_id: { bsonType: "objectId" },
              nombre_comercial: { bsonType: "string" },
              ingrediente_activo: { bsonType: "string" },
              dosis_por_hectarea: { bsonType: "string" },
            },
            additionalProperties: false,
          },
        },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

db.createCollection("insumos", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "insumos",
      required: ["nombre_comercial", "ingrediente_activo", "unidad_medida"],
      properties: {
        _id: { bsonType: "objectId" },
        nombre_comercial: { bsonType: "string" },
        ingrediente_activo: { bsonType: "string" },
        unidad_medida: { bsonType: "string" },
        precio_referencial: { bsonType: "number", minimum: 0 },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

db.createCollection("comercios", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "comercios",
      required: ["titular_id", "titular_nombre", "razon_social", "ruc", "ubicacion", "stock"],
      properties: {
        _id: { bsonType: "objectId" },
        titular_id: { bsonType: "objectId" },
        titular_nombre: { bsonType: "string" },
        razon_social: { bsonType: "string" },
        ruc: { bsonType: "string", pattern: "^[0-9]{11}$" },
        direccion: { bsonType: "string" },
        ubicacion: {
          bsonType: "object",
          required: ["departamento", "provincia", "distrito"],
          properties: {
            departamento: { bsonType: "string" },
            provincia: { bsonType: "string" },
            distrito: { bsonType: "string" },
          },
          additionalProperties: false,
        },
        stock: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: [
              "insumo_id",
              "nombre_comercial",
              "ingrediente_activo",
              "cantidad_disponible",
              "precio_venta",
            ],
            properties: {
              insumo_id: { bsonType: "objectId" },
              nombre_comercial: { bsonType: "string" },
              ingrediente_activo: { bsonType: "string" },
              cantidad_disponible: { bsonType: "int", minimum: 0 },
              precio_venta: { bsonType: "number", minimum: 0 },
            },
            additionalProperties: false,
          },
        },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

db.createCollection("campanas", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "campanas",
      required: [
        "parcela_id",
        "parcela_nombre",
        "propietario_id",
        "cultivo",
        "fecha_inicio",
        "fecha_fin",
        "estado",
        "resumen",
      ],
      properties: {
        _id: { bsonType: "objectId" },
        parcela_id: { bsonType: "objectId" },
        parcela_nombre: { bsonType: "string" },
        propietario_id: { bsonType: "objectId" },
        cultivo: {
          bsonType: "object",
          required: ["cultivo_id", "nombre_comun", "categoria"],
          properties: {
            cultivo_id: { bsonType: "objectId" },
            nombre_comun: { bsonType: "string" },
            categoria: { bsonType: "string" },
          },
          additionalProperties: false,
        },
        fecha_inicio: { bsonType: "date" },
        fecha_fin: { bsonType: ["date", "null"] },
        estado: { bsonType: "string", enum: ["Activa", "Finalizada", "Cancelada"] },
        resumen: {
          bsonType: "object",
          required: ["total_capturas", "total_detecciones"],
          properties: {
            total_capturas: { bsonType: "int", minimum: 0 },
            total_detecciones: { bsonType: "int", minimum: 0 },
            ultima_captura: { bsonType: "date" },
          },
          additionalProperties: false,
        },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

db.createCollection("capturas", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "capturas",
      required: ["campana_id", "parcela_id", "fecha_hora", "imagen_ruta", "detecciones"],
      properties: {
        _id: { bsonType: "objectId" },
        campana_id: { bsonType: "objectId" },
        parcela_id: { bsonType: "objectId" },
        fecha_hora: { bsonType: "date" },
        imagen_ruta: { bsonType: "string" },
        observacion: { bsonType: "string" },
        detecciones: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: [
              "deteccion_id",
              "plaga",
              "severidad",
              "confianza",
              "fecha",
              "recomendaciones",
            ],
            properties: {
              deteccion_id: { bsonType: "objectId" },
              plaga: {
                bsonType: "object",
                required: ["plaga_id", "nombre_comun"],
                properties: {
                  plaga_id: { bsonType: "objectId" },
                  nombre_comun: { bsonType: "string" },
                },
                additionalProperties: false,
              },
              severidad: { bsonType: "string", enum: ["Baja", "Moderada", "Alta", "Critica"] },
              confianza: { bsonType: "number", minimum: 0, maximum: 100 },
              fecha: { bsonType: "date" },
              recomendaciones: {
                bsonType: "array",
                items: {
                  bsonType: "object",
                  required: [
                    "recomendacion_id",
                    "tratamiento",
                    "fecha",
                    "prioridad",
                    "aplicaciones",
                  ],
                  properties: {
                    recomendacion_id: { bsonType: "objectId" },
                    tratamiento: {
                      bsonType: "object",
                      required: ["tratamiento_id", "nombre", "tipo"],
                      properties: {
                        tratamiento_id: { bsonType: "objectId" },
                        nombre: { bsonType: "string" },
                        tipo: { bsonType: "string" },
                      },
                      additionalProperties: false,
                    },
                    descripcion: { bsonType: "string" },
                    fecha: { bsonType: "date" },
                    prioridad: { bsonType: "string", enum: ["Baja", "Media", "Alta", "Urgente"] },
                    aplicaciones: {
                      bsonType: "array",
                      items: {
                        bsonType: "object",
                        required: ["fecha_aplicacion", "efectividad"],
                        properties: {
                          fecha_aplicacion: { bsonType: "date" },
                          costo_total: { bsonType: "number", minimum: 0 },
                          efectividad: {
                            bsonType: "string",
                            enum: ["Alta", "Media", "Baja", "En evaluacion"],
                          },
                        },
                        additionalProperties: false,
                      },
                    },
                  },
                  additionalProperties: false,
                },
              },
            },
            additionalProperties: false,
          },
        },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

db.createCollection("alertas", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "alertas",
      required: [
        "deteccion_id",
        "captura_id",
        "usuario_id",
        "usuario_nombre",
        "mensaje",
        "fecha_hora",
        "estado",
        "notificaciones",
      ],
      properties: {
        _id: { bsonType: "objectId" },
        deteccion_id: { bsonType: "objectId" },
        captura_id: { bsonType: "objectId" },
        usuario_id: { bsonType: "objectId" },
        usuario_nombre: { bsonType: "string" },
        mensaje: { bsonType: "string" },
        fecha_hora: { bsonType: "date" },
        estado: { bsonType: "string", enum: ["Pendiente", "Leida", "Atendida"] },
        notificaciones: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["canal", "fecha_envio", "entregado"],
            properties: {
              canal: { bsonType: "string", enum: ["Push", "SMS", "WhatsApp", "Correo"] },
              fecha_envio: { bsonType: "date" },
              entregado: { bsonType: "bool" },
            },
            additionalProperties: false,
          },
        },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

db.createCollection("auditoria_detecciones", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "auditoria_detecciones",
      required: [
        "deteccion_id",
        "accion",
        "severidad_anterior",
        "severidad_nueva",
        "usuario_sistema",
        "fecha_cambio",
      ],
      properties: {
        _id: { bsonType: "objectId" },
        deteccion_id: { bsonType: "objectId" },
        accion: { bsonType: "string", enum: ["INSERT", "UPDATE"] },
        severidad_anterior: { bsonType: ["string", "null"] },
        severidad_nueva: { bsonType: "string" },
        usuario_sistema: { bsonType: "string" },
        fecha_cambio: { bsonType: "date" },
      },
      additionalProperties: false,
    },
  },
  validationLevel: "strict",
  validationAction: "error",
});

/* ---------------------------------------------------------------------
   2. INDICES
   --------------------------------------------------------------------- */
db.usuarios.createIndex({ correo: 1 }, { unique: true });
db.parcelas.createIndex({ propietario_id: 1 });
db.parcelas.createIndex({ ubicacion_gps: "2dsphere" });
db.registros_climaticos.createIndex({ parcela_id: 1, fecha: 1 }, { unique: true });
db.cultivos.createIndex({ nombre_comun: 1 }, { unique: true });
db.plagas.createIndex({ nombre_comun: 1 }, { unique: true });
db.tratamientos.createIndex({ nombre: 1 }, { unique: true });
db.insumos.createIndex({ nombre_comercial: 1, unidad_medida: 1 }, { unique: true });
db.comercios.createIndex({ ruc: 1 }, { unique: true });
db.comercios.createIndex({ "stock.insumo_id": 1 });
db.campanas.createIndex({ parcela_id: 1, estado: 1 });
db.capturas.createIndex({ campana_id: 1, fecha_hora: -1 });
db.capturas.createIndex({ "detecciones.plaga.plaga_id": 1 });
db.alertas.createIndex({ usuario_id: 1, estado: 1 });
db.auditoria_detecciones.createIndex({ deteccion_id: 1, fecha_cambio: -1 });

/* ---------------------------------------------------------------------
   3. CARGA DE DATOS DE EJEMPLO (datos ficticios)
   --------------------------------------------------------------------- */
const _ids = {};
const oid = (k) => (_ids[k] = _ids[k] || new ObjectId());

/* 3.1 usuarios (Rol embebido) */
db.usuarios.insertMany([
  {
    _id: oid("u_carlos"),
    rol: { nombre: "Agricultor", descripcion: "Registra parcelas y recibe alertas" },
    nombres: "Carlos",
    apellidos: "Quispe Huaman",
    correo: "carlos.quispe@example.com",
    clave_hash: "hash_demo_001",
    telefono: "987100001",
    fecha_registro: ISODate("2026-08-01T09:00:00-05:00"),
  },
  {
    _id: oid("u_rosa"),
    rol: { nombre: "Agricultor", descripcion: "Registra parcelas y recibe alertas" },
    nombres: "Rosa",
    apellidos: "Mamani Condori",
    correo: "rosa.mamani@example.com",
    clave_hash: "hash_demo_002",
    telefono: "987100002",
    fecha_registro: ISODate("2026-08-03T09:00:00-05:00"),
  },
  {
    _id: oid("u_luis"),
    rol: { nombre: "Agricultor", descripcion: "Registra parcelas y recibe alertas" },
    nombres: "Luis",
    apellidos: "Ccahuana Pariona",
    correo: "luis.ccahuana@example.com",
    clave_hash: "hash_demo_003",
    telefono: "987100003",
    fecha_registro: ISODate("2026-08-05T09:00:00-05:00"),
  },
  {
    _id: oid("u_zoila"),
    rol: { nombre: "Agronomo", descripcion: "Tecnico de campo" },
    nombres: "Zoila",
    apellidos: "Paredes Rojas",
    correo: "zoila.paredes@example.com",
    clave_hash: "hash_demo_004",
    telefono: "987100004",
    fecha_registro: ISODate("2026-08-06T09:00:00-05:00"),
  },
  {
    _id: oid("u_enrique"),
    rol: { nombre: "Agronomo", descripcion: "Tecnico de campo" },
    nombres: "Enrique",
    apellidos: "Salazar Meza",
    correo: "enrique.salazar@example.com",
    clave_hash: "hash_demo_005",
    telefono: "987100005",
    fecha_registro: ISODate("2026-08-07T09:00:00-05:00"),
  },
  {
    _id: oid("u_julia"),
    rol: { nombre: "Comerciante", descripcion: "Titular de comercio agricola" },
    nombres: "Julia",
    apellidos: "Rivas Medina",
    correo: "julia.rivas@example.com",
    clave_hash: "hash_demo_006",
    telefono: "987100006",
    fecha_registro: ISODate("2026-08-08T09:00:00-05:00"),
  },
  {
    _id: oid("u_manuel"),
    rol: { nombre: "Comerciante", descripcion: "Titular de comercio agricola" },
    nombres: "Manuel",
    apellidos: "Yupanqui Ccori",
    correo: "manuel.yupanqui@example.com",
    clave_hash: "hash_demo_007",
    telefono: "987100007",
    fecha_registro: ISODate("2026-08-09T09:00:00-05:00"),
  },
]);

/* 3.2 ubigeo (Departamento > Provincia > Distrito embebidos) */
db.ubigeo.insertMany([
  {
    departamento: "Junin",
    provincias: [{ nombre: "Huancayo", distritos: ["Huancayo", "El Tambo"] }],
  },
  {
    departamento: "Lima",
    provincias: [{ nombre: "Lima", distritos: ["La Molina", "San Martin de Porres"] }],
  },
  { departamento: "Cusco", provincias: [{ nombre: "Cusco", distritos: ["Wanchaq"] }] },
  { departamento: "Ayacucho", provincias: [{ nombre: "Huamanga", distritos: ["Ayacucho"] }] },
]);

/* 3.3 insumos */
db.insumos.insertMany([
  {
    _id: oid("i_confidor"),
    nombre_comercial: "Confidor 350 SC",
    ingrediente_activo: "Imidacloprid",
    unidad_medida: "Litro",
    precio_referencial: 185,
  },
  {
    _id: oid("i_ridomil"),
    nombre_comercial: "Ridomil Gold MZ 68 WP",
    ingrediente_activo: "Metalaxil-M + Mancozeb",
    unidad_medida: "Bolsa 1 Kg",
    precio_referencial: 92,
  },
  {
    _id: oid("i_beauv"),
    nombre_comercial: "Biobeauveria",
    ingrediente_activo: "Beauveria bassiana",
    unidad_medida: "Litro",
    precio_referencial: 70,
  },
  {
    _id: oid("i_dipel"),
    nombre_comercial: "Dipel DF",
    ingrediente_activo: "Bacillus thuringiensis",
    unidad_medida: "Bolsa 500 g",
    precio_referencial: 68,
  },
  {
    _id: oid("i_trampa"),
    nombre_comercial: "Trampa adhesiva amarilla",
    ingrediente_activo: "Pegamento entomologico",
    unidad_medida: "Paquete x 10",
    precio_referencial: 25,
  },
  {
    _id: oid("i_ajo"),
    nombre_comercial: "Extracto ajo-aji",
    ingrediente_activo: "Capsaicina y alicina",
    unidad_medida: "Litro",
    precio_referencial: 30,
  },
]);

/* 3.4 tratamientos (TratamientoInsumo embebido) */
db.tratamientos.insertMany([
  {
    _id: oid("t_fungi"),
    nombre: "Fungicida sistemico anti-rancha",
    tipo: "Quimico",
    descripcion: "Control quimico preventivo y curativo de la rancha",
    indicaciones: "Aplicar al follaje y repetir segun humedad del ambiente",
    insumos: [
      {
        insumo_id: oid("i_ridomil"),
        nombre_comercial: "Ridomil Gold MZ 68 WP",
        ingrediente_activo: "Metalaxil-M + Mancozeb",
        dosis_por_hectarea: "2.5 kg/ha",
      },
    ],
  },
  {
    _id: oid("t_beauv"),
    nombre: "Control biologico con Beauveria bassiana",
    tipo: "Biologico",
    descripcion: "Hongo entomopatogeno para controlar gorgojos",
    indicaciones: "Aplicar al suelo en horas de baja radiacion solar",
    insumos: [
      {
        insumo_id: oid("i_beauv"),
        nombre_comercial: "Biobeauveria",
        ingrediente_activo: "Beauveria bassiana",
        dosis_por_hectarea: "2 L/ha",
      },
    ],
  },
  {
    _id: oid("t_trampas"),
    nombre: "Trampas cromaticas amarillas",
    tipo: "Cultural",
    descripcion: "Captura de insectos voladores",
    indicaciones: "Instalar a la altura del cultivo y revisar semanalmente",
    insumos: [
      {
        insumo_id: oid("i_trampa"),
        nombre_comercial: "Trampa adhesiva amarilla",
        ingrediente_activo: "Pegamento entomologico",
        dosis_por_hectarea: "40 trampas/ha",
      },
    ],
  },
  {
    _id: oid("t_imida"),
    nombre: "Insecticida con imidacloprid",
    tipo: "Quimico",
    descripcion: "Control quimico de insectos chupadores",
    indicaciones: "Usar en rotacion para evitar resistencia",
    insumos: [
      {
        insumo_id: oid("i_confidor"),
        nombre_comercial: "Confidor 350 SC",
        ingrediente_activo: "Imidacloprid",
        dosis_por_hectarea: "0.3 L/ha",
      },
    ],
  },
  {
    _id: oid("t_bt"),
    nombre: "Bacillus thuringiensis",
    tipo: "Biologico",
    descripcion: "Bioinsecticida contra larvas de lepidopteros",
    indicaciones: "Aplicar al cogollo en estadios larvales tempranos",
    insumos: [
      {
        insumo_id: oid("i_dipel"),
        nombre_comercial: "Dipel DF",
        ingrediente_activo: "Bacillus thuringiensis",
        dosis_por_hectarea: "0.5 kg/ha",
      },
    ],
  },
  {
    _id: oid("t_ajo"),
    nombre: "Extracto de ajo y aji",
    tipo: "Organico",
    descripcion: "Repelente de bajo costo para insectos blandos",
    indicaciones: "Aplicar en las tardes y repetir cada 7 dias",
    insumos: [
      {
        insumo_id: oid("i_ajo"),
        nombre_comercial: "Extracto ajo-aji",
        ingrediente_activo: "Capsaicina y alicina",
        dosis_por_hectarea: "5 L/ha",
      },
    ],
  },
  {
    _id: oid("t_rota"),
    nombre: "Rotacion de cultivos y aporque",
    tipo: "Cultural",
    descripcion: "Practica de manejo que reduce la presion de plagas",
    indicaciones: "Planificar la rotacion antes de la siguiente campana",
    insumos: [],
  },
]);

/* 3.5 plagas (PlagaTratamiento embebido como referencia extendida) */
const tv = (k, n, t) => ({ tratamiento_id: oid(k), nombre: n, tipo: t });
db.plagas.insertMany([
  {
    _id: oid("p_rancha"),
    nombre_comun: "Rancha de la papa",
    nombre_cientifico: "Phytophthora infestans",
    descripcion: "Enfermedad fungica de rapida propagacion con clima humedo",
    sintomas: "Manchas oscuras acuosas en hojas y pudricion de tuberculos",
    tratamientos_validos: [
      tv("t_fungi", "Fungicida sistemico anti-rancha", "Quimico"),
      tv("t_rota", "Rotacion de cultivos y aporque", "Cultural"),
    ],
  },
  {
    _id: oid("p_gorgojo"),
    nombre_comun: "Gorgojo de los Andes",
    nombre_cientifico: "Premnotrypes spp.",
    descripcion: "Insecto que causa dano a tuberculos en campo y almacen",
    sintomas: "Perforaciones y galerias en tuberculos",
    tratamientos_validos: [
      tv("t_beauv", "Control biologico con Beauveria bassiana", "Biologico"),
      tv("t_rota", "Rotacion de cultivos y aporque", "Cultural"),
    ],
  },
  {
    _id: oid("p_cogollero"),
    nombre_comun: "Gusano cogollero",
    nombre_cientifico: "Spodoptera frugiperda",
    descripcion: "Larva que se alimenta del cogollo",
    sintomas: "Raspaduras y perforaciones en hojas jovenes",
    tratamientos_validos: [
      tv("t_bt", "Bacillus thuringiensis", "Biologico"),
      tv("t_imida", "Insecticida con imidacloprid", "Quimico"),
    ],
  },
  {
    _id: oid("p_pulgon"),
    nombre_comun: "Pulgon",
    nombre_cientifico: "Aphididae",
    descripcion: "Insecto chupador que debilita la planta",
    sintomas: "Hojas enrolladas y melaza pegajosa",
    tratamientos_validos: [
      tv("t_imida", "Insecticida con imidacloprid", "Quimico"),
      tv("t_ajo", "Extracto de ajo y aji", "Organico"),
    ],
  },
  {
    _id: oid("p_mosca"),
    nombre_comun: "Mosca blanca",
    nombre_cientifico: "Bemisia tabaci",
    descripcion: "Insecto vector de virus",
    sintomas: "Insectos blancos en el enves y amarillamiento",
    tratamientos_validos: [
      tv("t_trampas", "Trampas cromaticas amarillas", "Cultural"),
      tv("t_imida", "Insecticida con imidacloprid", "Quimico"),
      tv("t_ajo", "Extracto de ajo y aji", "Organico"),
    ],
  },
  {
    _id: oid("p_trips"),
    nombre_comun: "Trips",
    nombre_cientifico: "Thrips tabaci",
    descripcion: "Insecto raspador de tejido foliar",
    sintomas: "Manchas plateadas y deformacion de hojas",
    tratamientos_validos: [
      tv("t_trampas", "Trampas cromaticas amarillas", "Cultural"),
      tv("t_imida", "Insecticida con imidacloprid", "Quimico"),
    ],
  },
  {
    _id: oid("p_tierra"),
    nombre_comun: "Gusano de tierra",
    nombre_cientifico: "Agrotis ipsilon",
    descripcion: "Larva que corta plantulas al ras del suelo",
    sintomas: "Plantulas cortadas en la base",
    tratamientos_validos: [
      tv("t_rota", "Rotacion de cultivos y aporque", "Cultural"),
      tv("t_beauv", "Control biologico con Beauveria bassiana", "Biologico"),
    ],
  },
]);

/* 3.6 cultivos (Categoria y CultivoPlaga embebidos) */
const ps = (k, n, r) => ({ plaga_id: oid(k), nombre: n, nivel_riesgo: r });
db.cultivos.insertMany([
  {
    _id: oid("c_papa"),
    nombre_comun: "Papa",
    nombre_cientifico: "Solanum tuberosum",
    descripcion: "Tuberculo andino de alta importancia alimentaria",
    categoria: { nombre: "Tuberculos", descripcion: "Papa, camote, oca" },
    plagas_susceptibles: [
      ps("p_rancha", "Rancha de la papa", "Alto"),
      ps("p_gorgojo", "Gorgojo de los Andes", "Alto"),
      ps("p_tierra", "Gusano de tierra", "Medio"),
    ],
  },
  {
    _id: oid("c_maiz"),
    nombre_comun: "Maiz amilaceo",
    nombre_cientifico: "Zea mays",
    descripcion: "Cereal de grano blando cultivado en la sierra",
    categoria: { nombre: "Cereales", descripcion: "Maiz, trigo, cebada" },
    plagas_susceptibles: [
      ps("p_cogollero", "Gusano cogollero", "Alto"),
      ps("p_pulgon", "Pulgon", "Medio"),
      ps("p_tierra", "Gusano de tierra", "Medio"),
    ],
  },
  {
    _id: oid("c_palto"),
    nombre_comun: "Palto",
    nombre_cientifico: "Persea americana",
    descripcion: "Frutal de exportacion",
    categoria: { nombre: "Frutales", descripcion: "Palto, vid, mango" },
    plagas_susceptibles: [ps("p_trips", "Trips", "Medio")],
  },
  {
    _id: oid("c_tomate"),
    nombre_comun: "Tomate",
    nombre_cientifico: "Solanum lycopersicum",
    descripcion: "Hortaliza de fruto",
    categoria: { nombre: "Hortalizas", descripcion: "Tomate, cebolla, zanahoria" },
    plagas_susceptibles: [ps("p_mosca", "Mosca blanca", "Alto"), ps("p_pulgon", "Pulgon", "Medio")],
  },
  {
    _id: oid("c_cebolla"),
    nombre_comun: "Cebolla",
    nombre_cientifico: "Allium cepa",
    descripcion: "Hortaliza de bulbo",
    categoria: { nombre: "Hortalizas", descripcion: "Tomate, cebolla, zanahoria" },
    plagas_susceptibles: [
      ps("p_trips", "Trips", "Alto"),
      ps("p_tierra", "Gusano de tierra", "Bajo"),
    ],
  },
]);

/* 3.7 parcelas (TipoSuelo y VisitaTecnica embebidos; campana_activa = patron Subset) */
db.parcelas.insertMany([
  {
    _id: oid("par_rosa"),
    propietario_id: oid("u_carlos"),
    propietario_nombre: "Carlos Quispe Huaman",
    nombre: "Parcela Santa Rosa",
    ubicacion: {
      departamento: "Junin",
      provincia: "Huancayo",
      distrito: "Huancayo",
      referencia: "Sector Chongos Alto",
    },
    ubicacion_gps: { type: "Point", coordinates: [-75.2049, -12.0651] },
    area_ha: 2.5,
    tipo_suelo: {
      nombre: "Franco Arcilloso",
      ph_promedio: 6.5,
      descripcion: "Buena retencion de agua, drenaje moderado",
    },
    visitas_tecnicas: [
      {
        tecnico_id: oid("u_zoila"),
        tecnico_nombre: "Zoila Paredes Rojas",
        fecha: ISODate("2026-10-07T10:00:00-05:00"),
        diagnostico: "Se confirma rancha en floracion; se recomienda control sistemico inmediato",
      },
      {
        tecnico_id: oid("u_zoila"),
        tecnico_nombre: "Zoila Paredes Rojas",
        fecha: ISODate("2026-10-20T10:00:00-05:00"),
        diagnostico: "Seguimiento: control parcial de rancha, mantener monitoreo",
      },
    ],
    campana_activa: {
      campana_id: oid("cam_rosa_papa"),
      cultivo: "Papa",
      fecha_inicio: ISODate("2026-08-15T00:00:00-05:00"),
    },
  },
  {
    _id: oid("par_mirador"),
    propietario_id: oid("u_carlos"),
    propietario_nombre: "Carlos Quispe Huaman",
    nombre: "Parcela El Mirador",
    ubicacion: {
      departamento: "Junin",
      provincia: "Huancayo",
      distrito: "El Tambo",
      referencia: "Anexo Ahuac",
    },
    ubicacion_gps: { type: "Point", coordinates: [-75.23, -12.05] },
    area_ha: 1.2,
    tipo_suelo: {
      nombre: "Franco Arenoso",
      ph_promedio: 6,
      descripcion: "Drenaje rapido, baja retencion de agua",
    },
    visitas_tecnicas: [
      {
        tecnico_id: oid("u_enrique"),
        tecnico_nombre: "Enrique Salazar Meza",
        fecha: ISODate("2026-10-10T11:00:00-05:00"),
        diagnostico: "Gusano cogollero en estado larval temprano; aplicar bioinsecticida",
      },
    ],
    campana_activa: {
      campana_id: oid("cam_mirador_maiz"),
      cultivo: "Maiz amilaceo",
      fecha_inicio: ISODate("2026-07-10T00:00:00-05:00"),
    },
  },
  {
    _id: oid("par_qosqo"),
    propietario_id: oid("u_rosa"),
    propietario_nombre: "Rosa Mamani Condori",
    nombre: "Chacra Qosqo",
    ubicacion: {
      departamento: "Cusco",
      provincia: "Cusco",
      distrito: "Wanchaq",
      referencia: "Sector Larapa",
    },
    ubicacion_gps: { type: "Point", coordinates: [-71.9675, -13.5319] },
    area_ha: 0.8,
    tipo_suelo: {
      nombre: "Limoso",
      ph_promedio: 6.8,
      descripcion: "Alta fertilidad, riesgo de compactacion",
    },
    campana_activa: {
      campana_id: oid("cam_qosqo_tomate"),
      cultivo: "Tomate",
      fecha_inicio: ISODate("2026-09-20T00:00:00-05:00"),
    },
  },
  {
    _id: oid("par_olivos"),
    propietario_id: oid("u_luis"),
    propietario_nombre: "Luis Ccahuana Pariona",
    nombre: "Fundo Los Olivos",
    ubicacion: {
      departamento: "Lima",
      provincia: "Lima",
      distrito: "La Molina",
      referencia: "Zona agricola Camacho",
    },
    ubicacion_gps: { type: "Point", coordinates: [-76.94, -12.085] },
    area_ha: 3.8,
    tipo_suelo: {
      nombre: "Franco Arenoso",
      ph_promedio: 6,
      descripcion: "Drenaje rapido, baja retencion de agua",
    },
  },
]);

/* 3.8 campanas (referencia a parcela + referencia extendida de cultivo + resumen calculado) */
db.campanas.insertMany([
  {
    _id: oid("cam_rosa_papa"),
    parcela_id: oid("par_rosa"),
    parcela_nombre: "Parcela Santa Rosa",
    propietario_id: oid("u_carlos"),
    cultivo: { cultivo_id: oid("c_papa"), nombre_comun: "Papa", categoria: "Tuberculos" },
    fecha_inicio: ISODate("2026-08-15T00:00:00-05:00"),
    fecha_fin: null,
    estado: "Activa",
    resumen: {
      total_capturas: NumberInt(2),
      total_detecciones: NumberInt(2),
      ultima_captura: ISODate("2026-10-12T09:10:00-05:00"),
    },
  },
  {
    _id: oid("cam_mirador_maiz"),
    parcela_id: oid("par_mirador"),
    parcela_nombre: "Parcela El Mirador",
    propietario_id: oid("u_carlos"),
    cultivo: { cultivo_id: oid("c_maiz"), nombre_comun: "Maiz amilaceo", categoria: "Cereales" },
    fecha_inicio: ISODate("2026-07-10T00:00:00-05:00"),
    fecha_fin: null,
    estado: "Activa",
    resumen: {
      total_capturas: NumberInt(1),
      total_detecciones: NumberInt(1),
      ultima_captura: ISODate("2026-10-08T10:00:00-05:00"),
    },
  },
  {
    _id: oid("cam_qosqo_tomate"),
    parcela_id: oid("par_qosqo"),
    parcela_nombre: "Chacra Qosqo",
    propietario_id: oid("u_rosa"),
    cultivo: { cultivo_id: oid("c_tomate"), nombre_comun: "Tomate", categoria: "Hortalizas" },
    fecha_inicio: ISODate("2026-09-20T00:00:00-05:00"),
    fecha_fin: null,
    estado: "Activa",
    resumen: {
      total_capturas: NumberInt(1),
      total_detecciones: NumberInt(2),
      ultima_captura: ISODate("2026-10-15T07:45:00-05:00"),
    },
  },
  {
    _id: oid("cam_olivos_cebolla"),
    parcela_id: oid("par_olivos"),
    parcela_nombre: "Fundo Los Olivos",
    propietario_id: oid("u_luis"),
    cultivo: { cultivo_id: oid("c_cebolla"), nombre_comun: "Cebolla", categoria: "Hortalizas" },
    fecha_inicio: ISODate("2026-06-01T00:00:00-05:00"),
    fecha_fin: ISODate("2026-10-30T00:00:00-05:00"),
    estado: "Finalizada",
    resumen: {
      total_capturas: NumberInt(1),
      total_detecciones: NumberInt(1),
      ultima_captura: ISODate("2026-09-10T16:20:00-05:00"),
    },
  },
  {
    _id: oid("cam_rosa_papa_2025"),
    parcela_id: oid("par_rosa"),
    parcela_nombre: "Parcela Santa Rosa",
    propietario_id: oid("u_carlos"),
    cultivo: { cultivo_id: oid("c_papa"), nombre_comun: "Papa", categoria: "Tuberculos" },
    fecha_inicio: ISODate("2025-08-20T00:00:00-05:00"),
    fecha_fin: ISODate("2026-01-30T00:00:00-05:00"),
    estado: "Finalizada",
    resumen: { total_capturas: NumberInt(0), total_detecciones: NumberInt(0) },
  },
]);

/* 3.9 capturas (Deteccion > Recomendacion > AplicacionTratamiento embebidos) */
const ap = (f, c, e) => ({ fecha_aplicacion: ISODate(f), costo_total: c, efectividad: e });
db.capturas.insertMany([
  {
    _id: oid("cap1"),
    campana_id: oid("cam_rosa_papa"),
    parcela_id: oid("par_rosa"),
    fecha_hora: ISODate("2026-10-05T08:30:00-05:00"),
    imagen_ruta: "/media/capturas/c001.jpg",
    observacion: "Hojas con manchas oscuras y bordes acuosos",
    detecciones: [
      {
        deteccion_id: oid("det1"),
        plaga: { plaga_id: oid("p_rancha"), nombre_comun: "Rancha de la papa" },
        severidad: "Critica",
        confianza: 92.4,
        fecha: ISODate("2026-10-05T08:31:00-05:00"),
        recomendaciones: [
          {
            recomendacion_id: oid("rec1"),
            tratamiento: {
              tratamiento_id: oid("t_fungi"),
              nombre: "Fungicida sistemico anti-rancha",
              tipo: "Quimico",
            },
            descripcion: "Aplicar fungicida sistemico y proteger el follaje",
            fecha: ISODate("2026-10-05T08:35:00-05:00"),
            prioridad: "Urgente",
            aplicaciones: [ap("2026-10-06T07:00:00-05:00", 180, "Alta")],
          },
        ],
      },
    ],
  },
  {
    _id: oid("cap2"),
    campana_id: oid("cam_rosa_papa"),
    parcela_id: oid("par_rosa"),
    fecha_hora: ISODate("2026-10-12T09:10:00-05:00"),
    imagen_ruta: "/media/capturas/c002.jpg",
    observacion: "Perforaciones en tuberculos y follaje",
    detecciones: [
      {
        deteccion_id: oid("det2"),
        plaga: { plaga_id: oid("p_gorgojo"), nombre_comun: "Gorgojo de los Andes" },
        severidad: "Moderada",
        confianza: 85.1,
        fecha: ISODate("2026-10-12T09:11:00-05:00"),
        recomendaciones: [
          {
            recomendacion_id: oid("rec2"),
            tratamiento: {
              tratamiento_id: oid("t_beauv"),
              nombre: "Control biologico con Beauveria bassiana",
              tipo: "Biologico",
            },
            descripcion: "Aplicar Beauveria al suelo y realizar aporque",
            fecha: ISODate("2026-10-12T09:15:00-05:00"),
            prioridad: "Alta",
            aplicaciones: [ap("2026-10-13T07:00:00-05:00", 95.5, "En evaluacion")],
          },
        ],
      },
    ],
  },
  {
    _id: oid("cap3"),
    campana_id: oid("cam_mirador_maiz"),
    parcela_id: oid("par_mirador"),
    fecha_hora: ISODate("2026-10-08T10:00:00-05:00"),
    imagen_ruta: "/media/capturas/c003.jpg",
    observacion: "Hojas del cogollo con raspaduras",
    detecciones: [
      {
        deteccion_id: oid("det3"),
        plaga: { plaga_id: oid("p_cogollero"), nombre_comun: "Gusano cogollero" },
        severidad: "Alta",
        confianza: 88.75,
        fecha: ISODate("2026-10-08T10:01:00-05:00"),
        recomendaciones: [
          {
            recomendacion_id: oid("rec3"),
            tratamiento: {
              tratamiento_id: oid("t_bt"),
              nombre: "Bacillus thuringiensis",
              tipo: "Biologico",
            },
            descripcion: "Aplicar B. thuringiensis al cogollo temprano",
            fecha: ISODate("2026-10-08T10:05:00-05:00"),
            prioridad: "Alta",
            aplicaciones: [ap("2026-10-09T07:00:00-05:00", 60, "Media")],
          },
        ],
      },
    ],
  },
  {
    _id: oid("cap4"),
    campana_id: oid("cam_qosqo_tomate"),
    parcela_id: oid("par_qosqo"),
    fecha_hora: ISODate("2026-10-15T07:45:00-05:00"),
    imagen_ruta: "/media/capturas/c004.jpg",
    observacion: "Insectos pequenos blancos en el enves",
    detecciones: [
      {
        deteccion_id: oid("det4"),
        plaga: { plaga_id: oid("p_mosca"), nombre_comun: "Mosca blanca" },
        severidad: "Moderada",
        confianza: 90.2,
        fecha: ISODate("2026-10-15T07:46:00-05:00"),
        recomendaciones: [
          {
            recomendacion_id: oid("rec4"),
            tratamiento: {
              tratamiento_id: oid("t_trampas"),
              nombre: "Trampas cromaticas amarillas",
              tipo: "Cultural",
            },
            descripcion: "Instalar trampas amarillas y monitorear",
            fecha: ISODate("2026-10-15T07:50:00-05:00"),
            prioridad: "Media",
            aplicaciones: [ap("2026-10-16T07:00:00-05:00", 35, "Alta")],
          },
          {
            recomendacion_id: oid("rec5"),
            tratamiento: {
              tratamiento_id: oid("t_imida"),
              nombre: "Insecticida con imidacloprid",
              tipo: "Quimico",
            },
            descripcion: "Alternar con imidacloprid si la poblacion aumenta",
            fecha: ISODate("2026-10-15T07:50:00-05:00"),
            prioridad: "Media",
            aplicaciones: [],
          },
        ],
      },
      {
        deteccion_id: oid("det6"),
        plaga: { plaga_id: oid("p_pulgon"), nombre_comun: "Pulgon" },
        severidad: "Baja",
        confianza: 70.3,
        fecha: ISODate("2026-10-15T07:46:00-05:00"),
        recomendaciones: [
          {
            recomendacion_id: oid("rec7"),
            tratamiento: {
              tratamiento_id: oid("t_ajo"),
              nombre: "Extracto de ajo y aji",
              tipo: "Organico",
            },
            descripcion: "Aplicar extracto de ajo y aji",
            fecha: ISODate("2026-10-15T07:52:00-05:00"),
            prioridad: "Baja",
            aplicaciones: [],
          },
        ],
      },
    ],
  },
  {
    _id: oid("cap5"),
    campana_id: oid("cam_olivos_cebolla"),
    parcela_id: oid("par_olivos"),
    fecha_hora: ISODate("2026-09-10T16:20:00-05:00"),
    imagen_ruta: "/media/capturas/c005.jpg",
    observacion: "Manchas plateadas en hojas de cebolla",
    detecciones: [
      {
        deteccion_id: oid("det5"),
        plaga: { plaga_id: oid("p_trips"), nombre_comun: "Trips" },
        severidad: "Baja",
        confianza: 78.6,
        fecha: ISODate("2026-09-10T16:21:00-05:00"),
        recomendaciones: [
          {
            recomendacion_id: oid("rec6"),
            tratamiento: {
              tratamiento_id: oid("t_trampas"),
              nombre: "Trampas cromaticas amarillas",
              tipo: "Cultural",
            },
            descripcion: "Colocar trampas cromaticas en bordes del lote",
            fecha: ISODate("2026-09-10T16:25:00-05:00"),
            prioridad: "Baja",
            aplicaciones: [],
          },
        ],
      },
    ],
  },
]);

/* 3.10 alertas (NotificacionHistorial embebido) */
const nt = (c, f, e) => ({ canal: c, fecha_envio: ISODate(f), entregado: e });
db.alertas.insertMany([
  {
    deteccion_id: oid("det1"),
    captura_id: oid("cap1"),
    usuario_id: oid("u_carlos"),
    usuario_nombre: "Carlos Quispe Huaman",
    mensaje: "Deteccion CRITICA de rancha en Parcela Santa Rosa. Aplicar tratamiento urgente.",
    fecha_hora: ISODate("2026-10-05T08:36:00-05:00"),
    estado: "Atendida",
    notificaciones: [
      nt("Push", "2026-10-05T08:36:10-05:00", true),
      nt("SMS", "2026-10-05T08:36:20-05:00", true),
    ],
  },
  {
    deteccion_id: oid("det1"),
    captura_id: oid("cap1"),
    usuario_id: oid("u_zoila"),
    usuario_nombre: "Zoila Paredes Rojas",
    mensaje: "Revision tecnica recomendada: rancha en Parcela Santa Rosa.",
    fecha_hora: ISODate("2026-10-05T08:36:00-05:00"),
    estado: "Leida",
    notificaciones: [nt("Correo", "2026-10-05T08:37:00-05:00", true)],
  },
  {
    deteccion_id: oid("det2"),
    captura_id: oid("cap2"),
    usuario_id: oid("u_carlos"),
    usuario_nombre: "Carlos Quispe Huaman",
    mensaje: "Deteccion moderada de gorgojo en Parcela Santa Rosa.",
    fecha_hora: ISODate("2026-10-12T09:16:00-05:00"),
    estado: "Pendiente",
    notificaciones: [
      nt("WhatsApp", "2026-10-12T09:16:10-05:00", false),
      nt("Push", "2026-10-12T09:16:30-05:00", true),
    ],
  },
  {
    deteccion_id: oid("det3"),
    captura_id: oid("cap3"),
    usuario_id: oid("u_carlos"),
    usuario_nombre: "Carlos Quispe Huaman",
    mensaje: "Deteccion ALTA de gusano cogollero en Parcela El Mirador.",
    fecha_hora: ISODate("2026-10-08T10:06:00-05:00"),
    estado: "Pendiente",
    notificaciones: [nt("Push", "2026-10-08T10:06:10-05:00", true)],
  },
  {
    deteccion_id: oid("det4"),
    captura_id: oid("cap4"),
    usuario_id: oid("u_rosa"),
    usuario_nombre: "Rosa Mamani Condori",
    mensaje: "Deteccion moderada de mosca blanca en Chacra Qosqo.",
    fecha_hora: ISODate("2026-10-15T07:51:00-05:00"),
    estado: "Leida",
    notificaciones: [nt("WhatsApp", "2026-10-15T07:51:10-05:00", true)],
  },
]);

/* 3.11 comercios (StockComercio embebido) */
db.comercios.insertMany([
  {
    titular_id: oid("u_julia"),
    titular_nombre: "Julia Rivas Medina",
    razon_social: "Agroservicios Rivas S.A.C.",
    ruc: "20601234567",
    direccion: "Jr. Real 345, Huancayo",
    ubicacion: { departamento: "Junin", provincia: "Huancayo", distrito: "Huancayo" },
    stock: [
      {
        insumo_id: oid("i_confidor"),
        nombre_comercial: "Confidor 350 SC",
        ingrediente_activo: "Imidacloprid",
        cantidad_disponible: NumberInt(25),
        precio_venta: 190,
      },
      {
        insumo_id: oid("i_ridomil"),
        nombre_comercial: "Ridomil Gold MZ 68 WP",
        ingrediente_activo: "Metalaxil-M + Mancozeb",
        cantidad_disponible: NumberInt(40),
        precio_venta: 95,
      },
      {
        insumo_id: oid("i_beauv"),
        nombre_comercial: "Biobeauveria",
        ingrediente_activo: "Beauveria bassiana",
        cantidad_disponible: NumberInt(15),
        precio_venta: 72,
      },
      {
        insumo_id: oid("i_dipel"),
        nombre_comercial: "Dipel DF",
        ingrediente_activo: "Bacillus thuringiensis",
        cantidad_disponible: NumberInt(30),
        precio_venta: 70,
      },
    ],
  },
  {
    titular_id: oid("u_manuel"),
    titular_nombre: "Manuel Yupanqui Ccori",
    razon_social: "Agroinsumos Yupanqui E.I.R.L.",
    ruc: "20607654321",
    direccion: "Av. de la Cultura 1020, Wanchaq",
    ubicacion: { departamento: "Cusco", provincia: "Cusco", distrito: "Wanchaq" },
    stock: [
      {
        insumo_id: oid("i_confidor"),
        nombre_comercial: "Confidor 350 SC",
        ingrediente_activo: "Imidacloprid",
        cantidad_disponible: NumberInt(10),
        precio_venta: 188,
      },
      {
        insumo_id: oid("i_dipel"),
        nombre_comercial: "Dipel DF",
        ingrediente_activo: "Bacillus thuringiensis",
        cantidad_disponible: NumberInt(12),
        precio_venta: 71,
      },
      {
        insumo_id: oid("i_trampa"),
        nombre_comercial: "Trampa adhesiva amarilla",
        ingrediente_activo: "Pegamento entomologico",
        cantidad_disponible: NumberInt(100),
        precio_venta: 26.5,
      },
      {
        insumo_id: oid("i_ajo"),
        nombre_comercial: "Extracto ajo-aji",
        ingrediente_activo: "Capsaicina y alicina",
        cantidad_disponible: NumberInt(20),
        precio_venta: 32,
      },
    ],
  },
]);

/* 3.12 registros_climaticos (patron Bucket: un documento por parcela y dia) */
db.registros_climaticos.insertMany([
  {
    parcela_id: oid("par_rosa"),
    fecha: ISODate("2026-10-05T00:00:00-05:00"),
    lecturas: [
      { hora: ISODate("2026-10-05T06:00:00-05:00"), temperatura_c: 9.5, humedad_relativa: 88 },
      { hora: ISODate("2026-10-05T14:00:00-05:00"), temperatura_c: 17, humedad_relativa: 62 },
    ],
    resumen: {
      temp_min: 9.5,
      temp_max: 17,
      temp_prom: 13.25,
      hum_prom: 75,
      n_lecturas: NumberInt(2),
    },
  },
  {
    parcela_id: oid("par_rosa"),
    fecha: ISODate("2026-10-06T00:00:00-05:00"),
    lecturas: [
      { hora: ISODate("2026-10-06T06:00:00-05:00"), temperatura_c: 10.2, humedad_relativa: 91 },
    ],
    resumen: {
      temp_min: 10.2,
      temp_max: 10.2,
      temp_prom: 10.2,
      hum_prom: 91,
      n_lecturas: NumberInt(1),
    },
  },
  {
    parcela_id: oid("par_mirador"),
    fecha: ISODate("2026-10-08T00:00:00-05:00"),
    lecturas: [
      { hora: ISODate("2026-10-08T12:00:00-05:00"), temperatura_c: 19.5, humedad_relativa: 55 },
    ],
    resumen: {
      temp_min: 19.5,
      temp_max: 19.5,
      temp_prom: 19.5,
      hum_prom: 55,
      n_lecturas: NumberInt(1),
    },
  },
  {
    parcela_id: oid("par_qosqo"),
    fecha: ISODate("2026-10-15T00:00:00-05:00"),
    lecturas: [
      { hora: ISODate("2026-10-15T08:00:00-05:00"), temperatura_c: 14.8, humedad_relativa: 70 },
    ],
    resumen: {
      temp_min: 14.8,
      temp_max: 14.8,
      temp_prom: 14.8,
      hum_prom: 70,
      n_lecturas: NumberInt(1),
    },
  },
  {
    parcela_id: oid("par_olivos"),
    fecha: ISODate("2026-10-01T00:00:00-05:00"),
    lecturas: [
      { hora: ISODate("2026-10-01T12:00:00-05:00"), temperatura_c: 22.1, humedad_relativa: 78 },
    ],
    resumen: {
      temp_min: 22.1,
      temp_max: 22.1,
      temp_prom: 22.1,
      hum_prom: 78,
      n_lecturas: NumberInt(1),
    },
  },
]);

/* 3.13 auditoria_detecciones (equivalente al trigger relacional) */
db.auditoria_detecciones.insertMany([
  {
    deteccion_id: oid("det1"),
    accion: "INSERT",
    severidad_anterior: null,
    severidad_nueva: "Critica",
    usuario_sistema: "agroscan_api",
    fecha_cambio: ISODate("2026-10-05T08:31:00-05:00"),
  },
  {
    deteccion_id: oid("det2"),
    accion: "INSERT",
    severidad_anterior: null,
    severidad_nueva: "Moderada",
    usuario_sistema: "agroscan_api",
    fecha_cambio: ISODate("2026-10-12T09:11:00-05:00"),
  },
  {
    deteccion_id: oid("det1"),
    accion: "UPDATE",
    severidad_anterior: "Moderada",
    severidad_nueva: "Critica",
    usuario_sistema: "zoila.paredes",
    fecha_cambio: ISODate("2026-10-07T10:30:00-05:00"),
  },
]);