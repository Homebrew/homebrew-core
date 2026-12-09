class Webdav < Formula
  desc "Simple and standalone WebDAV server"
  homepage "https://github.com/hacdias/webdav"
  url "https://github.com/hacdias/webdav/archive/refs/tags/v6.0.0.tar.gz"
  sha256 "7a6024c94ab788af63b690cb896270e4e89dea396e3d771dd25f38b4fde6c7c4"
  license "MIT"
  head "https://github.com/hacdias/webdav.git", branch: "main"

  bottle do
    manifest_sha256 "4f2ce2760dca359c87151cd6677cc6262702f27b330fd06194fe3172a8218ea4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f1a3b65b04f94157b0e4a69019110818c33eceeaa2f17f5df51c1762d230d65c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f1a3b65b04f94157b0e4a69019110818c33eceeaa2f17f5df51c1762d230d65c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f1a3b65b04f94157b0e4a69019110818c33eceeaa2f17f5df51c1762d230d65c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b8c7a4c9669fab3ddeabd9c50f7449823d9cf4c1ab83d6d6b85f7a08a3ec264c"
    sha256 cellar: :any,                 x86_64_linux:      "5da4b0a0425c8e4bf84dd0128c8f3dccd15ecaed600180bbd9104207469c28a9"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/hacdias/webdav/v#{version.major}/cmd.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"webdav", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    (testpath/"config.yaml").write <<~YAML
      address: 127.0.0.1
      port: #{port}
      directory: #{testpath}
    YAML

    (testpath/"hello").write "World!"

    with_test_process(bin/"webdav", "--config", testpath/"config.yaml", signal: "INT") do
      sleep 2

      assert_match "World!", shell_output("curl -s --retry 5 --retry-connrefused http://127.0.0.1:#{port}/hello")
      assert_match version.to_s, shell_output("#{bin}/webdav version")
    end
  end
end
