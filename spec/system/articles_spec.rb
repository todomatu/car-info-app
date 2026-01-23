# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Articles', type: :system do
  describe '記事一覧ページ' do
    it '記事一覧が表示される' do
      article = create(:article, title: 'テスト記事', url: 'https://example.com/test')

      visit articles_path

      expect(page).to have_content('テスト記事')
    end

    it '記事がない場合でもページが表示される' do
      visit articles_path

      expect(page).to have_current_path(articles_path)
      expect(page).to have_content('記事がまだ登録されていません')
    end
  end

  describe '記事の保存' do
    it '正常に記事を保存できる' do
      visit articles_path

      fill_in '記事のURL', with: 'https://example.com/new-article'
      fill_in 'タイトル', with: '新しい記事'
      fill_in 'コメント', with: 'これは新しい記事です'

      click_button '保存'

      expect(page).to have_content('保存しました')
      expect(Article.last.title).to eq('新しい記事')
    end

    it 'URLが空の場合はエラーになる' do
      visit articles_path

      fill_in '記事のURL', with: ''
      click_button '保存'

      expect(page).to have_content('を入力してください')
    end

    it '無効なURLの場合はエラーになる' do
      visit articles_path

      fill_in '記事のURL', with: 'invalid-url'
      click_button '保存'

      expect(page).to have_content('は有効なURL')
    end
  end

  describe '記事と車の紐づけ' do
    let!(:car) { create(:car, name: '紐づけテスト車', maker: 'テストメーカー') }

    it '記事を車と紐づけて保存できる' do
      visit articles_path

      fill_in '記事のURL', with: 'https://example.com/car-article'
      fill_in 'タイトル', with: '車関連記事'
      check "テストメーカー 紐づけテスト車"

      click_button '保存'

      expect(page).to have_content('保存しました')
      expect(Article.last.cars).to include(car)
    end
  end

  describe '記事のフィルタリング' do
    let!(:car1) { create(:car, name: 'フィルタ車1', maker: 'メーカー1') }
    let!(:car2) { create(:car, name: 'フィルタ車2', maker: 'メーカー2') }
    let!(:article1) { create(:article, title: '記事1') }
    let!(:article2) { create(:article, title: '記事2') }

    before do
      create(:article_car, article: article1, car: car1)
      create(:article_car, article: article2, car: car2)
    end

    it '車でフィルタリングできる' do
      visit articles_path(car_id: car1.id)

      expect(page).to have_content('記事1')
      expect(page).not_to have_content('記事2')
    end
  end

  describe '記事の削除', js: true do
    let!(:article) { create(:article, title: '削除テスト記事') }

    it '記事を削除できる' do
      visit articles_path

      accept_confirm do
        click_link '削除'
      end

      expect(page).to have_content('削除しました')
      expect(Article.exists?(article.id)).to be false
    end
  end

  describe 'ロケーションとの連携' do
    let!(:location) { create(:location, name: 'テストロケーション') }

    it 'ロケーションを選択して記事を保存できる' do
      visit articles_path

      fill_in '記事のURL', with: 'https://example.com/location-article'
      fill_in 'タイトル', with: 'ロケーション記事'
      select 'テストロケーション', from: '関連ロケーション（任意）'

      click_button '保存'

      expect(Article.last.location).to eq(location)
    end
  end
end
