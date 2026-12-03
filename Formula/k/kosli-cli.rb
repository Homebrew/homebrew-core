class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.62.0.tar.gz"
  sha256 "6cb467f619c3cd8be70ec1c93ee3fcc72d52a91e125a30f7ef3b7e5ff0c1f88f"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "19acc4d4f768a96b87ed01588b353dd094ffc24d30472cbe9fa2a595fd44c4d5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4fdf66180bf07930ad2b01d220dcfc2b62af5e3cae9a36ef64c8ddb64eb5af1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e78a4165da845f6650d244fd1779b6fc64e45f95618f8601205a0f9c926ce1df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cfe8af098e2b38a6eeddadba1db70dfe69a27378b1a24bc6a995ba3754cab2de"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "55ea2984d2893dfb9dce162f9c5be9281edd67e2b7b9a59d183449c278159774"
    sha256 cellar: :any,                 x86_64_linux:      "d4639522a8ef739e669e3afdd62fb70277794d0797bbd2037f7c0bfdee8734a0"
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
