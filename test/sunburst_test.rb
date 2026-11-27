# frozen_string_literal: true

require "minitest/autorun"
require "open3"
require "tmpdir"
require_relative "../plugins/sunburst-images/skills/sunburst-images/scripts/lib/sunburst"

class SunburstTest < Minitest::Test
  CLI = File.expand_path("../plugins/sunburst-images/skills/sunburst-images/scripts/sunburst", __dir__)

  def request(**options)
    Sunburst::ImageRequest.new(prompt: "A sunlit garden", **options)
  end

  def test_defaults_and_all_library_entries
    assert_equal "openai/gpt-image-2.6/sunburst/text-to-image", Sunburst::Configuration::DEFAULT_MODEL
    payloads = [request.to_payload] + Sunburst::PromptLibrary.entries.values.map do |entry|
      spec = entry.to_spec
      spec.delete(:name)
      Sunburst::ImageRequest.new(**spec).to_payload
    end
    assert_equal 9, payloads.size
    payloads.each do |payload|
      assert_equal "high", payload[:quality]
      assert_equal "high", payload[:reasoning_effort]
    end
    payload = request(quality: "max", reasoning_effort: "low").to_payload
    assert_equal "max", payload[:quality]
    assert_equal "low", payload[:reasoning_effort]
  end

  def test_schema_limits_reject_invalid_requests_before_submission
    [
      { reasoning_effort: "xhigh" }, { num_images: 0 }, { num_images: 11 },
      { image_size: [512, 512] }, { image_size: [3840, 3840] },
      { image_size: [1025, 1024] }, { image_size: [3840, 1024] },
      { output_format: "svg", num_images: 2 }, { frame_count: 17 },
      { frame_duration_ms: 19 }, { svg_model: "unknown" },
      { output_format: "png", output_compression: 80 }
    ].each do |options|
      assert_raises(Sunburst::InvalidInputError, options.inspect) { request(**options) }
    end
    assert_raises(Sunburst::InvalidInputError) do
      Sunburst::ImageRequest.new(prompt: "x" * 32_001)
    end
    assert_equal 10, request(num_images: 10).num_images
    assert_equal({ width: 3840, height: 2160 }, request(image_size: [3840, 2160]).image_size)
    assert_equal({ width: 1024, height: 640 }, request(image_size: [1024, 640]).image_size)
  end

  def test_new_formats_and_optional_controls
    payload = request(output_format: "gif", frame_count: 4, frame_duration_ms: 120).to_payload
    assert_equal 4, payload[:frame_count]
    assert_equal 120, payload[:frame_duration_ms]
    assert_equal "gpt-6-astra", request(output_format: "svg", svg_model: "gpt-6-astra").to_payload[:svg_model]
    assert request.to_payload[:enable_safety_checker]
    refute request.to_payload.key?(:frame_count)
    { "image/gif" => "gif", "image/svg+xml" => "svg" }.each do |mime, extension|
      assert_equal extension, Sunburst::Image.new(url: "https://example.test/image", content_type: mime).extension
    end
  end

  # Run the real CLI against Excon's in-process mock transport. Any unexpected
  # URL fails; no credentials or paid generation calls are used.
  def with_cli(*arguments, stdin: "")
    Dir.mktmpdir("sunburst-test") do |dir|
      stub = File.join(dir, "fal_stub.rb")
      File.write(stub, <<~'RUBY')
        require "excon"
        require "json"
        Excon.defaults[:mock] = true
        Excon.stub({ method: :post, host: "queue.fal.run", path: "/openai/gpt-image-2.6/sunburst/text-to-image" }) do |params|
          File.write(ENV.fetch("TEST_PAYLOAD"), params[:body])
          { status: 200, body: JSON.generate(request_id: "test-id",
              status_url: "https://queue.fal.run/custom/status",
              response_url: "https://queue.fal.run/custom/result") }
        end
        Excon.stub({ method: :get, host: "queue.fal.run", path: "/custom/status" },
                   { status: 200, body: '{"status":"COMPLETED"}' })
        Excon.stub({ method: :get, host: "queue.fal.run", path: "/custom/result" },
                   { status: 200, body: '{"images":[{"url":"https://media.example.test/image","content_type":"image/svg+xml"}]}' })
        Excon.stub({ method: :get, host: "media.example.test", path: "/image" },
                   { status: 200, body: '<svg xmlns="http://www.w3.org/2000/svg"/>' })
      RUBY
      env = {
        "RUBYOPT" => "-r#{stub}", "FAL_KEY" => "offline-test-key",
        "FAL_HOST" => nil, "SUNBURST_MODEL" => nil, "SUNBURST_QUEUE_BASE" => nil,
        "TEST_PAYLOAD" => File.join(dir, "payload.json")
      }
      stdout, stderr, status = Open3.capture3(env, RbConfig.ruby, CLI, *arguments,
                                             "--out", dir, "--quiet", stdin_data: stdin)
      assert status.success?, "#{stdout}\n#{stderr}"
      payload = JSON.parse(File.read(env["TEST_PAYLOAD"]))
      sidecar = JSON.parse(File.read(Dir[File.join(dir, "*.json")].find { |p| !p.end_with?("payload.json") }))
      assert File.exist?(sidecar.fetch("images").first.fetch("path"))
      assert_equal ".svg", File.extname(sidecar.fetch("images").first.fetch("path"))
      yield payload, sidecar
    end
  end

  def test_cli_custom_prompt_defaults_reach_request_and_sidecar
    with_cli("prompt", stdin: "A sunlit garden") do |payload, sidecar|
      assert_equal "high", payload["quality"]
      assert_equal "high", payload["reasoning_effort"]
      assert_equal payload.reject { |key, _| key == "prompt" }, sidecar["input"]
    end
  end

  def test_cli_library_overrides_reach_request_and_sidecar
    with_cli("generate", "game_hud", "--quality", "medium", "--reasoning-effort", "low",
             "--format", "svg", "--svg-model", "gpt-6-astra") do |payload, sidecar|
      assert_equal "medium", payload["quality"]
      assert_equal "low", payload["reasoning_effort"]
      assert_equal "gpt-6-astra", payload["svg_model"]
      assert_equal payload.reject { |key, _| key == "prompt" }, sidecar["input"]
    end
  end
end
