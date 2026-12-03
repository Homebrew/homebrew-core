class LivekitCli < Formula
  desc "Command-line interface to LiveKit"
  homepage "https://livekit.io"
  url "https://github.com/livekit/livekit-cli/archive/refs/tags/v2.20.2.tar.gz"
  sha256 "6ee27198b12dac9ae8e782eb17491b5c192aacfe5c6ec651927030ea8ee44bf1"
  license "Apache-2.0"
  head "https://github.com/livekit/livekit-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8205f77d21b1a9ea215c23dc5a859cfb5866572d254de881107984d7e149657b"
    sha256 cellar: :any, arm64_golden_gate: "fa16803aab79bbcca699697067481d348a8c122d7ce1dba166926bb3231443a5"
    sha256 cellar: :any, arm64_tahoe:       "c6241360b976410052457618228c620b32df33570defe6b92fcc0e506a75c739"
    sha256 cellar: :any, arm64_sequoia:     "e5a820718646d6cf3cb26820d35d4356de44b3dbf3053ae9b48fe1520e142dec"
    sha256 cellar: :any, arm64_linux:       "6c5c332f30c8f7ba134d8c3200049f79f8aadb5ba72b4c83296846074237650a"
    sha256 cellar: :any, x86_64_linux:      "6d233c76ef147466d97bd69171d40a697de69569837550039c1b383561f8c9e6"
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

    bin.install_symlink "lk" => "livekit-cli"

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
