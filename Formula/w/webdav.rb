class Webdav < Formula
  desc "Simple and standalone WebDAV server"
  homepage "https://github.com/hacdias/webdav"
  url "https://github.com/hacdias/webdav/archive/refs/tags/v6.0.1.tar.gz"
  sha256 "556fac37bc3e5e4e7dcc5d97cd288f0e50a0d7aa62aadc33dea95a02ca8488a4"
  license "MIT"
  head "https://github.com/hacdias/webdav.git", branch: "main"

  bottle do
    manifest_sha256 "6cf625d611cdc6d1fe4e197b2a94af8b8d6fb540ef04cb74dfbfea8143ea0238"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d5069df444d7a0b49bdae34470bf11006aaa269f98102f0531c453fd495a0976"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d5069df444d7a0b49bdae34470bf11006aaa269f98102f0531c453fd495a0976"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d5069df444d7a0b49bdae34470bf11006aaa269f98102f0531c453fd495a0976"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f6cabb7c876b3770e977a12cc27145121fffadbbd7895a079e55efd0c4810346"
    sha256 cellar: :any,                 x86_64_linux:      "f73961e4b8dc7358166e7bc1cf97eb49d2639bba8be2652bfd5617648b07a650"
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
