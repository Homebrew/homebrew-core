class Webdav < Formula
  desc "Simple and standalone WebDAV server"
  homepage "https://github.com/hacdias/webdav"
  url "https://github.com/hacdias/webdav/archive/refs/tags/v6.0.3.tar.gz"
  sha256 "3cf1e4333907782befcf3060a2e79b68babcd92f8871d7c95a47734bcef95827"
  license "MIT"
  head "https://github.com/hacdias/webdav.git", branch: "main"

  bottle do
    manifest_sha256 "23529af459a05e64566f0287a2a76b6965516d794e18adda9fb03012aaf847db"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "91d7709523f768d813f4870a4cc3dd47bc57bc453bcba20d85153cfb16aefb94"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "91d7709523f768d813f4870a4cc3dd47bc57bc453bcba20d85153cfb16aefb94"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "91d7709523f768d813f4870a4cc3dd47bc57bc453bcba20d85153cfb16aefb94"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "874d51dc466596d773001b4f9556124987a59a51e8d4adaf7d0c08e0f30d122c"
    sha256 cellar: :any,                 x86_64_linux:      "4a8773c4430e71629f9466edb9ec4d4033fee102cfc4bcd3d84c5b47e434625d"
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
