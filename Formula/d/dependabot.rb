class Dependabot < Formula
  desc "Tool for testing and debugging Dependabot update jobs"
  homepage "https://github.com/dependabot/cli"
  url "https://github.com/dependabot/cli/archive/refs/tags/v1.99.0.tar.gz"
  sha256 "63e13e2d3dec5c50bbf962f844d524cd043602b6dfcf5acce9f6de87285dc267"
  license "MIT"
  head "https://github.com/dependabot/cli.git", branch: "main"

  bottle do
    manifest_sha256 "c260456f87771b56580a98ec97bf4c00ed07fe5c5ccac3b2b83b872761c9d92b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7fc05be7e9918b9973a4db0594a185593c5580251ba4da19af844ad4ef1121f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7fc05be7e9918b9973a4db0594a185593c5580251ba4da19af844ad4ef1121f7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7fc05be7e9918b9973a4db0594a185593c5580251ba4da19af844ad4ef1121f7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5225474ea017e90c723a1e31d916772222cd09239c30139d6e859231b8f44968"
    sha256 cellar: :any,                 x86_64_linux:      "a649e462a697dff5fe98efa53b23ea93c39883a05884bb4ff25e799ac9ec906a"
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
