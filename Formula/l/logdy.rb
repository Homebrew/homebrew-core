class Logdy < Formula
  desc "Web based real-time log viewer"
  homepage "https://logdy.dev"
  url "https://github.com/logdyhq/logdy-core/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "7553d2cb8391a4619bc186feed6de48bbe5fc577b9246a5481a00f063dc6bcd0"
  license "Apache-2.0"
  head "https://github.com/logdyhq/logdy-core.git", branch: "main"

  bottle do
    manifest_sha256 "7b289db1d06b84229a226c703c3878e671b3e2791927feac2668e9f79a8df9fa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5b95d96df9193dfe2ea09c6123425285b81201be94d309a2717cb2121ed89cc8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5b95d96df9193dfe2ea09c6123425285b81201be94d309a2717cb2121ed89cc8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5b95d96df9193dfe2ea09c6123425285b81201be94d309a2717cb2121ed89cc8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7f477771f079eb86c984c6887e93f23986c4166260c96c15315af4b78e854de0"
    sha256 cellar: :any,                 x86_64_linux:      "331e86a0d4a5e2bdf8ab7017c88018841c3d3d6183df45dffe74f9ed2896001d"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")

    generate_completions_from_executable(bin/"logdy", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    r, _, pid = PTY.spawn("#{bin}/logdy stdin --port=#{port}")
    assert_match "Listen to stdin (from pipe)", r.readline
  ensure
    Process.kill("TERM", pid)
  end
end
