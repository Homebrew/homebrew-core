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
    manifest_sha256 "94f0ecbe9f799269398211287f42f9c204e67a2e82e203354affff41ff1663d4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "60e155350b71fe2624788532d3703f28e7d409bee9109963bcc49ab8951e065d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "60e155350b71fe2624788532d3703f28e7d409bee9109963bcc49ab8951e065d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "60e155350b71fe2624788532d3703f28e7d409bee9109963bcc49ab8951e065d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6218798557f80c8632d9072cd7b9f2f1a50f9f66e8e0fc4628629ff09c45490b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bd35d12eaa2807c6a8a88b255cebee969008606b83ae406efd625d376e48e432"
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
