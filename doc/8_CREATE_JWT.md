# JWT 認証を実装できる

「TODO アプリ」に JWT 認証の機能を追加しましょう。仕様を以下にまとめます。

- ユーザーを登録できるようにします。ユーザーは email と password の情報を持ちます
- ユーザーがログインできるようにします。ログインに成功した場合は JWT トークンを返します
- TODO の追加、一覧表示、更新、削除のエンドポイントにアクセスするには、JWT トークンによる認証が必須となります。HTTP リクエストの Authorization ヘッダーに含まれている JWT トークンをデコードし、ユーザー ID を取得します。ユーザー ID のユーザーが存在した場合は、TODO の追加、一覧表示、更新、削除を許可します。ユーザーID のユーザーが存在しない場合、または JWT トークンが存在しない場合は、TODO の追加、一覧表示、更新、削除を許可しません

## 1. JWT ライブラリのインストール

JWT を扱うためのライブラリが各言語・フレームワークには存在します。調べてインストールしてください。

- - -

```Gemfile
gem 'jwt'
```
gem bcrypt 必要

`bundle install`

## 2. Users テーブルの作成

Users テーブルを作成してください。カラムとして以下を少なくとも持たせてください。

- email: メールアドレス
- password_digest: ハッシュ化されたパスワード。パスワードはセキュリティ上、ハッシュ化して保存するのが望ましいです。ハッシュ化するためのライブラリも各言語・フレームワークには存在します。必要に応じて調べてインストールしてください。なお、カラム名は違っても構いません

- - -

`rails g model User name:string email:string password_digest:string`
`rails db:migrate`

## 3. ユーザー登録の作成

ユーザーを登録するためのエンドポイントを作成してください。

email と password を POST することで、ユーザーを登録できるようにします。

`POST /api/users`

▼ リクエストボディ例

```js
{
  "user": {
    "email": "harry@example.com",
    "password": "harryharry"
  }
}
```

▼ レスポンスボディ例

```js
{
  "user": {
    "email": "harry@example.com",
    "token": null
  }
}
```

- - -

apiフォルダの中にusersコントローラーを作成
`rails g controller /api/Users`

```ruby:routes.rb
namespace 'api' do
  resources :users, only: %i[index create]
end
```

```ruby:api/users_controller.rb
class Api::UsersController < ApplicationController
  def index
    @users = User.all
    render status: 200, json: { users: @users }
  end

  def create
    @user = User.new(user_params)
    if @user.save
      render json: { user: { name: @user.name, email: @user.email } }
    else
      render json: { errors: { body: @user.errors } }, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.expect(user: %i[name email password])
  end
end
```

```ruby:app/models/user.rb
# パスワードのハッシュ化/bcryptで必要
class User < ApplicationRecord
  has_secure_password
end
```

railsサーバーを再起動(bcrypt読み込みのため)

POST MANにて下記のURLに対してPOSTリクエストする
`http://127.0.0.1:3000/api/users`

POST MAN / Body / raw
```json
{
  "user": {
    "name": "test",
    "email": "test@mail.com",
    "password": "1234"
  }
}
```

jsonレスポンス
```json
{
  "user": {
    "name": "test",
    "email": "test@mail.com"
  }
}
```

## 4. 認証機能の作成

認証(ログイン)するためのエンドポイントを作成してください。

email と password を POST されると、認証を行います。email と password の組み合わせが正しいユーザーが存在しているかどうかを確認し、存在している場合は JWT トークンをレスポンスに含めてください。

JWT トークンは、`{ user_id: 1 }` という JSON 形式のデータを、jwt ライブラリでエンコードしたものです。エンコードする時のアルゴリズムは `HS256` を使用してください。

`POST /api/users/login`

▼ リクエストボディ例

```js
{
  "user":{
    "email": "harry@example.com",
    "password": "harryharry"
  }
}
```

▼ レスポンスボディ例

```js
{
  "user": {
    "email": "harry@example.com",
    "token": "eyJhbGciIUzI1NiJ9.eyJ1c2VkIjo1fQ.SQrIgJo8VqB9CZs",
  }
}
```

- - -

ルーティング
```ruby
namespace "api" do
  resources :users, only: %i[index create]
  post "login", to: "authentication#login"
end
```

ログイン機能の作成
`rails g controller api/authentication`

```ruby:app/controllers/api/authentication_controller.rb
class Api::AuthenticationController < ApplicationController
  def login
    @user = User.find_by_email(params[:user][:email])
    if @user&.authentication(params[:user][:password])
      token = create_token(@user.id)
      render json: { user: { email: @user.email, token: token, name: @user.name } }
    else
      render status: :unauthorized
    end
  end
end
```

create_tokenメソッドの定義

