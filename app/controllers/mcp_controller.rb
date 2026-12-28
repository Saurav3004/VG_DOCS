# frozen_string_literal: true

class McpController < ActionController::Metal
  TOOL_CONTROLLERS = {
    'search_templates' => Mcp::SearchTemplatesController,
    'load_template' => Mcp::LoadTemplateController,
    'create_template' => Mcp::CreateTemplateController,
    'send_documents' => Mcp::SendDocumentsController,
    'search_documents' => Mcp::SearchDocumentsController
  }.freeze

  TOOLS = TOOL_CONTROLLERS.map { |_, controller| controller::SCHEMA }.freeze

  class << self
    def tools_for(ability)
      TOOL_CONTROLLERS.filter_map do |name, controller|
        controller::SCHEMA if tool_allowed?(name, ability)
      end
    end

    private

    def tool_allowed?(name, ability)
      case name
      when 'search_templates', 'load_template'
        ability.can?(:read, Template)
      when 'search_documents'
        ability.can?(:read, Submission)
      when 'create_template'
        ability.can?(:create, Template)
      when 'send_documents'
        ability.can?(:read, Template) && ability.can?(:create, Submission)
      else
        false
      end
    end
  end

  def call
    return Mcp::ProtocolController.dispatch(:ok, request, response) if request.raw_post.blank?

    body = JSON.parse(request.raw_post)
    body = nil unless body.is_a?(Hash)

    request.request_parameters = body || {}

    action =
      case body&.dig('method')
      when 'initialize' then :initialize_request
      when 'notifications/initialized' then :initialized_notification
      when 'ping' then :ping
      when 'tools/list' then :tools_list
      when 'tools/call'
        tool = TOOL_CONTROLLERS[body.dig('params', 'name')]

        return tool.dispatch(:call, request, response) if tool

        :tool_not_found
      else
        :method_not_found
      end

    Mcp::ProtocolController.dispatch(action, request, response)
  rescue JSON::ParserError
    request.request_parameters = {}

    Mcp::ProtocolController.dispatch(:parse_error, request, response)
  end
end
