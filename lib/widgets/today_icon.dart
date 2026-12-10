import 'package:material_ui/material_ui.dart';

import '../core/app_icons.dart';

/// Icono de «Hoy»: el calendario en blanco de Fluent con el número del día.
///
/// Toma el tamaño y el color del `IconTheme`, como un `Icon` normal, así que
/// sigue al tema y al estado seleccionado igual que los demás iconos. Con
/// [filled], el calendario va relleno y el número en un color que contrasta.
class TodayIcon extends StatelessWidget {
  const TodayIcon({super.key, this.filled = false, this.now});

  final bool filled;

  /// Fecha que se muestra; por defecto, la de hoy. Sirve para las pruebas.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final size = iconTheme.size ?? 24;
    final color = iconTheme.color ?? Theme.of(context).colorScheme.onSurface;
    final numberColor = filled
        ? (ThemeData.estimateBrightnessForColor(color) == Brightness.dark
              ? Colors.white
              : Colors.black)
        : color;
    final day = (now ?? DateTime.now()).day;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            filled ? AppIcons.todayFilled : AppIcons.today,
            size: size,
            color: color,
          ),
          // El número va en la parte baja del calendario, bajo la franja.
          Positioned(
            left: 0,
            right: 0,
            top: size * 0.36,
            child: Text(
              '$day',
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontSize: size * (day < 10 ? 0.42 : 0.38),
                height: 1,
                fontWeight: FontWeight.w700,
                color: numberColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
