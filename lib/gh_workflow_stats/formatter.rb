# frozen_string_literal: true

module GhWorkflowStats
  class Formatter
    COLORS = {
      green: "\e[32m",
      red: "\e[31m",
      yellow: "\e[33m",
      cyan: "\e[36m",
      dim: "\e[2m",
      bold: "\e[1m",
      reset: "\e[0m"
    }.freeze

    def initialize(color: true)
      @color = color
    end

    def format_summary(stats, days:)
      lines = []
      lines << colorize("📊 Workflow Stats (last #{days} days)", :bold)
      lines << ""

      if stats.total_runs.zero?
        lines << colorize("No workflow runs found", :dim)
        return lines.join("\n")
      end

      lines << "#{colorize("Total runs:", :dim)} #{stats.total_runs}"
      lines << "#{colorize("Success rate:", :dim)} #{format_rate(stats.success_rate)}"
      lines << "#{colorize("Avg duration:", :dim)} #{format_duration(stats.avg_duration_seconds)}"
      lines << ""
      lines << "#{colorize("✓", :green)} #{stats.successful} passed  " \
               "#{colorize("✗", :red)} #{stats.failed} failed  " \
               "#{colorize("○", :yellow)} #{stats.cancelled} cancelled"

      lines.join("\n")
    end

    def format_breakdown(workflow_stats)
      return "" if workflow_stats.empty?

      lines = []
      lines << ""
      lines << colorize("By workflow:", :bold)

      workflow_stats.each do |ws|
        status = ws.success_rate >= 90 ? :green : (ws.success_rate >= 70 ? :yellow : :red)
        rate = colorize("#{ws.success_rate}%", status)

        lines << "  #{ws.workflow_name}"
        lines << "    #{rate} success (#{ws.total_runs} runs, avg #{format_duration(ws.avg_duration_seconds)})"
      end

      lines.join("\n")
    end

    private

    def format_rate(rate)
      color = rate >= 90 ? :green : (rate >= 70 ? :yellow : :red)
      colorize("#{rate}%", color)
    end

    def format_duration(seconds)
      return "0s" if seconds.zero?

      if seconds < 60
        "#{seconds}s"
      elsif seconds < 3600
        "#{seconds / 60}m #{seconds % 60}s"
      else
        hours = seconds / 3600
        mins = (seconds % 3600) / 60
        "#{hours}h #{mins}m"
      end
    end

    def colorize(text, color)
      return text unless @color

      "#{COLORS[color]}#{text}#{COLORS[:reset]}"
    end
  end
end
