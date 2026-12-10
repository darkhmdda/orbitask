/// Iconos de Orbitask (Fluent UI System Icons, de Microsoft, licencia MIT).
///
/// Todos los iconos de la app salen de aquí: para cambiar uno, o la familia
/// entera, basta con tocar este archivo. Cada icono es la versión de
/// contorno; los que pueden ir seleccionados (menú, listas, pestañas)
/// tienen además su versión rellena con el sufijo `Filled`.
library;

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppIcons {
  /// Inicio.
  static const IconData home = FluentIcons.home_24_regular;

  /// Inicio (seleccionado).
  static const IconData homeFilled = FluentIcons.home_24_filled;

  /// Hoy (calendario en blanco: `TodayIcon` le pone el día encima).
  static const IconData today = FluentIcons.calendar_empty_24_regular;

  /// Hoy, seleccionado (ver `TodayIcon`).
  static const IconData todayFilled = FluentIcons.calendar_empty_24_filled;

  /// Importantes.
  static const IconData star = FluentIcons.star_24_regular;

  /// Importantes (seleccionado).
  static const IconData starFilled = FluentIcons.star_24_filled;

  /// Completadas.
  static const IconData completed = FluentIcons.checkmark_circle_24_regular;

  /// Completadas (seleccionado).
  static const IconData completedFilled =
      FluentIcons.checkmark_circle_24_filled;

  /// Papelera.
  static const IconData trash = FluentIcons.delete_24_regular;

  /// Papelera (seleccionado).
  static const IconData trashFilled = FluentIcons.delete_24_filled;

  /// Bandeja de entrada.
  static const IconData inbox = FluentIcons.mail_inbox_24_regular;

  /// Bandeja de entrada (seleccionado).
  static const IconData inboxFilled = FluentIcons.mail_inbox_24_filled;

  /// Universidad.
  static const IconData school = FluentIcons.hat_graduation_24_regular;

  /// Universidad (seleccionado).
  static const IconData schoolFilled = FluentIcons.hat_graduation_24_filled;

  /// Proyectos.
  static const IconData computer = FluentIcons.laptop_24_regular;

  /// Proyectos (seleccionado).
  static const IconData computerFilled = FluentIcons.laptop_24_filled;

  /// Compras.
  static const IconData shopping = FluentIcons.cart_24_regular;

  /// Compras (seleccionado).
  static const IconData shoppingFilled = FluentIcons.cart_24_filled;

  /// Ideas.
  static const IconData idea = FluentIcons.lightbulb_24_regular;

  /// Ideas (seleccionado).
  static const IconData ideaFilled = FluentIcons.lightbulb_24_filled;

  /// Objetivos.
  static const IconData target = FluentIcons.target_24_regular;

  /// Objetivos (seleccionado).
  static const IconData targetFilled = FluentIcons.target_24_filled;

  /// Herramientas.
  static const IconData tools = FluentIcons.wrench_24_regular;

  /// Herramientas (seleccionado).
  static const IconData toolsFilled = FluentIcons.wrench_24_filled;

  /// Lista.
  static const IconData list = FluentIcons.task_list_ltr_24_regular;

  /// Lista (seleccionado).
  static const IconData listFilled = FluentIcons.task_list_ltr_24_filled;

  /// Lista sin icono.
  static const IconData folder = FluentIcons.folder_24_regular;

  /// Lista sin icono (seleccionado).
  static const IconData folderFilled = FluentIcons.folder_24_filled;

  /// Nueva lista.
  static const IconData folderAdd = FluentIcons.folder_add_24_regular;

  /// Añadir.
  static const IconData add = FluentIcons.add_24_regular;

  /// Nueva tarea.
  static const IconData addTask = FluentIcons.task_list_add_24_regular;

  /// Cerrar.
  static const IconData close = FluentIcons.dismiss_24_regular;

  /// Aceptar.
  static const IconData check = FluentIcons.checkmark_24_regular;

  /// Quitar.
  static const IconData remove = FluentIcons.subtract_24_regular;

  /// Editar.
  static const IconData edit = FluentIcons.edit_24_regular;

  /// Renombrar.
  static const IconData rename = FluentIcons.rename_24_regular;

  /// Guardar.
  static const IconData save = FluentIcons.save_24_regular;

  /// Más opciones.
  static const IconData more = FluentIcons.more_horizontal_24_regular;

  /// Buscar.
  static const IconData search = FluentIcons.search_24_regular;

  /// Búsqueda sin resultados.
  static const IconData searchEmpty = FluentIcons.search_info_24_regular;

  /// Ajustes.
  static const IconData settings = FluentIcons.settings_24_regular;

  /// Ordenar.
  static const IconData sort = FluentIcons.arrow_sort_24_regular;

  /// Quitar filtros.
  static const IconData filterOff = FluentIcons.filter_dismiss_24_regular;

  /// Sincronizar.
  static const IconData sync = FluentIcons.arrow_sync_24_regular;

  /// Recargar.
  static const IconData refresh = FluentIcons.arrow_clockwise_24_regular;

  /// Sincronizado.
  static const IconData cloudDone = FluentIcons.cloud_checkmark_24_regular;

  /// Sin conexión.
  static const IconData cloudOff = FluentIcons.cloud_off_24_regular;

  /// Datos locales.
  static const IconData storage = FluentIcons.database_24_regular;

  /// Restaurar.
  static const IconData restore = FluentIcons.arrow_undo_24_regular;

  /// Eliminar para siempre.
  static const IconData deleteForever = FluentIcons.delete_dismiss_24_regular;

  /// Vaciar papelera.
  static const IconData deleteSweep = FluentIcons.broom_24_regular;

  /// Hora.
  static const IconData clock = FluentIcons.clock_24_regular;

  /// Recordatorio.
  static const IconData alarm = FluentIcons.clock_alarm_24_regular;

  /// Fecha.
  static const IconData calendar = FluentIcons.calendar_ltr_24_regular;

  /// Fecha personalizada.
  static const IconData calendarEdit = FluentIcons.calendar_edit_24_regular;

  /// Rango de fechas.
  static const IconData calendarRange = FluentIcons.calendar_date_24_regular;

  /// Sin fecha.
  static const IconData calendarCancel = FluentIcons.calendar_cancel_24_regular;

  /// Avisos.
  static const IconData notifications = FluentIcons.alert_24_regular;

  /// Avisos (seleccionado).
  static const IconData notificationsFilled = FluentIcons.alert_24_filled;

  /// Avisos activos.
  static const IconData notificationsActive = FluentIcons.alert_on_24_regular;

  /// Adjuntar.
  static const IconData attach = FluentIcons.attach_24_regular;

  /// Descargar.
  static const IconData download = FluentIcons.arrow_download_24_regular;

  /// Ver.
  static const IconData visibility = FluentIcons.eye_24_regular;

  /// Ocultar.
  static const IconData visibilityOff = FluentIcons.eye_off_24_regular;

  /// Archivo.
  static const IconData file = FluentIcons.document_24_regular;

  /// PDF.
  static const IconData pdf = FluentIcons.document_pdf_24_regular;

  /// Imagen.
  static const IconData image = FluentIcons.image_24_regular;

  /// Foto.
  static const IconData camera = FluentIcons.camera_24_regular;

  /// Descripción.
  static const IconData notes = FluentIcons.text_description_24_regular;

  /// Subtareas.
  static const IconData checklist = FluentIcons.task_list_square_ltr_24_regular;

  /// Prioridad.
  static const IconData flag = FluentIcons.flag_24_regular;

  /// Prioridad alta.
  static const IconData priorityHigh = FluentIcons.chevron_up_24_regular;

  /// Prioridad media.
  static const IconData priorityMedium =
      FluentIcons.line_horizontal_1_24_regular;

  /// Prioridad baja.
  static const IconData priorityLow = FluentIcons.chevron_down_24_regular;

  /// Arrastrar.
  static const IconData dragHandle =
      FluentIcons.re_order_dots_vertical_24_regular;

  /// Desplegar.
  static const IconData expand = FluentIcons.chevron_down_24_regular;

  /// Desplegable.
  static const IconData dropdown = FluentIcons.caret_down_24_regular;

  /// Continuar.
  static const IconData arrowForward = FluentIcons.arrow_right_24_regular;

  /// Perfil.
  static const IconData person = FluentIcons.person_24_regular;

  /// Perfil (seleccionado).
  static const IconData personFilled = FluentIcons.person_24_filled;

  /// Crear cuenta.
  static const IconData personAdd = FluentIcons.person_add_24_regular;

  /// Nombre visible.
  static const IconData badge = FluentIcons.contact_card_24_regular;

  /// Username.
  static const IconData mention = FluentIcons.mention_24_regular;

  /// Correo.
  static const IconData mail = FluentIcons.mail_24_regular;

  /// Contraseña.
  static const IconData lock = FluentIcons.lock_closed_24_regular;

  /// Cambiar contraseña.
  static const IconData password = FluentIcons.password_24_regular;

  /// Recuperar contraseña.
  static const IconData lockReset = FluentIcons.key_reset_24_regular;

  /// Entrar.
  static const IconData login = FluentIcons.person_arrow_right_24_regular;

  /// Cerrar sesión.
  static const IconData logout = FluentIcons.sign_out_24_regular;

  /// Seguridad.
  static const IconData shield = FluentIcons.shield_24_regular;

  /// Tema.
  static const IconData palette = FluentIcons.color_24_regular;

  /// Tema (seleccionado).
  static const IconData paletteFilled = FluentIcons.color_24_filled;

  /// Tema claro.
  static const IconData lightMode = FluentIcons.weather_sunny_24_regular;

  /// Tema claro (seleccionado).
  static const IconData lightModeFilled = FluentIcons.weather_sunny_24_filled;

  /// Tema oscuro.
  static const IconData darkMode = FluentIcons.weather_moon_24_regular;

  /// Información.
  static const IconData info = FluentIcons.info_24_regular;

  /// Información (seleccionado).
  static const IconData infoFilled = FluentIcons.info_24_filled;

  /// Aviso.
  static const IconData warning = FluentIcons.warning_24_regular;

  /// Resumen.
  static const IconData stats = FluentIcons.data_bar_vertical_24_regular;

  /// Captura rápida.
  static const IconData bolt = FluentIcons.flash_24_regular;

  /// Captura rápida (seleccionado).
  static const IconData boltFilled = FluentIcons.flash_24_filled;

  /// Tema.
  static const IconData heart = FluentIcons.heart_24_regular;

  /// Tema (seleccionado).
  static const IconData heartFilled = FluentIcons.heart_24_filled;

  /// Tema Rimuru.
  static const IconData drop = FluentIcons.drop_24_regular;

  /// Tema Rimuru (seleccionado).
  static const IconData dropFilled = FluentIcons.drop_24_filled;

  /// Tema Itsuki.
  static const IconData leaf = FluentIcons.leaf_two_24_regular;

  /// Tema Itsuki (seleccionado).
  static const IconData leafFilled = FluentIcons.leaf_two_24_filled;

  /// Tema Rem.
  static const IconData snowflake = FluentIcons.weather_snowflake_24_regular;

  /// Tema Rem (seleccionado).
  static const IconData snowflakeFilled =
      FluentIcons.weather_snowflake_24_filled;

  /// Tema Senku.
  static const IconData science = FluentIcons.beaker_24_regular;

  /// Tema Senku (seleccionado).
  static const IconData scienceFilled = FluentIcons.beaker_24_filled;

  /// Tema Eren.
  static const IconData wind = FluentIcons.weather_squalls_24_regular;

  /// Tema Eren (seleccionado).
  static const IconData windFilled = FluentIcons.weather_squalls_24_filled;

  /// Punto.
  static const IconData circle = FluentIcons.circle_24_regular;

  /// Punto (seleccionado).
  static const IconData circleFilled = FluentIcons.circle_24_filled;
}
