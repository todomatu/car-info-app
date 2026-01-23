# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Articles', type: :request do
  describe 'GET /articles' do
    it 'returns http success' do
      get articles_path
      expect(response).to have_http_status(:success)
    end

    it 'displays articles' do
      article = create(:article, title: 'Test Article')
      get articles_path
      expect(response.body).to include('Test Article')
    end

    context 'with car filter' do
      it 'filters articles by car' do
        car = create(:car, name: 'Filter Car')
        article1 = create(:article, title: 'Linked Article')
        article2 = create(:article, title: 'Other Article')
        create(:article_car, article: article1, car: car)

        get articles_path, params: { car_id: car.id }
        expect(response.body).to include('Linked Article')
        expect(response.body).not_to include('Other Article')
      end
    end

    context 'with location filter' do
      it 'filters articles by location' do
        location = create(:location, name: 'Filter Location')
        article1 = create(:article, title: 'Located Article', location: location)
        article2 = create(:article, title: 'No Location Article', location: nil)

        get articles_path, params: { location_id: location.id }
        expect(response.body).to include('Located Article')
        expect(response.body).not_to include('No Location Article')
      end
    end
  end

  describe 'POST /articles' do
    context 'with valid parameters' do
      let(:valid_params) do
        { article: { url: 'https://example.com/article', title: 'New Article' } }
      end

      it 'creates a new article' do
        expect {
          post articles_path, params: valid_params
        }.to change(Article, :count).by(1)
      end

      it 'redirects to articles index' do
        post articles_path, params: valid_params
        expect(response).to redirect_to(articles_path)
      end
    end

    context 'with car_ids' do
      it 'creates article_car associations' do
        car = create(:car)
        valid_params = {
          article: { url: 'https://example.com/article', title: 'Test' },
          car_ids: [car.id]
        }

        expect {
          post articles_path, params: valid_params
        }.to change(ArticleCar, :count).by(1)
      end
    end

    context 'with location_id' do
      it 'redirects to location page' do
        location = create(:location)
        valid_params = {
          article: { url: 'https://example.com/article', title: 'Test', location_id: location.id }
        }

        post articles_path, params: valid_params
        expect(response).to redirect_to(location_path(location))
      end
    end

    context 'with invalid parameters' do
      it 'does not create an article' do
        expect {
          post articles_path, params: { article: { url: 'invalid-url' } }
        }.not_to change(Article, :count)
      end
    end
  end

  describe 'DELETE /articles/:id' do
    it 'destroys the article' do
      article = create(:article)
      expect {
        delete article_path(article)
      }.to change(Article, :count).by(-1)
    end

    it 'redirects to articles index' do
      article = create(:article)
      delete article_path(article)
      expect(response).to redirect_to(articles_path)
    end

    context 'with return_to location' do
      it 'redirects to location page' do
        location = create(:location)
        article = create(:article, location: location)

        delete article_path(article), params: { return_to: 'location' }
        expect(response).to redirect_to(location_path(location))
      end
    end
  end
end
