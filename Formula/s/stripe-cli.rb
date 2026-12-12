class StripeCli < Formula
  desc "Command-line tool for Stripe"
  homepage "https://docs.stripe.com/stripe-cli"
  url "https://github.com/stripe/stripe-cli/archive/refs/tags/v1.56.3.tar.gz"
  sha256 "4409bd2099d19d976482c2d2c457bbf27c6d7408919e1cf32d186525fa4c78aa"
  license "Apache-2.0"

  # Upstream creates releases as pre-releases before promoting them
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "50b6c143a20b269ef5a4db324e43fc7a4970c81ea84f9891ea5d2e8491094e1e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d3e767bf29b9193ed8532d3ee652f91fde9589c33c6eb659f6fa0846db526f4a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d3e767bf29b9193ed8532d3ee652f91fde9589c33c6eb659f6fa0846db526f4a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d3e767bf29b9193ed8532d3ee652f91fde9589c33c6eb659f6fa0846db526f4a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "736910eadbee4c1b74dfcdac2eb4c9c951dda7bb3d36c8bb260de1f5b68db11b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "298e85919358e7178c43e73f2241bac5f05d31bd27a8c415c8e7f3327dd7f66f"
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
