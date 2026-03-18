# frozen_string_literal: true

require "time"

module GhWorkflowStats
  class Stats
    RunStats = Struct.new(
      :workflow_name,
      :total_runs,
      :successful,
      :failed,
      :cancelled,
      :in_progress,
      :success_rate,
      :avg_duration_seconds,
      :min_duration_seconds,
      :max_duration_seconds,
      keyword_init: true
    )

    def initialize(runs)
      @runs = runs
    end

    def by_workflow
      grouped = @runs.group_by { |r| r["name"] }

      grouped.map do |name, runs|
        calculate_stats(name, runs)
      end.sort_by { |s| -s.total_runs }
    end

    def overall
      calculate_stats("All workflows", @runs)
    end

    private

    def calculate_stats(name, runs)
      completed = runs.select { |r| r["status"] == "completed" }
      successful = runs.count { |r| r["conclusion"] == "success" }
      failed = runs.count { |r| r["conclusion"] == "failure" }
      cancelled = runs.count { |r| r["conclusion"] == "cancelled" }
      in_progress = runs.count { |r| r["status"] == "in_progress" }

      durations = completed.filter_map do |run|
        next unless run["run_started_at"] && run["updated_at"]

        started = Time.parse(run["run_started_at"])
        ended = Time.parse(run["updated_at"])
        (ended - started).to_i
      end

      RunStats.new(
        workflow_name: name,
        total_runs: runs.length,
        successful: successful,
        failed: failed,
        cancelled: cancelled,
        in_progress: in_progress,
        success_rate: completed.any? ? (successful.to_f / completed.length * 100).round(1) : 0,
        avg_duration_seconds: durations.any? ? (durations.sum / durations.length) : 0,
        min_duration_seconds: durations.min || 0,
        max_duration_seconds: durations.max || 0
      )
    end
  end
end
