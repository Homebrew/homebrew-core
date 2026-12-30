class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.69.0.tar.gz"
  sha256 "98f02e5218917f05863195e0f8d72f5f338f63edcd4a409eea981a0401573856"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2e1974441c4ffeee5cb382a3da87626ded2ec7a4643fa032f8c3363ff610905a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9d09ebf697959b648c5a42b5603d1941d768b8ac53c17e575bcadfda4df760e7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a293d129c5b12c45b65b62447a925ecaf2c1dfac99b449ffcb367e6406eb71e2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f5228ae3d5ce14b428165591403708b54d10cdd86c40c2c9ce773028d62c9e00"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "26709f869e792aaff5469b9fd7d682abedb467a68eab69212694f0ec8063238d"
    sha256 cellar: :any,                 x86_64_linux:      "bbd21dfb049caeb70363f551de5d2350b8889ed051f625fa772c8c883433f816"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/kosli-dev/cli/internal/version.version=#{version}
      -X github.com/kosli-dev/cli/internal/version.gitCommit=#{tap.user}
      -X github.com/kosli-dev/cli/internal/version.gitTreeState=clean
    ]
    system "go", "build", *std_go_args(output: bin/"kosli", ldflags:), "./cmd/kosli"

    generate_completions_from_executable(bin/"kosli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kosli version")

    assert_match "OK", shell_output("#{bin}/kosli status")
  end
end
