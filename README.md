## バージョン管理について

バージョン管理は tfenv を使用しています。

```
brew install tfenv
tfenv install [version]
tfenv use [version]
```

## ディレクトリ構造について

```
.
├── README.md
├── modules
│   └── gcp
│   └── aws
│       ├── custom // カスタムリソース。設定項目が巨大で、一般化しづらいサービスを作成する場合に使用。ALBなど
│       │   └── alb_cp
│       ├── multiple // 同一リソースだが、設定項目が一般化しづらいサービスを複数作成する場合に使用。ECR、SecretsManager、TargetGroup、IAMロール、Security Group、Lambdaなど
│       │   ├── ecr
│       │   ├── ecs_task_definition
│       │   ├── iam_role
│       │   ├── lambda
│       │   ├── parameter_store
│       │   ├── s3
│       │   ├── secrets_manager
│       │   ├── security_group
│       │   └── target_group
│       ├── service // 複数の異なるリソースを組み合わせて作成するような大きめなサービスで使用。ECS、RDS、VPCなど
│       │   ├── alb_listener
│       │   ├── ecs
│       │   ├── rds
│       │   └── vpc
│       └── unit // シンプルなリソースを作成する場合に使用(目安は2つ以下)。ECR、NATなど
│           ├── acm
│           ├── alb
│           ├── ec2
│           ├── ecr
│           ├── internet_gateway
│           ├── nat
│           ├── route_table
│           └── target_group
├── prd
│   └── variables.tf
│   └── backend.tf
│   └── variables.tf
│   └── versions.tf
└── stg
    ├── aws.tf
    ├── backend.tf
    ├── variables.tf
    └── versions.tf
```
