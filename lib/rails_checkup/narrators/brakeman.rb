# frozen_string_literal: true

module RailsCheckup
  module Narrators
    class Brakeman
      TOP_WARNINGS = {
        "SQL Injection" => {
          title: "Possible SQL injection",
          summary: "User input may be reaching a SQL query.",
          fix: "Use parameter binding or Rails hash conditions."
        },
        "Cross-Site Scripting" => {
          title: "Possible cross-site scripting",
          summary: "Untrusted content may be rendered into a response.",
          fix: "Escape output or use Rails helpers that mark only trusted HTML as safe."
        },
        "Cross Site Scripting" => {
          title: "Possible cross-site scripting",
          summary: "Untrusted content may be rendered into a response.",
          fix: "Escape output or use Rails helpers that mark only trusted HTML as safe."
        },
        "Command Injection" => {
          title: "Possible command injection",
          summary: "User input may be reaching a shell command.",
          fix: "Avoid shell interpolation; pass arguments as arrays or use safer APIs."
        },
        "Mass Assignment" => {
          title: "Possible mass assignment",
          summary: "Request parameters may assign fields that should not be user-controlled.",
          fix: "Use strong parameters and permit only the fields this action accepts."
        },
        "Cross-Site Request Forgery" => {
          title: "Possible CSRF protection issue",
          summary: "A controller action may be missing request forgery protection.",
          fix: "Enable Rails request forgery protection unless this endpoint is intentionally exempt."
        },
        "Cross Site Request Forgery" => {
          title: "Possible CSRF protection issue",
          summary: "A controller action may be missing request forgery protection.",
          fix: "Enable Rails request forgery protection unless this endpoint is intentionally exempt."
        },
        "Redirect" => {
          title: "Possible unsafe redirect",
          summary: "User input may control a redirect target.",
          fix: "Allow only trusted redirect targets or validate the destination host."
        },
        "Unsafe Redirect" => {
          title: "Possible unsafe redirect",
          summary: "User input may control a redirect target.",
          fix: "Allow only trusted redirect targets or validate the destination host."
        }
      }.freeze

      def initialize(warning)
        @warning = warning
      end

      def title
        entry.fetch(:title, fallback_title)
      end

      def summary
        entry.fetch(:summary, @warning["message"].to_s)
      end

      def fix
        entry.fetch(:fix, "Review the Brakeman warning and follow the linked guidance.")
      end

      private

      def entry
        TOP_WARNINGS.fetch(@warning["warning_type"].to_s, {})
      end

      def fallback_title
        @warning["warning_type"].to_s.empty? ? "Brakeman warning" : @warning["warning_type"].to_s
      end
    end
  end
end
