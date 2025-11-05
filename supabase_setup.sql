-- ============================================
-- SCRIPT DE CONFIGURACIÓN DE BASE DE DATOS
-- Para: Practica-014 - Generador de Crucigramas
-- ============================================

-- TABLA 1: words
-- Almacena las palabras que se utilizarán en los crucigramas
-- ============================================
CREATE TABLE IF NOT EXISTS words (
  id SERIAL PRIMARY KEY,
  word TEXT UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Insertar palabras iniciales (puedes agregar más)
INSERT INTO words (word) VALUES
('darkrippers'),
('kirito'),
('eromechi'),
('pablini'),
('secuaz'),
('nino'),
('celismor'),
('wesuangelito'),
('azuna'),
('carlos'),
('minecraft'),
('flutter'),
('programacion'),
('desarrollo'),
('aplicacion')
ON CONFLICT (word) DO NOTHING;

-- ============================================
-- TABLA 2: game_users
-- Almacena información de los jugadores
-- ============================================
CREATE TABLE IF NOT EXISTS game_users (
  id SERIAL PRIMARY KEY,
  username TEXT UNIQUE NOT NULL,
  best_score INTEGER DEFAULT 0,
  games_completed INTEGER DEFAULT 0,
  last_played TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- TABLA 3: game_sessions
-- Almacena cada sesión de juego completada
-- ============================================
CREATE TABLE IF NOT EXISTS game_sessions (
  id SERIAL PRIMARY KEY,
  user_id INTEGER REFERENCES game_users(id) ON DELETE CASCADE,
  words_found INTEGER DEFAULT 0,
  score INTEGER DEFAULT 0,
  completed_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- TABLA 4: discovered_words_log
-- Registra cada palabra descubierta en una sesión
-- ============================================
CREATE TABLE IF NOT EXISTS discovered_words_log (
  id SERIAL PRIMARY KEY,
  session_id INTEGER REFERENCES game_sessions(id) ON DELETE CASCADE,
  word TEXT NOT NULL,
  discovered_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- ÍNDICES PARA OPTIMIZAR CONSULTAS
-- ============================================
CREATE INDEX IF NOT EXISTS idx_game_sessions_user_id ON game_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_discovered_words_session_id ON discovered_words_log(session_id);
CREATE INDEX IF NOT EXISTS idx_game_users_best_score ON game_users(best_score);

-- ============================================
-- POLÍTICAS DE SEGURIDAD (Row Level Security)
-- ============================================

-- Habilitar RLS en todas las tablas
ALTER TABLE words ENABLE ROW LEVEL SECURITY;
ALTER TABLE game_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE game_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE discovered_words_log ENABLE ROW LEVEL SECURITY;

-- Política para words: Lectura pública, escritura solo autenticados
CREATE POLICY "Allow public read access on words"
ON words FOR SELECT
TO public
USING (true);

CREATE POLICY "Allow authenticated insert on words"
ON words FOR INSERT
TO authenticated
WITH CHECK (true);

-- Política para game_users: Lectura pública, escritura/actualización pública
CREATE POLICY "Allow public read access on game_users"
ON game_users FOR SELECT
TO public
USING (true);

CREATE POLICY "Allow public insert on game_users"
ON game_users FOR INSERT
TO public
WITH CHECK (true);

CREATE POLICY "Allow public update on game_users"
ON game_users FOR UPDATE
TO public
USING (true);

-- Política para game_sessions: Lectura pública, inserción pública
CREATE POLICY "Allow public read access on game_sessions"
ON game_sessions FOR SELECT
TO public
USING (true);

CREATE POLICY "Allow public insert on game_sessions"
ON game_sessions FOR INSERT
TO public
WITH CHECK (true);

-- Política para discovered_words_log: Lectura pública, inserción pública
CREATE POLICY "Allow public read access on discovered_words_log"
ON discovered_words_log FOR SELECT
TO public
USING (true);

CREATE POLICY "Allow public insert on discovered_words_log"
ON discovered_words_log FOR INSERT
TO public
WITH CHECK (true);

-- ============================================
-- VISTAS ÚTILES PARA CONSULTAS
-- ============================================

-- Vista del ranking global de jugadores
CREATE OR REPLACE VIEW ranking_global AS
SELECT 
  username,
  best_score,
  games_completed,
  last_played,
  RANK() OVER (ORDER BY best_score ASC) as rank
FROM game_users
WHERE best_score > 0
ORDER BY best_score ASC;

-- Vista de estadísticas de sesiones por usuario
CREATE OR REPLACE VIEW user_session_stats AS
SELECT 
  u.username,
  COUNT(s.id) as total_sessions,
  AVG(s.score) as avg_score,
  MAX(s.score) as max_score,
  SUM(s.words_found) as total_words_found
FROM game_users u
LEFT JOIN game_sessions s ON u.id = s.user_id
GROUP BY u.id, u.username;

-- ============================================
-- COMENTARIOS Y DOCUMENTACIÓN
-- ============================================

COMMENT ON TABLE words IS 'Almacena las palabras disponibles para generar crucigramas';
COMMENT ON TABLE game_users IS 'Información de los jugadores registrados';
COMMENT ON TABLE game_sessions IS 'Registro de cada partida completada';
COMMENT ON TABLE discovered_words_log IS 'Log de palabras encontradas en cada partida';

COMMENT ON COLUMN game_users.best_score IS 'Mejor tiempo en segundos (menor es mejor)';
COMMENT ON COLUMN game_users.games_completed IS 'Cantidad de juegos completados';
COMMENT ON COLUMN game_sessions.score IS 'Tiempo en segundos para completar el juego';

-- ============================================
-- FIN DEL SCRIPT
-- ============================================
