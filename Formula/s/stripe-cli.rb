class StripeCli < Formula
  desc "Command-line tool for Stripe"
  homepage "https://docs.stripe.com/stripe-cli"
  url "https://github.com/stripe/stripe-cli/archive/refs/tags/v1.56.2.tar.gz"
  sha256 "baf3a6b3e6d12ed3092aaa6c80b14c885c897e977bb9c48f6a552e0d886f2496"
  license "Apache-2.0"

  # Upstream creates releases as pre-releases before promoting them
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a0b50d2da2c7fcf31033d3b995d4aa6c1dee08c4c264aeeb7829ccdf8437c04b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "41ed4d11181c2a41cc97da577bdfba9526ad633e6144d44400df9ae5246e44bf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "41ed4d11181c2a41cc97da577bdfba9526ad633e6144d44400df9ae5246e44bf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "41ed4d11181c2a41cc97da577bdfba9526ad633e6144d44400df9ae5246e44bf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "09962099223c9b3bbf094996e0f2ce7352cc1fa470c955e4370ae59d80bbafe2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1db911e70d075d8cf6f297b0d61d7660d271913ab6c3883a98b1bd9f6ba40464"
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
