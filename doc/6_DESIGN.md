# API を設計できる

## 1. API の設計項目

API を設計する際には多くの場合、以下の項目を考慮する必要があります。

- リクエストライン（HTTP リクエスト）
- リクエストヘッダー
- クエリパラメータ（リクエストのパラメータ）
- リクエストボディ
- レスポンス
- エラーレスポンス

そのことを念頭に置いた上で、有名な API がどのように設計されているのかを調べてみてください。

[LINE Messaging API](https://developers.line.biz/ja/reference/messaging-api/) や [Google YouTube Data API](https://developers.google.com/youtube/v3/docs?hl=ja) などが参考になります。

## 2. API の設計

TODO アプリ API の各エンドポイントに対して、API 設計をドキュメントにまとめてください。

具体的には、各エンドポイントに対して、以下の項目を記載してください。足りない項目があれば必要に応じて足してください。

- リクエストライン（HTTP リクエスト）
- リクエストボディ
- リクエストの例
- レスポンス
- レスポンスの例
- エラーレスポンス
- エラーレスポンスの例

ドキュメントにまとめる際は、1 で見た有名な API の書き方を真似してください。

- - -

## 共通プロパティ

- id:integer 作成したユーザーのID
- title:string todoのタイトル
- created_at todoを作成した日時
- updated_at todoを更新した日時

## HTTP メソッド一覧
- GET /todos 全てのtodoを取得
- POST /todos todoを作成
- GET /todos/:id todoごとに取得
- PUT /todos/:id todo更新
- DELETE /todos/:id todo削除

### jsonとの疎通確認

URLリクエスト

`http://localhost:3000/health`


レスポンス
```json
{
  "status": "success"
}
```

## Todo API

### GET /todos

#### URLリクエスト

`http://localhost:3000/todos`

#### レスポンス例

```json
{
  "todos": [
    {
      "id": 1,
      "title": "test",
      "created_at": "...",
      "updated_at": "..."
    }
  ]
}
```

#### ステータス
- 200 OK

### GET /todos/:id

#### URLリクエスト例

`http://127.0.0.1:3000/todos/5`

#### レスポンス例
```json
{
  "todo": {
    "id": 5,
    "title": "学習",
    "created_at": "...",
    "updated_at": "..."
  }
}
```

#### ステータス
- 200 OK

### POST /todos

#### URLリクエスト

`http://127.0.0.1:3000/todos`

#### リクエストbody例
```json
{
  "todo": {
    "title": "学習"
  }
}
```

レスポンス例
```json
{
  "todo": {
    "id": 1,
    "title": "学習"
  }
}
```

### PUT /todos/:id

#### URLリクエスト

`http://127.0.0.1:3000/todos/6`

#### リクエストbody例
```json
{
  "todo": {
    "title": "学習しますよ！"
  }
}
```

#### レスポンス例
```json
{
  "todo": {
    "id": 6,
    "title": "学習しますよ！",
    "created_at": "...",
    "updated_at": "..."
  }
}
```

### DELETE /todos/:id

URLリクエスト

`http://127.0.0.1:3000/todos/6`

ステータス: 204 No Content

### エラー例
```json
{
  "errors": ["Title can't be blank"]
}
```

#### ステータス
- 422 Unprocessable Entity

