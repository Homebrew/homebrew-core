class Logdy < Formula
  desc "Web based real-time log viewer"
  homepage "https://logdy.dev"
  url "https://github.com/logdyhq/logdy-core/archive/refs/tags/v0.20.2.tar.gz"
  sha256 "62cf900f36a76c211cd7eef48aee9fe1a867208457dbafff62f5b3da0e16f477"
  license "Apache-2.0"
  head "https://github.com/logdyhq/logdy-core.git", branch: "main"

  bottle do
    manifest_sha256 "4dff323f38114c9a81268403fd899343133a7731aafa2d6ac2392a5744c9e8aa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "af6b2cd9fbbd0beb5acc0d875d3e7a7703d71c79a7db08796d9a4231275b4180"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "af6b2cd9fbbd0beb5acc0d875d3e7a7703d71c79a7db08796d9a4231275b4180"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "af6b2cd9fbbd0beb5acc0d875d3e7a7703d71c79a7db08796d9a4231275b4180"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b9ab731a306c134ffa361f05d5b406472523fc0a0e38c0c3603969d427369f3b"
    sha256 cellar: :any,                 x86_64_linux:      "b1c400e1f7ecebb71ba0f6a053607eb859375d14cf5a120280244eb87413b1d1"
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
