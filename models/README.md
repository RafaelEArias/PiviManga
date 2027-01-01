# Modelos de mejora de imagen

`models.json` es la lista que lee la app. Los archivos están en la release `models-mangajanai-v1`.

- **Origen:** [MangaJaNai V1](https://github.com/the-database/MangaJaNai) de the-database, modelos 2x ESRGAN.
- **Licencia:** [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/): solo uso no comercial, con atribución.
- **Cambios:** convertidos a Core ML con precisión de 16 bits (`Tools/upscaling`, workflow `upscaling-models.yml`).
- **Elección:** el modelo cuya altura se parezca más a la de las páginas originales.
- **Falta 1400p:** su conversión a 16 bits superó por poco el margen de precisión de la prueba
  (diferencia media 0,00513; límite 0,005), así que no se publica.
