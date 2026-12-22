class Octl < Formula
  desc "Modern CLI for Outscale"
  homepage "https://github.com/outscale/octl"
  url "https://github.com/outscale/octl/archive/refs/tags/v0.0.38.tar.gz"
  sha256 "2ccf43e635300a2b408a8b5add62b1e2ddc057541821a9e9cf862453739d489e"
  license "BSD-3-Clause"
  head "https://github.com/outscale/octl.git", branch: "main"

  bottle do
    manifest_sha256 "a3a00e9b8301838dc9840ece731f0ca723fe4ac94bcb29562fd9aef828def447"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4414752a41e567ed3d296fd28fcf5227f8bff2f97cfa900a70e96106bcc0ad30"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "72f609eee58f11aeb714e747eedaf6885d2a87d0d9548c6994669c261264a828"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0743e4dd511664738557b19840d43c8ea8d1d825878e5814e3bfb5349822a817"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d81545b8f9019466177a7f7c4f49fb88ff6d5be451bc9029c67213bf3936044b"
    sha256 cellar: :any,                 x86_64_linux:      "925d2ea7b9fc3705c929bdad390ed4bf5ad7bae5ceb0f54e0f2ee2f4e920b765"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/outscale/octl/pkg/version.Version=v#{version}]
    system "go", "build", *std_go_args(ldflags:, tags: "homebrew")

    generate_completions_from_executable(bin/"octl", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/octl --version")

    assert_match "One CLI to rule them all", shell_output("#{bin}/octl 2>&1")

    config = testpath/"config.json"
    system bin/"octl", "profile", "add", "brew-test",
           "--ak", "AKIADUMMY", "--sk", "SKDUMMY", "--region", "eu-west-2", "--config", config
    assert_match "eu-west-2", shell_output("#{bin}/octl profile list --config #{config}")
  end
end
