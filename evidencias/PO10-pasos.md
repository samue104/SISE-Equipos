# PO10 - pasos de demostración en laboratorio

1. Guarda el SHA y confirma el pipeline verde inicial.
2. En una rama de práctica, agrega temporalmente una prueba unitaria que falle con
   una aserción deliberada. No la mezcles en la entrega final.
3. Ejecuta el pipeline y guarda URL/build, SHA y log que muestre la etapa de tests fallida
   y las etapas dependientes omitidas.
4. Retira solo la aserción deliberada, vuelve a ejecutar tests y pipeline.
5. Guarda el SHA corregido, URL/build verde y artefacto; enlaza ambas ejecuciones en E10.
6. Confirma que no se incluyeron credenciales ni state Terraform.

No marques este criterio realizado hasta haber guardado los resultados reales.
