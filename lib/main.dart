import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

void main() {
  runApp(MyApp());
}

//////////////////////////////////////////////////////
// 🗄️ BASE DE DATOS
//////////////////////////////////////////////////////

class DatabaseHelper {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await openDatabase(
      join(await getDatabasesPath(), 'usuarios.db'),
      onCreate: (db, version) {
        return db.execute(
          "CREATE TABLE usuarios(id INTEGER PRIMARY KEY AUTOINCREMENT, usuario TEXT, password TEXT)",
        );
      },
      version: 1,
    );

    return _database!;
  }

  Future<void> insertarUsuario(String user, String pass) async {
    final db = await database;

    await db.insert('usuarios', {
      'usuario': user,
      'password': pass,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<bool> login(String user, String pass) async {
    final db = await database;

    final result = await db.query(
      'usuarios',
      where: 'usuario = ? AND password = ?',
      whereArgs: [user, pass],
    );

    return result.isNotEmpty;
  }
}

//////////////////////////////////////////////////////
// 🚀 APP
//////////////////////////////////////////////////////

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: LoginPage());
  }
}

//////////////////////////////////////////////////////
// 🔐 LOGIN
//////////////////////////////////////////////////////

class LoginPage extends StatelessWidget {
  final TextEditingController userController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: userController,
              decoration: InputDecoration(labelText: "Usuario"),
            ),
            TextField(
              controller: passController,
              obscureText: true,
              decoration: InputDecoration(labelText: "Contraseña"),
            ),
            SizedBox(height: 20),

            ElevatedButton(
              child: Text("Ingresar"),
              onPressed: () async {
                bool ok = await DatabaseHelper().login(
                  userController.text,
                  passController.text,
                );

                if (ok) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => HomePage()),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Usuario no encontrado")),
                  );
                }
              },
            ),

            TextButton(
              child: Text("Crear cuenta"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => RegisterPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////
// 📝 REGISTRO
//////////////////////////////////////////////////////

class RegisterPage extends StatelessWidget {
  final TextEditingController userController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Registro")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: userController,
              decoration: InputDecoration(labelText: "Usuario"),
            ),
            TextField(
              controller: passController,
              obscureText: true,
              decoration: InputDecoration(labelText: "Contraseña"),
            ),
            SizedBox(height: 20),

            ElevatedButton(
              child: Text("Registrar"),
              onPressed: () async {
                await DatabaseHelper().insertarUsuario(
                  userController.text,
                  passController.text,
                );

                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////
// 🏠 HOME
//////////////////////////////////////////////////////

class HomePage extends StatelessWidget {
  final List<Map<String, String>> lugares = [
    {
      "nombre": "Parque La Carolina",
      "imagen": "assets/images/Carolina.png",
      "descripcion":
          "El Parque La Carolina es uno de los espacios verdes más importantes de Quito. Se encuentra en el centro-norte de la ciudad y es muy visitado por familias, deportistas y turistas. Cuenta con amplias áreas verdes, canchas deportivas, juegos infantiles y senderos para caminar o trotar. Además, cerca del parque hay centros comerciales, restaurantes y zonas de recreación, lo que lo convierte en un lugar ideal para relajarse y disfrutar al aire libre.",
    },
    {
      "nombre": "Mitad del Mundo",
      "imagen": "assets/images/Mitade_mundo.jpg",
      "descripcion":
          "La Ciudad Mitad del Mundo es un atractivo turístico emblemático del país, ubicado en la parroquia de San Antonio. Aquí se encuentra el monumento que marca la línea ecuatorial que divide el planeta en hemisferio norte y sur. El lugar cuenta con museos, actividades culturales y experiencias interactivas donde los visitantes pueden aprender sobre geografía, ciencia y cultura ecuatoriana. Es un destino muy popular tanto para turistas nacionales como extranjeros.",
    },
    {
      "nombre": "Teleférico",
      "imagen": "assets/images/Teleferico.jpg",
      "descripcion":
          "El Teleférico de Quito es una de las principales atracciones turísticas de la ciudad. Permite ascender desde la ciudad hasta las faldas del volcán Pichincha, alcanzando una gran altura en pocos minutos. Desde la cima se pueden observar impresionantes vistas panorámicas de Quito. Además, ofrece actividades como caminatas, fotografía y paseos al aire libre, siendo un lugar perfecto para quienes buscan aventura y naturaleza.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Lugares Cercanos")),
      body: ListView.builder(
        itemCount: lugares.length,
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              leading: Image.asset(
                lugares[index]["imagen"]!,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
              ),
              title: Text(lugares[index]["nombre"]!),
              subtitle: Text(lugares[index]["descripcion"]!),
              trailing: ElevatedButton(
                child: Text("Ver"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailPage(
                        nombre: lugares[index]["nombre"]!,
                        imagen: lugares[index]["imagen"]!,
                        descripcion: lugares[index]["descripcion"]!,
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

//////////////////////////////////////////////////////
// 📍 DETALLE
//////////////////////////////////////////////////////

class DetailPage extends StatefulWidget {
  final String nombre;
  final String imagen;
  final String descripcion;

  DetailPage({
    required this.nombre,
    required this.imagen,
    required this.descripcion,
  });

  @override
  _DetailPageState createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool mostrarDetalles = false;

  Map<String, String> getDetalles(String nombre) {
    if (nombre == "Parque La Carolina") {
      return {
        "ubicacion": "Ubicacion: Quito - Av. Amazonas",
        "juegos": "Juegos: Sí, juegos infantiles y deportivos",
        "comida": "Comida: Restaurantes cercanos",
        "centros comerciales": "Centros comerciales: Quicentro Norte y CCI",
        "horarios": "Horarios: Todo el dia",
        "TARIFAS UNICAS": "Tarifa unica: Entrada gratis",
      };
    } else if (nombre == "Mitad del Mundo") {
      return {
        "ubicacion": "Ubicacion: Quito - San Antonio",
        "juegos": "Juegos: Museos interactivos",
        "comida": "Comida: Comida tipica",
        "centros comerciales": "Centros comerciales: Condado Shopping",
        "horarios": "Horarios: 9 am a 18 pm",
        "TARIFAS UNICAS":
            "Tarifa unica: Adultos 5 dolares y niños de 2 a 3 dolares",
      };
    } else {
      return {
        "ubicacion": "Ubicacion: Quito - Teleférico",
        "juegos": "Juegos: Actividades al aire libre",
        "comida": "Comida: Cafeterías",
        "centros comerciales":
            "Centros comerciales: Centro Comercial El Bosque",
        "horarios":
            "Horarios: Lunes a Jueves de 10 am a 18 pm, Viernes de 8 am a 18 pm, Sabado y domingo de 8 am a 19 pm",
        "TARIFAS PROMOCIONALES":
            " Tarifas promocionales: Presentando la cédula ecuatoriana Menores de 18 años………………..3.25 Adultos……………………………………5.25 Tercera Edad………………………….2.50Personas con discapacidad………2.50 Los niños ingresan a partir de 18 meses de edad",
        "TARIFAS UNICAS":
            "Tarifas unicas: Menores de 18 años………………7.00 Adultos………………………………..9.00 Tercera Edad………………………. 6.50 Personas con discapacidad………6.50 Los niños ingresan a partir de 18 meses de edad",
        "TARIFAS ESPECIALES":
            "Tarifas especiales: Bicicleta una subida………………5.25, Bicicleta todo un día………………9.00, Alquiler de Locker…………………2.00, Mascotas a partir de los 30cm de altura………………………………5.00",
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final detalles = getDetalles(widget.nombre);

    return Scaffold(
      appBar: AppBar(title: Text(widget.nombre)),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(widget.imagen),
              SizedBox(height: 20),

              Text(widget.descripcion, style: TextStyle(fontSize: 18)),
              SizedBox(height: 20),

              ElevatedButton(
                child: Text("Más detalles"),
                onPressed: () {
                  setState(() {
                    mostrarDetalles = !mostrarDetalles;
                  });
                },
              ),

              if (mostrarDetalles) ...[
                SizedBox(height: 20),

                Text("📍 ${detalles["ubicacion"] ?? ""}"),
                Text("🎡 ${detalles["juegos"] ?? ""}"),
                Text("🍔 ${detalles["comida"] ?? ""}"),
                Text("🏬 ${detalles["centros comerciales"] ?? ""}"),
                Text("⏰ ${detalles["horarios"] ?? ""}"),
                Text("💲 ${detalles["TARIFAS UNICAS"] ?? ""}"),
                Text("💲 ${detalles["TARIFAS PROMOCIONALES"] ?? ""}"),
                Text("💲 ${detalles["TARIFAS ESPECIALES"] ?? ""}"),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
