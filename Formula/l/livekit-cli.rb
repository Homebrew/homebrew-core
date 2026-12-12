class LivekitCli < Formula
  desc "Command-line interface to LiveKit"
  homepage "https://livekit.io"
  url "https://github.com/livekit/livekit-cli/archive/refs/tags/v3.0.1.tar.gz"
  sha256 "75441a4291322d8d550cbcb1f722c60cc2cfc45bc6c65235025c2bca3ca25e5a"
  license "Apache-2.0"
  head "https://github.com/livekit/livekit-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "dfe20e2dfd7fc38e062e60c25aea1b47c4d1e9f0244100ba6af3dd338173dfbb"
    sha256 cellar: :any, arm64_golden_gate: "6de325a52c129ad101cc186ce383d55f072d5538f6f5a0e1f394127354e4f9f4"
    sha256 cellar: :any, arm64_tahoe:       "10da3cec682a83dd6675f667cec69ff66fcc16b29c2c39d034fbc6551cd4a4db"
    sha256 cellar: :any, arm64_sequoia:     "a4b29fd37631c71b0be45a319c9b546523295e98b0194ba40f5aa4af907ce8da"
    sha256 cellar: :any, arm64_linux:       "bba37eba51c84d0d9b57968f7f07a8e1c3788ae07c0e90788dde55cf34f239a0"
    sha256 cellar: :any, x86_64_linux:      "b86c2a237b3dfedb2fa0664366fbe3aed50c97d8cd5d94d7fc3b3c8f3375a57e"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "portaudio"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"
    system "go", "build", *std_go_args(tags: "portaudio_system", output: bin/"lk"), "./cmd/lk"

    bash_completion.install "autocomplete/bash_autocomplete" => "lk"
    zsh_completion.install "autocomplete/zsh_autocomplete" => "_lk"
    generate_completions_from_executable(bin/"lk", "generate-fish-completion",
                                         shell_parameter_format: :none, shells: [:fish])
  end

  test do
    output = shell_output("#{bin}/lk token create --list --api-key key --api-secret secret 2>&1")
    assert_match "valid for (mins): 5", output
    assert_match "lk version #{version}", shell_output("#{bin}/lk --version")
  end
end
