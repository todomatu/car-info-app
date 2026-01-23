# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Locations', type: :system do
  describe 'ロケーション一覧ページ' do
    it 'ロケーション一覧が表示される' do
      location = create(:location, name: 'テストロケーション')

      visit locations_path

      # 地図ページではロケーション数が表示される
      expect(page).to have_content('1 件のロケーション')
    end

    it 'ロケーションがない場合でもページが表示される' do
      visit locations_path

      expect(page).to have_current_path(locations_path)
      expect(page).to have_content('0 件のロケーション')
    end

    it '新規登録リンクが機能する' do
      visit locations_path

      click_link '+ 新しいロケーション'

      expect(page).to have_current_path(new_location_path)
    end
  end

  describe 'ロケーションの新規登録' do
    it '正常にロケーションを登録できる' do
      visit new_location_path

      fill_in 'ロケーション名', with: '東京タワー'
      fill_in '緯度', with: '35.6586'
      fill_in '経度', with: '139.7454'
      fill_in 'コメント', with: '東京のシンボル'

      click_button class: 'btn-primary'

      # 詳細ページにリダイレクトされ、作成されたロケーションが表示される
      expect(page).to have_content('東京タワー')
      expect(page).to have_content('東京のシンボル')
      expect(Location.last.name).to eq('東京タワー')
    end

    it '名前が空の場合はエラーになる' do
      visit new_location_path

      fill_in 'ロケーション名', with: ''
      fill_in '緯度', with: '35.6586'
      fill_in '経度', with: '139.7454'
      click_button class: 'btn-primary'

      expect(page).to have_content('error')
    end

    it 'URLパラメータから座標を受け取れる' do
      visit new_location_path(lat: '35.6586', lng: '139.7454')

      expect(page).to have_field('緯度', with: '35.6586')
      expect(page).to have_field('経度', with: '139.7454')
    end
  end

  describe 'ロケーションの詳細ページ' do
    let!(:location) { create(:location, name: '詳細テストロケーション', description: 'テスト説明') }

    it 'ロケーションの情報が表示される' do
      visit location_path(location)

      expect(page).to have_content('詳細テストロケーション')
      expect(page).to have_content('テスト説明')
    end

    it '関連記事が表示される' do
      article = create(:article, title: '関連記事', location: location)

      visit location_path(location)

      expect(page).to have_content('関連記事')
    end
  end

  describe 'ロケーションの編集' do
    let!(:location) { create(:location, name: '編集前ロケーション') }

    it 'ロケーションを更新できる' do
      visit edit_location_path(location)

      fill_in 'ロケーション名', with: '編集後ロケーション'
      click_button class: 'btn-primary'

      # 詳細ページにリダイレクトされ、更新されたロケーションが表示される
      expect(page).to have_content('編集後ロケーション')
      expect(location.reload.name).to eq('編集後ロケーション')
    end
  end

  describe 'ロケーションの削除', js: true do
    let!(:location) { create(:location, name: '削除テストロケーション') }

    it 'ロケーションを削除できる' do
      visit location_path(location)

      accept_confirm do
        click_button '削除'
      end

      expect(page).to have_content('削除しました')
      expect(page).to have_current_path(locations_path)
      expect(Location.exists?(location.id)).to be false
    end
  end

  describe '車でのフィルタリング' do
    let!(:car) { create(:car, name: 'フィルタ車', maker: 'テストメーカー') }
    let!(:location1) { create(:location, name: 'フィルタロケーション1') }
    let!(:location2) { create(:location, name: 'フィルタロケーション2') }

    before do
      create(:car_location, car: car, location: location1)
    end

    it '車でフィルタリングできる' do
      visit locations_path(car_id: car.id)

      # フィルタリングされると1件のみ表示される
      expect(page).to have_content('1 件のロケーション')
    end
  end

  describe '地図表示', js: true do
    it '地図が表示される' do
      visit locations_path

      expect(page).to have_css('#locations-map')
    end
  end
end
