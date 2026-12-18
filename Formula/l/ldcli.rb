class Ldcli < Formula
  desc "CLI for managing LaunchDarkly feature flags"
  homepage "https://launchdarkly.com/docs/home/getting-started/ldcli"
  url "https://github.com/launchdarkly/ldcli/archive/refs/tags/v4.0.2.tar.gz"
  sha256 "31e838f9fb7cfcdabdfc114dff06c97bee56e7e016b0ad25373f1983c06c289e"
  license "Apache-2.0"
  head "https://github.com/launchdarkly/ldcli.git", branch: "main"

  bottle do
    manifest_sha256 "f5641a609182e11dc62d21e90781ffb47d9c7a36ec3172c37ab11af41302636f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "80331ce1c470c2968c3ace3dc4409989619b937f4846ae0ae40c9cba234c7a3b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bc06f148ede49ef7f9bb6a0c1a46d38f89c5f5a6613ee90e0b6905e54110ad42"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "88fa75e4db6bdaea6cb5ef0b4c8fe58bd7d5da64a498e562b8328f3689880a18"
    sha256 cellar: :any,                 arm64_linux:       "6be25050da1cbcb6ec81a0c80164cbc1bba6321137f1714ff0ac618e3bcf5c2c"
    sha256 cellar: :any,                 x86_64_linux:      "b640ddf75b2ac27cd0c10496b7ca70551d80b4585cac9dc433321817254f551d"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"

    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")

    generate_completions_from_executable(bin/"ldcli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ldcli --version")

    output = shell_output("#{bin}/ldcli flags list --access-token=Homebrew --project=Homebrew 2>&1", 1)
    assert_match "Invalid account ID header", output
  end
end
