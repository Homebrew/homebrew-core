class StripeCli < Formula
  desc "Command-line tool for Stripe"
  homepage "https://docs.stripe.com/stripe-cli"
  url "https://github.com/stripe/stripe-cli/archive/refs/tags/v1.56.4.tar.gz"
  sha256 "31eece143009581d990a60699a636abf83c48aaa4c12efd9fb1a85b988372ec3"
  license "Apache-2.0"

  # Upstream creates releases as pre-releases before promoting them
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6ffc9a7dcb9a8c3ba2122e9e87ca189c14d44e605851fad5f557b4cdbea02a30"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8a5eda7aac86cd8963f44653ff9d31dac2187c26088b5098e993cb9d848b13c0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8a5eda7aac86cd8963f44653ff9d31dac2187c26088b5098e993cb9d848b13c0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8a5eda7aac86cd8963f44653ff9d31dac2187c26088b5098e993cb9d848b13c0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6e681f460b7b80d37ecbea82c42cbf4bef465de56a672a1346327318939ae30a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "698aac14f5d517a06fc2a14ba35ff983aeff5b453ceeca244d3cfb3671661315"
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
