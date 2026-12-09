class LivekitCli < Formula
  desc "Command-line interface to LiveKit"
  homepage "https://livekit.io"
  url "https://github.com/livekit/livekit-cli/archive/refs/tags/v3.0.0.tar.gz"
  sha256 "85ab15dc9179a533a37b0e4f3196b5e1a5de3353f5e0a55bf8c88ab75a571234"
  license "Apache-2.0"
  head "https://github.com/livekit/livekit-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e7ee9e06a7f5256e9a3e9d89a06ba6eec2b2a2e401ff2000137fb7b6beb8a973"
    sha256 cellar: :any, arm64_golden_gate: "17abefd7af2c11775cc076117f2b20c7587db7a5253c6b1ff6849f2a59c58f87"
    sha256 cellar: :any, arm64_tahoe:       "cc52bfdb666d90abdbdc0b356e95da09de481cf30303200539b6778f1d92b33d"
    sha256 cellar: :any, arm64_sequoia:     "cfb65144a0c8eed2322d07788177e6d6db0ffb879fdf97a81d35b305709feff6"
    sha256 cellar: :any, arm64_linux:       "e40a0128530aaf18b8a6ea94f4f028439cb31fa7483f073d8fca2143d455e346"
    sha256 cellar: :any, x86_64_linux:      "73bba106ac5d2676b8b5657dca11bbb2836db762706c642ec75d5d8e753dfccd"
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
