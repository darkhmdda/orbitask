# Notas de release

Cada archivo `<etiqueta>.md` (por ejemplo `v0.27-dev.md` o `v1.2.0.md`) es el texto de esa release en GitHub. Los workflows de release lo ponen solos al crear el borrador (ver `.github/scripts/release_draft.sh`), así que para publicar basta con abrir el borrador y pulsar **Publish release**.

- Las notas se escriben en el mismo PR que el cambio, antes de lanzar los workflows: el workflow lee el archivo de la rama que compila.
- En español y en Markdown. Las de prueba empiezan por `> ⚠️ **Versión de prueba (pre-release).**`.
- Si falta el archivo, el borrador se crea igual con un texto provisional y el workflow avisa en el log.
