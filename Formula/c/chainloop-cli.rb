class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.141.0.tar.gz"
  sha256 "332a92ab3355919fea2165124436694dcb4c448388e549e502691a6698c10836"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5bde2cef071a4a19ed87d2b66d1b0d812cee94fc5a2ae2f55672980399931c35"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "684fc14dab110a64f48fc8578ca7e2df807a0a6183175ddda3c395db9e1afceb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "684fc14dab110a64f48fc8578ca7e2df807a0a6183175ddda3c395db9e1afceb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "684fc14dab110a64f48fc8578ca7e2df807a0a6183175ddda3c395db9e1afceb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1e23445be61e73902f56a7d9cfb4d528a18263ace68c4f02073f1a046ab9713e"
    sha256 cellar: :any,                 x86_64_linux:      "aa9d25afd053b210621f862b830c5089c3b295ffa330b016879683e36e2a6526"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/chainloop-dev/chainloop/app/cli/cmd.Version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"chainloop"), "./app/cli"

    generate_completions_from_executable(bin/"chainloop", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/chainloop version 2>&1")

    output = shell_output("#{bin}/chainloop artifact download 2>&1", 1)
    assert_match "chainloop auth login", output
  end
end
