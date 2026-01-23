# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Cars', type: :system do
  describe '車一覧ページ' do
    it '車一覧が表示される' do
      car = create(:car, name: 'テスト車', maker: 'テストメーカー')

      visit cars_path

      expect(page).to have_content('テスト車')
      expect(page).to have_content('テストメーカー')
    end

    it '車がない場合でもページが表示される' do
      visit cars_path

      expect(page).to have_current_path(cars_path)
      expect(page).to have_content('まだ記録がありません')
    end

    it '新規登録リンクが機能する' do
      visit cars_path

      click_link '+ 新しい車を記録'

      expect(page).to have_current_path(new_car_path)
    end
  end

  describe '車の新規登録' do
    it '正常に車を登録できる' do
      visit new_car_path

      fill_in '車名', with: '新しい車'
      fill_in 'メーカー', with: 'ホンダ'
      fill_in '年式', with: '2023'
      select 'SUV', from: 'ボディタイプ'

      click_button '記録する'

      expect(page).to have_content('記録しました')
      expect(Car.last.name).to eq('新しい車')
    end

    it '名前が空の場合はエラーになる' do
      visit new_car_path

      fill_in '車名', with: ''
      fill_in 'メーカー', with: 'テスト'
      click_button '記録する'

      expect(page).to have_content('を入力してください')
    end
  end

  describe '車の詳細ページ' do
    let!(:car) { create(:car, name: '詳細テスト車', maker: 'トヨタ', year: 2022) }

    it '車の情報が表示される' do
      visit car_path(car)

      expect(page).to have_content('詳細テスト車')
      expect(page).to have_content('トヨタ')
    end

    it '編集リンクが機能する' do
      visit car_path(car)

      click_link '編集'

      expect(page).to have_current_path(edit_car_path(car))
    end
  end

  describe '車の編集' do
    let!(:car) { create(:car, name: '編集前の名前', maker: '編集前メーカー') }

    it '車の情報を更新できる' do
      visit edit_car_path(car)

      fill_in '車名', with: '編集後の名前'
      fill_in 'メーカー', with: '編集後メーカー'
      click_button '記録する'

      expect(page).to have_content('更新しました')
      expect(car.reload.name).to eq('編集後の名前')
      expect(car.reload.maker).to eq('編集後メーカー')
    end

    it '名前を空にするとエラーになる' do
      visit edit_car_path(car)

      fill_in '車名', with: ''
      click_button '記録する'

      expect(page).to have_content('を入力してください')
    end
  end

  describe '車の削除', js: true do
    let!(:car) { create(:car, name: '削除テスト車') }

    it '車を削除できる' do
      visit car_path(car)

      accept_confirm do
        click_button 'この記録を削除'
      end

      expect(page).to have_content('削除しました')
      expect(page).to have_current_path(cars_path)
      expect(Car.exists?(car.id)).to be false
    end
  end

  describe 'グレードとスペック' do
    let!(:car) { create(:car, name: 'スペックテスト車') }

    it 'デフォルトグレードが自動作成される' do
      visit edit_car_path(car)

      expect(car.grades.count).to eq(1)
      expect(car.default_grade).to be_present
    end
  end
end
