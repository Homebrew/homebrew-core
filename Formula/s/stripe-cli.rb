class StripeCli < Formula
  desc "Command-line tool for Stripe"
  homepage "https://docs.stripe.com/stripe-cli"
  url "https://github.com/stripe/stripe-cli/archive/refs/tags/v1.55.20.tar.gz"
  sha256 "b057662b2ceabffb7ffc3e3e6c70b13748185f154e4d1d41f81ff1088b349f45"
  license "Apache-2.0"

  # Upstream creates releases as pre-releases before promoting them
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "89455f52005ffed870a2f4c468164a299430bd05d1053bc1ef66d992451ae36c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a6b4b78929d15efbde31ff79742d1ea045d687eff11308f8bb17df1a5cf869a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6b4b78929d15efbde31ff79742d1ea045d687eff11308f8bb17df1a5cf869a6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6b4b78929d15efbde31ff79742d1ea045d687eff11308f8bb17df1a5cf869a6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0a8ce91d0a360df6fbe7fa015a67dea2ff853e3aff26bb1235b9362811aecc34"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bcabc82904edad6e910c3cd27c6c5e2ae1bd6e13207a9868e00c9c9f980cae8d"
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
