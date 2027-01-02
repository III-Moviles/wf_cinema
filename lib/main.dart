import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:video_player/video_player.dart';

import 'firebase_options.dart';

import 'services/usuario_service.dart';
import 'services/datos_iniciales.dart';
import 'services/pelicula_service.dart';
import 'services/carga_videos_service.dart';

// ==========================================
// INICIALIZACIÓN DE FIREBASE
// ==========================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    FirebaseDatabase.instance.databaseURL =
        'https://wf-cinema-default-rtdb.firebaseio.com/';

    runApp(const WFCinema());
  } catch (error) {
    runApp(FirebaseErrorApp(error: error.toString()));
  }
}

// ==========================================
// COLORES
// ==========================================

const Color azulOscuro = Color(0xFF071B33);
const Color azul = Color(0xFF0878D1);
const Color verde = Color(0xFF00C9A7);
const Color textoSecundario = Color(0xFFA9C7DD);

// ==========================================
// APLICACIÓN PRINCIPAL
// ==========================================

class WFCinema extends StatelessWidget {
  const WFCinema({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WF Cinema',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: azulOscuro,
        colorScheme: ColorScheme.fromSeed(
          seedColor: verde,
          brightness: Brightness.dark,
        ),
      ),
      home: const Bienvenida(),
    );
  }
}

// ==========================================
// ERROR DE FIREBASE
// ==========================================

class FirebaseErrorApp extends StatelessWidget {
  final String error;

