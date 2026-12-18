class StripeCli < Formula
  desc "Command-line tool for Stripe"
  homepage "https://docs.stripe.com/stripe-cli"
  url "https://github.com/stripe/stripe-cli/archive/refs/tags/v1.57.0.tar.gz"
  sha256 "c86036da6d18a2b0b5fef6612c24c02c4525162fbf956e4c3ed213083bd666d9"
  license "Apache-2.0"

  # Upstream creates releases as pre-releases before promoting them
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f0f974479ca9dac10dd42409537fa9ab8fb969b5c447c1927b7f2678b7c89802"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1ed4b6462b00595f3e49aee3b53b3aba6d3e07fa4a533e770a974ceeb711f6c9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1ed4b6462b00595f3e49aee3b53b3aba6d3e07fa4a533e770a974ceeb711f6c9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1ed4b6462b00595f3e49aee3b53b3aba6d3e07fa4a533e770a974ceeb711f6c9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "16faba01ec1ee43e3d6463fa35fba2f571d0d150466d7a41c2b0c2368e6453f6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f3f14fff8f84563fa3346307c82e9c48d803c0597166d3b32ffbd45b51d66da8"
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
