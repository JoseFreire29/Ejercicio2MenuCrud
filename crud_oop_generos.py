import pyodbc
import json


class GestorGeneros:

    def __init__(self):
        try:
            with open('config.json', 'r') as archivo_config:
                config = json.load(archivo_config)

            controlador_odbc = config['controlador_odbc']
            name_server = config['name_server']
            database = config['database']
            username = config['username']
            password = config['password']

            self.connection_string = (
                f'DRIVER={controlador_odbc};'
                f'SERVER={name_server};'
                f'DATABASE={database};'
                f'UID={username};'
                f'PWD={password};'
                f'TrustServerCertificate=yes;'
            )

            self.conexion = pyodbc.connect(self.connection_string)
            print("Conexión exitosa a SQL Server.")

        except Exception as e:
            print("Error al conectar con SQL Server:")
            print(e)
            self.conexion = None

    def consultar_generos(self):
        try:
            cursor = self.conexion.cursor()
            cursor.execute("{CALL Catalogo.sp_ConsultarGeneros}")

            rows = cursor.fetchall()

            print("\n--- LISTADO DE GÉNEROS ---")
            for row in rows:
                print(row)

        except Exception as e:
            print("Error al consultar géneros:")
            print(e)

    def insertar_genero(self):
        try:
            nombre = input("Ingrese nombre del género: ")

            cursor = self.conexion.cursor()
            cursor.execute(
                "{CALL Catalogo.sp_InsertarGenero (?)}",
                (nombre,)
            )

            self.conexion.commit()
            print("Género insertado correctamente.")

        except Exception as e:
            print("Error al insertar género:")
            print(e)

    def actualizar_genero(self):
        try:
            idgenero = int(input("Ingrese ID del género a actualizar: "))
            nombre = input("Ingrese nuevo nombre del género: ")

            cursor = self.conexion.cursor()
            cursor.execute(
                "{CALL Catalogo.sp_ActualizarGenero (?, ?)}",
                (idgenero, nombre)
            )

            self.conexion.commit()
            print("Género actualizado correctamente.")

        except Exception as e:
            print("Error al actualizar género:")
            print(e)

    def eliminar_genero(self):
        try:
            idgenero = int(input("Ingrese ID del género a eliminar: "))

            cursor = self.conexion.cursor()
            cursor.execute(
                "{CALL Catalogo.sp_EliminarGenero (?)}",
                (idgenero,)
            )

            self.conexion.commit()
            print("Género eliminado correctamente.")

        except Exception as e:
            print("Error al eliminar género:")
            print(e)

    def ejecutar_menu(self):
        if self.conexion is None:
            print("No hay conexión con la base de datos.")
            return

        while True:
            print("\n\t** SISTEMA CRUD STREAMFLOWDB - GÉNEROS **")
            print("\t1. Crear registro")
            print("\t2. Consultar registros")
            print("\t3. Actualizar registro")
            print("\t4. Eliminar registro")
            print("\t5. Salir")

            opcion = input("\nSeleccione una opción: ")

            if opcion == "1":
                self.insertar_genero()
            elif opcion == "2":
                self.consultar_generos()
            elif opcion == "3":
                self.actualizar_genero()
            elif opcion == "4":
                self.eliminar_genero()
            elif opcion == "5":
                print("Programa finalizado.")
                self.conexion.close()
                break
            else:
                print("Opción incorrecta.")


gestor = GestorGeneros()
gestor.ejecutar_menu()