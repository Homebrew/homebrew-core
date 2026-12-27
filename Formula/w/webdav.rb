class Webdav < Formula
  desc "Simple and standalone WebDAV server"
  homepage "https://github.com/hacdias/webdav"
  url "https://github.com/hacdias/webdav/archive/refs/tags/v6.0.2.tar.gz"
  sha256 "f06617a7f33ef4e986538b5a241387e966c71c6618c762d2e394df36513db6b8"
  license "MIT"
  head "https://github.com/hacdias/webdav.git", branch: "main"

  bottle do
    manifest_sha256 "3ef10f5cf5342560a88fc400e5a80e17f3b51c3db713c9bd83d2ccfe39ee8a7c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3953430c07c991f4e734ed8627768eaa0c4ef66318408797f5ef7b8fa36c32d7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3953430c07c991f4e734ed8627768eaa0c4ef66318408797f5ef7b8fa36c32d7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3953430c07c991f4e734ed8627768eaa0c4ef66318408797f5ef7b8fa36c32d7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "76c88acb0b62c8f801e1c39ae1edf26e3c62e3b7f7660b108e00ade406b3d9ff"
    sha256 cellar: :any,                 x86_64_linux:      "25328a6db69e194935cea23729461340e036333c56d74cc7abe74bc8257bdb9a"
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
