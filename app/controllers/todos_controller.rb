class TodosController < ApplicationController
    before_action :set_todo, only: %i[ show update destroy]
    before_action :authenticate

    def index
        @todos = Todo.all
        render json: @todos, status: :ok
    end

    def show
        render json: @todo, status: :ok
    end

    def create
        @todo = Todo.new(todo_params)
        if @todo.save
            render json: @todo, status: :created, location: @todo
        else
            render json: @todo.errors, status: :unprocessable_entity
        end
    end

    def update
        if @todo.update(todo_params)
            render json: @todo
        else
            render json: @todo.errors, status: :unprocessable_entity
        end
    end

    def destroy
        @todo.destroy
    end

    private

    def set_todo
        @todo = Todo.find(params[:id])
    end

    def todo_params
        params.expect(todo: [:title])
    end
end
