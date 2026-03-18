# frozen_string_literal: true

require "gh_workflow_stats"

RSpec.describe GhWorkflowStats::Stats do
  let(:sample_runs) do
    [
      {
        "name" => "CI",
        "status" => "completed",
        "conclusion" => "success",
        "run_started_at" => "2026-03-18T10:00:00Z",
        "updated_at" => "2026-03-18T10:05:30Z",
        "created_at" => "2026-03-18T10:00:00Z"
      },
      {
        "name" => "CI",
        "status" => "completed",
        "conclusion" => "success",
        "run_started_at" => "2026-03-17T10:00:00Z",
        "updated_at" => "2026-03-17T10:08:00Z",
        "created_at" => "2026-03-17T10:00:00Z"
      },
      {
        "name" => "CI",
        "status" => "completed",
        "conclusion" => "failure",
        "run_started_at" => "2026-03-16T10:00:00Z",
        "updated_at" => "2026-03-16T10:03:00Z",
        "created_at" => "2026-03-16T10:00:00Z"
      },
      {
        "name" => "Lint",
        "status" => "completed",
        "conclusion" => "success",
        "run_started_at" => "2026-03-18T10:00:00Z",
        "updated_at" => "2026-03-18T10:01:00Z",
        "created_at" => "2026-03-18T10:00:00Z"
      }
    ]
  end

  describe "#overall" do
    it "calculates overall stats" do
      stats = GhWorkflowStats::Stats.new(sample_runs).overall

      expect(stats.total_runs).to eq(4)
      expect(stats.successful).to eq(3)
      expect(stats.failed).to eq(1)
      expect(stats.success_rate).to eq(75.0)
    end
  end

  describe "#by_workflow" do
    it "groups stats by workflow name" do
      stats = GhWorkflowStats::Stats.new(sample_runs).by_workflow

      expect(stats.length).to eq(2)

      ci_stats = stats.find { |s| s.workflow_name == "CI" }
      expect(ci_stats.total_runs).to eq(3)
      expect(ci_stats.successful).to eq(2)
      expect(ci_stats.failed).to eq(1)

      lint_stats = stats.find { |s| s.workflow_name == "Lint" }
      expect(lint_stats.total_runs).to eq(1)
      expect(lint_stats.success_rate).to eq(100.0)
    end

    it "sorts by total runs descending" do
      stats = GhWorkflowStats::Stats.new(sample_runs).by_workflow

      expect(stats.first.workflow_name).to eq("CI")
    end
  end

  describe "duration calculations" do
    it "calculates average duration in seconds" do
      stats = GhWorkflowStats::Stats.new(sample_runs).overall

      # (330 + 480 + 180 + 60) / 4 = 262.5 -> 262
      expect(stats.avg_duration_seconds).to eq(262)
    end
  end
end

RSpec.describe GhWorkflowStats::Formatter do
  let(:formatter) { GhWorkflowStats::Formatter.new(color: false) }

  describe "#format_summary" do
    it "formats zero runs gracefully" do
      stats = GhWorkflowStats::Stats::RunStats.new(
        workflow_name: "All",
        total_runs: 0,
        successful: 0,
        failed: 0,
        cancelled: 0,
        in_progress: 0,
        success_rate: 0,
        avg_duration_seconds: 0,
        min_duration_seconds: 0,
        max_duration_seconds: 0
      )

      output = formatter.format_summary(stats, days: 7)
      expect(output).to include("No workflow runs found")
    end
  end
end
