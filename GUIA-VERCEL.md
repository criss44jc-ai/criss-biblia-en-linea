# Biblia Paralela en Vercel: guía paso a paso

Este paquete ya viene listo para Vercel. Contenido:

- `www/` — la aplicación (página única, ícono, manifiesto y service worker para instalarla en el celular).
- `vercel.json` — configuración: publica la carpeta `www/` y evita que se guarde una versión vieja de la app.
- `supabase.sql` — tablas y permisos para cuentas, administrador, notas, estudios, paralelos, imágenes e ilustraciones.
- `apk/` — solo si más adelante quieres generar el APK de Android.

La app funciona sin servidor (modo local). Para cuentas, administrador y datos compartidos necesitas Supabase (pasos 1 y 2).

## 1. Crear el servidor (Supabase, ~20 min)
1. Entra a **supabase.com**, crea un proyecto y guarda la contraseña de la base de datos.
2. En **SQL Editor**, pega todo `supabase.sql` y ejecútalo. Si te marca que algo "ya existe", ignora ese aviso y revisa que no haya otro error.
3. En **Settings > API** copia la **Project URL** y la **anon public key**. Pégalas en `www/config.js`. Nunca uses la `service_role key`.

## 2. Subir a Vercel
**Opción A (recomendada): con GitHub**
1. Crea un repositorio nuevo en GitHub (puede ser privado) y sube TODO el contenido de esta carpeta (`www`, `vercel.json`, `supabase.sql`, `apk`, `.gitignore`). El archivo `www/index.html` pesa ~12 MB; la subida por navegador acepta hasta 25 MB por archivo, así que sirve.
2. En **vercel.com/new**, elige "Import" y selecciona el repositorio.
3. Deja el *Framework Preset* en **Other**. No cambies nada más: `vercel.json` ya indica que no hay compilación y que se publica `www/`.
4. Pulsa **Deploy**. En ~1 minuto tendrás una dirección `https://tu-proyecto.vercel.app`.

**Opción B: con la línea de comandos**
```
npm i -g vercel
vercel login
vercel          # primera vez: responde las preguntas (acepta los valores por defecto)
vercel --prod   # publica la versión final
```
Ejecuta los comandos dentro de esta carpeta (donde está `vercel.json`).

## 3. Conectar Supabase con tu dirección de Vercel
En Supabase, **Authentication > URL Configuration**:
- **Site URL:** `https://tu-proyecto.vercel.app` (o tu dominio propio).
- **Redirect URLs:** agrega la misma dirección.
Revisa en **Authentication > Providers > Email** que la confirmación por correo esté activa y los límites de envío del plan gratuito.

## 4. Hacerte administrador
1. Abre tu dirección, ve a **Cuenta > Crear cuenta** y confirma el correo.
2. En Supabase, **SQL Editor**, ejecuta (con tu correo):
   `update public.profiles set role = 'admin' where email = 'tu@correo.com';`
3. Cierra sesión y vuelve a entrar. Verás: formulario de contenido y banco de imágenes en **Inicio**, agregar paralelos en **Paralelos** y agregar ilustraciones en **Leer**.

## 5. Instalarla en el celular
- **Android (Chrome):** abre tu dirección, menú ⋮ y **Instalar aplicación**.
- **iPhone (Safari):** **Compartir > Añadir a pantalla de inicio**.
Tras la primera carga funciona sin internet (la Biblia y los estudios), aunque las cuentas y lo compartido necesitan conexión.

## 6. Actualizar la app
Cambia los archivos y vuelve a publicar: con GitHub basta con subir el cambio (Vercel despliega solo); con la línea de comandos, `vercel --prod`. Si instalaste la app en un celular, se actualiza al abrirla con internet.

## 7. Dominio propio (opcional)
En Vercel, **Settings > Domains** del proyecto. Actualiza luego el *Site URL* en Supabase.

## 8. APK de Android (opcional)
Necesitas Node.js y Android Studio. Dentro de la carpeta `apk/`:
```
npm install
npx cap add android
npx cap sync
npx cap open android
```
En Android Studio: **Build > Generate Signed Bundle / APK**. Guarda tu archivo de firma (keystore): sin él no podrás actualizar la app. Cambia `appId` en `apk/capacitor.config.json` por uno propio. Para repartir el APK fuera de la tienda, el usuario debe permitir instalar apps de orígenes desconocidos.

## Antes de publicarla al público
- **Planes de Vercel y Supabase:** revisa los límites y condiciones actuales. El plan gratuito de Vercel (Hobby) está pensado para uso personal y no comercial; si la app tendrá ingresos o uso comercial, revisa si necesitas otro plan.
- **Política de privacidad** pública (recoges correos). Obligatoria en Google Play.
- **Imágenes:** sube solo las que tengas derecho a usar.
- **Revisión del contenido:** las traducciones al español de las 300 palabras más frecuentes, la lista de pasajes paralelos y la "RV actualizada" son adaptaciones mías y conviene que alguien con formación bíblica las revise.
- **Créditos y licencias** (ya aparecen al pie del lector): RV 1909 y KJV (dominio público); hebreo: Open Scriptures Hebrew Bible (CC BY 4.0); griego: Nestle 1904 (dominio público); diccionario Strong de Open Scriptures (CC BY-SA, mantener la misma licencia); referencias cruzadas: OpenBible.info (CC BY); Versión Biblia Libre (CC BY-SA 4.0) y La Biblia en Español Sencillo (CC BY 4.0, AudioBiblia.org / Irma Flores); palabras de Jesús en rojo: kjvstudy.org (licencia ISC, mantener el aviso de Kenneth Reitz).
- **No incluyas la Reina-Valera 1960** sin licencia de sus titulares.
