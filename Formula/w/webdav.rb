class Webdav < Formula
  desc "Simple and standalone WebDAV server"
  homepage "https://github.com/hacdias/webdav"
  url "https://github.com/hacdias/webdav/archive/refs/tags/v6.0.0.tar.gz"
  sha256 "7a6024c94ab788af63b690cb896270e4e89dea396e3d771dd25f38b4fde6c7c4"
  license "MIT"
  head "https://github.com/hacdias/webdav.git", branch: "main"

  bottle do
    manifest_sha256 "ec7c396fa4a599b11b787ead0130691bfa2e1f3c4ec5b13a92dccc92c9bf7ab2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "048fabda21572f4653dd1def323fae64f6b0853eb5a3ef9a2d9a2aa0bce7cba9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "048fabda21572f4653dd1def323fae64f6b0853eb5a3ef9a2d9a2aa0bce7cba9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "048fabda21572f4653dd1def323fae64f6b0853eb5a3ef9a2d9a2aa0bce7cba9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b98f6cdadeb3cafc69d1c92bc5a4462547e81e745015dcc4f7aaf335899f2dd8"
    sha256 cellar: :any,                 x86_64_linux:      "54ea3c0e2dc651ee90311b027611d051073009ece42743464b97f51ed7536f96"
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
