# CORS の設定ができる

## 1. CORS とは

API を利用する際に、CORS という概念が出てきます。CORS とは何か、何のために CORS という仕組みがあるのか、プログラミング初心者にもわかるように説明してください。

- - -

CORS（Cross-Origin Resource Sharing）とは、
異なるオリジン間でのリクエストを制御する仕組みです。

通常、ブラウザはセキュリティのために
「異なるオリジンへのリクエスト」を制限します（同一オリジンポリシー）。

例えば、
http://localhost:3000 の画面から
http://localhost:4000 のAPIにアクセスする場合、
オリジンが異なるため、そのままでは通信がブロックされます。

そこでCORSを設定することで、
「このオリジンからのアクセスは許可する」とサーバー側が指定できます。

これにより、安全に外部APIと通信できるようになります。

## 2. CORS 許可

TODO アプリ API において、CORS を許可してください。

今回は HTTP ヘッダーにて、以下を許可します。

- オリジン：全てのサイトを許可する
- リソース：全てのファイルを許可する
- ヘッダー：全てのヘッダーを許可する
- メソッド：`GET`,`POST`,`PUT`,`DELETE` のみ許可する

なお、CORS の設定は一から記載することもできますが、ライブラリを使うと簡単に設定できることが多いです。

- - -

gem 'rack-cors'を使用する。

```ruby:cors.rb
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins "*"
    resource "*",
      headers: :any,
      methods: [:get, :post, :put, :delete]
  end
end
```

https://qiita.com/mtoyopet/items/326ba62d485e9ef0dacd

