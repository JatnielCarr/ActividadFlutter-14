# Configuración de Supabase para Practica-014

## 📊 Base de Datos Actualizada

La aplicación ahora está conectada a la nueva base de datos de Supabase:

- **URL**: `https://hfzbqgzrgmrfvvmlgxfh.supabase.co`
- **API Key**: Ya configurada en el código

## 🚀 Pasos para Configurar la Base de Datos

### 1. Acceder al Dashboard de Supabase

Ve a [https://supabase.com](https://supabase.com) e inicia sesión en tu proyecto.

### 2. Ejecutar el Script SQL

1. En el dashboard de Supabase, ve a **SQL Editor**
2. Crea una nueva consulta
3. Copia y pega el contenido del archivo `supabase_setup.sql`
4. Haz clic en **RUN** para ejecutar el script

Esto creará automáticamente:
- ✅ Tabla `words` - Para almacenar palabras del crucigrama
- ✅ Tabla `game_users` - Para los jugadores
- ✅ Tabla `game_sessions` - Para las partidas completadas
- ✅ Tabla `discovered_words_log` - Para el registro de palabras encontradas
- ✅ Políticas de seguridad (RLS)
- ✅ Vistas útiles para consultas

### 3. Verificar las Tablas

En el panel de **Table Editor**, deberías ver las 4 tablas creadas:

1. **words**
2. **game_users**
3. **game_sessions**
4. **discovered_words_log**

## 📝 Funcionalidades Implementadas

### 1. Palabras del Crucigrama
- La app descarga palabras desde la tabla `words` en Supabase
- Si no hay conexión, usa palabras locales predefinidas
- Puedes agregar más palabras ejecutando:
  ```sql
  INSERT INTO words (word) VALUES ('nuevapalabra');
  ```

### 2. Sistema de Ranking
- Los puntajes se guardan automáticamente en `game_users`
- El ranking se ordena por mejor tiempo (menor es mejor)
- Se puede ver en la pantalla "Puntajes y Estadísticas"

### 3. Registro de Sesiones
- Cada partida completada se guarda en `game_sessions`
- Se registran: usuario, palabras encontradas, puntaje y fecha
- Las palabras encontradas se guardan en `discovered_words_log`

### 4. Sincronización Automática
- La app sincroniza datos con Supabase cuando hay internet
- Funciona offline usando SharedPreferences
- Al recuperar conexión, sincroniza automáticamente

## 🔍 Consultas Útiles

### Ver el Ranking Global
```sql
SELECT * FROM ranking_global;
```

### Ver Estadísticas de un Jugador
```sql
SELECT * FROM user_session_stats WHERE username = 'Player 1';
```

### Ver Palabras Más Encontradas
```sql
SELECT word, COUNT(*) as times_found
FROM discovered_words_log
GROUP BY word
ORDER BY times_found DESC
LIMIT 10;
```

### Ver Últimas Partidas
```sql
SELECT 
  u.username,
  s.score,
  s.words_found,
  s.completed_at
FROM game_sessions s
JOIN game_users u ON s.user_id = u.id
ORDER BY s.completed_at DESC
LIMIT 20;
```

## 📱 Cómo Usar la Aplicación

### Modo Online (Con Internet)
1. La app descarga palabras desde Supabase
2. Guarda puntajes en la base de datos
3. El ranking se sincroniza con otros dispositivos

### Modo Offline (Sin Internet)
1. Usa palabras locales predefinidas (más de 1000)
2. Guarda puntajes localmente
3. Sincroniza cuando recupere conexión

## 🎮 Funciones del Juego

### Ver Ranking
- Presiona el botón **"Ver Ranking"** en la pantalla principal
- Se muestra:
  - Tu perfil y estadísticas
  - Ranking global de todos los jugadores
  - Mejor tiempo de cada jugador

### Gestionar Jugadores
- Presiona el icono de **perfil** para ver jugadores
- Puedes:
  - Cambiar entre jugadores
  - Crear nuevos jugadores
  - Renombrar jugadores
  - Ver estadísticas individuales

## 🛠️ Personalización

### Agregar Más Palabras

#### Opción 1: Desde Supabase Dashboard
```sql
INSERT INTO words (word) VALUES
('palabra1'),
('palabra2'),
('palabra3');
```

#### Opción 2: Desde la Aplicación (próxima feature)
Actualmente puedes modificar la lista `baseWords` en `supabase_service.dart`

### Modificar Políticas de Seguridad

Las políticas actuales permiten acceso público para lectura y escritura. Si deseas más seguridad:

```sql
-- Requerir autenticación para insertar
DROP POLICY "Allow public insert on game_users" ON game_users;

CREATE POLICY "Allow authenticated insert on game_users"
ON game_users FOR INSERT
TO authenticated
WITH CHECK (true);
```

## 🐛 Solución de Problemas

### No se cargan las palabras desde Supabase
1. Verifica que las tablas estén creadas
2. Revisa las políticas de RLS
3. Verifica la conexión a internet
4. La app debería funcionar con palabras locales como fallback

### No se guarda el ranking
1. Verifica las credenciales en `supabase_service.dart`
2. Revisa que la tabla `game_users` exista
3. Verifica las políticas de la tabla

### Error de conexión
- La app funciona offline, los datos se guardarán localmente
- Al recuperar internet, se sincronizará automáticamente

## 📊 Monitoreo

### Ver Logs en Supabase
1. Ve a **Logs** en el dashboard
2. Selecciona **API Logs** para ver peticiones
3. Verifica que las operaciones se ejecuten correctamente

### Ver Datos en Tiempo Real
1. Ve a **Table Editor**
2. Selecciona una tabla
3. Los datos se actualizan automáticamente

## 🔐 Seguridad

- La API Key incluida es la clave **anon** (pública)
- Es segura de usar en aplicaciones cliente
- Las políticas RLS protegen los datos
- No compartas la **service_role** key en el código

## ✅ Verificación Final

Ejecuta estos pasos para verificar que todo funciona:

1. ✅ Ejecuta la app
2. ✅ Completa un crucigrama
3. ✅ Ve al ranking
4. ✅ Verifica que tu puntaje aparezca
5. ✅ Revisa en Supabase Dashboard que los datos se guardaron

---

**¡Listo!** Tu aplicación ahora está conectada a la nueva base de datos de Supabase. 🎉
