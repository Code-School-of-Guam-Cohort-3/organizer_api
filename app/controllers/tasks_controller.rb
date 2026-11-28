class TasksController < ApplicationController

  before_action :authorize_request
  # CRUD
  # Create
  # Read - Index and Show
  # Update
  # Destroy

  # Every task action needs a token.
  # Users (signed in): full CRUD on their own tasks only

  # READ - ALL TASKS
  def index
    tasks = current_user.tasks
    
    render json: tasks
  end


  # CREATE
  def create
    task = current_user.tasks.new(
      name: params[:name] || "Practice #{Faker::Job.key_skill}",
      description: params[:description] || Faker::Lorem.paragraph
    )
    if task.save
      # HAPPY PATH
      render json: task, status: :created
    else
      # SAD PATH
      render json: { errors: task.errors.full_messages },
        status: :unprocessable_entity
    end
  end


  # READ - ONE TASK
  def show
    task = current_user.tasks.find_by(id: params[:id])

    if task
      # HAPPY PATH
      render json: task
    else
      # SAD PATH
      render json: { message: "Task doesn't exist." },
        status: :not_found
    end
  end


  # UPDATE
  def update
    task = current_user.tasks.find_by(id: params[:id])

    if task
      if task.update(
        name: params[:name] || task.name,
        description: params[:description] || task.description
      )
        # HAPPY PATH
        render json: task
      else
        # SAD PATH - Task exists, but update failed
        render json: { errors: task.errors.full_messages },
          status: :unprocessable_entity
      end
    else
      # SAD PATH - Task doesn't exist (or isn't yours)
      render json: { message: "Task doesn't exist." },
        status: :not_found
    end
  end


  # DESTROY
  def destroy
    task = current_user.tasks.find_by(id: params[:id])

    if task
      # HAPPY PATH
      task.destroy

      render json: { message: "Task deleted." }
    else
      # SAD PATH - Task doesn't exist (or isn't yours)
      render json: { message: "Task doesn't exist." },
        status: :not_found
    end
  end
end
