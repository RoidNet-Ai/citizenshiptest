/// Spanish strings (US audience, neutral Latin American). Keys match stringsEn.
const stringsEs = <String, String>{
  'appName': 'Examen de Ciudadanía 2027',

  // Onboarding
  'welcomeTitle': 'Aprueba tu examen de ciudadanía americana',
  'welcomeBody':
      'Todas las preguntas oficiales de civismo de USCIS, las reglas reales del examen y herramientas creadas para la entrevista oral.',
  'filingDateTitle': '¿Cuándo presentaste (o presentarás) el Formulario N-400?',
  'filedBefore': 'Antes del 20 de octubre de 2025',
  'filedOnAfter': 'El 20 de octubre de 2025 o después',
  'whichTest2025':
      'Harás el examen de 2025: 20 preguntas orales de un banco de 128, y necesitas 12 respuestas correctas para aprobar.',
  'whichTest2008':
      'Harás el examen de 2008: 10 preguntas orales de un banco de 100, y necesitas 6 respuestas correctas para aprobar.',
  'notSureYet': 'No estoy seguro/a / aún no la presenté',
  'notSureNote':
      'La mayoría de los solicitantes nuevos hacen el examen de 2025. Puedes cambiarlo en cualquier momento en Configuración.',
  'seniorTitle':
      '¿Tienes 65 años o más y más de 20 años como residente permanente?',
  'seniorNote':
      'Puedes estudiar una lista más corta de 20 preguntas y hacer el examen en el idioma que elijas.',
  'stateTitle': '¿En qué estado o territorio vives?',
  'stateNote':
      'Se usa para respuestas que dependen de dónde vives, como la capital de tu estado. Puedes cambiarlo después.',
  'disclaimerTitle': 'Es importante saberlo',
  'disclaimerBody':
      'Esta app no está afiliada a USCIS ni a ninguna agencia del gobierno. '
      'Todas las preguntas y respuestas son los materiales oficiales de estudio de USCIS, que son información pública. '
      'Algunas respuestas cambian tras elecciones o nombramientos; confirma siempre a los funcionarios vigentes en tu entrevista. '
      'La app te muestra dónde verificar.',
  'agreeContinue': 'Entendido - continuar',
  'getStarted': 'Comenzar',
  'next': 'Siguiente',
  'back': 'Atrás',
  'skip': 'Omitir por ahora',

  // Navigation
  'navHome': 'Inicio',
  'navStudy': 'Estudiar',
  'navExam': 'Examen',
  'navStats': 'Progreso',
  'navSettings': 'Ajustes',

  // Home
  'readiness': 'Preparación',
  'masteredOf': 'dominadas',
  'continueStudying': 'Seguir estudiando',
  'practice': 'Práctica',
  'flashcards': 'Tarjetas',
  'mockExam': 'Examen de prueba',
  'mistakes': 'Errores',
  'bookmarks': 'Guardadas',
  'listenMode': 'Escuchar',
  'categories': 'Categorías',
  'dayStreak': 'días seguidos',
  'examsTaken': 'exámenes hechos',
  'passRate': 'tasa de aprobado',
  'rulesShort': 'Examen {0} · {1}/{2} para aprobar',
  'quickActions': 'Acciones rápidas',
  'answersThatChange': 'Respuestas que cambian',
  'answersThatChangeSub':
      'Funcionarios, senadores, tu gobernador: verifica antes de la entrevista',

  // Study
  'studyAll': 'Todas las preguntas',
  'searchQuestions': 'Buscar preguntas',
  'officialAnswers': 'Respuestas oficiales',
  'officialTranslation': 'Traducción oficial de USCIS',
  'myAnswer': 'Mi respuesta',
  'chooseYourAnswer': 'Toca una respuesta para elegirla: aparece primero y la entrevista la lee primero.',
  'tapToReveal': 'Toca para ver las respuestas',
  'starredOnly': 'Lista 65/20',
  'variableAnswer': 'Esta respuesta depende de ti o cambia con el tiempo',

  // Practice
  'practiceTitle': 'Práctica',
  'correct': '¡Correcto!',
  'rightLabel': 'correctas',
  'wrongLabel': 'incorrectas',
  'notQuite': 'No exactamente',
  'acceptableAnswers': 'USCIS acepta estas respuestas:',
  'nextQuestion': 'Siguiente pregunta',
  'finish': 'Terminar',
  'sessionComplete': 'Sesión completada',
  'youAnswered': 'Respondiste',

  // Flashcards
  'knewIt': 'La sabía',
  'didntKnow': 'No la sabía',
  'tapToFlip': 'Toca la tarjeta para ver las respuestas',
  'deckFinished': 'Mazo terminado',
  'restartDeck': 'Reiniciar mazo',

  // Exam
  'examTitle': 'Examen de prueba',
  'examHowItWorks': 'Igual que la entrevista real',
  'examRules2025':
      'El oficial te hace hasta {0} preguntas. Apruebas con {1} respuestas correctas y repruebas con {2} incorrectas. La entrevista se detiene en cuanto apruebas o repruebas.',
  'examRules2008':
      'El oficial te hace hasta 10 preguntas. Apruebas con 6 respuestas correctas.',
  'examRules6520':
      'Te harán hasta 10 preguntas de tu lista especial de 20. Apruebas con 6 respuestas correctas.',
  'startExam': 'Iniciar examen',
  'resumeExam': 'Continuar simulacro',
  'resumeExamSub': '{0} de {1} respondidas',
  'bankShareLine': '{0} preguntas - {1}% del banco',
  'readAloud': 'Leer en voz alta',
  'saveQuestion': 'Guardar pregunta',
  'showAnswers': 'Ver respuestas oficiales',
  'iAnsweredCorrectly': 'Respondí correctamente',
  'iWasWrong': 'Me equivoqué',
  'youPassed': '¡Aprobaste!',
  'youFailed': 'Esta vez no',
  'passMessage':
      'Hoy habrías aprobado el examen de civismo real. Mantén el ritmo hasta tu entrevista.',
  'failMessage':
      'El examen real también se detiene aquí. Repasa tus errores e inténtalo de nuevo: cada vez estás más cerca.',
  'examStoppedEarly':
      'La entrevista terminó antes, exactamente como la real.',
  'tryAgain': 'Intentar de nuevo',
  'reviewMistakes': 'Repasar errores',

  // Mistakes
  'mistakesTitle': 'Errores por repasar',
  'noMistakes': 'No hay errores ahora mismo. Buen trabajo.',
  'clearWhenMastered':
      'Una pregunta sale de esta lista cuando la respondes correctamente dos veces.',

  // Stats
  'statsTitle': 'Tu progreso',
  'byCategory': 'Por categoría',
  'examHistory': 'Historial de exámenes',
  'noExamsYet':
      'Aún no hay exámenes de prueba. Haz uno desde la pestaña Examen.',
  'accuracy': 'Precisión',
  'questionsSeen': 'Preguntas vistas',
  'passed': 'APROBADO',
  'failed': 'NO APROBADO',

  // Officials page
  'officialsTitle': 'Respuestas que cambian',
  'officialsIntro':
      'USCIS pregunta por los funcionarios en el cargo el día de TU entrevista. Cambian tras elecciones y nombramientos. Verifica siempre antes de tu entrevista:',
  'federalNow':
      'Funcionarios federales (página de actualizaciones de USCIS, sept. 2025)',
  'president': 'Presidente',
  'vicePresident': 'Vicepresidente',
  'speaker': 'Presidente de la Cámara de Representantes',
  'chiefJustice': 'Presidente de la Corte Suprema',
  'inYourState': 'En tu estado',
  'stateCapital': 'Capital del estado',
  'yourSenators': 'Tus senadores federales',
  'yourRepresentative': 'Tu representante federal',
  'yourGovernor': 'Tu gobernador(a)',
  'checkAt': 'Verificar en',
  'chooseStateFirst':
      'Elige tu estado en Ajustes para ver aquí las respuestas locales.',
  'dcNote':
      'Washington, D.C. no tiene senadores federales ni representante con voto.',
  'territoryNote':
      'Los territorios no tienen senadores federales; algunos tienen un delegado sin voto.',
  'officialUpdates': 'USCIS: busca actualizaciones del examen',

  // Settings
  'appLanguage': 'Idioma de la app',
  'settingsTitle': 'Ajustes',
  'testSection': 'Tu examen',
  'testVersion': 'Versión del examen',
  'test2025': 'Examen de 2025 (128 preguntas)',
  'test2008': 'Examen de 2008 (100 preguntas)',
  'mode6520label': 'Lista corta 65/20',
  'mode6520sub': 'Estudia solo las 20 preguntas marcadas',
  'stateOfResidence': 'Estado / territorio',
  'displaySection': 'Pantalla',
  'themeLabel': 'Tema',
  'themeSystem': 'Sistema',
  'themeLight': 'Claro',
  'themeDark': 'Oscuro',
  'textSize': 'Tamaño del texto',
  'speechRate': 'Velocidad de lectura',
  'voice': 'Voz',
  'hardestQuestions': 'Preguntas más difíciles',
  'missedTimes': '{0}x fallada',
  'voiceFemale': 'Femenina',
  'voiceMale': 'Masculina',
  'dataSection': 'Tus datos',
  'resetProgress': 'Borrar todo el progreso',
  'resetConfirm':
      'Esto borra tus estadísticas, preguntas guardadas e historial de exámenes en este dispositivo. ¿Continuar?',
  'cancel': 'Cancelar',
  'reset': 'Borrar',
  'aboutSection': 'Acerca de',
  'shareApp': 'Compartir esta app',
  'rateApp': 'Calificar esta app',
  'feedback': 'Enviar comentarios',
  'privacyPolicy': 'Política de privacidad',
  'adsPrivacyOptions': 'Opciones de privacidad de anuncios',
  'termsOfUse': 'Términos de uso',
  'disclaimerEntry': 'Aviso legal y fuentes',
  'version': 'Versión',
  'shareText':
      '¿Estás estudiando para el examen de ciudadanía americana? Esta app tiene todas las preguntas oficiales de USCIS con las reglas reales del examen: ',
  'feedbackSubject': 'Examen de Ciudadanía - comentarios',
  'sourcesBody':
      'Preguntas y respuestas: materiales oficiales de estudio de civismo de USCIS (información pública según las políticas del sitio uscis.gov). '
      'Esta app no está afiliada a USCIS, DHS ni a ninguna agencia del gobierno, ni cuenta con su respaldo. '
      'No se usan imágenes, logotipos ni sellos de USCIS. Confirma siempre en tu entrevista las respuestas que cambian.',

  // Splash
  'loading': 'Preparando tus preguntas...',
  'ready': 'Listo',

  // Reading test
  'readingTest': 'Examen de lectura',
  'readingIntro':
      'En la entrevista real el oficial te muestra una oración en una tableta y te pide leerla en voz alta. Debes leer correctamente 1 de 3 oraciones. Practica con oraciones creadas solo con la lista oficial de vocabulario de USCIS.',
  'readThisSentence':
      'Lee esta oración en voz alta y luego evalúate con honestidad:',
  'iReadIt': 'La leí correctamente',
  'needsPractice': 'Necesita práctica',

  // Writing test
  'writingTest': 'Examen de escritura',
  'writingIntro':
      'En la entrevista real el oficial lee una oración en voz alta y te pide escribirla en una tableta. Debes escribir correctamente 1 de 3 oraciones. Escucha cada oración y escribe lo que oigas. Todas las oraciones usan solo la lista oficial de vocabulario de USCIS.',
  'listenAndWrite': 'Escucha la oración y escribe lo que oigas.',
  'playSentence': 'Reproducir oración',
  'typeWhatYouHear': 'Escribe lo que oigas',
  'checkAnswer': 'Revisar respuesta',

  // N-400 interview practice
  'n400Title': 'Práctica de la entrevista N-400',
  'n400Short': 'Entrevista N-400',
  'whyOfficerAsks': 'Por qué el oficial hace esta pregunta',
  'hearQuestion': 'Escuchar la pregunta',
  'allParts': 'Todas las partes',
  'practiceAnswering':
      'Responde en voz alta con TU información real, como en la entrevista.',
  'previousQuestion': 'Anterior',

  // Explanations
  'whyThisAnswer': 'Por qué esta es la respuesta',

  // Listen mode
  'listenTitle': 'Modo de escucha',

  // Daily plan + reminders
  'studyPlan': 'Plan de estudio',
  'processGuide': 'Guía del proceso',
  'dailyGoalLabel': 'Meta diaria',
  'questionsPerDay': '{0} preguntas al día',
  'dailyReminder': 'Recordatorio diario',
  'reminderSubtitle':
      'Una notificación local al día. Nada sale de tu teléfono.',
  'reminderOff': 'Apagado',
  'reminderDenied':
      'Las notificaciones están desactivadas para esta app. Actívalas en los ajustes del sistema para recibir recordatorios.',
  'reminderTitle': 'Hora de tu práctica de civismo',
  'reminderBody': 'Estudia {0} preguntas hoy para mantener tu racha.',

  // Spoken mock interview
  'spokenInterview': 'Entrevista oral',
  'spokenIntro':
      'La práctica más parecida a la real: la app lee cada pregunta en voz alta, respondes con tu voz, luego escuchas las respuestas oficiales y te evalúas con honestidad.',
  'yourTurn': 'Tu turno: responde en voz alta',
  'hearOfficialAnswers': 'Escuchar las respuestas oficiales',
  'question': 'Pregunta',
  'listenIntro':
      'Práctica manos libres: cada pregunta y sus respuestas oficiales leídas en voz alta, una tras otra. La entrevista real es oral, así que entrenar el oído importa.',
  'playAll': 'Reproducir todas las preguntas',
  'speechSpeed': 'Velocidad',
  'listenFinished': 'Terminaste todo el banco. ¡Bien hecho!',

  // Misc
  'pressBackAgainToExit': 'Pulsa atrás de nuevo para salir',
  'notNow': 'Ahora no',
  'storeUnavailable': 'La tienda no está disponible. Revisa tu conexión e inténtalo de nuevo.',
  'purchaseNotCompleted': 'La compra no se completó.',
  'proActive': 'Pro está activo',
  'restoreNoneFound': 'No se encontraron compras para restaurar.',
  'proWelcomeTitle': 'Oferta de bienvenida: 40% de descuento',
  'proHeadline': 'Entra listo a tu entrevista con Pro',
  'proWelcomeBody': 'Un descuento único, solo para ti. Acceso Pro de por vida a nuestro precio más bajo.',
  'proFeatureMocks': 'Exámenes de práctica ilimitados',
  'proFeatureDrills': 'Ejercicios de áreas débiles',
  'proFeatureReadAloud': 'Modo de lectura en voz alta',
  'proFeatureChallenge': 'Nivel de desafío difícil',
  'proFeatureOffline': 'Funciona totalmente sin conexión',
  'proFeatureRemoveAds': 'Quita todos los anuncios',
  'rewardedMockTitle': 'Un simulacro más',
  'rewardedMockBody': 'Mira un anuncio corto para desbloquear un simulacro extra, o pásate a Pro para simulacros ilimitados.',
  'rewardedWatch': 'Ver anuncio',
  'rewardedGoPro': 'Pasar a Pro',
  'rewardedUnavailable': 'No hay anuncios disponibles ahora. Inténtalo en un momento.',
  'proLifetime': 'De por vida',
  'proYearly': 'Anual',
  'pass1Week': 'Pase de 1 semana',
  'pass1Month': 'Pase de 1 mes',
  'payOnceKeepForever': 'Paga una vez y consérvalo para siempre',
  'billedYearly': 'Se factura una vez al año',
  'proBestValue': 'Mejor valor',
  'passSectionLabel': 'Pases de corto plazo',
  'passDaysAccess': 'Pago único · {0} días de Pro',
  'proWelcomeOff': '40% de descuento',
  'continuePurchase': 'Continuar',
  'restorePurchases': 'Restaurar compras',
  'purchaseLegal': 'El pago se carga a tu cuenta de la tienda. El plan anual es una suscripción que se renueva automáticamente hasta que la canceles en tu cuenta de la tienda. Los pases y el plan de por vida son compras únicas que no se renuevan.',
  'proSection': 'Pro',
  'upgradeToPro': 'Mejorar a Pro',
  'proPassUntil': 'Pro hasta el {0}',
  'goalTitle': 'Tu meta diaria',
  'goalSubtitle': 'Un pequeño hábito diario aprueba el examen.',
  'interviewDateTitle': 'Fecha de la entrevista (opcional)',
  'interviewDateHint': 'Ajustaremos tu plan a esta fecha.',
  'interviewCountdownTitle': 'Cuenta regresiva para la entrevista',
  'interviewInDays': '{0} días para tu entrevista',
  'interviewToday': '¡Tu entrevista es hoy!',
  'interviewTomorrow': '¡Tu entrevista es mañana!',
  'interviewDateEmpty': 'Sin fecha',
  'interviewClear': 'Borrar fecha',
  'mockLimitTitle': 'Ya usaste el examen de práctica gratuito de hoy',
  'mockLimitBody': 'La versión gratuita incluye un examen de práctica completo al día. Mejora a Pro para exámenes ilimitados.',
  'dailyQuestion': 'Pregunta del día',
  'proLockTitle': 'Función Pro',
  'proLockBody': 'Esta función es parte de Pro. Mejora a Pro para desbloquearla.',
  'challengeMode': 'Desafío',
  'challengeRules': 'Una respuesta incorrecta o el tiempo agotado termina la ronda. 15 segundos por pregunta. ¿Hasta dónde llegas?',
  'challengeBest': 'Mejor racha: {0}',
  'challengeOverTitle': 'Fin de la ronda',
  'challengeScore': 'Respondiste {0} seguidas',
  'challengeNewBest': '¡Nueva mejor racha!',
  'playAgain': 'Jugar de nuevo',
  'updateAvailableTitle': 'Actualización disponible',
  'updateAvailableBody': 'Hay una nueva versión ({0}) con mejoras y correcciones. Actualiza ahora para la mejor experiencia.',
  'updateNow': 'Actualizar ahora',
  'updateLater': 'Más tarde',
  'latestVersion': 'Ya tienes la última versión',
  'checkForUpdates': 'Buscar actualizaciones',
  'voiceGrading': 'Calificación por voz',
  'voiceGradingSub': 'Di tu respuesta y la app la califica (solo en inglés)',
  'tapToSpeak': 'Toca el micrófono y di tu respuesta',
  'listeningTapStop': 'Escuchando... toca para detener',
  'heardYou': 'Escuché: "{0}"',
  'verdictCorrect': '¡Correcto!',
  'verdictClose': 'Casi - compara con las respuestas oficiales',
  'verdictWrong': 'No es correcto - compara con las respuestas oficiales',
  'voiceUnavailable': 'El reconocimiento de voz no está disponible en este dispositivo - califícate tú mismo',
  'voiceVariable': 'Esta respuesta cambia (estado/elecciones), así que califícate tú mismo',
  'micPermission': 'Se necesita acceso al micrófono para la calificación por voz',
  'n400FiledBeforeSub': 'N-400 presentada antes del 20 oct 2025',
  'n400FiledOnAfterSub': 'N-400 presentada el/después del 20 oct 2025',
  'privacyOptionsFailed': 'No se pudieron abrir las opciones de privacidad.',
  'freeOpenCount': '{0} de {1} preguntas están abiertas gratis',
  'rewardedUnlock10': 'Mira un video y abre 10 preguntas más',
  'rewardedUnlocked': 'Listo. Se abrieron 10 preguntas más.',
  'arabicExplanation': 'Explicación simple en árabe',
  'journeyTitle': 'Tu camino a la entrevista',
  'journeyLearn': 'Aprende con explicaciones en árabe',
  'journeySpeak': 'Habla en una entrevista de práctica',
  'journeyReadWrite': 'Práctica de lectura y escritura',
  'journeyPlan': 'Plan hasta la fecha de tu entrevista',
  'planIntro': 'Elige la fecha de tu entrevista. Repartimos las preguntas entre tus días, añadimos repaso de tus preguntas débiles y te decimos cuándo hacer una entrevista de práctica.',
  'planPickDate': 'Elegir fecha de la entrevista',
  'planChangeDate': 'Cambiar fecha',
  'planDeleteDate': 'Borrar fecha',
  'planDeleteConfirm': '¿Borrar la fecha de tu entrevista? Tu progreso se queda.',
  'planDaysLeft': 'Faltan {0} días para tu entrevista',
  'planToday': 'Hoy',
  'planLearnNew': 'Aprende {0} preguntas nuevas',
  'planReviewWeak': 'Repasa {0} preguntas débiles',
  'planReadWrite': 'Lectura y escritura: 10 minutos',
  'planMockToday': 'Haz hoy una entrevista oral de práctica',
  'planMockIn': 'Próxima entrevista oral de práctica en {0} días',
  'planAllMastered': 'Dominas todas las preguntas. Sigue repasando las débiles.',
  'planPerDay': 'Unas {0} preguntas al día para terminar a tiempo',
};
