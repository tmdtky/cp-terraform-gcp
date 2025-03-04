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
├── modules // モジュール
│   └── gcp
│   └── aws
│       ├── ecr
│       ├── iam_role
│       ├── lambda
│       ├── parameter_store
│       ├── s3
│       ├── secrets_manager
│       ├── security_group
│       └── target_group
├── prd
│   └── variables.tf // ローカル変数やシークレット変数を定義
│   └── backend.tf // tfstateファイルの保存先を設定
│   └── versions.tf // Terraformのバージョンやプロバイダーのバージョンを設定
│   └── aws.tf // AWSリソースを定義
│   └── .envrc // ローカル環境用のenvファイル
└── stg
    ├── aws.tf
    ├── backend.tf
    ├── variables.tf
    └── versions.tf
    └── .envrc
```
