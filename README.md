# 軍団ゲリラ編成 Webアプリ

## できること
- メールアドレスとパスワードでログイン
- 軍団員はメンバー・大会・編成結果を閲覧
- 管理者だけがメンバー登録、チーム作成、手動割り当て、削除を実行
- 大領主・殿堂・性別・参加可能時間を管理
- 21:00〜26:00を30分刻みで選択
- 1人を複数チームに割り当てない（DB側でも制約）
- LINE/Discord用に編成結果をコピー

## 公開に必要なもの
このZIPは公開可能なWebアプリのソース一式です。インターネット上のURLを発行するには、あなた自身のGitHubとSupabaseアカウントで設定・公開する必要があります。こちらから外部アカウントへログインしたり、URLを発行したりはできません。

## 1. Supabaseを準備
1. https://supabase.com でプロジェクトを作成
2. Project Settings > API から Project URL と anon/public key を控える
3. SQL Editorで `supabase/schema.sql` の内容を実行
4. Authentication > Providers で Email を有効にする
5. Authentication > Settings で一般公開サインアップを無効にする（軍団長がアカウントを発行する運用を推奨）

## 2. 管理者・軍団員アカウントを作成
1. Supabaseの Authentication > Users から管理者ユーザーを作成
2. 同じ画面から軍団員ユーザーも作成（軍団員は一般ユーザーのまま）
3. 管理者の User ID をコピー
4. SQL Editorで次を実行（メールアドレスを実際のものに置き換え）

```sql
insert into public.guild_admins(user_id)
select id from auth.users where email = 'ADMIN_EMAIL_HERE';
```

管理者にしたい人だけ `guild_admins` に登録します。軍団員は登録しません。

## 3. アプリに接続情報を設定
`index.html` の先頭付近にある次の箇所を編集します。

```js
const CONFIG={
  SUPABASE_URL:"YOUR_SUPABASE_URL",
  SUPABASE_ANON_KEY:"YOUR_SUPABASE_ANON_KEY"
};
```

Supabaseの Project URL と anon/public key を入力します。
**service_role key / secret key は絶対にブラウザ側へ貼らないでください。**

## 4. GitHub Pagesで公開
1. GitHubで新しいRepositoryを作成（例: `guild-raid-manager`）
2. `index.html` をリポジトリ直下にアップロード
3. Settings > Pages > Deploy from a branch を選択
4. Branchを `main`、folderを `/ (root)` にしてSave
5. Pagesに表示されるURLを軍団員へ共有

## 権限とプライバシー
- ログインしたユーザーだけがデータを読めます。
- 管理者権限はSupabaseのRLSで確認するため、画面上の表示切替だけではありません。
- URLとanon/public keyは公開される前提です。データ保護はRLSが担当します。
- メンバー名・参加可能時間・称号は軍団内情報として扱い、必要な人にだけアカウントを配布してください。
- 退団者はSupabase Authenticationからアカウントを無効化/削除してください。
- Supabaseのバックアップ設定も確認してください。

## 現在の仕様・制限
- 自動編成なし。割り当ては管理者が手動で行います。
- 24:00〜26:00は翌日扱いの表示です。
- 時間は30分刻みで21:00〜26:00。
- 一般ユーザーは閲覧専用です。
- この版はメール/パスワード認証です。パスワードの共有は避け、各自に個別アカウントを発行してください。
- 現在のUIではメンバーの編集（登録後の属性変更）は未実装です。必要なら次版で追加できます。
