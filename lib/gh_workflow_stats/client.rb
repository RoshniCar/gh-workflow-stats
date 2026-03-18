# frozen_string_literal: true

require "net/http"
require "json"
require "uri"

module GhWorkflowStats
  class Client
    API_BASE = "https://api.github.com"

    def initialize(token: nil)
      @token = token || ENV["GITHUB_TOKEN"] || ENV["GH_TOKEN"]
      raise AuthError, "No GitHub token found. Set GITHUB_TOKEN or GH_TOKEN env var." unless @token
    end

    def workflows(repo)
      get("/repos/#{repo}/actions/workflows")["workflows"] || []
    end

    def workflow_runs(repo, workflow_id, per_page: 30)
      get("/repos/#{repo}/actions/workflows/#{workflow_id}/runs", per_page: per_page)["workflow_runs"] || []
    end

    def all_runs(repo, per_page: 100, days: 7)
      runs = get("/repos/#{repo}/actions/runs", per_page: per_page)["workflow_runs"] || []
      cutoff = Time.now - (days * 24 * 60 * 60)
      runs.select { |r| Time.parse(r["created_at"]) > cutoff }
    end

    private

    def get(path, **params)
      uri = URI("#{API_BASE}#{path}")
      uri.query = URI.encode_www_form(params) if params.any?

      request = Net::HTTP::Get.new(uri)
      request["Authorization"] = "Bearer #{@token}"
      request["Accept"] = "application/vnd.github+json"
      request["X-GitHub-Api-Version"] = "2022-11-28"

      response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
        http.request(request)
      end

      case response.code.to_i
      when 200
        JSON.parse(response.body)
      when 401
        raise AuthError, "Invalid GitHub token"
      when 404
        raise NotFoundError, "Repository or workflow not found"
      else
        raise Error, "GitHub API error: #{response.code} - #{response.body}"
      end
    end
  end
end
