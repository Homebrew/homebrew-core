class Dependabot < Formula
  desc "Tool for testing and debugging Dependabot update jobs"
  homepage "https://github.com/dependabot/cli"
  url "https://github.com/dependabot/cli/archive/refs/tags/v1.98.0.tar.gz"
  sha256 "ba9835fefc45fff9f43a569af2cffc195255b7e9037039d093606ac3c30531f2"
  license "MIT"
  head "https://github.com/dependabot/cli.git", branch: "main"

  bottle do
    manifest_sha256 "bd8a73f03f91266fe4f7d4ac87a2e9a52d8df144bf4f7e6f7e6624f0f015932e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ba9b8937bacd22a0fc47e9126a38a4a8a70c8a83d9977e4e7cf1d24b9c4805c5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ba9b8937bacd22a0fc47e9126a38a4a8a70c8a83d9977e4e7cf1d24b9c4805c5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ba9b8937bacd22a0fc47e9126a38a4a8a70c8a83d9977e4e7cf1d24b9c4805c5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c0fb07774c302060d11a5e289b04c1898981d1158e1317bc09786e64630eb9a5"
    sha256 cellar: :any,                 x86_64_linux:      "27e6da73e7c1cb0bcf09da0b9fcb573aa27bcd60c890c37ccd57d9f1a977a9be"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/dependabot/cli/cmd/dependabot/internal/cmd.version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/dependabot"

    generate_completions_from_executable(bin/"dependabot", shell_parameter_format: :cobra)
  end

  test do
    ENV["DOCKER_HOST"] = "unix://#{testpath}/invalid.sock"
    assert_match("dependabot version #{version}", shell_output("#{bin}/dependabot --version"))
    output = shell_output("#{bin}/dependabot update bundler Homebrew/homebrew 2>&1", 1)
    assert_match("Cannot connect to the Docker daemon", output)
  end
end
