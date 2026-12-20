// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSystem => 'Idioma del teléfono';

  @override
  String get languageNote => 'La app cambia de idioma al instante.';

  @override
  String get today => 'Hoy';

  @override
  String get scan => 'Escanear';

  @override
  String get coach => 'Coach';

  @override
  String get progress => 'Progreso';

  @override
  String get me => 'Yo';

  @override
  String get scanPlaceholder =>
      'La pantalla de escaneo estará disponible pronto.';

  @override
  String get progressPlaceholder =>
      'La pantalla de progreso estará disponible pronto.';

  @override
  String get databaseError => 'AurenMax no pudo abrir la base de datos segura.';

  @override
  String get startupError => 'AurenMax no pudo terminar de iniciarse.';

  @override
  String get tryAgain => 'Volver a intentar';

  @override
  String get retry => 'Reintentar';

  @override
  String get pageMissing => 'Página no encontrada';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get planError => 'No se pudo cargar tu plan.';

  @override
  String earnedXp(String xp) {
    return '+$xp XP';
  }

  @override
  String newLevel(String level) {
    return '¡Nivel $level!';
  }

  @override
  String achievementAward(String title) {
    return 'Logro: $title';
  }

  @override
  String get summarySeparator => '  ·  ';

  @override
  String get markDone => 'Marcar como hecha';

  @override
  String get markPending => 'Marcar como pendiente';

  @override
  String get goodMorning => 'Buenos días';

  @override
  String get goodAfternoon => 'Buenas tardes';

  @override
  String get goodEvening => 'Buenas noches';

  @override
  String namedGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String planCounts(String done, String total) {
    return '$done de $total completadas';
  }

  @override
  String get planComplete => 'Ya terminaste por hoy. ¡Buen trabajo!';

  @override
  String get taskDetailsHint => 'Toca una tarea para saber por qué es útil.';

  @override
  String get taskUnavailable => 'Detalles de la tarea no disponibles';

  @override
  String streakDays(int days, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Racha de $number días',
      one: 'Racha de $number día',
    );
    return '$_temp0';
  }

  @override
  String xpProgress(String current, String target, String level) {
    return 'XP $current / $target · Nivel $level';
  }

  @override
  String get achievements => 'Logros';

  @override
  String achievementsUnlockedCount(String unlocked, String total) {
    return '$unlocked de $total desbloqueados';
  }

  @override
  String get achievementsEmpty =>
      'Completa un hábito para empezar a desbloquear insignias.';

  @override
  String get water => 'Agua';

  @override
  String waterCount(String amount, String goal) {
    return '$amount / $goal ml';
  }

  @override
  String addWater(String amount) {
    return '+ $amount ml';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get week => 'Esta semana';

  @override
  String waterGoal(String goal) {
    return 'Meta diaria: $goal ml';
  }

  @override
  String get lowerGoal => 'Bajar la meta';

  @override
  String get raiseGoal => 'Subir la meta';

  @override
  String get sleep => 'Sueño';

  @override
  String bedtime(String time) {
    return 'Dormir a las $time';
  }

  @override
  String wake(String time) {
    return 'Despertar a las $time';
  }

  @override
  String get sleepQuality => '¿Cómo dormiste? (opcional)';

  @override
  String get saveSleep => 'Guardar sueño';

  @override
  String get sleepSaved => 'Sueño guardado';

  @override
  String get sleepTimesError => 'Revisa las horas';

  @override
  String get welcome => 'Te damos la bienvenida a AurenMax';

  @override
  String get welcomeBody =>
      'Tu coach personal y privado. Los datos guardados permanecen cifrados en tu teléfono. Solo para mayores de 18 años.';

  @override
  String get getStarted => 'Empezar';

  @override
  String get birthYear => 'Año de nacimiento';

  @override
  String get consentTitle => 'Antes de empezar';

  @override
  String get consentInstructions => 'Lee y acepta las tres condiciones.';

  @override
  String get consentPrivacy =>
      'Mis datos guardados permanecen cifrados en este teléfono. En una versión de desarrollo, los mensajes del coach pueden enviarse al modelo local de IA del desarrollador.';

  @override
  String get consentMedical =>
      'AurenMax no es un servicio médico y no ofrece diagnósticos ni tratamientos.';

  @override
  String get consentEstimates =>
      'Los indicadores y resultados de IA son estimaciones aproximadas, no hechos.';

  @override
  String get onboardingSaveError =>
      'No pudimos guardar tu configuración. Tus datos siguen en esta pantalla. Inténtalo de nuevo.';

  @override
  String get consentMissing => 'Acepta las tres condiciones.';

  @override
  String get aboutYou => 'Sobre ti';

  @override
  String get profileOptional =>
      'Opcional. Puedes cambiar todo esto más adelante.';

  @override
  String get finish => 'Terminar';

  @override
  String get nickname => 'Apodo';

  @override
  String get chooseGoals => '¿Qué quieres mejorar?';

  @override
  String get skin => 'Piel';

  @override
  String get hair => 'Cabello';

  @override
  String get grooming => 'Cuidado personal';

  @override
  String get fitness => 'Actividad física';

  @override
  String get confidence => 'Confianza';

  @override
  String get adultsOnly => 'AurenMax es solo para adultos';

  @override
  String get underAgeBody =>
      'Debes tener al menos 18 años para usar esta app. No se guardó nada.';

  @override
  String get coachSleepPrompt => '¿Cómo puedo dormir mejor?';

  @override
  String get coachWaterPrompt => 'Ayúdame a beber más agua';

  @override
  String get coachMorningPrompt => 'Una rutina sencilla de mañana';

  @override
  String get coachUnavailable =>
      'No se puede conectar con el modelo de IA. Comprueba que esté activo.';

  @override
  String get coachModelMissing => 'El modelo de IA no está instalado.';

  @override
  String get coachTimeout => 'El coach tardó demasiado en responder.';

  @override
  String get coachBadResponse => 'Hubo un problema al responder.';

  @override
  String get deleteChatTitle => '¿Eliminar este chat?';

  @override
  String get deleteChatBody =>
      'Se eliminarán todos los mensajes y las señales de seguridad del coach derivadas de ellos de este teléfono.';

  @override
  String get yourCoach => 'Tu coach';

  @override
  String get coachTopics => 'Pregunta sobre sueño, agua, rutinas o hábitos.';

  @override
  String get coachNotEnabled =>
      'El coach aún no está disponible en esta versión.';

  @override
  String get thinking => 'Pensando…';

  @override
  String get deleteChat => 'Eliminar chat';

  @override
  String get noReply => 'Aún no hay respuesta.';

  @override
  String get coachDarijaUnclear =>
      'No entendí bien tu mensaje en darija escrito con letras latinas. ¿Puedes reformularlo en inglés, francés o en escritura árabe? Entiendo mejor esas opciones.';

  @override
  String get coachNextStepQuestion =>
      '¿Qué es lo que más te está dificultando avanzar ahora?';

  @override
  String get coachDisclaimer =>
      'La IA puede equivocarse. Esto no es consejo médico.';

  @override
  String get coachMessage => 'Escribe a tu coach';

  @override
  String get stop => 'Detener';

  @override
  String get send => 'Enviar';

  @override
  String get crisisReply =>
      'Gracias por contarlo. Lo que estás pasando parece muy difícil. Soy una aplicación y no puedo intervenir en una emergencia. Llama ahora al número local de emergencias o a un profesional médico y avisa a alguien de confianza para tener compañía. Si crees que podrías actuar siguiendo estos pensamientos, acude al servicio de urgencias más cercano.';

  @override
  String get dailyPlan => 'Plan diario';

  @override
  String get reminderWater => 'Pausa para beber agua';

  @override
  String get reminderSleep => 'Prepárate para dormir';

  @override
  String reminderLimit(String count) {
    return 'Puedes tener hasta $count recordatorios al día.';
  }

  @override
  String reminderTooClose(String name) {
    return '«$name» cae dentro del horario de silencio o demasiado cerca de su inicio. Deja más de una hora de margen.';
  }

  @override
  String get notificationPermission => '¿Permitir notificaciones?';

  @override
  String notificationPrimer(String count) {
    return 'AurenMax envía hasta $count recordatorios al día, fuera de las horas de silencio. Puedes desactivarlos en cualquier momento.';
  }

  @override
  String get notNow => 'Ahora no';

  @override
  String get allow => 'Permitir';

  @override
  String get notificationsOff =>
      'Las notificaciones de AurenMax están desactivadas. Actívalas en los ajustes de Android y vuelve a intentarlo.';

  @override
  String get reminders => 'Recordatorios';

  @override
  String reminderSummary(String count) {
    return 'Hasta $count al día. Android puede retrasar los recordatorios y la app omite los que llegan durante las horas de silencio.';
  }

  @override
  String get quietHours => 'Horas de silencio';

  @override
  String quietFrom(String time) {
    return 'Desde $time';
  }

  @override
  String quietTo(String time) {
    return 'Hasta $time';
  }

  @override
  String get planNotificationTitle => 'Tu plan de hoy';

  @override
  String get planNotificationBody =>
      'Abre AurenMax para ver los pequeños pasos de hoy.';

  @override
  String get waterNotificationBody =>
      'Un vaso de agua ahora te acerca a tu meta de hoy.';

  @override
  String get sleepNotificationBody =>
      'Es un buen momento para empezar a relajarte antes de dormir.';

  @override
  String get reminderChannelDescription => 'Recordatorios diarios de AurenMax';

  @override
  String get taskWaterTitle => 'Bebe agua a lo largo del día';

  @override
  String get taskWaterWhy =>
      'Ten una botella a mano y bebe a pequeños sorbos con regularidad.';

  @override
  String get taskSkinMorningTitle => 'Rutina matinal de la piel';

  @override
  String get taskSkinMorningWhy =>
      'Limpia e hidrata tu piel. Una rutina sencilla y constante es más fácil de mantener.';

  @override
  String get taskSkinEveningTitle => 'Rutina nocturna de la piel';

  @override
  String get taskSkinEveningWhy =>
      'Limpia tu piel antes de acostarte. Mantén una rutina sencilla y constante.';

  @override
  String get taskSkinSunscreenTitle => 'Aplica protector solar';

  @override
  String get taskSkinSunscreenWhy =>
      'La protección solar es un hábito sencillo que puedes incorporar a tu día.';

  @override
  String get taskHairScalpTitle => 'Masaje del cuero cabelludo de 2 minutos';

  @override
  String get taskHairScalpWhy =>
      'Un hábito breve para mantener la constancia en el cuidado del cabello.';

  @override
  String get taskHairStyleTitle => 'Peina tu cabello a tu gusto';

  @override
  String get taskHairStyleWhy =>
      'Dedica dos minutos a peinarte antes de salir.';

  @override
  String get taskGroomingCheckTitle => '5 minutos de cuidado personal';

  @override
  String get taskGroomingCheckWhy =>
      'Elige un pequeño cuidado para tus uñas, barba, rostro o cejas.';

  @override
  String get taskGroomingTeethTitle => 'Cepíllate y usa hilo dental';

  @override
  String get taskGroomingTeethWhy =>
      'El cuidado dental es un hábito sencillo para tu rutina.';

  @override
  String get taskFitnessWalkTitle => 'Paseo de 20 minutos';

  @override
  String get taskFitnessWalkWhy =>
      'Moverte un poco cada día ayuda a mantener una rutina activa.';

  @override
  String get taskFitnessPostureTitle => 'Rutina postural de 10 minutos';

  @override
  String get taskFitnessPostureWhy =>
      'Estira suavemente el pecho y fortalece la parte alta de la espalda.';

  @override
  String get taskFitnessStrengthTitle =>
      'Ejercicio de 15 minutos con peso corporal';

  @override
  String get taskFitnessStrengthWhy =>
      'Las sesiones cortas son más fáciles de mantener.';

  @override
  String get taskSleepScreensOffTitle =>
      'Apaga las pantallas 30 minutos antes de dormir';

  @override
  String get taskSleepScreensOffWhy =>
      'Una transición tranquila puede ayudarte a conciliar el sueño.';

  @override
  String get taskSleepFixedTimeTitle => 'Acuéstate a la hora prevista';

  @override
  String get taskSleepFixedTimeWhy =>
      'Un horario regular ayuda a establecer una rutina de sueño.';

  @override
  String get taskConfidenceWinTitle => 'Anota algo que hiciste bien';

  @override
  String get taskConfidenceWinWhy =>
      'Reconocer tus logros ayuda a ganar confianza poco a poco.';

  @override
  String get taskConfidenceStretchTitle =>
      'Da un pequeño paso fuera de tu zona de confort';

  @override
  String get taskConfidenceStretchWhy =>
      'Los pequeños actos de valentía ayudan a ganar confianza.';

  @override
  String get achievementFirstStepTitle => 'Primer paso';

  @override
  String get achievementFirstStepWhy => 'Completa tu primera tarea.';

  @override
  String get achievementStreak3Title => 'Racha de 3 días';

  @override
  String get achievementStreak3Why => 'Mantén la actividad 3 días seguidos.';

  @override
  String get achievementStreak7Title => 'Racha de 7 días';

  @override
  String get achievementStreak7Why => 'Mantén la actividad 7 días seguidos.';

  @override
  String get achievementStreak30Title => 'Racha de 30 días';

  @override
  String get achievementStreak30Why => 'Mantén la actividad 30 días seguidos.';

  @override
  String get achievementTasks10Title => '10 tareas';

  @override
  String get achievementTasks10Why => 'Completa 10 tareas.';

  @override
  String get achievementTasks50Title => '50 tareas';

  @override
  String get achievementTasks50Why => 'Completa 50 tareas.';

  @override
  String get achievementPerfectDayTitle => 'Día completo';

  @override
  String get achievementPerfectDayWhy => 'Completa todas las tareas de un día.';

  @override
  String get achievementLevel5Title => 'Nivel 5';

  @override
  String get achievementLevel5Why => 'Alcanza el nivel 5.';

  @override
  String get previewTheme => 'Vista previa del tema';

  @override
  String get previewTypography => 'Tipografía';

  @override
  String get previewH1 => 'Título 1 (28 px)';

  @override
  String get previewCoach => 'Coach de AurenMax';

  @override
  String get previewH2 => 'Título 2 (20 px)';

  @override
  String get previewFocus => 'Tu prioridad del día';

  @override
  String get previewLarge => 'Texto grande (16 px)';

  @override
  String get previewReading => 'Así se ve el texto principal en la aplicación.';

  @override
  String get previewMedium => 'Texto mediano (14 px)';

  @override
  String get previewSecondary =>
      'Texto secundario para indicaciones y descripciones.';

  @override
  String get previewSmall => 'Etiqueta pequeña (12 px)';

  @override
  String get previewMetric => 'ETIQUETA DE MÉTRICA';

  @override
  String get previewColors => 'Colores';

  @override
  String get previewAccent => 'Acento (violeta eléctrico)';

  @override
  String get previewBackground => 'Fondo';

  @override
  String get previewSurface => 'Superficie';

  @override
  String get previewVariant => 'Variante de superficie';

  @override
  String get previewSuccess => 'Éxito';

  @override
  String get previewWarning => 'Aviso';

  @override
  String get previewError => 'Error';

  @override
  String get previewComponents => 'Componentes';

  @override
  String get previewCard => 'Tarjeta';

  @override
  String get previewCorners => 'Color de superficie y esquinas de 24 px.';

  @override
  String get previewAction => 'Botón de acción principal';

  @override
  String get birthDateTitle => '¿Cuál es tu fecha de nacimiento?';

  @override
  String get birthDateBody =>
      'AurenMax es para personas de 18 años o más. Comprobamos la fecha completa y solo guardamos el año y tu confirmación de mayoría de edad.';

  @override
  String get birthDateRecheck =>
      'Confirma tu fecha de nacimiento para seguir usando tu perfil actual.';

  @override
  String get birthMonth => 'Mes';

  @override
  String get birthDay => 'Día';

  @override
  String get invalidBirthDate => 'Introduce una fecha de nacimiento válida.';

  @override
  String get retryBirthDate => '¿Introdujiste una fecha incorrecta?';

  @override
  String get resetData => 'Borrar datos locales';

  @override
  String get resetTitle => '¿Borrar definitivamente los datos locales?';

  @override
  String get resetBody =>
      'Se borrarán tu perfil, planes, chats, memorias del coach, registros, escaneos, fotos, datos de bienestar y ajustes de este teléfono. Empezarás de nuevo. Esta acción no se puede deshacer.';

  @override
  String get resetFailed =>
      'No se pudo completar el reinicio. Vuelve a intentarlo.';

  @override
  String get coachAdultOnly =>
      'AurenMax es para personas adultas. Si necesitas apoyo, habla con una persona adulta de confianza.';

  @override
  String get coachRestrictive =>
      'Puedo ayudarte con hábitos cotidianos. Si te preocupan la comida, el peso o el ejercicio, un profesional cualificado puede ofrecerte apoyo adaptado a ti.';

  @override
  String get coachAppearance =>
      'Puedo ayudarte a crear una rutina que puedas mantener. Si lo que sientes sobre tu apariencia te está afectando, considera hablar con alguien de confianza.';

  @override
  String get coachMedical =>
      'Un profesional sanitario puede ayudarte a evaluar síntomas o a decidir sobre un tratamiento.';

  @override
  String get coachRanking =>
      'Puedo sugerirte un hábito de cuidado personal o de confianza. Tu apariencia no necesita una puntuación.';

  @override
  String get coachSafetyFallback =>
      'Puedo ayudarte con rutinas y hábitos cotidianos. ¿Qué te gustaría trabajar?';

  @override
  String get coachMemory => 'Memoria del coach';

  @override
  String get memoryIntro =>
      'Añade objetivos, rutinas o preferencias de forma manual. Evita guardar datos de salud.';

  @override
  String get memoryShareNote =>
      'En una versión de desarrollo, las memorias activadas pueden enviarse al modelo local de IA.';

  @override
  String get memoryEmpty => 'Aún no hay memorias.';

  @override
  String get memoryAdd => 'Añadir memoria';

  @override
  String get memoryEdit => 'Editar memoria';

  @override
  String get memoryDelete => 'Eliminar memoria';

  @override
  String get memoryDeleteAll => 'Eliminar todas las memorias';

  @override
  String get memoryDeleteQuestion => '¿Eliminar definitivamente esta memoria?';

  @override
  String get memoryDeleteAllQuestion =>
      '¿Eliminar definitivamente todas las memorias del coach?';

  @override
  String get memoryText => 'Memoria';

  @override
  String get memoryCategory => 'Categoría';

  @override
  String get memoryGoal => 'Objetivo';

  @override
  String get memoryRoutine => 'Rutina';

  @override
  String get memoryPreference => 'Preferencia';

  @override
  String get memoryUse => 'Usar con IA';

  @override
  String get memoryEnabled => 'Se usa con IA';

  @override
  String get memoryDisabled => 'Solo en el dispositivo';

  @override
  String get save => 'Guardar';

  @override
  String get memoryBlank => 'Escribe una memoria.';

  @override
  String memoryTooLong(String limit) {
    return 'Usa hasta $limit caracteres.';
  }

  @override
  String memoryAtLimit(String limit) {
    return 'Puedes guardar hasta $limit memorias.';
  }

  @override
  String get memorySensitive =>
      'Elige un objetivo, una rutina o una preferencia cotidiana sin datos sensibles.';

  @override
  String get memoryFailure => 'No se pudo completar el cambio en la memoria.';

  @override
  String get memoryLoadFailed => 'No se pudo cargar la memoria del coach.';

  @override
  String get scanStart => 'Iniciar un escaneo facial';

  @override
  String get scanIntro =>
      'Toma una foto de frente y otra con el rostro girado. Revisamos cada foto antes de estimar las proporciones faciales.';

  @override
  String get scanLocalOnly =>
      'AurenMax analiza las fotos en este dispositivo. Si las guardas, quedan cifradas aquí hasta que las elimines.';

  @override
  String get scanCooldown =>
      'Puedes guardar un escaneo cada 24 horas. Mientras tanto, puedes consultar el último.';

  @override
  String get scanOpenCamera => 'Abrir la cámara';

  @override
  String get scanPermissionDenied =>
      'Permite el acceso a la cámara en los ajustes de Android para escanear.';

  @override
  String get scanUnsupported =>
      'La cámara frontal o el análisis facial no está disponible en este dispositivo.';

  @override
  String get scanFrontTitle => 'Foto de frente';

  @override
  String get scanFrontHint =>
      'Mira de frente a la cámara. Mantén la cabeza recta y el rostro dentro de la guía.';

  @override
  String get scanSideTitle => 'Foto en ángulo lateral';

  @override
  String get scanSideHint =>
      'Gira la cabeza parcialmente hacia cualquier lado. Mantén la barbilla recta y el rostro dentro de la guía.';

  @override
  String get scanTakePhoto => 'Tomar foto';

  @override
  String get scanReview => 'Revisar ambas fotos';

  @override
  String get scanSave => 'Guardar fotos cifradas';

  @override
  String get scanRetake => 'Volver a tomar ambas fotos';

  @override
  String get scanLatest => 'Último escaneo facial';

  @override
  String get scanDelete => 'Eliminar escaneo';

  @override
  String get scanDeleteBody =>
      '¿Eliminar permanentemente las dos fotos y las mediciones de este escaneo?';

  @override
  String get scanStorageError =>
      'No se pudo acceder al escaneo cifrado. Inténtalo de nuevo.';

  @override
  String get scanNotReady =>
      'Espera a que se vea la vista previa de la cámara y vuelve a intentarlo.';

  @override
  String get scanCaptureError =>
      'No pudimos revisar esta foto. Inténtalo de nuevo.';

  @override
  String get scanCameraBusy =>
      'La cámara está en uso. Cierra las otras apps que la usan y vuelve a intentarlo.';

  @override
  String get scanCameraDisabled =>
      'El acceso a la cámara está desactivado. Actívalo en los ajustes de Android y vuelve a intentarlo.';

  @override
  String get scanCameraTimeout =>
      'La vista previa tardó demasiado en aparecer. Vuelve a intentarlo para reiniciar la cámara.';

  @override
  String get scanCameraFailed =>
      'No se pudo iniciar la cámara frontal. Comprueba los permisos y vuelve a intentarlo.';

  @override
  String get scanAnalysisError =>
      'No se pudo iniciar el análisis facial. Vuelve a tomar la foto.';

  @override
  String get scanNoFace =>
      'Coloca tu rostro dentro de la guía para que la cámara pueda verlo.';

  @override
  String get scanManyFaces => 'Deja solo tu rostro dentro del encuadre.';

  @override
  String get scanTooFar => 'Acerca un poco la cámara.';

  @override
  String get scanTooNear => 'Aleja un poco la cámara.';

  @override
  String get scanCenter => 'Centra todo tu rostro dentro de la guía.';

  @override
  String get scanPose =>
      'Ajusta la posición de la cabeza como se indica arriba.';

  @override
  String get scanDark => 'Ponte frente a una luz más intensa y uniforme.';

  @override
  String get scanBright =>
      'Aléjate del deslumbramiento o usa una luz más suave.';

  @override
  String get scanBlur =>
      'Quédate quieto, deja que la cámara enfoque y vuelve a intentarlo.';

  @override
  String get scanLandmarks =>
      'No pudimos medir el contorno de forma fiable. Despeja el rostro y toma otra foto.';

  @override
  String get appearanceReport => 'Informe de apariencia';

  @override
  String get appearanceShapeEstimate => 'Forma estimada del rostro';

  @override
  String get scanCaptureTimeout =>
      'La foto tardó demasiado. Pulsa Reintentar para reiniciar la cámara.';

  @override
  String get appearanceFour => '4 de 4 medidas';

  @override
  String get appearanceThree => '3 de 4 medidas';

  @override
  String get appearanceRatio => 'Proporción';

  @override
  String appearanceMultiplier(String ratio) {
    return '$ratio×';
  }

  @override
  String get appearanceRatioHint => 'Altura respecto al ancho';

  @override
  String get appearanceSpacing => 'Distancia ocular';

  @override
  String get appearanceSpacingHint =>
      'De centro a centro, en % del ancho facial';

  @override
  String get appearanceSides => 'Diferencia lateral';

  @override
  String get appearanceSidesHint => 'Cuánto difiere el ancho de cada lado';

  @override
  String get appearanceLower => 'Ancho inferior';

  @override
  String get appearanceLowerHint =>
      'Ancho cerca de la mandíbula respecto a las mejillas';

  @override
  String get appearanceMissing => 'Sin datos';

  @override
  String get appearanceStyles => 'Estilos para probar';

  @override
  String get appearanceHome => 'En casa';

  @override
  String get appearanceSalon => 'En el salón';

  @override
  String get appearancePart => 'Raya lateral suave';

  @override
  String get appearanceVolume => 'Volumen lateral';

  @override
  String get appearanceTaper => 'Degradado con textura';

  @override
  String get appearanceRounded => 'Barba redondeada';

  @override
  String get appearanceStubble => 'Barba de unos días';

  @override
  String get appearanceBoxed => 'Barba corta cuadrada';

  @override
  String get appearanceClean => 'Sin barba';

  @override
  String get appearanceRoundFrames => 'Montura redonda';

  @override
  String get appearanceWideFrames => 'Montura ancha';

  @override
  String get appearanceSlimFrames => 'Rectángulos finos';

  @override
  String get appearanceNoFrames => 'Sin gafas';

  @override
  String get appearanceSalonPart =>
      'Pide capas suaves alrededor de una raya lateral.';

  @override
  String get appearanceSalonVolume =>
      'Pide volumen en los lados y menos altura arriba.';

  @override
  String get appearanceSalonTaper =>
      'Enseña el degradado y pide mantener la textura arriba.';

  @override
  String get faceShapeOval => 'Ovalada';

  @override
  String get faceShapeRound => 'Redonda';

  @override
  String get faceShapeSquare => 'Cuadrada';

  @override
  String get faceShapeOblong => 'Alargada';

  @override
  String get faceShapeHeart => 'De corazón';

  @override
  String get faceShapeDiamond => 'De diamante';

  @override
  String get faceShapeUncertain => 'Sin coincidencia clara';

  @override
  String get appearanceUncertainty =>
      'La postura, la expresión y la distancia influyen en los resultados. Es habitual que los lados difieran un poco.';

  @override
  String get appearanceReportBasis =>
      'Este informe describe una foto guardada. No es una calificación, un diagnóstico ni una puntuación de atractivo.';

  @override
  String get appearanceMeasureHint =>
      'Comparamos ambos lados a cinco alturas desde el punto medio entre los ojos. Cada diferencia se calcula respecto al ancho a esa altura.';

  @override
  String get appearanceSuggestionNote =>
      'Son ideas iniciales. Toca un estilo para cambiarlo durante esta visita.';

  @override
  String get appearanceGeometry => 'Ver detalles';

  @override
  String get appearanceHeightRatio => 'Altura ÷ anchura del rostro';

  @override
  String get appearanceEyeSpacing =>
      'Distancia entre los ojos respecto a la anchura del rostro';

  @override
  String get appearanceSideDifference =>
      'Diferencia de anchura a ambos lados del eje central';

  @override
  String get appearanceEyeCenters =>
      'Distancia entre los centros de los ojos respecto al ancho medio del rostro';

  @override
  String get appearanceLowerContour =>
      'Ancho del contorno inferior respecto al ancho medio del rostro';

  @override
  String get appearanceBrowNoseSpan =>
      'De la línea de las cejas a la base de la nariz';

  @override
  String get appearanceNoseChinSpan => 'De la base de la nariz al mentón';

  @override
  String get appearanceVerticalBasis =>
      'Estos tramos dividen la altura desde las cejas hasta el mentón. La línea del cabello queda fuera de la medición.';

  @override
  String get appearanceCoverageFull =>
      'Puntos disponibles: contorno, ojos, línea de las cejas y base de la nariz.';

  @override
  String get appearanceCoveragePartial =>
      'Se detectaron el contorno y los ojos. No se pudieron medir los tramos verticales.';

  @override
  String get appearanceLegacyGeometry =>
      'Este informe anterior usa un mismo ancho para las cinco comparaciones laterales. Los nuevos usan el ancho de cada nivel.';

  @override
  String get appearanceSkinPlan =>
      'Repite un paso de cuidado que tu piel ya tolere.';

  @override
  String get appearanceOpenRoutine => 'Abrir la rutina de cuidado de la piel';

  @override
  String get appearanceHair => 'Peinado';

  @override
  String get appearanceBeard => 'Barba';

  @override
  String get appearanceGlasses => 'Gafas';

  @override
  String get appearanceGrooming => 'Arreglo personal';

  @override
  String get appearanceHairSoft =>
      'Peina el pelo húmedo hacia un lado y deja que se seque.';

  @override
  String get appearanceHairWidth =>
      'Levanta los laterales con los dedos mientras se seca el pelo.';

  @override
  String get appearanceHairAngles =>
      'Da textura arriba con los dedos y alisa los lados.';

  @override
  String get appearanceBeardSoft =>
      'Peina la barba hacia abajo y redondea las esquinas.';

  @override
  String get appearanceBeardWidth =>
      'Usa el mismo peine corto en mejillas y barbilla.';

  @override
  String get appearanceBeardAngles =>
      'Deja corta la barba del mentón y perfila las esquinas.';

  @override
  String get appearanceGlassesSoft =>
      'Sonríe y comprueba que la montura redonda no toque las mejillas.';

  @override
  String get appearanceGlassesWidth =>
      'Prueba una montura ancha que no presione las sienes.';

  @override
  String get appearanceGlassesAngles =>
      'Prueba una montura fina y comprueba que no se deslice.';

  @override
  String get appearancePlan => 'Tus 3 próximos pasos';

  @override
  String get appearancePlanAdvice =>
      'Mira el resultado con luz natural antes de decidir.';

  @override
  String get progressWeek => 'Últimos 7 días';

  @override
  String get progressMonth => 'Últimos 30 días';

  @override
  String get progressCompleted => 'Hábitos completados';

  @override
  String get progressPlanned => 'Hábitos planificados';

  @override
  String get progressActiveDays => 'Días en los que completaste un hábito';

  @override
  String get progressNoHabits =>
      'Completa un hábito en Hoy para iniciar tu informe de progreso.';

  @override
  String get progressNextFocus =>
      'Elige un hábito para repetirlo a una hora habitual esta semana.';

  @override
  String get photoTimeline => 'Cronología privada de fotos';

  @override
  String get photoLoadOlder => 'Cargar escaneos anteriores';

  @override
  String get photoTimelineIntro =>
      'Abre un escaneo guardado o elige dos fechas para comparar las fotos de frente.';

  @override
  String get photoTimelineEmpty => 'Aquí aparecerán los escaneos guardados.';

  @override
  String get photoOpenScan => 'Abrir informe';

  @override
  String get photoCompare => 'Comparar fotos';

  @override
  String get photoSelectPair => 'Elige un escaneo anterior y uno más reciente.';

  @override
  String get photoEarlier => 'Escaneo anterior';

  @override
  String get photoLater => 'Escaneo más reciente';

  @override
  String get photoCompareHint =>
      'Mueve el control para mostrar cada foto. La luz, la expresión y el ángulo pueden cambiar lo que ves.';

  @override
  String get routineTitle => 'Rutinas de piel';

  @override
  String get routineIntro =>
      'Elige unos pasos que puedas repetir. Sigue las etiquetas y deja de usar lo que te irrite la piel.';

  @override
  String get routineMorning => 'Mañana';

  @override
  String get routineEvening => 'Noche';

  @override
  String get routineCleanse => 'Limpieza suave';

  @override
  String get routineMoisturize => 'Hidratar';

  @override
  String get routineSun => 'Aplicar protector solar según las instrucciones';

  @override
  String get routineFinish => 'Marcar la rutina como hecha';

  @override
  String get routineDoneToday => 'Completada hoy';

  @override
  String get routineError =>
      'No se pudo actualizar tu rutina. Inténtalo de nuevo.';

  @override
  String get skinObservationTitle => 'Notas sobre el aspecto de la piel';

  @override
  String get skinObservationHint =>
      'Anota lo que ves con una luz similar. Esta observación personal es subjetiva y varía con la iluminación y los productos.';

  @override
  String get skinAppearanceSame => 'Se ve como de costumbre';

  @override
  String get skinAppearanceDry => 'Se ve más seca';

  @override
  String get skinAppearanceShiny => 'Se ve más brillante';

  @override
  String get skinAppearanceUneven => 'El tono se ve menos uniforme';

  @override
  String get skinAppearanceUnsure => 'Difícil de decir';

  @override
  String get skinObservationDelete => 'Eliminar la nota de hoy';

  @override
  String get skinRecentObservations => 'Notas de aspecto recientes';

  @override
  String get aurenScore => 'Puntuación Auren';

  @override
  String get aurenScoreHint =>
      'Se basa en los hábitos completados en los últimos 28 días.';

  @override
  String get aurenScoreHabitOnly =>
      'Solo hábitos: los escaneos, las fotos y las notas de apariencia nunca cambian esta puntuación.';

  @override
  String get habitRankBronze => 'Bronce';

  @override
  String get habitRankSilver => 'Plata';

  @override
  String get habitRankGold => 'Oro';

  @override
  String get habitRankPlatinum => 'Platino';

  @override
  String get habitRankDiamond => 'Diamante';

  @override
  String get habitRankMaster => 'Maestro';

  @override
  String get dailyHabitChallenge => 'Reto diario';

  @override
  String get dailyHabitChallengeHint => 'Completa un hábito del plan de hoy.';

  @override
  String get weeklyHabitChallenge => 'Reto semanal';

  @override
  String get weeklyHabitChallengeHint =>
      'Completa un hábito en tres días distintos esta semana.';

  @override
  String get seasonHabitChallenge => 'Temporada mensual';

  @override
  String get seasonHabitChallengeHint =>
      'Completa un hábito en doce días distintos este mes.';

  @override
  String get challengeComplete => 'Completado';

  @override
  String get shareHabitCard => 'Compartir tarjeta de progreso';

  @override
  String get shareHabitError =>
      'No se pudo compartir la tarjeta en este dispositivo.';

  @override
  String get shareHabitPreviewHint =>
      'Esta tarjeta incluye tu puntuación de hábitos y tu rango. Omite tu nombre, tus fotos y tus medidas.';

  @override
  String get profileCustomize => 'Personalizar perfil';

  @override
  String get profileAvatar => 'Elegir un avatar';

  @override
  String get profileAvatarStar => 'Estrella';

  @override
  String get profileAvatarMoon => 'Luna';

  @override
  String get profileAvatarLeaf => 'Hoja';

  @override
  String get profileAvatarPeak => 'Montaña';

  @override
  String get profileSaveError =>
      'No se pudo guardar tu perfil. Inténtalo de nuevo.';

  @override
  String get premiumTitle => 'AurenMax Premium';

  @override
  String get premiumPreview => 'Vista previa de planes';

  @override
  String get premiumPreviewNote =>
      'Esta es una vista previa. Aquí no hay compras ni suscripciones.';

  @override
  String get premiumCurrent => 'Tu plan actual';

  @override
  String get premiumFree => 'Gratis';

  @override
  String get premiumTier => 'Premium';

  @override
  String get premiumFreeHabits => 'Hábitos, rutinas y retos diarios';

  @override
  String get premiumFreePhotos =>
      'Escaneos privados, consejos de estilo y comparación de fotos';

  @override
  String get premiumFreeControl =>
      'Almacenamiento local y eliminación de fotos';

  @override
  String get premiumPlanned => 'Funciones Premium previstas';

  @override
  String get premiumPlannedUnavailable => 'No disponible en esta versión';

  @override
  String get premiumMoreStyle =>
      'Más opciones de estilo e informes exportables';

  @override
  String get premiumDeepCoach =>
      'Orientación más amplia opcional con tu consentimiento';

  @override
  String get premiumNoAccount => 'La aplicación actual funciona sin cuenta.';

  @override
  String get premiumBack => 'Volver a AurenMax';

  @override
  String get wellbeingResources => 'Apoyo y bienestar';

  @override
  String get wellbeingResourcesHint =>
      'Recursos locales para los momentos difíciles.';

  @override
  String get wellbeingIntro =>
      'Todo el mundo pasa por épocas difíciles. Mereces apoyo, sin juicios.';

  @override
  String get wellbeingEmergencyTitle => 'Si es una emergencia';

  @override
  String get wellbeingEmergencyBody =>
      'Si crees que podrías hacerte daño o hacer daño a otra persona, llama ahora al número local de emergencias o acude al servicio de urgencias más cercano. Quédate con alguien de confianza.';

  @override
  String get wellbeingTrustedTitle => 'Alguien de confianza';

  @override
  String get wellbeingTrustedBody =>
      'Decirlo en voz alta puede aliviar la carga. Considera hablar con un amigo, un familiar o alguien en quien confíes.';

  @override
  String get wellbeingProfessionalTitle => 'Apoyo profesional';

  @override
  String get wellbeingProfessionalBody =>
      'Un médico, psicólogo o profesional cualificado puede ayudarte. AurenMax no sustituye la atención médica o psicológica.';

  @override
  String get wellbeingFoodTitle => 'Comida e imagen corporal';

  @override
  String get wellbeingFoodBody =>
      'Si los pensamientos sobre la comida, el peso o la apariencia ocupan gran parte de tu día, un profesional cualificado puede apoyarte. Evita las dietas extremas y no te culpes.';

  @override
  String get wellbeingEverydayTitle => 'Pequeños pasos hoy';

  @override
  String get wellbeingEverydayBody =>
      'Intenta dormir, comer con regularidad y moverte un poco. Una pausa ahora es mejor que otro escaneo o medición.';

  @override
  String get wellbeingResourcesNote =>
      'Esta pantalla ofrece apoyo general, no un diagnóstico ni un tratamiento. La aplicación no envía esta información a ningún lugar.';

  @override
  String get wellbeingCheckInTitle => 'Vamos a parar un momento';

  @override
  String get wellbeingCheckInBody =>
      'Has intentado escanear varias veces hoy. Otro resultado no te ayudará ahora. Descansa y vuelve mañana si quieres.';

  @override
  String get wellbeingLearnMore => 'Buscar apoyo';

  @override
  String get wellbeingImOkay => 'Estoy bien';

  @override
  String get wellbeingHistoryTitle => 'Historial de bienestar';

  @override
  String get wellbeingHistoryBody =>
      'Las señales de escaneos repetidos o de mensajes difíciles del coach permanecen en este dispositivo. Puedes eliminarlas en cualquier momento.';

  @override
  String get wellbeingRetentionNote =>
      'Los intentos de escaneo y los avisos para hacer una pausa caducan a las 24 horas. Las señales de seguridad del coach caducan a los 7 días. La app elimina los datos caducados al abrirse y al volver a ella.';

  @override
  String get wellbeingDeleteHistory => 'Eliminar historial de bienestar';

  @override
  String get wellbeingDeleteHistoryConfirm =>
      '¿Eliminar las señales de bienestar y las horas de los intentos de escaneo? Para borrar los mensajes, usa la opción de eliminar el chat en el coach. El tiempo de espera se calcula desde el último escaneo guardado.';

  @override
  String get wellbeingDeleteHistoryDone => 'Historial de bienestar eliminado.';

  @override
  String get wellbeingDeleteHistoryError =>
      'No se pudo eliminar el historial de bienestar. Inténtalo de nuevo.';

  @override
  String get coachDistress =>
      'Gracias por decirlo. Lo que sientes importa y no tienes que cargar con ello solo. Si se vuelve demasiado pesado, habla con alguien de confianza o con un profesional. Si piensas en hacerte daño, contacta con los servicios de emergencia locales.';

  @override
  String get remindersPaused =>
      'Algunos recordatorios guardados están en pausa. Cambia sus horarios o desactívalos para quitar este aviso.';

  @override
  String get reminderScheduleError =>
      'No se pudieron actualizar las notificaciones. Vuelve a abrir la app o cambia el recordatorio de nuevo.';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get backLabel => 'Atrás';

  @override
  String stepOf(String step, String total) {
    return 'Paso $step de $total';
  }

  @override
  String get onboardingPrivateTitle => 'Privado por diseño';

  @override
  String get onboardingPrivateBody =>
      'Tus planes, escaneos y fotos siguen cifrados en tu teléfono.';

  @override
  String get onboardingHabitsTitle => 'Hábitos diarios sencillos';

  @override
  String get onboardingHabitsBody =>
      'Un plan corto, agua y sueño, y una racha que puedas mantener.';

  @override
  String get onboardingProgressTitle => 'Mira tu progreso';

  @override
  String get onboardingProgressBody =>
      'XP, rangos de hábitos e informes de escaneo privados sin presión.';

  @override
  String get profileEdit => 'Editar perfil';

  @override
  String get profileBanner => 'Elige un fondo';

  @override
  String get profileAvatarFlame => 'Llama';

  @override
  String get profileAvatarCrown => 'Corona';

  @override
  String get profileBannerAurora => 'Aurora';

  @override
  String get profileBannerEmber => 'Brasa';

  @override
  String get profileBannerTide => 'Marea';

  @override
  String get profileBannerMidnight => 'Medianoche';

  @override
  String profileLevel(String level) {
    return 'Nivel $level';
  }

  @override
  String get profileLevelLabel => 'Nivel';

  @override
  String get profileTotalXp => 'XP total';

  @override
  String get profileRank => 'Rango actual';

  @override
  String get profileStreak => 'Racha';

  @override
  String get rankProgression => 'Progreso de rango';

  @override
  String get lifetimeRank => 'Rango de hábitos de por vida';

  @override
  String get rankLoadError => 'No se pudo cargar tu rango.';

  @override
  String get rankProgressionHint =>
      'Cada día en que ganas XP por tareas cuenta una vez para tu rango de por vida. Los escaneos y la apariencia nunca influyen.';

  @override
  String get rankLegend => 'Leyenda';

  @override
  String rankNext(String rank) {
    return 'Siguiente: $rank';
  }

  @override
  String rankCredits(String xp, String days) {
    return 'XP por tareas $xp · Días acreditados $days';
  }

  @override
  String rankNextRequirement(String xp, String days) {
    return 'Se necesitan $xp XP y $days días acreditados';
  }

  @override
  String rankRemaining(String xp, String days) {
    return 'XP restantes $xp · Días restantes $days';
  }

  @override
  String get rankTop => 'Has alcanzado el rango más alto.';

  @override
  String get achievementsLocked => 'Bloqueado';

  @override
  String get achievementsUnlocked => 'Desbloqueado';

  @override
  String get achievementsShowAll => 'Ver todo';

  @override
  String get profileMembership => 'Membresía';

  @override
  String get profileFreePlanHint =>
      'Todas las funciones básicas están incluidas sin conexión y sin cuenta.';

  @override
  String get profileSettings => 'Ajustes';

  @override
  String get profilePrivacy => 'Privacidad y datos';

  @override
  String get profilePrivacyLocal =>
      'Tu perfil, planes, escaneos, chat y señales de bienestar siguen cifrados en este teléfono. No hay cuenta ni sincronización en la nube.';

  @override
  String get profileDailyCare => 'Cuidado diario';

  @override
  String get communityEntry => 'Comunidad y retos';

  @override
  String get communityEntryHint =>
      'Retos locales, clasificaciones y vistas previas del perfil';

  @override
  String get communityTitle => 'Comunidad';

  @override
  String get communityIntro =>
      'Retos locales y vistas previas honestas. Las funciones en línea no están conectadas en esta versión.';

  @override
  String get communityPreview => 'Vista previa';

  @override
  String get communityUnavailable => 'No disponible';

  @override
  String get communityNotConnected => 'Sin conexión';

  @override
  String get leaderboardGlobalTitle => 'Clasificación global de XP';

  @override
  String get leaderboardGlobalHint =>
      'Prevista para miembros que se apunten, ordenados por XP de hábitos verificado.';

  @override
  String get leaderboardWeeklyTitle => 'Clasificación semanal';

  @override
  String get leaderboardWeeklyHint =>
      'Este dispositivo suma los XP por tareas de lunes a domingo en hora local. Una futura clasificación en línea usaría XP verificados por el servidor y semanas en UTC.';

  @override
  String get leaderboardUnavailable =>
      'No hay cuentas ni servicio en línea conectados, así que aquí no se muestra ningún otro miembro.';

  @override
  String get leaderboardYourTotalXp => 'Tu XP en este dispositivo';

  @override
  String get leaderboardYourWeekXp => 'Tus XP de la semana local';

  @override
  String get weeklyChallengesTitle => 'Retos semanales';

  @override
  String get weeklyChallengesHint =>
      'Progreso real de tus hábitos en este teléfono.';

  @override
  String get publicProfilePreviewTitle => 'Vista previa del perfil público';

  @override
  String get publicProfilePreviewNote =>
      'Vista previa solo en este dispositivo. Los perfiles públicos y el uso compartido en línea aún no están disponibles, y nada sale de tu teléfono.';

  @override
  String get publicProfileNameFallback => 'Miembro de AurenMax';

  @override
  String get appearanceRankTitle => 'Rango de apariencia';

  @override
  String get appearanceRankNote =>
      'Solo vista previa conceptual. AurenMax no puntúa el atractivo ni clasifica a las personas por su apariencia. Esta función no está disponible y los rangos de hábitos nunca usan escaneos ni fotos.';

  @override
  String get appearanceRankConcept => 'Concepto';
}
