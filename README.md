## arquitectura
Una base de datos postgresql conectada a un mcp que se encarga de ejecutar las
consultas y devolver los resultados.
La base de datos se encuentra en docker 5454:5432, postgres/postgres123, dbname:
northwind
Instalar el modelo MCPSERVER
que permite acceder a bases de datos en postgres.

La web es nextjs 16 y esta creada en web.

## el modelo llm que vamos a usar es el de anthropic claude 3.7 sono
{
"modet： "claude-3-7-sonnet-20250219"，
"provider": "anthropic",
"api_key": "sk-ant-ap103-123456789@"
}
..
## el la home de la web tendremos un textarea grande para escribir la consulta
y un boton para ejecutarla.
Cuando se ejecute la consulta, se mostrara el resultado en una tabla con los
campos y valores.