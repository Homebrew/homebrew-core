class Render < Formula
  desc "Command-line interface for Render"
  homepage "https://render.com/docs/cli"
  url "https://github.com/render-oss/cli/archive/refs/tags/v2.44.0.tar.gz"
  sha256 "3d4ac8a5738642c13cb20d93510bcd330819b398fa5f55097e7d12c58b407718"
  license "Apache-2.0"
  head "https://github.com/render-oss/cli.git", branch: "main"

  bottle do
    manifest_sha256 "5b6df07c03b00fd83535a9faac18f86ad04f17e286dd8b345e7c45825b948ba3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b4273f1539f67c01909b539385569107e069e3cb7627a70b0e66832559c0e3a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b4273f1539f67c01909b539385569107e069e3cb7627a70b0e66832559c0e3a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b4273f1539f67c01909b539385569107e069e3cb7627a70b0e66832559c0e3a3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "311eabed5afd6b2768ac95a50406b4a52f0230cedc9db4f7e78865d94f6c9203"
    sha256 cellar: :any,                 x86_64_linux:      "e771f48182fdebb5029f87bfd5aff13ba0fed62b8af6e98126aa1bce0a5d5ede"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/render-oss/cli/pkg/cfg.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/render --version")

    output = shell_output("#{bin}/render services -o json 2>&1", 1)
    assert_match "Error: no workspace set. Use `render workspace set` to set a workspace", output
  end
end
