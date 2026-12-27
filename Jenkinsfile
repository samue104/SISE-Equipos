pipeline {
  agent { label 'ea2-local' }
  options { timestamps(); disableConcurrentBuilds() }
  stages {
    stage('Checkout and SHA') {
      steps { checkout scm; powershell 'git rev-parse HEAD' }
    }
    stage('Unit tests') {
      steps { powershell 'python -m unittest discover -s tests -v' }
    }
    stage('Package Lambda') {
      steps {
        powershell '''
          python -c "import zipfile; z=zipfile.ZipFile('lambda.zip','w',zipfile.ZIP_DEFLATED); z.write('lambda/app.py','app.py'); z.close()"
          python -c "import zipfile; z=zipfile.ZipFile('lambda.zip'); assert 'app.py' in z.namelist()"
        '''
      }
    }
    stage('Emulator') { steps { powershell 'docker compose up -d floci' } }
    stage('Terraform') {
      steps {
        powershell '''
          terraform -chdir=terraform init -input=false
          terraform -chdir=terraform fmt -check -recursive
          terraform -chdir=terraform validate
          terraform -chdir=terraform plan -input=false -out=tfplan
          terraform -chdir=terraform apply -input=false -auto-approve tfplan
        '''
      }
    }
    stage('Docker and smoke') {
      steps {
        powershell '''
          $env:API_BASE_URL = terraform -chdir=terraform output -raw frontend_api_base_url
          docker compose up -d --build frontend
          ./scripts/smoke.ps1 -BaseUrl http://localhost:18080/api
        '''
      }
    }
  }
  post {
    always {
      archiveArtifacts artifacts: 'lambda.zip', allowEmptyArchive: false
      powershell 'git rev-parse HEAD'
    }
  }
}
