# frozen_string_literal: true

require 'rails_helper'

RSpec.describe '統合フロー', type: :system do
  describe '車登録からスペック入力までの一連の流れ' do
    it '車を登録し、詳細ページで確認できる' do
      # 1. 新規登録ページへ
      visit new_car_path

      # 2. 車情報を入力
      fill_in '車名', with: 'ランドクルーザー'
      fill_in 'メーカー', with: 'トヨタ'
      fill_in '年式', with: '2023'
      select 'SUV', from: 'ボディタイプ'
      fill_in 'クイックメモ', with: '最高のオフロード車'

      # 3. 登録
      click_button '記録する'

      # 4. 編集ページにリダイレクト
      expect(page).to have_content('記録しました')

      # 5. 車が作成されたことを確認
      expect(Car.find_by(name: 'ランドクルーザー')).to be_present
    end
  end

  describe '記事と車の紐づけフロー' do
    let!(:car) { create(:car, name: 'プリウス', maker: 'トヨタ') }

    it '記事を保存して車と紐づけできる' do
      # 1. 記事一覧ページへ
      visit articles_path

      # 2. 記事情報を入力
      fill_in '記事のURL', with: 'https://example.com/prius-review'
      fill_in 'タイトル', with: 'プリウス試乗レビュー'
      fill_in 'コメント', with: '燃費が素晴らしい'
      check 'トヨタ プリウス'

      # 3. 保存
      click_button '保存'

      # 4. 確認
      expect(page).to have_content('保存しました')
      expect(Article.last.cars).to include(car)
    end
  end

  describe 'ロケーションと記事の紐づけフロー' do
    it 'ロケーションを登録し、そこに記事を紐づけできる' do
      # 1. ロケーション登録
      visit new_location_path

      fill_in 'ロケーション名', with: 'テストドライブコース'
      fill_in '緯度', with: '35.6762'
      fill_in '経度', with: '139.6503'
      fill_in 'コメント', with: 'オフロード体験ができる'
      click_button class: 'btn-primary'

      # 詳細ページにリダイレクトされる
      expect(page).to have_content('テストドライブコース')

      # 2. 記事一覧で記事を追加
      visit articles_path

      fill_in '記事のURL', with: 'https://example.com/test-drive'
      fill_in 'タイトル', with: 'テストドライブ体験記'
      select 'テストドライブコース', from: '関連ロケーション（任意）'
      click_button '保存'

      # 3. ロケーション詳細で記事が表示されることを確認
      location = Location.find_by(name: 'テストドライブコース')
      visit location_path(location)

      expect(page).to have_content('テストドライブ体験記')
    end
  end

  describe '車とロケーションの関連付けフロー' do
    let!(:car) { create(:car, name: '関連テスト車', maker: 'テストメーカー') }
    let!(:location) { create(:location, name: '関連テストロケーション') }

    before do
      create(:car_location, car: car, location: location)
    end

    it 'ロケーションページで関連する車が表示される' do
      visit location_path(location)

      expect(page).to have_content('関連テスト車')
    end

    it '車でフィルタリングしたロケーション一覧が表示される' do
      other_location = create(:location, name: '無関係ロケーション')

      visit locations_path(car_id: car.id)

      # フィルタリングされると1件のみ表示される（関連ロケーションのみ）
      expect(page).to have_content('1 件のロケーション')
    end
  end
end
