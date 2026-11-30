class StripeCli < Formula
  desc "Command-line tool for Stripe"
  homepage "https://docs.stripe.com/stripe-cli"
  url "https://github.com/stripe/stripe-cli/archive/refs/tags/v1.55.17.tar.gz"
  sha256 "e7ab92aa7f987e14a1cc29b25fb3f750b1040a2a6f5c70ae38d3d2130bc2570d"
  license "Apache-2.0"

  # Upstream creates releases as pre-releases before promoting them
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1c514ec3f54c2f0ffd4fb1d197d07f38e38fbe38dfe59ba7154986f3737611ed"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9558f259c59df78d238e73ba6989e85c392fb7f35ae828fe8831c73cc99da3ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9558f259c59df78d238e73ba6989e85c392fb7f35ae828fe8831c73cc99da3ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9558f259c59df78d238e73ba6989e85c392fb7f35ae828fe8831c73cc99da3ac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5755f000ed1e000264f0a1d7c2839a5899765f5716444d52c32445b6dbc20262"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b991404bd114af3a1bd995fb67f21c0fb9b492db7b350e8b5684d4f5cd70fdce"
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
