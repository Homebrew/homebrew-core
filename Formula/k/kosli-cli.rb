class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.65.3.tar.gz"
  sha256 "d6d2d806876f15c0f7440dd62ed5898d43d6c147c7d6aa9e48c6bd97f716841e"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a22b19751b82acf4dcac59dd3d9552fffc18f59c8481e95ee8248fa782546bc2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "daacb03536a2608ad7e2958a00585002581a9299710b53c54a437098e9c94da9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8b88fbf0d1524dff264194bf732d281ffbfafe7cf078400d9cdbcded1e51e283"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "70e90e3cb2c47f9d4367ed6cc50c2d9a826900c7497a45cb42275fd721527390"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f5bb5fde3053417ebbd47b75d84aeb6a05d9cab609d16c7d903cab47ae29896e"
    sha256 cellar: :any,                 x86_64_linux:      "24e9954b6c24b2cdc74294e43bdf7548b9d8190127411410dda27908daf647a5"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/kosli-dev/cli/internal/version.version=#{version}
      -X github.com/kosli-dev/cli/internal/version.gitCommit=#{tap.user}
      -X github.com/kosli-dev/cli/internal/version.gitTreeState=clean
    ]
    system "go", "build", *std_go_args(output: bin/"kosli", ldflags:), "./cmd/kosli"

    generate_completions_from_executable(bin/"kosli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kosli version")

    assert_match "OK", shell_output("#{bin}/kosli status")
  end
end
