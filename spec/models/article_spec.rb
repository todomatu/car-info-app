# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Article, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:location).optional }
    it { is_expected.to have_many(:article_cars).dependent(:destroy) }
    it { is_expected.to have_many(:cars).through(:article_cars) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:url) }

    describe 'url format' do
      it 'is valid with a valid URL' do
        article = build(:article, url: 'https://example.com/article')
        expect(article).to be_valid
      end

      it 'is valid with http URL' do
        article = build(:article, url: 'http://example.com/article')
        expect(article).to be_valid
      end

      it 'is invalid with invalid URL' do
        article = build(:article, url: 'not-a-url')
        expect(article).not_to be_valid
        expect(article.errors[:url]).to include('は有効なURLを入力してください')
      end

      it 'is invalid with empty string' do
        article = build(:article, url: '')
        expect(article).not_to be_valid
      end
    end
  end

  describe 'scopes' do
    describe '.recent' do
      it 'returns articles ordered by created_at desc' do
        old_article = create(:article, created_at: 1.day.ago)
        new_article = create(:article, created_at: 1.hour.ago)

        expect(Article.recent.first).to eq(new_article)
        expect(Article.recent.last).to eq(old_article)
      end
    end

    describe '.for_car' do
      it 'returns articles for a specific car' do
        car1 = create(:car)
        car2 = create(:car)
        article1 = create(:article)
        article2 = create(:article)

        create(:article_car, article: article1, car: car1)
        create(:article_car, article: article2, car: car2)

        expect(Article.for_car(car1.id)).to include(article1)
        expect(Article.for_car(car1.id)).not_to include(article2)
      end
    end

    describe '.for_location' do
      it 'returns articles for a specific location' do
        location = create(:location)
        article_with_location = create(:article, location: location)
        article_without_location = create(:article, location: nil)

        expect(Article.for_location(location.id)).to include(article_with_location)
        expect(Article.for_location(location.id)).not_to include(article_without_location)
      end
    end
  end
end
