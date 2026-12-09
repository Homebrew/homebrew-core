class Logdy < Formula
  desc "Web based real-time log viewer"
  homepage "https://logdy.dev"
  url "https://github.com/logdyhq/logdy-core/archive/refs/tags/v0.19.1.tar.gz"
  sha256 "71398032f91dc9b8e018da72b8d806588500cd7ddc006b03160d0adf5c4528b5"
  license "Apache-2.0"
  head "https://github.com/logdyhq/logdy-core.git", branch: "main"

  bottle do
    manifest_sha256 "b5198e6e39457c79fcd41ade423ff355c991b6a9439e742a592eaafbf4c9ffdd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b4174435fc6fbb3e8eeecb82c0a3b23e889c2eea5225a63c27d3b051dbc999c6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b4174435fc6fbb3e8eeecb82c0a3b23e889c2eea5225a63c27d3b051dbc999c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b4174435fc6fbb3e8eeecb82c0a3b23e889c2eea5225a63c27d3b051dbc999c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1a594846b0f1dec516fae68fbf02c4b6063f5e0f40e19fc4a0e5c94ec264dc81"
    sha256 cellar: :any,                 x86_64_linux:      "c2544f90cf5857cecfe1c91ce4a814f2ca64ffe86ac56b9be2bfe30e2b117d2b"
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