  const FirebaseErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: azulOscuro,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_off, color: Colors.red, size: 75),
                const SizedBox(height: 20),
                const Text(
                  'Error al conectar con Firebase',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: textoSecundario, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// PANTALLA 1: BIENVENIDA
// ==========================================

class Bienvenida extends StatelessWidget {
  const Bienvenida({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: azulOscuro,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.movie_creation, size: 110, color: verde),
            const SizedBox(height: 20),
            const Text(
              'WF CINEMA',
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 15),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 35),
              child: Text(
                'Tu cine, en un solo lugar. '
                'Disfruta de tus películas favoritas.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, color: textoSecundario),
              ),
            ),
            const SizedBox(height: 45),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Login()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: azul,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 55,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'COMENZAR',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// PANTALLA 2: INICIO DE SESIÓN
// ==========================================

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController correoController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final UsuarioService usuarioService = UsuarioService();

  bool ocultarPassword = true;
  bool cargando = false;

  @override
  void dispose() {
    correoController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> iniciarSesion() async {
    final String correo = correoController.text.trim();
    final String password = passwordController.text;

    if (correo.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa todos los campos'),
          backgroundColor: azul,
        ),
      );
      return;
    }

    setState(() {
      cargando = true;
    });

    try {
      final credencial = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: correo,
        password: password,
      );

      final usuario = credencial.user;

      if (usuario == null) {
        throw Exception('No se pudo obtener el usuario autenticado');
      }

      // Renovar el token para recibir las Custom Claims más recientes.
      // En la cuenta administradora debe aparecer: admin: true.
      final tokenResult = await usuario.getIdTokenResult(true);
      debugPrint('Custom Claims del usuario: ${tokenResult.claims}');

      final usuarioExistente = await usuarioService.obtenerUsuario(usuario.uid);

      if (usuarioExistente == null) {
        await usuarioService.guardarUsuario(usuario);
      } else {
        await usuarioService.actualizarUltimoAcceso(usuario.uid);
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Catalogo()),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;

      String mensaje;

      switch (error.code) {
        case 'invalid-email':
          mensaje = 'El correo electrónico no es válido';
          break;

        case 'user-not-found':
        case 'invalid-credential':
        case 'wrong-password':
          mensaje = 'Correo o contraseña incorrectos';
          break;

        case 'user-disabled':
          mensaje = 'Esta cuenta está deshabilitada';
          break;

        case 'too-many-requests':
          mensaje = 'Demasiados intentos. Inténtalo más tarde';
          break;

        case 'network-request-failed':
          mensaje = 'Comprueba tu conexión a Internet';
          break;

        default:
          mensaje =
              'No se pudo iniciar sesión: '
              '${error.message ?? error.code}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar o consultar los datos: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          cargando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: azulOscuro,
      appBar: AppBar(
        backgroundColor: azulOscuro,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: verde),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Iniciar sesión',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.account_circle, size: 95, color: verde),
              const SizedBox(height: 20),
              const Text(
                '¡Bienvenido!',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Ingresa tus datos para continuar',
                style: TextStyle(fontSize: 16, color: textoSecundario),
              ),
              const SizedBox(height: 35),
              TextField(
                controller: correoController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: const Icon(Icons.email, color: verde),
                  filled: true,
                  fillColor: const Color(0xFF102B49),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: passwordController,
                obscureText: ocultarPassword,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: const Icon(Icons.lock, color: verde),
                  suffixIcon: IconButton(
                    icon: Icon(
                      ocultarPassword ? Icons.visibility_off : Icons.visibility,
                      color: verde,
                    ),
                    onPressed: () {
                      setState(() {
                        ocultarPassword = !ocultarPassword;
                      });
                    },
                  ),
                  filled: true,
                  fillColor: const Color(0xFF102B49),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 35),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: cargando ? null : iniciarSesion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: azul,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: cargando
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'INICIAR SESIÓN',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),

              TextButton(
                onPressed: cargando
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Registro(),
                          ),
                        );
                      },
                child: const Text(
                  '¿No tienes cuenta? Regístrate',
                  style: TextStyle(
                    color: Colors.lightBlueAccent,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Disfruta del mejor entretenimiento',
                style: TextStyle(color: textoSecundario, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// PANTALLA: REGISTRO DE USUARIOS
// ==========================================

class Registro extends StatefulWidget {
  const Registro({super.key});

  @override
  State<Registro> createState() => _RegistroState();
}

class _RegistroState extends State<Registro> {
  final TextEditingController correoController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmarPasswordController =
      TextEditingController();

  final UsuarioService usuarioService = UsuarioService();

  bool ocultarPassword = true;
  bool ocultarConfirmacion = true;
  bool cargando = false;

  @override
  void dispose() {
    correoController.dispose();
    passwordController.dispose();
    confirmarPasswordController.dispose();
    super.dispose();
  }

  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> registrarUsuario() async {
    final correo = correoController.text.trim();
    final password = passwordController.text;
    final confirmarPassword = confirmarPasswordController.text;

    if (correo.isEmpty || password.isEmpty || confirmarPassword.isEmpty) {
      mostrarMensaje('Completa todos los campos.');
      return;
    }

    if (password.length < 6) {
      mostrarMensaje('La contraseña debe tener al menos 6 caracteres.');
      return;
    }

    if (password != confirmarPassword) {
      mostrarMensaje('Las contraseñas no coinciden.');
      return;
    }

    setState(() {
      cargando = true;
    });

    try {
      final credencial = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: correo, password: password);

      final usuario = credencial.user;

      if (usuario == null) {
        throw Exception('No se pudo crear la cuenta.');
      }

      // Guardar los datos del usuario en Realtime Database.
      await usuarioService.guardarUsuario(usuario);

      if (!mounted) return;

      mostrarMensaje('¡Cuenta creada correctamente!');

      // Firebase inicia sesión automáticamente después del registro.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Catalogo()),
      );
    } on FirebaseAuthException catch (error) {
      String mensaje;

      switch (error.code) {
        case 'email-already-in-use':
          mensaje = 'Este correo ya está registrado.';
          break;
        case 'invalid-email':
          mensaje = 'El correo electrónico no es válido.';
          break;
        case 'weak-password':
          mensaje = 'La contraseña es demasiado débil.';
          break;
        case 'operation-not-allowed':
          mensaje = 'El registro por correo no está habilitado en Firebase.';
          break;
        case 'network-request-failed':
          mensaje = 'Error de conexión. Comprueba tu internet.';
          break;
        case 'too-many-requests':
          mensaje = 'Demasiados intentos. Inténtalo más tarde.';
          break;
        default:
          mensaje = 'No se pudo registrar: ${error.message}';
      }

      if (mounted) {
        mostrarMensaje(mensaje);
      }
    } catch (error) {
      if (mounted) {
        mostrarMensaje('Error al guardar el usuario: $error');
      }
    } finally {
      if (mounted) {
        setState(() {
          cargando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: azulOscuro,
      appBar: AppBar(
        backgroundColor: azulOscuro,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Crear cuenta'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.person_add_alt_1,
                  size: 85,
                  color: Colors.lightBlueAccent,
                ),

                const SizedBox(height: 20),

                const Text(
                  'Únete a WF Cinema',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Crea tu cuenta para disfrutar del catálogo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textoSecundario, fontSize: 14),
                ),

                const SizedBox(height: 30),

                TextField(
                  controller: correoController,
                  keyboardType: TextInputType.emailAddress,
                  enabled: !cargando,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Correo electrónico',
                    labelStyle: const TextStyle(color: textoSecundario),
                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      color: Colors.lightBlueAccent,
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                TextField(
                  controller: passwordController,
                  obscureText: ocultarPassword,
                  enabled: !cargando,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    labelStyle: const TextStyle(color: textoSecundario),
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: Colors.lightBlueAccent,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          ocultarPassword = !ocultarPassword;
                        });
                      },
                      icon: Icon(
                        ocultarPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.white70,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                TextField(
                  controller: confirmarPasswordController,
                  obscureText: ocultarConfirmacion,
                  enabled: !cargando,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Confirmar contraseña',
                    labelStyle: const TextStyle(color: textoSecundario),
                    prefixIcon: const Icon(
                      Icons.lock_reset,
                      color: Colors.lightBlueAccent,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          ocultarConfirmacion = !ocultarConfirmacion;
                        });
                      },
                      icon: Icon(
                        ocultarConfirmacion
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.white70,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: cargando ? null : registrarUsuario,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: cargando
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'CREAR CUENTA',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 15),

                TextButton(
                  onPressed: cargando
                      ? null
                      : () {
                          Navigator.pop(context);
                        },
                  child: const Text(
                    '¿Ya tienes cuenta? Inicia sesión',
                    style: TextStyle(color: Colors.lightBlueAccent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// PANTALLA 3: CATÁLOGO
// ==========================================

class Catalogo extends StatefulWidget {
  const Catalogo({super.key});

  @override
  State<Catalogo> createState() => _CatalogoState();
}

class _CatalogoState extends State<Catalogo> {
  final TextEditingController buscarController = TextEditingController();
  final PeliculaService peliculaService = PeliculaService();

  String busqueda = '';
  String generoSeleccionado = 'Todas';
  bool esAdministrador = false;

  @override
  void initState() {
    super.initState();
    verificarAdministrador();
    cargarPeliculasIniciales();
  }

  Future<void> verificarAdministrador() async {
    try {
      final usuario = FirebaseAuth.instance.currentUser;

      if (usuario == null) return;

      final tokenResult = await usuario.getIdTokenResult(true);
      final claims = tokenResult.claims;

      if (!mounted) return;

      setState(() {
        esAdministrador = claims?['admin'] == true;
      });

      debugPrint('¿Es administrador?: $esAdministrador');
    } catch (e) {
      debugPrint('Error verificando administrador: $e');
    }
  }

  Future<void> cargarPeliculasIniciales() async {
    try {
      await DatosIniciales().cargarPeliculas();
      debugPrint('Películas cargadas correctamente');
    } catch (e) {
      debugPrint('Error al cargar películas: $e');
    }
  }

  String obtenerImagenRespaldo(String titulo) {
    switch (titulo) {
      case 'Spider-Man: Into the Spider-Verse':
        return 'https://image.tmdb.org/t/p/w500/qQ87fVgIsyCpEKdBI6RFWbBZxTJ.jpg';

      case 'Rápidos y Furiosos':
        return 'https://image.tmdb.org/t/p/w500/1E5baAaEse26fej7uHcjOgEE2t2.jpg';

      case 'Avengers: Doomsday':
        return 'https://image.tmdb.org/t/p/w500/jzPwsojjFStf5lR5Nm07w2hH56G.jpg';

      default:
        return '';
    }
  }

  Future<void> cerrarSesion() async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Bienvenida()),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cerrar sesión: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    buscarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WF CINEMA'),
        backgroundColor: azulOscuro,
        foregroundColor: Colors.white,
        actions: [
          if (esAdministrador)
            IconButton(
              icon: const Icon(Icons.cloud_upload, color: verde),
              tooltip: 'Administrar videos',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CargaVideosAdmin(),
                  ),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.logout, color: verde),
            tooltip: 'Cerrar sesión',
            onPressed: cerrarSesion,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Catálogo de películas',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Selecciona tu película favorita',
              style: TextStyle(color: textoSecundario),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: buscarController,
              onChanged: (valor) {
                setState(() {
                  busqueda = valor;
                });
              },
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar película...',
                hintStyle: const TextStyle(color: textoSecundario),
                prefixIcon: const Icon(Icons.search, color: verde),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close, color: textoSecundario),
                  onPressed: () {
                    buscarController.clear();
                    setState(() {
                      busqueda = '';
                    });
                  },
                ),
                filled: true,
                fillColor: const Color(0xFF102B49),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Categorías',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: peliculaService.escucharPeliculas(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error al consultar las películas:\n'
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(color: verde),
                    );
                  }

                  final peliculas = snapshot.data ?? [];

                  if (peliculas.isEmpty) {
                    return const Center(
                      child: Text(
                        'Todavía no hay películas registradas',
                        style: TextStyle(color: textoSecundario, fontSize: 17),
                      ),
                    );
                  }

                  final categorias =
                      peliculas
                          .map(
                            (pelicula) =>
                                pelicula['categoria']?.toString() ?? '',
                          )
                          .where((categoria) => categoria.isNotEmpty)
                          .toSet()
                          .toList()
                        ..sort();

                  final filtros = ['Todas', ...categorias];

                  final peliculasFiltradas = peliculas.where((pelicula) {
                    final titulo = pelicula['titulo']?.toString() ?? '';
                    final categoria = pelicula['categoria']?.toString() ?? '';

                    final coincideTitulo = titulo.toLowerCase().contains(
                      busqueda.toLowerCase(),
                    );

                    final coincideGenero =
                        generoSeleccionado == 'Todas' ||
                        categoria == generoSeleccionado;

                    return coincideTitulo && coincideGenero;
                  }).toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: filtros.map((genero) {
                          final seleccionado = generoSeleccionado == genero;

                          return ChoiceChip(
                            label: Text(genero),
                            selected: seleccionado,
                            selectedColor: verde,
                            backgroundColor: const Color(0xFF102B49),
                            labelStyle: TextStyle(
                              color: seleccionado ? azulOscuro : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (valor) {
                              setState(() {
                                generoSeleccionado = genero;
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 15),
                      Expanded(
                        child: peliculasFiltradas.isEmpty
                            ? const Center(
                                child: Text(
                                  'No se encontraron películas',
                                  style: TextStyle(
                                    color: textoSecundario,
                                    fontSize: 17,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: peliculasFiltradas.length,
                                itemBuilder: (context, index) {
                                  final pelicula = peliculasFiltradas[index];

                                  final titulo =
                                      pelicula['titulo']?.toString() ??
                                      'Sin título';

                                  final genero =
                                      pelicula['categoria']?.toString() ??
                                      'Sin categoría';

                                  final imagenFirebase =
                                      pelicula['imagenUrl']?.toString() ?? '';

                                  final imagen = imagenFirebase.isNotEmpty
                                      ? imagenFirebase
                                      : obtenerImagenRespaldo(titulo);

                                  final sinopsis =
                                      pelicula['sinopsis']?.toString() ??
                                      'Sin sinopsis disponible.';

                                  final anio =
                                      pelicula['anio']?.toString() ??
                                      'No disponible';

                                  return Card(
                                    color: const Color(0xFF102B49),
                                    margin: const EdgeInsets.only(bottom: 18),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.all(12),
                                      leading: SizedBox(
                                        width: 75,
                                        height: 112,
                                        child: imagen.isEmpty
                                            ? const ColoredBox(
                                                color: azulOscuro,
                                                child: Icon(
                                                  Icons.movie,
                                                  size: 40,
                                                  color: verde,
                                                ),
                                              )
                                            : Image.network(
                                                imagen,
                                                fit: BoxFit.contain,
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) {
                                                      return const ColoredBox(
                                                        color: azulOscuro,
                                                        child: Icon(
                                                          Icons.broken_image,
                                                          size: 40,
                                                          color: verde,
                                                        ),
                                                      );
                                                    },
                                              ),
                                      ),
                                      title: Text(
                                        titulo,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '$genero • $anio',
                                        style: const TextStyle(
                                          color: textoSecundario,
                                        ),
                                      ),
                                      trailing: const Icon(
                                        Icons.play_circle_fill,
                                        color: verde,
                                        size: 35,
                                      ),
                                      onTap: () {
                                        debugPrint(
                                          'Abriendo película: $titulo',
                                        );

                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => Reproductor(
                                              titulo: titulo,
                                              genero: genero,
                                              imagen: imagen,
                                              sinopsis: sinopsis,
                                              anio: anio,
                                              videoUrl:
                                                  pelicula['videoUrl']
                                                      ?.toString() ??
                                                  '',
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// PANTALLA 4: REPRODUCTOR HTML5 INTEGRADO
// ==========================================

class Reproductor extends StatefulWidget {
  final String titulo;
  final String genero;
  final String imagen;
  final String sinopsis;
  final String anio;
  final String videoUrl;

  const Reproductor({
    super.key,
    required this.titulo,
    required this.genero,
    required this.imagen,
    required this.sinopsis,
    required this.anio,
    required this.videoUrl,
  });

  @override
  State<Reproductor> createState() => _ReproductorState();
}

class _ReproductorState extends State<Reproductor> {
  VideoPlayerController? _controller;

  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    inicializarVideo();
  }

  // Respaldo temporal mientras Firebase Storage
  // todavía no está habilitado.
  String? obtenerVideoLocal(String titulo) {
    final nombre = titulo.toLowerCase();

    if (nombre.contains('spider-man') || nombre.contains('spiderman')) {
      return 'assets/videos/spiderman.mp4';
    }

    if (nombre.contains('rapidos') ||
        nombre.contains('rápidos') ||
        nombre.contains('furiosos')) {
      return 'assets/videos/rfx.mp4';
    }

    if (nombre.contains('avengers') || nombre.contains('doomsday')) {
      return 'assets/videos/doomsday.mp4';
    }

    return null;
  }

  Future<void> inicializarVideo() async {
    try {
      late VideoPlayerController nuevoController;

      if (widget.videoUrl.trim().isNotEmpty) {
        // Reproducción desde Firebase Storage.
        nuevoController = VideoPlayerController.networkUrl(
          Uri.parse(widget.videoUrl),
        );
      } else {
        // Respaldo temporal desde los assets locales.
        final rutaLocal = obtenerVideoLocal(widget.titulo);

        if (rutaLocal == null) {
          throw Exception('Esta película todavía no tiene un video asignado.');
        }

        nuevoController = VideoPlayerController.asset(rutaLocal);
      }

      _controller = nuevoController;

      await nuevoController.initialize();

      if (!mounted) return;

      setState(() {
        _cargando = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargando = false;
        _error = 'No se pudo cargar el video: $e';
      });
    }
  }

  Future<void> alternarReproduccion() async {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }

    if (mounted) setState(() {});
  }

  Future<void> cambiarVolumen(double valor) async {
    await _controller?.setVolume(valor);
  }

  String formatearDuracion(Duration duracion) {
    final minutos = duracion.inMinutes;
    final segundos = duracion.inSeconds.remainder(60);

    return '$minutos:${segundos.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      backgroundColor: azulOscuro,
      appBar: AppBar(
        title: const Text('Reproductor de película'),
        backgroundColor: azulOscuro,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.imagen.isNotEmpty)
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        widget.imagen,
                        height: 220,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),

                const SizedBox(height: 22),

                Text(
                  widget.titulo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  widget.genero,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, color: textoSecundario),
                ),

                const SizedBox(height: 10),

                Text(
                  'Año de estreno: ${widget.anio}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: verde,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'SINOPSIS',
                  style: TextStyle(
                    color: verde,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  widget.sinopsis,
                  textAlign: TextAlign.justify,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: textoSecundario,
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'REPRODUCIR PELÍCULA',
                  style: TextStyle(
                    color: verde,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                if (_cargando)
                  const AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ColoredBox(
                      color: Colors.black,
                      child: Center(
                        child: CircularProgressIndicator(color: verde),
                      ),
                    ),
                  )
                else if (_error != null)
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFF102B49),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 15,
                      ),
                    ),
                  )
                else if (controller != null && controller.value.isInitialized)
                  Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: AspectRatio(
                          aspectRatio: controller.value.aspectRatio,
                          child: VideoPlayer(controller),
                        ),
                      ),

                      const SizedBox(height: 12),

                      VideoProgressIndicator(
                        controller,
                        allowScrubbing: true,
                        colors: const VideoProgressColors(
                          playedColor: verde,
                          bufferedColor: textoSecundario,
                          backgroundColor: Colors.white24,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          IconButton(
                            onPressed: alternarReproduccion,
                            icon: Icon(
                              controller.value.isPlaying
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_fill,
                              color: verde,
                              size: 42,
                            ),
                          ),

                          Text(
                            formatearDuracion(controller.value.position),
                            style: const TextStyle(color: Colors.white),
                          ),

                          const Spacer(),

                          const Icon(Icons.volume_down, color: textoSecundario),

                          Expanded(
                            child: Slider(
                              value: controller.value.volume,
                              min: 0,
                              max: 1,
                              activeColor: verde,
                              onChanged: cambiarVolumen,
                            ),
                          ),

                          Text(
                            formatearDuracion(controller.value.duration),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),

                const SizedBox(height: 30),

                Center(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('VOLVER AL CATÁLOGO'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: azul,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 15,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// PANTALLA 5: ADMINISTRACIÓN DE VIDEOS
// ==========================================

class CargaVideosAdmin extends StatefulWidget {
  const CargaVideosAdmin({super.key});

  @override
  State<CargaVideosAdmin> createState() => _CargaVideosAdminState();
}

class _CargaVideosAdminState extends State<CargaVideosAdmin> {
  final CargaVideosService _cargaVideosService = CargaVideosService();

  bool _verificandoPermisos = true;
  bool _esAdministrador = false;
  bool _cargando = false;

  String _mensaje = '';
  List<String> _resultados = [];

  @override
  void initState() {
    super.initState();
    _verificarPermisos();
  }

  // Verificar nuevamente los permisos al entrar a esta pantalla.
  Future<void> _verificarPermisos() async {
    try {
      final usuario = FirebaseAuth.instance.currentUser;

      if (usuario == null) {
        throw Exception('No hay un usuario autenticado.');
      }

      final tokenResult = await usuario.getIdTokenResult(true);
      final claims = tokenResult.claims;

      if (!mounted) return;

      setState(() {
        _esAdministrador = claims?['admin'] == true;
        _verificandoPermisos = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _esAdministrador = false;
        _verificandoPermisos = false;
        _mensaje = 'No se pudieron verificar los permisos: $e';
      });
    }
  }

  // Solicitar confirmación antes de iniciar cualquier transferencia.
  Future<void> _cargarVideos() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirmar carga de videos'),
          content: const Text(
            'Se intentarán cargar los tres videos a Firebase Storage. '
            'Los que ya tengan una URL registrada en Realtime Database '
            'se omitirán. Esta operación utilizará datos de tu proyecto '
            'Firebase. ¿Deseas continuar?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Continuar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    setState(() {
      _cargando = true;
      _mensaje = 'Procesando los videos...';
      _resultados = [];
    });

    try {
      final resultados = await _cargaVideosService.cargarVideosIniciales();

      if (!mounted) return;

      setState(() {
        _resultados = resultados;
        _mensaje = 'Proceso finalizado.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _mensaje = 'Ocurrió un error durante la carga: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  Widget _construirVideo(String titulo, String archivo) {
    return Card(
      color: const Color(0xFF102B49),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.movie, color: verde),
        title: Text(titulo, style: const TextStyle(color: Colors.white)),
        subtitle: Text(archivo, style: const TextStyle(color: textoSecundario)),
        trailing: const Icon(Icons.video_file, color: verde),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_verificandoPermisos) {
      return Scaffold(
        backgroundColor: azulOscuro,
        appBar: AppBar(
          title: const Text('Administración de videos'),
          backgroundColor: azulOscuro,
        ),
        body: const Center(child: CircularProgressIndicator(color: verde)),
      );
    }

    if (!_esAdministrador) {
      return Scaffold(
        backgroundColor: azulOscuro,
        appBar: AppBar(
          title: const Text('Acceso restringido'),
          backgroundColor: azulOscuro,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock, color: Colors.redAccent, size: 65),
                const SizedBox(height: 16),
                const Text(
                  'No tienes permisos de administrador.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                if (_mensaje.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    _mensaje,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: textoSecundario),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: azulOscuro,
      appBar: AppBar(
        title: const Text('Administración de videos'),
        backgroundColor: azulOscuro,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.cloud_upload, size: 75, color: verde),
                const SizedBox(height: 18),
                const Text(
                  'Firebase Storage',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Carga los videos de WF Cinema desde los archivos '
                  'locales hacia Firebase Storage.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textoSecundario),
                ),
                const SizedBox(height: 28),
                _construirVideo('Spider-Man', 'spiderman.mp4'),
                _construirVideo('Rápidos y Furiosos', 'rfx.mp4'),
                _construirVideo('Avengers: Doomsday', 'doomsday.mp4'),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: _cargando ? null : _cargarVideos,
                  icon: const Icon(Icons.cloud_upload),
                  label: Text(_cargando ? 'PROCESANDO...' : 'CARGAR VIDEOS'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: verde,
                    foregroundColor: azulOscuro,
                    padding: const EdgeInsets.symmetric(vertical: 17),
                  ),
                ),
                if (_cargando) ...[
                  const SizedBox(height: 20),
                  const LinearProgressIndicator(color: verde),
                ],
                if (_mensaje.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    _mensaje,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
                if (_resultados.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'Resultados:',
                    style: TextStyle(color: verde, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ..._resultados.map(
                    (resultado) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SelectableText(
                        resultado,
                        style: const TextStyle(color: textoSecundario),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
