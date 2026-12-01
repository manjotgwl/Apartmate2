// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'OpenDoor';

  @override
  String get language => 'Idioma';

  @override
  String get systemDefault => 'Predeterminado del sistema';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Español';

  @override
  String get refresh => 'Actualizar';

  @override
  String get refreshFriends => 'Actualizar amigos';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get signUp => 'Crear cuenta';

  @override
  String get email => 'Correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get phoneNumber => 'Número de teléfono';

  @override
  String get confirmPassword => 'Confirmar contraseña';

  @override
  String get enterEmail => 'Introduce tu correo electrónico';

  @override
  String get enterPassword => 'Introduce tu contraseña';

  @override
  String get enterPhoneNumber => 'Introduce tu número de teléfono';

  @override
  String get phoneCountryCode => 'Introduce un número con código de país';

  @override
  String get passwordMinLength =>
      'La contraseña debe tener al menos 8 caracteres';

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get unknownErrorTryAgain => 'Error desconocido, inténtalo de nuevo';

  @override
  String get dontHaveAccount => '¿Aún no tienes una cuenta? Regístrate';

  @override
  String get checkEmailConfirmation =>
      'Revisa tu correo para confirmar la cuenta.';

  @override
  String get noInternetConnection => 'Sin conexión a Internet';

  @override
  String get connectToInternet => 'Conéctate a Internet.';

  @override
  String get home => 'Inicio';

  @override
  String get forum => 'Foro';

  @override
  String get events => 'Eventos';

  @override
  String get profile => 'Perfil';

  @override
  String get upcomingEvents => 'Próximos eventos';

  @override
  String get noUpcomingEvents => 'Aún no hay próximos eventos';

  @override
  String get meetNeighbors => 'Conoce a tus vecinos';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '1 persona',
      zero: 'Ninguna persona',
    );
    return '$_temp0';
  }

  @override
  String get noRecommendations => 'Aún no hay recomendaciones. ¡Vuelve pronto!';

  @override
  String get skip => 'Omitir';

  @override
  String get friends => 'Amigos';

  @override
  String get requestSent => 'Solicitud enviada';

  @override
  String get acceptRequest => 'Aceptar solicitud';

  @override
  String get addFriend => 'Añadir amigo';

  @override
  String get neighbor => 'Vecino';

  @override
  String get requests => 'Solicitudes';

  @override
  String get noRequests => 'No hay solicitudes.';

  @override
  String get accept => 'Aceptar';

  @override
  String get deny => 'Rechazar';

  @override
  String get pending => 'Pendiente';

  @override
  String get noPendingRequests => 'No hay solicitudes pendientes.';

  @override
  String get myFriends => 'Mis amigos';

  @override
  String get noFriends =>
      'Aún no tienes amigos. Toca el corazón en Inicio para añadir personas.';

  @override
  String get noPhoneNumber => 'Sin número de teléfono';

  @override
  String get myProfile => 'Mi perfil';

  @override
  String get profileNotAvailable => 'Perfil no disponible';

  @override
  String get retry => 'Reintentar';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get changePhoto => 'Cambiar foto';

  @override
  String get displayName => 'Nombre visible';

  @override
  String get bio => 'Biografía';

  @override
  String get enterDisplayName => 'Introduce tu nombre visible';

  @override
  String get interests => 'Intereses';

  @override
  String get selectInterests =>
      'Selecciona intereses para conectar con personas similares';

  @override
  String get saveProfile => 'Guardar perfil';

  @override
  String get profileUpdated => '¡Perfil actualizado correctamente!';

  @override
  String get contact => 'Contacto';

  @override
  String get newPost => 'Nueva publicación';

  @override
  String get createPost => 'Crear publicación';

  @override
  String get postType => 'Tipo de publicación';

  @override
  String get offer => 'Oferta';

  @override
  String get request => 'Solicitud';

  @override
  String get title => 'Título';

  @override
  String get description => 'Descripción';

  @override
  String get contactMe => 'Contáctame';

  @override
  String get enterTitle => 'Introduce un título';

  @override
  String get enterDescription => 'Introduce una descripción';

  @override
  String get enterContact => 'Indica cómo pueden contactarte';

  @override
  String get publishPost => 'Publicar';

  @override
  String get unableToCreatePost => 'No se pudo crear la publicación.';

  @override
  String get emptyForum => 'Aún no hay publicaciones. ¡Inicia la conversación!';

  @override
  String get markPostResolved => '¿Marcar esta publicación como resuelta?';

  @override
  String get postRemovedFromForum => 'Se eliminará del foro.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get resolve => 'Resolver';

  @override
  String get postDetails => 'Detalles de la publicación';

  @override
  String get createdThisPost => 'Creaste esta publicación';

  @override
  String get markResolved => 'Marcar como resuelta';

  @override
  String get failedToResolvePost => 'No se pudo resolver la publicación.';

  @override
  String get justNow => 'Ahora mismo';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count días',
      one: 'Hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count horas',
      one: 'Hace 1 hora',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count minutos',
      one: 'Hace 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get createEvent => 'Crear evento';

  @override
  String get editEvent => 'Editar evento';

  @override
  String get create => 'Crear';

  @override
  String get save => 'Guardar';

  @override
  String get saved => 'Guardado.';

  @override
  String get type => 'Tipo';

  @override
  String get date => 'Fecha';

  @override
  String get starts => 'Comienza';

  @override
  String get ends => 'Termina';

  @override
  String get where => 'Lugar';

  @override
  String get placeHelper =>
      'Elige un lugar público, como una cafetería o biblioteca.';

  @override
  String get detailsOptional => 'Detalles (opcional)';

  @override
  String get maxPeople => 'Máximo de personas';

  @override
  String undoField(String field) {
    return 'Deshacer $field';
  }

  @override
  String redoField(String field) {
    return 'Rehacer $field';
  }

  @override
  String get distance => 'Distancia:';

  @override
  String get settings => 'Ajustes';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get noEventsThisDay => 'Aún no hay eventos este día.';

  @override
  String get happeningNow => 'En curso';

  @override
  String get hosting => 'Anfitrión';

  @override
  String get going => 'Asistiré';

  @override
  String get maybe => 'Quizás';

  @override
  String get full => 'Completo';

  @override
  String get join => 'Unirse';

  @override
  String get eventEnded => 'Este evento ha terminado.';

  @override
  String get hostingGoing => 'Eres el anfitrión, así que asistirás.';

  @override
  String get leaveEvent => 'Salir del evento';

  @override
  String get addToCalendar => 'Añadir a Google Calendar';

  @override
  String get addedToCalendar => 'Añadido a Google Calendar.';

  @override
  String get cancelEvent => 'Cancelar evento';

  @override
  String get eventCanceled => 'Evento cancelado.';

  @override
  String get cancelEventForEveryone => '¿Cancelar este evento para todos?';

  @override
  String get keepIt => 'Conservarlo';

  @override
  String get noOneYet => 'Nadie todavía';

  @override
  String get eventTypeCoffee => 'Café';

  @override
  String get eventTypeStudy => 'Estudio';

  @override
  String get eventTypeFood => 'Comida';

  @override
  String get eventTypeErrand => 'Recado';

  @override
  String get eventTypeOther => 'Otro';

  @override
  String get today => 'Hoy';

  @override
  String get tomorrow => 'Mañana';

  @override
  String eventWhen(Object day, Object end, Object start) {
    return '$day, $start - $end';
  }

  @override
  String get distanceUnknown => 'Distancia desconocida';

  @override
  String distanceAway(double miles) {
    return 'A $miles mi';
  }

  @override
  String eventGoing(int going, int max) {
    return '$going de $max asistirán';
  }

  @override
  String get anywhere => 'Cualquier distancia';

  @override
  String radiusMiles(double miles) {
    return '$miles mi';
  }

  @override
  String get locationOff =>
      'La ubicación está desactivada; las distancias están ocultas.';

  @override
  String get allowLocation => 'Permite la ubicación para ver distancias.';

  @override
  String get locationBlocked => 'La ubicación está bloqueada en Ajustes.';

  @override
  String get locationFailed => 'No se pudo encontrar tu ubicación.';

  @override
  String get couldNotFindPlace =>
      'No se encontró el lugar. Prueba una dirección más completa o activa la ubicación.';

  @override
  String get couldNotLoadEvents => 'No se pudieron cargar los eventos.';

  @override
  String get eventFull => 'Este evento está completo.';

  @override
  String get eventHostCannotLeave =>
      'Los anfitriones no pueden salir de su propio evento.';

  @override
  String get eventNotHost => 'Solo el anfitrión puede cambiar este evento.';

  @override
  String get eventInvalidForm => 'Corrige el formulario primero.';

  @override
  String get eventCalendarFailed => 'No se pudo añadir a Google Calendar.';

  @override
  String get eventSaveFailed => 'No se pudo guardar. Comprueba tu conexión.';

  @override
  String get addTitle => 'Añade un título.';

  @override
  String get titleTooLong => 'El título es demasiado largo.';

  @override
  String get addWhere => 'Añade el lugar.';

  @override
  String get detailsTooLong => 'Los detalles son demasiado largos.';

  @override
  String get startInFuture => 'Elige una hora de inicio futura.';

  @override
  String get startWithinDays => 'Elige un día dentro de los próximos 14 días.';

  @override
  String get endAfterStart =>
      'La hora de finalización debe ser posterior al inicio.';

  @override
  String get peopleRange => 'Elige entre 2 y 20 personas.';

  @override
  String get peopleAlreadyGoing => 'Ya hay más personas asistiendo.';

  @override
  String get editTooltip => 'Editar evento';

  @override
  String get cancelTooltip => 'Cancelar evento';

  @override
  String get eventGoingLabel => 'Asistirán';

  @override
  String get eventMaybeLabel => 'Quizás';

  @override
  String get friendLoadFailed => 'No se pudieron cargar los amigos.';

  @override
  String get friendSendFailed => 'No se pudo enviar la solicitud.';

  @override
  String get friendAcceptFailed => 'No se pudo aceptar la solicitud.';

  @override
  String get friendDenyFailed => 'No se pudo rechazar la solicitud.';

  @override
  String get profileLoadFailed => 'No se pudo cargar tu perfil.';

  @override
  String get profileUpdateFailed => 'No se pudo actualizar tu perfil.';

  @override
  String get avatarUpdateFailed => 'No se pudo actualizar tu foto de perfil.';

  @override
  String get peopleLoadFailed => 'No se pudieron cargar las personas.';

  @override
  String get postsLoadFailed => 'No se pudieron cargar las publicaciones.';

  @override
  String get authFailed =>
      'No se pudo iniciar sesión. Comprueba tus datos e inténtalo de nuevo.';

  @override
  String get appLanguage => 'Idioma de la aplicación';

  @override
  String get fieldTitle => 'título';

  @override
  String get fieldDetails => 'detalles';

  @override
  String get fieldContact => 'contacto';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get loading => 'Cargando';

  @override
  String get yourProfilePhoto => 'Tu foto de perfil';

  @override
  String joinEventLabel(String title) {
    return 'Unirse a $title';
  }

  @override
  String acceptFriendLabel(String name) {
    return 'Aceptar a $name';
  }

  @override
  String denyFriendLabel(String name) {
    return 'Rechazar a $name';
  }
}
