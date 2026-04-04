# Postman を使って API をテストできる

## 1. 新規プロジェクト

ローカルにて API のプロジェクトを作成しましょう。サーバーサイドのフレームワーク(Rails等)を学習中の場合、そのフレームワークを使用して新規プロジェクトを作成してください。

次に、以下のエンドポイントを作成してください。エンドポイントが作成できたら、Postman でリクエストを送信してみましょう。

HTTP リクエストは以下の通りです。

- GET /health

HTTP レスポンスは以下の通りです。

```js
{
  "status": "success"
}
```

- - -

コマンド:railsプロジェクト作成
```
rails new my_api --api
```

routes.rb:ルーティング設定

```rb
resources :health, only: :index
```

コマンド:helth作成

```
rails g controller Health
```

health_controller.rb

```rb
def index
  render json: { status: "success" }
end
```

次のコマンドでサーバーを起動して、URLにアクセス
```
rails s
```

http://127.0.0.1:3000/health
