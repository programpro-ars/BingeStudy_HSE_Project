/// Spanish translations for Binge Study
library;

const translationsEs = {
  // ============================================================
  // COMMON - Shared across multiple features
  // ============================================================
  'cancel': 'Cancelar',
  'change': 'Cambiar',
  'save': 'Guardar',
  'delete': 'Eliminar',
  'back': 'Atrás',
  'finish': 'Finalizar',
  'error': 'Error: ',
  'error_loading_question': 'Error al cargar la pregunta',
  'choose_avatar': 'Elegir avatar',
  'tap_below': 'Toca abajo',
  'true_option': 'Verdadero',
  'false_option': 'Falso',
  'no_topics_provided': 'No se proporcionaron temas',
  'past': 'PASADO',
  // Loading tips
  'tip_be_precise': 'Consejo: Sé preciso para obtener preguntas relevantes',
  'tip_combine_topics': 'Consejo: Combina temas para conexiones únicas',
  'tip_use_subfields':
      "Consejo: Usa subcampos específicos como 'Química Orgánica'",
  'tip_practice_varied':
      'Consejo: Practica con diferentes dificultades frecuentemente',
  'tip_review_solutions':
      'Consejo: Revisa las soluciones para aprender de tus errores',
  'tip_explain_answers':
      'Consejo: Explícate las respuestas a ti mismo primero',
  'tip_focus_weak': 'Consejo: Enfócate en tus áreas débiles específicamente',

  // ============================================================
  // NAVIGATION - Bottom navigation and routing
  // ============================================================
  'nav_learn': 'Aprender',
  'nav_exams': 'Exámenes',
  'nav_maps': 'Mapas',
  'nav_trophies': 'Trofeos',

  // ============================================================
  // LEARN - Study session and quiz features
  // ============================================================
  'hint': 'Ingresa un tema...',
  'question': 'Pregunta',
  'score': 'Tu Puntuación: ',
  'try_again': 'Menú Principal',
  'Warmup': 'Calentamiento',
  'Beginner': 'Principiante',
  'Intermediate': 'Intermedio',
  'Advanced': 'Avanzado',
  'Adult': 'Intermedio',
  'Expert': 'Experto',
  'swipe': 'Desliza',
  'solution': 'Solución',
  'outstanding': '¡Sobresaliente!',
  'good_job': '¡Buen Trabajo!',
  'keep_practicing': '¡Sigue Practicando!',
  'add_topic': '+ Agregar otro tema',
  'topic_limit': 'Límite de Temas Alcanzado',
  'answer_first': 'Responde primero',
  'correct_answer': 'RESPUESTA CORRECTA',
  'type_answer': 'Escribe tu respuesta...',
  'submit_answer': 'Enviar',
  'model_answer': 'Respuesta Correcta',
  'select_answers': 'Selecciona todas las que apliquen',
  'hold_drag_reorder': 'Mantén y arrastra para ordenar',
  'confirm_selection': 'Confirmar',
  'finish_quiz_title': '¿Finalizar Quiz?',
  'finish_quiz_message':
      '¿Estás seguro de que quieres finalizar? Tu progreso se guardará y verás tus resultados.',
  // From File feature
  'from_file': 'Desde Archivo',
  'from_file_title': 'Importar desde Archivo',
  'from_file_desc':
      'Sube un examen, programa de estudios o material para extraer temas automáticamente',
  'from_file_formats': 'Formatos: PDF, PNG, JPG, WEBP',
  'from_file_select': 'Seleccionar Archivo',
  'from_file_analyzing': 'Analizando tu documento...',
  'from_file_extracting': 'Extrayendo temas con IA',
  'from_file_extracting_text': 'Extrayendo texto del documento...',
  'from_file_processing_chunk': 'Analizando sección {current} de {total}...',
  'from_file_merging_results': 'Combinando resultados...',
  'from_file_success': 'Temas Extraídos',
  'from_file_topics': 'Temas Encontrados',
  'from_file_create_exam': 'Crear Examen y Estudiar',
  'from_file_error': 'Error al analizar el archivo',
  'retry': 'Intentar de Nuevo',
  // Camera feature
  'take_photo': 'Tomar Foto',
  'from_gallery': 'Elegir de la Galería',

  // ============================================================
  // EXAMS - Exam tracking and preparation
  // ============================================================
  'create_exam': 'Crear Examen',
  'add_exam': 'Añadir Examen',
  'exam_singular': 'examen',
  'exam_plural': 'exámenes',
  'edit_exam': 'Editar Examen',
  'exam_name': 'Nombre del Examen',
  'exam_name_hint': 'ej. Parcial de Física',
  'no_date': 'Sin fecha',
  'subtopics': 'Subtemas',
  'subtopics_hint': 'ej. Mecánica Cuántica',
  'max_subtopics': 'Máximo 5 subtemas',
  'preparedness': 'Preparación',
  'no_exams': 'Sin Exámenes Aún',
  'no_exams_desc':
      'Crea tu primer examen para seguir tu progreso de preparación',
  'days_until': 'días para',
  'today': '¡Hoy!',
  'tomorrow': 'Mañana',
  'delete_exam': 'Eliminar Examen',
  'delete_exam_confirm': '¿Estás seguro de que quieres eliminar este examen?',
  // Exam Detail Page
  'questions': 'preguntas',
  // Preparedness tiers
  // Exam form
  'create_exam_desc': 'Agrega un examen para seguir tu preparación',
  'edit_exam_desc': 'Actualiza los detalles de tu examen',
  'error_exam_name_required': 'Por favor ingresa un nombre de examen',
  'error_subtopic_required': 'Por favor agrega al menos un subtema',
  'error_save_exam':
      'Error al guardar el examen. Por favor intenta de nuevo.',
  'error_delete_exam':
      'Error al eliminar el examen. Por favor intenta de nuevo.',

  // ============================================================
  // STATS - Statistics and analytics
  // ============================================================
  'accuracy': 'Precisión',
  'correct_short': 'correctas',
  'wrong_short': 'incorrectas',
  'total_short': 'total',
  'analyzing': 'Analizando...',
  'generating': 'Generando...',
  // XP and Level
  'xp': 'XP',
  'xp_to_level': 'para nivel',
  'sessions': 'Sesiones',
  // Daily Challenges
  'daily_challenges': 'Desafíos Diarios',
  'no_challenges_today': 'Sin desafíos hoy',
  // Challenge titles
  'challenge_warm_up': 'Calentamiento',
  'challenge_quick_win': 'Victoria Rápida',
  'challenge_get_going': 'En Marcha',
  'challenge_keep_rolling': 'Sigue Así',
  'challenge_sharp_mind': 'Mente Aguda',
  'challenge_double_up': 'Doble Esfuerzo',
  'challenge_power_hour': 'Hora Intensa',
  'challenge_ace_it': 'Domínalo',
  'challenge_flawless': 'Impecable',
  // Challenge descriptions
  'challenge_answer_n': 'Responde {n} preguntas',
  'challenge_get_n_right': 'Acierta {n}',
  'challenge_start_session': 'Inicia una sesión',
  'challenge_complete_n_sessions': 'Completa {n} sesiones',
  'challenge_perfect_session': 'Obtén 100% en una sesión',
  // Daily Goal
  'theme_title': 'Elige Tu Tema',
  'theme_subtitle': 'Escoge el estilo que más te guste',
  'theme_dark': 'Oscuro',
  'theme_dark_desc': 'Suave para la vista, perfecto para estudiar de noche',
  'theme_light': 'Claro',
  'theme_light_desc': 'Limpio y brillante para concentrarse de día',
  'theme_auto': 'Auto',
  'theme_auto_desc': 'Se adapta al tema actual de tu dispositivo',
  'theme_mode': 'Tema',
  'goal_title': 'Establece Tu Meta Diaria',
  'goal_casual': 'Casual',
  'goal_casual_desc': 'Repaso ligero diario',
  'goal_regular': 'Regular',
  'goal_regular_desc': 'Práctica diaria constante',
  'goal_serious': 'Serio',
  'goal_serious_desc': 'Estudiante comprometido',
  'goal_intense': 'Intenso',
  'goal_intense_desc': 'Resultados máximos',
  'goal_questions_per_day': '{n} preguntas/día',
  'daily_goal': 'Meta Diaria',
  'questions_short': 'preguntas',
  'goal_reached': '¡Meta alcanzada!',
  'goal_progress_title': 'Progreso Diario',
  // Trend card
  // SRS Health card
  // Stats card

  // ============================================================
  // ACHIEVEMENTS - Trophies and achievements
  // ============================================================
  'achievements': 'Logros',
  // Profile section
  'streak': 'Racha',
  'day_streak': 'día',
  'days_streak': 'días',
  'unlocked': 'desbloqueado',
  'earned': 'Obtenido',
  'locked': 'Bloqueado',
  'progress_complete': 'Completo',
  'achievement_unlocked': '¡Logro Desbloqueado!',
  'completed': 'Completado',
  'progress': 'Progreso',
  'category_mastery': 'Maestría',
  'category_dedication': 'Dedicación',
  'category_consistency': 'Constancia',
  'category_perfection': 'Perfección',
  'category_explorer': 'Explorador',
  // Mastery achievements
  'ach_first_spark': 'Primera Chispa',
  'ach_correct_5_desc': 'Responde 5 preguntas correctamente',
  'ach_rising_star': 'Estrella en Ascenso',
  'ach_correct_25_desc': 'Responde 25 preguntas correctamente',
  'ach_centurion': 'Centurión',
  'ach_correct_100_desc': 'Responde 100 preguntas correctamente',
  'ach_sage': 'Sabio',
  'ach_correct_500_desc': 'Responde 500 preguntas correctamente',
  'ach_enlightened': 'Iluminado',
  'ach_correct_2000_desc': 'Responde 2000 preguntas correctamente',
  // Dedication achievements
  'ach_first_step': 'Primer Paso',
  'ach_sessions_1_desc': 'Completa tu primera sesión',
  'ach_committed': 'Comprometido',
  'ach_sessions_10_desc': 'Completa 10 sesiones de estudio',
  'ach_devoted': 'Devoto',
  'ach_sessions_50_desc': 'Completa 50 sesiones de estudio',
  'ach_scholar': 'Erudito',
  'ach_sessions_200_desc': 'Completa 200 sesiones de estudio',
  'ach_grandmaster': 'Gran Maestro',
  'ach_sessions_1000_desc': 'Completa 1000 sesiones de estudio',
  // Consistency achievements
  'ach_double_down': 'Doble Esfuerzo',
  'ach_streak_2_desc': 'Mantén una racha de 2 días',
  'ach_week_warrior': 'Guerrero Semanal',
  'ach_streak_7_desc': 'Mantén una racha de 7 días',
  'ach_monthly_master': 'Maestro Mensual',
  'ach_streak_30_desc': 'Mantén una racha de 30 días',
  'ach_unstoppable': 'Imparable',
  'ach_streak_100_desc': 'Mantén una racha de 100 días',
  'ach_eternal_flame': 'Llama Eterna',
  'ach_streak_365_desc': 'Mantén una racha de 365 días',
  // Perfection achievements
  'ach_flawless': 'Impecable',
  'ach_perfect_1_desc': 'Completa 1 sesión perfecta',
  'ach_precision': 'Precisión',
  'ach_perfect_5_desc': 'Completa 5 sesiones perfectas',
  'ach_perfectionist': 'Perfeccionista',
  'ach_perfect_25_desc': 'Completa 25 sesiones perfectas',
  'ach_immaculate': 'Inmaculado',
  'ach_perfect_100_desc': 'Completa 100 sesiones perfectas',
  'ach_transcendent': 'Trascendente',
  'ach_perfect_500_desc': 'Completa 500 sesiones perfectas',
  // Explorer achievements
  'ach_curious': 'Curioso',
  'ach_questions_10_desc': 'Responde 10 preguntas',
  'ach_inquisitive': 'Inquisitivo',
  'ach_questions_50_desc': 'Responde 50 preguntas',
  'ach_adventurer': 'Aventurero',
  'ach_questions_250_desc': 'Responde 250 preguntas',
  'ach_voyager': 'Viajero',
  'ach_questions_1000_desc': 'Responde 1000 preguntas',
  'ach_infinite_mind': 'Mente Infinita',
  'ach_questions_5000_desc': 'Responde 5000 preguntas',

  // ============================================================
  // PREMIUM - Subscription and paywall
  // ============================================================
  'continue': 'Continuar',
  'purchase_failed': 'Compra fallida. Por favor intenta de nuevo.',
  'restore_failed': 'No hay compras para restaurar.',
  // New premium dialog
  // Document upload (Premium feature)
  // Premium carousel slides
  // Premium active state
  // Congratulations screen

  // ============================================================
  // STREAK CELEBRATION - Full-screen streak overlay
  // ============================================================
  'streak_celebrate_building': '¡Estás creando un hábito!',
  'streak_celebrate_rolling': '¡Vas en racha!',
  'streak_celebrate_week': '¡Casi una semana completa!',
  'streak_celebrate_dedicated': '¡Dedicación increíble!',
  'streak_celebrate_month': '¡Imparable! ¡Sigue así!',
  'streak_celebrate_legend': '¡Compromiso legendario!',
  'streak_celebrate_year': '¡Un año completo! ¡Eres un maestro!',
  'streak_celebrate_continue': 'Continuar',

  // ============================================================
  // REFERRAL - Referral system
  // ============================================================

  // ============================================================
  // RATE APP - In-app review prompt
  // ============================================================

  // ============================================================
  // SETTINGS - App settings and preferences
  // ============================================================
  'settings': 'Ajustes',
  'app_section': 'App',
  'sound': 'Sonido',
  'haptics': 'Vibración',
  'text_scale': 'Tamaño de Texto',
  'language': 'Idioma',
  // Notifications
  'reminders': 'Recordatorios',
  'notification_time': 'Hora del Recordatorio',
  'notifications_off_system':
      'Notificaciones desactivadas en ajustes del sistema',
  'clear_cache': 'Limpiar Caché',
  'cache_cleared': 'Caché limpiado',
  'clear': 'Limpiar',
  'cached_questions_count': '{n} elementos',
  'clear_cache_confirm':
      'Esto eliminará todas las preguntas y soluciones en caché. ¿Continuar?',
  // Subscription management

  // ============================================================
  // SRS - Spaced Repetition System
  // ============================================================
  'no_reviews_due':
      'No hay repasos pendientes. Sigue estudiando para construir tu mazo.',
  'start_review': 'Iniciar Repaso',
  'review_complete': '¡Repaso Completo!',
  'reviewed': 'Repasadas',
  'done': 'Listo',
  'exit_review': '¿Salir del Repaso?',
  'exit_review_message': 'Tu progreso ha sido guardado.',
  'remaining': 'restantes',
  'exit': 'Salir',
  // Quick quiz from review cards
  'cards_to_review': 'tarjetas por repasar',
  'due_now': 'pendiente',

  // ============================================================
  // ONBOARDING
  // ============================================================
  'onboarding_choose_language': 'Elige tu idioma',
  'onboarding_profile_title': 'Vamos a conocerte',
  'onboarding_profile_subtitle':
      'Tu nombre aparecerá en logros y resultados compartidos',
  'onboarding_first_name': 'Nombre',
  'onboarding_last_name': 'Apellido',
  'onboarding_add_avatar': 'Agregar avatar',
  'onboarding_tap_to_change': 'Toca para cambiar',
  'onboarding_continue': 'Continuar',
  // Premium onboarding page
  // Premium feature highlights
  // Subscription required screen
  'onboarding_enter_first_name':
      'Por favor ingresa tu nombre para continuar',
  'onboarding_hello': 'Hola',
  'onboarding_welcome_tagline': 'Comencemos a aprender',

  // Hook Mini App
  'hook_title': '¿Qué estás estudiando?',
  'hook_subtitle': 'Escribe cualquier tema y prueba un quiz rápido',
  'hook_generate': 'Generar Quiz',
  'hook_loading': 'Creando tu quiz...',
  'hook_loading_tip': 'La IA está generando preguntas solo para ti',
  'hook_results_title': '¡Quiz completado!',
  'hook_score_perfect': '¡Perfecto! ¡Eres un genio natural!',
  'hook_score_great': '¡Impresionante! ¡Casi perfecto!',
  'hook_score_good': '¡Buen comienzo! ¡Sigue así!',
  'hook_score_ok': '¡Buen esfuerzo! La práctica hace al maestro',
  'hook_score_low': 'Todo experto fue alguna vez principiante',
  'hook_continue': 'Continuar',
  'hook_skip': 'Omitir',
  'hook_error_network': 'Sin conexión a internet. Inténtalo de nuevo.',
  'hook_error_generation': 'No se pudieron generar preguntas. Prueba otro tema.',
  'hook_studies_prefix': '{name} estudia',

  // ============================================================
  // ROADMAPS - Study roadmaps feature
  // ============================================================
  'roadmaps': 'Rutas de Estudio',
  'search_roadmaps': 'Buscar rutas de estudio...',
  'no_results': 'No se encontraron resultados',
  'sections': 'Secciones',
  'topics': 'Temas',
  'study': 'Estudiar',
  'preparedness_explanation':
      'Tu puntuación de preparación se basa en la práctica y precisión. Más preguntas respondidas correctamente lleva a mayor preparación.',
  'got_it': 'Entendido',
  'started': 'Iniciadas',
  'explore': 'Explorar',
  'no_started_roadmaps':
      'No has iniciado ninguna ruta aún. ¡Explora y comienza a aprender!',
  'use_topics': 'Usar Temas',

  // ============================================================
  // ROADMAP CONTENT - Names, descriptions, and categories
  // ============================================================
  // Categories
  'category_social_sciences': 'Ciencias Sociales',
  'category_science': 'Ciencias',
  'category_mathematics': 'Matemáticas',
  'category_technology': 'Tecnología',
  'category_humanities': 'Humanidades',
  'category_business': 'Negocios',
  'category_languages': 'Idiomas',
  'category_exams': 'Exámenes',

  // Roadmap: Psychology 101
  // Roadmap: Introduction to Biology
  // Roadmap: Calculus I
  // Roadmap: Microeconomics
  // Roadmap: Intro to Computer Science

  // ============================================================
  // AUTH & SYNC
  // ============================================================
  'auth_error_generic': 'Algo salió mal. Por favor intenta de nuevo.',

  // Social
  'notifications': 'Notificaciones',

  // Privacy & compliance settings

  // ============================================================
  // TIME FORMATTING - Compact relative time for cards/lists
  // ============================================================

  // ============================================================
  // FORECAST - Review deck forecast day labels
  // ============================================================

  // ============================================================
  // UI LABELS - Misc UI strings
  // ============================================================
  'level_short': 'Niv.',
  'error_share_failed': 'Error al compartir',

  // ============================================================
  // SHAREABLE CARD LABELS - Share card images
  // ============================================================

  // ============================================================
  // NOTIFICATIONS - Push notification titles and bodies
  // ============================================================
  'notif_exam_7_days_title': 'Examen en 7 días',
  'notif_exam_7_days_body':
      '¡{name} se acerca! Es hora de comenzar a repasar.',
  'notif_exam_3_days_title': 'Examen en 3 días',
  'notif_exam_3_days_body':
      '¡{name} está casi aquí! Enfócate en las áreas débiles.',
  'notif_exam_tomorrow_title': '¡Examen mañana!',
  'notif_exam_tomorrow_body':
      '{name} es mañana. ¡Hora del repaso final!',
  'notif_streak_title': '¡Mantén tu racha viva!',
  'notif_streak_body':
      'No has estudiado hoy. ¡No rompas tu racha!',
  'notif_streak_title_2': '¡Tu racha te espera!',
  'notif_streak_body_2': 'Solo necesitas unos minutos. ¡No pierdas el ritmo!',
  'notif_streak_title_3': '¡No pares ahora!',
  'notif_streak_body_3': 'Lo estás haciendo genial. ¡Abre la app y mantén tu racha!',
  'notif_streak_title_4': 'Solo 5 minutos bastan',
  'notif_streak_body_4': 'Protege tu racha con una sesión rápida de estudio hoy.',
  'notif_streak_title_5': '¡Aún hay tiempo para estudiar!',
  'notif_streak_body_5': 'Tu racha está en juego. ¡Entra antes de que termine el día!',
  'notif_challenge_title': '¡Nuevos desafíos diarios!',
  'notif_challenge_body':
      'Nuevos desafíos te esperan. ¿Puedes completarlos todos?',
  'notif_challenge_title_2': '¡Los desafíos de hoy están listos!',
  'notif_challenge_body_2': 'Nuevas preguntas te esperan. ¡Inténtalo!',
  'notif_challenge_title_3': '¿Listo para ponerte a prueba?',
  'notif_challenge_body_3': 'Los desafíos diarios se acaban de actualizar. ¡Vamos!',
  'notif_challenge_title_4': '¡Desafíate hoy!',
  'notif_challenge_body_4': 'Mira cuánto has aprendido. ¡Nuevos desafíos disponibles!',
  'notif_challenge_title_5': '¡Hora de subir de nivel!',
  'notif_challenge_body_5': 'Los desafíos de hoy están aquí. ¡Gana XP y mejora tus habilidades!',
  'notif_review_title': '¡Tarjetas listas para repasar!',
  'notif_review_body': 'Tienes tarjetas pendientes. ¡Un repaso rápido mantiene el conocimiento fresco!',
  'notif_review_title_2': '¡Hora de repasar!',
  'notif_review_body_2': 'Refuerza tu memoria — tus tarjetas de repaso te esperan.',
  'notif_review_title_3': '¡No olvides repasar!',
  'notif_review_body_3': 'La repetición espaciada funciona mejor cuando repasas a tiempo.',

  // ============================================================
  // ERROR MESSAGES - User-facing API and service errors
  // ============================================================
  'error_quota_exceeded':
      'Cuota de API excedida. Por favor intenta más tarde.',
  'error_network':
      'Error de red. Por favor verifica tu conexión.',
  'error_timeout':
      'La solicitud expiró. Por favor intenta de nuevo.',
  'error_service_unavailable':
      'Servicio temporalmente no disponible. Por favor intenta de nuevo.',
  'error_ai_no_content':
      'La IA no pudo generar contenido. Por favor intenta con un tema diferente.',
  'error_content_blocked':
      'Este contenido no está disponible en nuestra app. Por favor elige un tema educativo.',
  'error_safety_filter':
      'Tema restringido por filtros de seguridad. Por favor intenta con un tema diferente.',
  'error_recitation':
      'Contenido muy similar a fuentes existentes. Por favor reformula tu solicitud.',
  'error_empty_response':
      'La respuesta de la IA fue vacía. Por favor intenta de nuevo.',
  'error_invalid_format':
      'La IA devolvió un formato vacío o inválido.',
  'error_invalid_structure':
      'La IA devolvió un formato inválido (estructura incorrecta).',
  'error_no_internet':
      'Sin conexión a internet. Por favor verifica tu red e intenta de nuevo.',
  'error_exam_no_subtopics': 'El examen no tiene subtemas',

  // ============================================================
  // MISSING TRANSLATIONS - Previously hardcoded strings
  // ============================================================
  // Solution view
  'solution_ai_subtitle': 'Explicación con IA',
  'solution_generating': 'Generando explicación...',
  // Error fallbacks
  'error_unknown': 'Error desconocido',
  // Rate limiter
  'error_rate_limit_wait':
      'Por favor espera un momento antes de hacer otra solicitud.',
  'error_rate_limit_minute':
      'Límite de frecuencia alcanzado. Por favor espera un minuto antes de intentar de nuevo.',
  'error_rate_limit_hour':
      'Límite por hora alcanzado. Por favor intenta más tarde.',
  'error_rate_limit_day':
      'Límite diario alcanzado. Por favor intenta de nuevo mañana.',
  'error_session_limit':
      'Límite de sesiones alcanzado. Por favor espera antes de iniciar una nueva sesión de estudio.',
  'error_max_questions':
      'Máximo de preguntas alcanzado para esta sesión. Por favor inicia una nueva sesión.',
  // Daily question limit
  'daily_limit_reached':
      '¡Has alcanzado tu límite diario de preguntas. Vuelve mañana o actualiza!',
  // Auth errors
  'error_auth_failed': 'Error de autenticación',
  // Exam file
  'error_pdf_encrypted':
      'Este PDF está protegido con contraseña y no puede ser procesado.',
  'error_file_too_large':
      'El archivo es demasiado grande. El tamaño máximo es 10 MB.',
  'error_too_many_pages':
      'El PDF tiene demasiadas páginas. Máximo 25 páginas permitidas.',
  // Attachments
  'attachments': 'Archivos Adjuntos',
  'add_attachment': 'Agregar archivo',
  'max_attachments': 'Máximo {count} archivos por examen',
  'camera': 'Cámara',
  'gallery': 'Galería',
  'file': 'Archivo',
  'analyzing_attachments': 'Analizando contenido del archivo adjunto...',
  'extraction_retry_success': 'Archivo reanalizado correctamente',
  'extraction_retry_failed': 'Error al reanalizar el archivo',
  // AI topic generation
  'ai_generate_topics': 'Temas con IA',
  'error_generate_topics': 'No se pudieron generar los temas',
  'error_name_required_for_ai': 'Ingresa un nombre de examen primero',
  // Profile hints
  'hint_first_name': 'Nombre',
  'hint_last_name': 'Apellido',
  // XP Level titles
  'xp_level_newcomer': 'Novato',
  'xp_level_student': 'Estudiante',
  'xp_level_learner': 'Aprendiz',
  'xp_level_apprentice': 'Practicante',
  'xp_level_scholar': 'Erudito',
  'xp_level_achiever': 'Triunfador',
  'xp_level_expert': 'Experto',
  'xp_level_master': 'Maestro',
  'xp_level_grandmaster': 'Gran Maestro',
  'xp_level_legend': 'Leyenda',
  'xp_level_mythic': 'Mítico',
  'xp_level_transcendent': 'Trascendente',
  'xp_level_enlightened': 'Iluminado',
  'xp_level_sage': 'Sabio',
  'xp_level_oracle': 'Oráculo',
  'xp_level_visionary': 'Visionario',
  'xp_level_luminary': 'Luminaria',
  'xp_level_paragon': 'Parangón',
  'xp_level_titan': 'Titán',
  'xp_level_apex': 'Cúspide',
  'xp_level_apex_n': 'Cúspide {n}',

  // Onboarding agreement (COPPA / Apple Nov 2025)
  'agreement_accept': 'Aceptar y Continuar',
};

/// Localized subject examples for Spanish
const localizedSubjectsEs = [
  'Mecánica Cuántica',
  'Historia Universal',
  'Química Orgánica',
  'Microeconomía',
  'Cálculo',
  'Psicología',
  'Historia del Arte',
  'Ciencias de la Computación',
  'Biología Molecular',
  'Filosofía',
  'Literatura Hispanoamericana',
  'Astronomía',
  'Sociología',
  'Teoría Musical',
  'Ciencias Políticas',
  'Lingüística',
  'Aprendizaje Automático',
  'Anatomía Humana',
  'Derecho Constitucional',
  'Estadística',
  'Ciencias Ambientales',
  'Diseño Gráfico',
  'Neurociencia',
  'Roma Antigua',
  'Emprendimiento',
  'Gramática Española',
];
