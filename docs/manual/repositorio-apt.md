# Repositorio APT y actualizaciones

Los equipos con Blaro-UDIT tienen configurado el repositorio propio (`/etc/apt/sources.list.d/blaro-udit.sources`, instalado por `udit-base`), así que reciben las nuevas versiones con:

```bash
sudo apt update && sudo apt upgrade
```

## Cómo se publica

1. Se sube la versión (`VERSION`) y se anota el CHANGELOG.
2. Al fusionar en `main` (o al etiquetar `vX.Y.Z`), GitHub Actions construye los `.deb`, genera el repositorio con **reprepro**, lo **firma** con la clave de Blaro-UDIT y lo publica en GitHub Pages (`/apt`).
3. A mano: `make repo` deja el repositorio en `apt/public`.
4. **Mientras GitHub no tenga el secreto** `APT_GPG_PRIVATE_KEY`, se publica desde el PC (es como se publicaron la 0.4.0 y la 0.4.1):

   ```bash
   git worktree add ../blaro-udit-pages gh-pages          # una sola vez
   tools/publicar-apt.sh ../blaro-udit-pages              # en WSL; firma con .secrets/ en un anillo temporal
   cd ../blaro-udit-pages && git add -A && git commit -m "Repositorio APT X.Y.Z" && git push
   ```

## La clave de firma

- Huella: `D339 3800 FAAD 71C3 397D  6846 C3E0 0A8D 0487 A356` (Ed25519, caduca en 2031).
- La pública va en `udit-base` (`/usr/share/keyrings/blaro-udit.gpg`) y en `https://…/apt/blaro-udit.gpg`.
- La **privada** no está en el repositorio: va en el secreto `APT_GPG_PRIVATE_KEY` de GitHub y en una copia segura del responsable. Si se pierde, se genera otra, se publica una versión de `udit-base` con la nueva clave pública y los equipos la reciben con la última actualización firmada con la antigua.

## Prueba de actualización (criterio RF-09)

1. En un equipo instalado con la versión X.Y.Z: `apt policy udit-base`.
2. Publica X.Y.Z+1 (por ejemplo, un cambio en `blaro-ayuda`).
3. En el equipo: `sudo apt update && sudo apt upgrade` → `apt policy udit-base` muestra la nueva versión y `blaro-ayuda` el cambio.

Hecha el 14/12/2026 en el robot instalado: de 0.4.0 a 0.4.1 los seis paquetes `udit-*` (ver `docs/pruebas/v0.4.0/resultados.md`).
