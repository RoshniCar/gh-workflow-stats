# frozen_string_literal: true

require_relative "gh_workflow_stats/version"
require_relative "gh_workflow_stats/client"
require_relative "gh_workflow_stats/stats"
require_relative "gh_workflow_stats/formatter"

module GhWorkflowStats
  class Error < StandardError; end
  class AuthError < Error; end
  class NotFoundError < Error; end
end
