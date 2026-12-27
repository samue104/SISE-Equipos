# Informe EA2 - SISE Equipos

Completa con resultados reales después de correr el laboratorio. No uses resultados
esperados como evidencia.

## Identificación
- Estudiante/sección: [completar]
- Fecha: [completar]
- SHA: [git rev-parse HEAD]
- Versiones Python/Docker/Terraform/Kubernetes/Jenkins: [completar]

## Arquitectura
Navegador -> frontend/proxy -> API Gateway REST stage dev -> Lambda Python 3.12
(app.handler) -> DynamoDB ea2-prestamos, clave id (String). El frontend recibe
API_BASE_URL; Lambda recibe TABLE_NAME y DDB_ENDPOINT.

## Matriz PO1-PO10
| Punto | Implementación | Resultado y evidencia real |
| --- | --- | --- |
| PO1 | Compose, variables y arquitectura | [E01, SHA, docker compose config] |
| PO2 | Dockerfile y exclusiones | [E02, comando e imagen] |
| PO3 | Recursos Terraform | [E03, init/fmt/validate/plan] |
| PO4 | Apply, Lambda ZIP y servicios | [E04, outputs y comprobación] |
| PO5 | Frontend Docker con API | [E05, alta/consulta] |
| PO6 | Unitarias, ZIP, seis estados HTTP | [E06, resultados] |
| PO7 | Actions | [E07, URL, SHA, logs, artefacto] |
| PO8 | Jenkins | [E08, build, SHA, logs, artefacto] |
| PO9 | Kubernetes | [E09, rollout, Pods/Service, alta/consulta] |
| PO10 | IAM, bloqueo por fallo y corrección | [E10, dos builds/SHA] |

## Seguridad
El rol limita DynamoDB a GetItem/PutItem en la tabla ea2-prestamos y limita logs a esta
función. test/test es solo para el emulador; no acredita seguridad AWS real. [Añadir
observaciones del laboratorio y riesgos que se comprobaron.]

## Incidencias y conclusiones
[Registrar fallas reales, correcciones y qué componentes quedaron probados.]
