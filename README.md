# Desafio Aquarela: Implantação de Microserviços no EKS com IaC e Cert-Manager

##  Visão Geral do Projeto

Este repositório documenta e contém o código-fonte para a implantação completa da aplicação de demonstração **Sock Shop** em um cluster **Amazon EKS (Elastic Kubernetes Service)**. O projeto foi desenvolvido como parte do Desafio para vaga de Assistente Cloud, focando na criação de uma infraestrutura robusta, segura e automatizada, utilizando as seguintes tecnologias:

*   **Infraestrutura como Código (IaC):** Terraform para provisionamento de toda a infraestrutura AWS.
*   **Orquestração de Containers:** Kubernetes (EKS) para gerenciar a aplicação Sock Shop.
*   **Rede e Acesso:** Ingress-Nginx para expor o serviço `front-end` e gerenciar o tráfego externo.
*   **Segurança:** Cert-Manager para provisionamento automático de certificados TLS (HTTPS) via Let's Encrypt.

O objetivo principal foi simular um ambiente de produção, enfrentando desafios comuns como conectividade de *worker nodes*, acesso à API do cluster e configuração de TLS de ponta a ponta.

## Arquitetura da Solução

A solução segue um modelo de arquitetura *Cloud Native* e é dividida em duas grandes etapas: Infraestrutura e Aplicação.

| Componente | Tecnologia | Função |
| :--- | :--- | :--- |
| **Infraestrutura** | Terraform (Módulos) | Provisiona a **VPC**, subnets (públicas e privadas), **NAT Gateway** para conectividade de saída, e o cluster **EKS**. |
| **Cluster EKS** | Kubernetes | Orquestra os *microservices* da aplicação Sock Shop. Configurado com *worker nodes* em subnets privadas. |
| **Aplicação** | Sock Shop (Microservices) | Conjunto de serviços de demonstração (Catálogo, Carrinho, Pedidos, etc.) implantados via manifestos Kubernetes. |
| **Acesso Público** | Ingress-Nginx Controller | Provisiona um **AWS Network Load Balancer (NLB)** para ser o ponto de entrada HTTP/HTTPS do cluster. |
| **TLS/Certificado** | Cert-Manager + Let's Encrypt | Automatiza a emissão e renovação de certificados TLS, garantindo o acesso seguro via HTTPS. |

## Pré-requisitos

Para replicar esta implantação, você precisará ter instalado e configurado:

*   [AWS CLI](https://aws.amazon.com/cli/)
*   [Terraform](https://www.terraform.io/downloads) (v1.0+)
*   [kubectl](https://kubernetes.io/docs/tasks/tools/install-kubectl/)
*   Um domínio DNS registrado (ou um serviço como DuckDNS, conforme utilizado no desafio).

##  Guia de Implantação

O processo de implantação é dividido em três etapas principais:

### 1. Provisionamento da Infraestrutura (Terraform)

Os arquivos do Terraform estão localizados em `./terraform-modules`.

1.  **Configurar Variáveis:**
    Edite o arquivo `variables.tf` ou crie um arquivo `terraform.tfvars` para configurar as variáveis de ambiente AWS e o nome do cluster.

2.  **Inicializar e Aplicar:**
    ```bash
    cd ./terraform-modules
    terraform init
    terraform apply
    ```
    Este passo provisionará a VPC, o NAT Gateway e o cluster EKS.

3.  **Configurar Acesso ao Cluster:**
    Após a criação do EKS, configure o `kubectl` para se conectar ao novo cluster.
    ```bash
    aws eks update-kubeconfig --name <NOME_DO_CLUSTER> --region <REGIAO_AWS>
    ```

### 2. Implantação dos Componentes de Plataforma (Ingress e Cert-Manager)

Com o cluster ativo, é necessário instalar os componentes que gerenciarão o tráfego e a segurança.

#### 2.1. Ingress-Nginx Controller

Instale o Ingress Controller, que provisionará o Load Balancer na AWS.

```bash
# Exemplo de instalação via Helm (método recomendado para produção)
# Ou use o manifesto YAML oficial, se preferir.
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/aws/deploy.yaml
```

#### 2.2. Cert-Manager

Instale o Cert-Manager e configure o `ClusterIssuer` para a Let's Encrypt.

1.  **Instalar o Cert-Manager:**
    ```bash
    kubectl create namespace cert-manager
    kubectl apply -f https://github.com/cert-manager/cert-manager/releases/latest/download/cert-manager.yaml
    ```
2.  **Configurar o ClusterIssuer:**
    O `ClusterIssuer` define como o Cert-Manager irá se comunicar com a Let's Encrypt. O arquivo de configuração está em `./k8s/cluster-issuer.yaml`.
    ```bash
    kubectl apply -f ../k8s/cluster-issuer.yaml
    ```

### 3. Implantação da Aplicação Sock Shop

A aplicação de microserviços e o Ingress específico do serviço são implantados em seguida.

1.  **Criar Namespace e Implantar Microserviços:**
    Os manifestos da aplicação Sock Shop estão em `./microservices-demo/deploy/kubernetes/manifests`.
    ```bash
    kubectl apply -f ../microservices-demo/deploy/kubernetes/manifests/00-sock-shop-ns.yaml # Cria o namespace
    kubectl apply -f ../microservices-demo/deploy/kubernetes/manifests/ # Aplica todos os manifestos
    ```

2.  **Configurar DNS e Ingress/Certificado:**
    *   Pegue o endereço externo do Load Balancer provisionado pelo Ingress-Nginx e aponte seu domínio DNS para ele.
    *   Edite o arquivo `./k8s/certificate-sock-shop.yaml` e `./microservices-demo/deploy/kubernetes/manifests/ingress-sock-shop.yaml` para usar o seu domínio.
    *   Aplique os manifestos de certificado e Ingress:
    ```bash
    kubectl apply -f ../k8s/certificate-sock-shop.yaml
    kubectl apply -f ../microservices-demo/deploy/kubernetes/manifests/ingress-sock-shop.yaml
    ```

O Cert-Manager irá automaticamente solicitar o certificado e configurá-lo no Ingress, permitindo o acesso via **HTTPS** no seu domínio.

## Lições Aprendidas e Desafios Técnicos

Durante o desenvolvimento deste desafio, os seguintes pontos técnicos foram cruciais:

| Desafio | Solução Técnica |
| :--- | :--- |
| **Conectividade dos Worker Nodes** | Configuração correta da tabela de rotas nas subnets privadas, direcionando o tráfego de saída (`0.0.0.0/0`) para o **NAT Gateway** na subnet pública. |
| **Acesso à API do Cluster (kubectl)** | O *Endpoint* da API do EKS foi configurado para **acesso público restrito**, permitindo que o IP da máquina local fosse adicionado ao *Security Group* do *Endpoint*. |
| **Rede Interna do Kubernetes** | Instalação e configuração dos *Add-ons* essenciais, como `vpc-cni`, `kube-proxy` e `coredns`, para garantir a comunicação entre Pods e a resolução de DNS dentro do cluster. |
| **HTTPS e TLS** | Utilização do **Cert-Manager** para automatizar o processo de obtenção e renovação de certificados Let's Encrypt, integrando-o ao Ingress-Nginx. |

---

