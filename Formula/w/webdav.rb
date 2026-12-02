class Webdav < Formula
  desc "Simple and standalone WebDAV server"
  homepage "https://github.com/hacdias/webdav"
  url "https://github.com/hacdias/webdav/archive/refs/tags/v5.18.0.tar.gz"
  sha256 "c8f8867e4e35c28624234d53d879b0aa0f1dddca0b70a43aecfdab1f8c9b25d8"
  license "MIT"
  head "https://github.com/hacdias/webdav.git", branch: "main"

  bottle do
    manifest_sha256 "d350a569857eef7c314203d6e53372aef6e294eb47bb5808d224ff37b5e8f4bc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fddb714ef26e5a8d0ea8a0b889671207bcbc217c8702a3bde92d0ebde57cd427"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fddb714ef26e5a8d0ea8a0b889671207bcbc217c8702a3bde92d0ebde57cd427"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fddb714ef26e5a8d0ea8a0b889671207bcbc217c8702a3bde92d0ebde57cd427"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "57d9be43a2e0dfc53b727b05f22d5906c553aaeb0e49838d69f40cfd8516421c"
    sha256 cellar: :any,                 x86_64_linux:      "22af26ef7c74a4f492b7615a26ebc8f575f442f7fd730dec830d9e32c3c691b9"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/hacdias/webdav/v5/cmd.version=#{version}"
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

      assert_match "World!", shell_output("curl -s http://127.0.0.1:#{port}/hello")
      assert_match version.to_s, shell_output("#{bin}/webdav version")
    end
  end
end
