class StripeCli < Formula
  desc "Command-line tool for Stripe"
  homepage "https://docs.stripe.com/stripe-cli"
  url "https://github.com/stripe/stripe-cli/archive/refs/tags/v1.56.1.tar.gz"
  sha256 "d607e1fce6bdc7833a7c4e5e60086e06983501275d3241568a0bf71c8dfab036"
  license "Apache-2.0"

  # Upstream creates releases as pre-releases before promoting them
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "28602efd0d65e7600756b804414b997568cc36f03c5f04097fca94f3b80af360"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4383214efa5f7223672660a942ebbf4f838c109972a3c6bb9d8dab91fd7a906c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4383214efa5f7223672660a942ebbf4f838c109972a3c6bb9d8dab91fd7a906c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4383214efa5f7223672660a942ebbf4f838c109972a3c6bb9d8dab91fd7a906c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ea117667facbb6c4870de07b6d7b0b649f7cb00d9408d84030e6d6b77861b944"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "21b928c059fc0d2172785dca7e11da27e21f056f2bca06aca14bc482a6cf4f14"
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
