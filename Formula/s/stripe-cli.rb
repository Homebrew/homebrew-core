class StripeCli < Formula
  desc "Command-line tool for Stripe"
  homepage "https://docs.stripe.com/stripe-cli"
  url "https://github.com/stripe/stripe-cli/archive/refs/tags/v1.55.19.tar.gz"
  sha256 "226b1c33bdd837ca5383909cdf7be60036d1b7d71c2a1723f27d8d32f65a4db8"
  license "Apache-2.0"

  # Upstream creates releases as pre-releases before promoting them
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0cac99ddd00f0755ec975e40e01bc470b035d4cb8b505b1aec0c4fe80e4c8fa8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "915d9aa56d70a1e5a168b6969e607214344ec631290981e7316cc32547603aad"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "915d9aa56d70a1e5a168b6969e607214344ec631290981e7316cc32547603aad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "915d9aa56d70a1e5a168b6969e607214344ec631290981e7316cc32547603aad"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b4f72ff1ecea108afb475aac595083e9963b643b1ec5f5dae31b3c8c503ac220"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "fa01c4ab3ad29c3d4cf76d05736330eaadb0f6419451391aac9014576233e1ba"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # See configuration in `.goreleaser` directory
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"
    ldflags = %W[-X github.com/stripe/stripe-cli/pkg/version.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:, output: bin/"stripe"), "cmd/stripe/main.go"

    generate_completions_from_executable(bin/"stripe", "completion", "--write-to-stdout", "--shell")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/stripe version")
    assert_match "secret or restricted key",
                 shell_output("#{bin}/stripe --api-key=not_real_key get ch_1EGYgUByst5pquEtjb0EkYha 2>&1", 1)
    assert_match "-F __start_stripe",
                 shell_output("bash -c 'source #{bash_completion}/stripe && complete -p stripe'")
  end
end
