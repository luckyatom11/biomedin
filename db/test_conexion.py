import os
from dotenv import load_dotenv
import psycopg2

# 1. Cargar las variables del archivo .env
load_dotenv("config/.env")

try:
    # 2. Conectar usando la cadena DATABASE_URL
    conexion = psycopg2.connect(os.getenv("DATABASE_URL"))

    # 3. Crear un "cursor" para ejecutar consultas
    cursor = conexion.cursor()

    # 4. Consultar cuántos análisis hay en el catálogo
    cursor.execute("SELECT count(*) FROM public.catalogo_analisis;")
    total = cursor.fetchone()[0]
    print(f"Conexión exitosa. El catálogo tiene {total} análisis.")

    cursor.close()
    conexion.close()
except Exception as e:
    print("Error de conexión:", e)