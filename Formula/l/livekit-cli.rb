class LivekitCli < Formula
  desc "Command-line interface to LiveKit"
  homepage "https://livekit.io"
  url "https://github.com/livekit/livekit-cli/archive/refs/tags/v3.0.2.tar.gz"
  sha256 "23ab68482a7ab1bc8c8ef01fcd019f03d8ff720f419c7e4a721b0c2f02d3bcd5"
  license "Apache-2.0"
  head "https://github.com/livekit/livekit-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7a21dd4647d18aff9802ff87df520c7000a09ed7bb7ee922abb9fd48dc606f7a"
    sha256 cellar: :any, arm64_golden_gate: "68ec305c4d9efbb017bc5d8313ac4475718a82716f98322dd4000c4aa2775d0f"
    sha256 cellar: :any, arm64_tahoe:       "032012734206aad22b7744a35b514d2cb11cd3d32decfeb13843382d272b2f84"
    sha256 cellar: :any, arm64_sequoia:     "fbe473383e2294e1cefe47f56d66a80fe8be0a1772df5329d27c543ea4b7df88"
    sha256 cellar: :any, arm64_linux:       "98f53d938c8b9c5d19fdb3a5d314e8fbe5024b0d30f196bdb37775b8bcb39c94"
    sha256 cellar: :any, x86_64_linux:      "b1fef6f4597cc02ad437b319ae6bd34f84ba2dc8c51fab167a1288ab0b59245e"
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
