class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.139.0.tar.gz"
  sha256 "339f5291dec003f094ec7e02ba23d5689c70c834726afbc970def225bf79c3ee"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6beff3045ba05b1215729a8a2e9071c679df20765a1c2bf553ef98a2485b4a2e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1254d1ce13bedf065f849ea6b25a79d1904dcf93b7bbd8e9fc062e073729e7b7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1254d1ce13bedf065f849ea6b25a79d1904dcf93b7bbd8e9fc062e073729e7b7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1254d1ce13bedf065f849ea6b25a79d1904dcf93b7bbd8e9fc062e073729e7b7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "06d630218c8d7ca89d23e881a6b185f9b8abc403a788be07e5d552aafce9bce8"
    sha256 cellar: :any,                 x86_64_linux:      "e3798200b2f88c9dacd2eab0eb0afa4ea3fa4f8db5b9c791c3df6689382477df"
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
