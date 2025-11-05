# ⚡ Guía Rápida - Nueva Base de Datos Supabase

## 🎯 ¿Qué se cambió?

Se actualizó la conexión de la base de datos de Supabase a:
- **Nueva URL**: `https://hfzbqgzrgmrfvvmlgxfh.supabase.co`
- **Nuevo API Key**: Configurado automáticamente

## 📋 Pasos Rápidos para Configurar

### 1️⃣ Accede a Supabase
Ve a: [https://supabase.com/dashboard](https://supabase.com/dashboard)

### 2️⃣ Abre el SQL Editor
En tu proyecto, ve a **SQL Editor** → **New Query**

### 3️⃣ Ejecuta el Script
1. Abre el archivo `supabase_setup.sql`
2. Copia todo el contenido
3. Pégalo en el SQL Editor
4. Haz clic en **RUN**

### 4️⃣ Verifica las Tablas
Ve a **Table Editor** y verifica que existan:
- ✅ `words`
- ✅ `game_users`
- ✅ `game_sessions`
- ✅ `discovered_words_log`

### 5️⃣ Ejecuta la App
```bash
flutter run
```

## 🎮 ¿Qué hace la app ahora?

### Con Internet 🌐
- Descarga palabras desde tu base de datos Supabase
- Guarda rankings en la nube
- Sincroniza datos entre dispositivos

### Sin Internet 📵
- Usa 1000+ palabras locales
- Guarda datos localmente
- Sincroniza cuando recupere conexión

## 📚 Documentación Completa

- **`SUPABASE_SETUP.md`** - Guía detallada de configuración
- **`CAMBIOS_REALIZADOS.md`** - Lista completa de cambios
- **`supabase_setup.sql`** - Script de base de datos

## 🆘 Ayuda Rápida

### ❓ La app no carga palabras
→ Verifica que ejecutaste el script SQL

### ❓ No se guarda el ranking
→ Revisa que las tablas existan en Supabase

### ❓ Error de conexión
→ La app funciona offline automáticamente

## ✅ Checklist

- [x] Código actualizado con nuevas credenciales
- [x] Script SQL creado
- [x] Documentación completa
- [ ] **TU TAREA**: Ejecutar script en Supabase
- [ ] **TU TAREA**: Probar la aplicación

---

**¿Todo listo?** ¡Ejecuta la app y a jugar! 🎉
