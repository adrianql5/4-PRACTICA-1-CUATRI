import os
import time
import redis
from flask import Flask

# Crea una aplicación web Flask.
app = Flask(__name__)

# Crea un cliente Redis para conectarse al servidor 'redis-server'
# a través del puerto 6379.
cache = redis.Redis(host='redis-servidor', port=6379,
                    password=os.environ.get('REDIS_PASSWORD'))

def get_hit_count():
    # Número máximo de reintentos si falla la conexión con Redis.
    retries = 5
    # Repite la operación hasta que tenga éxito o se agoten
    # los reintentos.
    while True:
        try:
            # Incrementa en una unidad el contador 'hits' almacenado
            # en Redis y devuelve su nuevo valor.
            return cache.incr('hits')

        except redis.exceptions.ConnectionError as exc:
            # Si se han agotado los reintentos, propaga la excepción.
            if retries == 0:
                raise exc
            # Decrementa el número de reintentos disponibles.
            retries -= 1
            # Espera medio segundo antes de volver a intentarlo.
            time.sleep(0.5)

# Asocia la ruta raíz ('/') de la aplicación con la función hello().
# Cuando un cliente accede a esta ruta mediante una petición HTTP,
# Flask ejecuta dicha función.
@app.route('/')
def hello():
    # Incrementa el contador de accesos y obtiene su nuevo valor.
    count = get_hit_count()
    # Devuelve una respuesta HTTP con el número de accesos registrados.
    return 'Hola mundo MODIFICADO! Has accedido a la web {} veces\n'.format(count)