```ruby:app/controllers/application_controller.rb
class ApplicationController < ActionController::API
  def create_token(user_id)
    payload = {user_id: user_id}
    secret_key = Rails.application.credentials.secret_key_base
    token = JWT.encode(payload, secret_key)
    return token
  end
end
```

POSTMANリクエスト

POST http://localhost:3000/api/login
```json
{
  "user": {
    "email": "test@mail.com",
    "password": "1234"
  }
}
```

レスポンス
```json
{
  "user": {
    "email": "test@mail.com",
    "token": "eyJhbGciOiJIUzI1NiJ9.eyJ1c2VyX2lkIjoxfQ.2QtLYINVBdsKYShytoYi1E0X-vHM4WOblVme1MuD1z4",
    "name": "test"
  }
}
```

## 5. JWT トークンの認証

TODO の追加、一覧表示、更新、削除のエンドポイントにアクセスするには、JWT トークンによる認証が必要にしてください。

TODO の追加、一覧表示、更新、削除のエンドポイントにアクセスされたら以下を行うようにしましょう。

- TODO の追加、一覧表示、更新、削除のエンドポイントにアクセス際に、HTTP リクエストの Authorization ヘッダーに JWT トークンを含めます。Postman を使用している場合、Authorization タブの Type に Bearer Token を選択し、Token に JWT トークンを入力します
- JWT トークンをデコードし、ユーザー ID を取得します
- ユーザー ID のユーザーが存在するかどうかを確認します
- ユーザー ID のユーザーが存在する場合は、TODO の追加、一覧表示、更新、削除の処理に進みます
- ユーザー ID のユーザーが存在しない場合は、HTTP 401 Unauthorized を返します

※本来は TODO のデータとユーザーのデータを紐づけし、TODO を作成したユーザーだけが TODO を操作できるようにするのが望ましいです。今回は簡易のため、ユーザー ID が存在するかどうかのみで認証を行います。

- - -
ルーティング
```ruby:routes.rb
Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  resources :health, only: :index
  resources :todos
  namespace "api" do
    resources :users, only: %i[index create]
    post "login", to: "authentication#login"
  end
end
```

ログインした時にtokenを作成します。
```ruby:authentication_controller.rb
class Api::AuthenticationController < ApplicationController
  def login
    @user = User.find_by_email(params[:user][:email])
    if @user&.authenticate(params[:user][:password])
      token = create_token(@user.id)
      render json: { user: { email: @user.email, token: token, name: @user.name } }
    else
      render status: :unauthorized
    end
  end
end
```

トークン作成・認証メソッド
```ruby:app/controllers/application_controller.rb
class ApplicationController < ActionController::API
  def create_token(user_id)
    payload = { user_id: user_id, exp: (DateTime.current + 14.days).to_i }
    secret_key = Rails.application.credentials.secret_key_base
    token = JWT.encode(payload, secret_key, 'HS256')
    return token
  end

  def authenticate
    header = request.headers[:authorization]

    if !header
      render_unauthorized
    else
      token = header.split(" ")[1]
      puts token
      secret_key = Rails.application.credentials.secret_key_base

      begin
        decode_token = JWT.decode(token, secret_key)
        @current_user = User.find(decode_token[0]['user_id'])
      rescue ActiveRecord::RecordNotFound
        render_unauthorized
      rescue JWT::ExpiredSignature
        render json: { errors: 'ExpiredSignature' }, status: :unauthorized
      rescue JWT::DecodeError
        render_unauthorized
      end
    end
  end

  def render_unauthorized
    render json: { errors: 'Unauthorized' }, status: :unauthorized
  end
end
```

todos_controller.rbに下記を追加して認証後に投稿できるようにすること
`before_action :authenticate`

POST MANで
http://localhost:3000/api/login
に対して、下記データをPOST送信します。
```json:リクエスト
{
  "user": {
    "email": "test@mail.com",
    "password": "1234"
  }
}
```

レスポンスされたtokenをPOST MANの`Authorization/Auth Type/Bearer Token`に保存します。

```json:レスポンス
{
  "user": {
    "email": "test@mail.com",
    "token": ここを入力,
    "name": "test"
  }
}
```

その後、下記URLに対してtodos POSTリクエストを作成します。
http://localhost:3000/todos

```json:リクエスト
{
  "todo": {
    "title": "筋トレ"
  }
}
```

tokenがなければ下記401が返ってきます。

```json:レスポンス
{
  "errors": "Unauthorized"
}
```

簡単なJWT(ジェット)
```
JWT = 身分証
ログイン → 身分証を発行
API叩く → 身分証を見せる
サーバー → 本物か確認
```

参考

https://zenn.dev/makoto00000/articles/9c5a6ed9fe4adc

