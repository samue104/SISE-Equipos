# EA2 - SISE Equipos

Proyecto base más infraestructura para completar la Evaluación Aplicativa 2. Evidencias y reporte son plantillas: aún no representan ejecuciones.

## Requisitos

Docker Desktop/Compose con socket Docker para LocalStack y Lambdas, Terraform >=1.5, Python 3.12, Git y Kubernetes local. GitHub Actions requiere runner autoalojado conectado al Docker Engine local; Jenkins requiere agente con Docker, Terraform y Python.

La evaluación exige que las pruebas y sustentación sean propias. Guarda comandos, salidas y capturas reales en evidencias/E01-E10. No publiques secretos ni state Terraform.

El ZIP base trae metadatos Git sin commits. Antes de pedir un SHA, crea el primer commit:

   git status
   git add -A
   git commit -m "Preparar EA2 SISE Equipos"

Configura un remoto GitHub para Actions/Jenkins y sube la rama cuando el docente permita
usar ese repositorio. No incluyas state, planes, .env ni secretos.

## Contrato

Se conserva el código base. Lambda: lambda/app.py, handler app.handler y ZIP con app.py en raíz. DynamoDB: ea2-prestamos, clave id String. Lambda usa TABLE_NAME y DDB_ENDPOINT; frontend usa API_BASE_URL.

## Despliegue local (PowerShell)

Desde esta carpeta:

1. docker compose up -d floci
2. terraform -chdir=terraform init
3. terraform -chdir=terraform fmt -recursive
4. terraform -chdir=terraform validate
5. terraform -chdir=terraform plan -out=tfplan
6. terraform -chdir=terraform apply tfplan
7. terraform -chdir=terraform output

Terraform conecta por defecto a http://localhost:14566. Si FLOCI usa otro puerto, pasa -var='floci_endpoint=http://localhost:PUERTO'. El ZIP generado contiene app.py en la raíz. terraform init genera .terraform.lock.hcl; consérvalo.

8. $env:API_BASE_URL = (terraform -chdir=terraform output -raw frontend_api_base_url)
9. docker compose up -d --build frontend
10. Abre http://localhost:18080. /healthz comprueba solo el frontend; /api/health comprueba integración.

Usa datos ficticios, crea un préstamo y consulta el mismo ID. Smoke HTTP de seis casos:
./scripts/smoke.ps1 -BaseUrl http://localhost:18080/api

## Docker y Kubernetes

Imagen: docker build -t ea2-frontend:dev .
En k8s/configmap.yaml sustituye el marcador API ID con
terraform -chdir=terraform output -raw kubernetes_api_base_url.
Luego kubectl apply -f k8s/, kubectl -n ea2 rollout status deployment/frontend,
kubectl -n ea2 get pods,svc y kubectl -n ea2 port-forward svc/frontend 18080:8080.
Abre http://localhost:18080 y prueba alta/consulta. Ajusta endpoint/imagen si el contexto
del laboratorio difiere. Readiness /healthz no demuestra persistencia.

## CI

El workflow usa runner [self-hosted, ea2-local]. Jenkinsfile usa agente ea2-local.
Ajusta labels al agente preparado por el docente. Ambos flujos detienen despliegue
dependiente ante errores.

Respuestas_Teoria.md contiene las alternativas. Informe_EA2.md es plantilla para completar
con resultados reales y exportar a PDF. Evidencias E01-E10 son recordatorios, no pruebas.
